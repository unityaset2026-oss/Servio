# Provider Chat and Offer Actions Plan

## Context

Provider home navigation currently includes a `Mesajlar` tab, but `navIndex == 4`
falls through to the generic `Yakinda...` placeholder. Accepted offer detail also
shows appointment and payment sections, but it does not provide a direct chat
action.

Current chat flow already supports both customer and provider participants:

- Conversations are created through `get_or_create_conversation_for_job`.
- The RPC requires an accepted offer for the job/provider pair.
- Message sending uses `send_chat_message`.
- Conversation list uses `get_my_conversations`.
- Chat detail uses Supabase Realtime on `public.messages`.

The implementation should reuse the existing chat repository, providers, routes,
and conversation bootstrap controller.

## Goals

- Open the real conversation list from the provider `Mesajlar` tab.
- Add a chat action to accepted offer detail.
- Keep chat unavailable for pending, rejected, or cancelled offers.
- Avoid changing the existing accepted-job action panel behavior.
- Keep the change scoped to UI wiring and existing controller reuse.

## Non-Goals

- Do not redesign the chat screen.
- Do not change chat database schema or RPC contracts.
- Do not add direct deep-link URL parsing for chat detail.
- Do not move appointment actions unless needed for layout consistency.
- Do not enable or change push notification infrastructure.

## Implementation Plan

### 1. Wire Provider Messages Tab

File:

- `lib/features/catalog/presentation/screens/provider_home_screen.dart`

Current behavior:

```dart
1 => const ProviderAvailableJobsScreen(),
2 => const MyOffersScreen(),
5 => const ProviderProfileTab(),
_ => const Center(child: Text('Yakinda...')),
```

Required behavior:

```dart
1 => const ProviderAvailableJobsScreen(),
2 => const MyOffersScreen(),
4 => const ConversationsScreen(),
5 => const ProviderProfileTab(),
_ => const Center(child: Text('Yakinda...')),
```

Add import:

```dart
import '../../../chat/presentation/screens/conversations_screen.dart';
```

Expected result:

- Provider taps `Mesajlar`.
- `ConversationsScreen` renders instead of the placeholder.

### 2. Verify Provider Conversation Parameters

File:

- `lib/features/chat/presentation/screens/conversations_screen.dart`

The current provider path sends:

```dart
role: 'provider',
profileId: currentUserId
```

This matches the RPC contract because `get_my_conversations` resolves provider
participation through:

```sql
provider_profiles.profile_id = p_profile_id
```

No change is expected unless manual testing shows that provider role detection is
stale. If the list is empty for a provider who has accepted offers, verify:

- `profileSetupControllerProvider.selectedRole`
- `authControllerProvider.session.user.id`
- `provider_profiles.profile_id`

If role detection is stale, update role resolution to prefer the persisted
profile role over a stale local selection state.

### 3. Add Accepted Offer Chat Action

Create file:

- `lib/features/offers/presentation/widgets/offer_detail_actions_section.dart`

Responsibilities:

- Render only for accepted offers.
- Show a primary chat button.
- Use different Turkish labels by role:
  - Provider: `Musteriye Mesaj At`
  - Customer: `Ustaya Mesaj At`
- Show loading state while opening/creating the conversation.
- Show `Mesajlasma baslatilamadi.` snackbar on failure.

The widget should use:

```dart
conversationBootstrapControllerProvider
```

and call:

```dart
openConversation(
  jobId: offer.jobId,
  providerId: offer.providerId,
)
```

On success:

```dart
context.push(RoutePaths.chatDetail, extra: conversation.id);
```

### 4. Insert Action Section Into Offer Detail

File:

- `lib/features/offers/presentation/screens/offer_detail_screen.dart`

Add the new actions section inside the accepted-offer block, before appointment
and payment sections.

Suggested order:

1. Status header
2. Profile section
3. Accepted offer actions section
4. Appointment section
5. Payment section
6. Offer information
7. Description
8. Related job summary

Condition:

```dart
if (isAccepted && postAcceptanceState != null) ...
```

The chat action should not depend on an appointment existing. Accepted offer is
the only required precondition.

### 5. Preserve Appointment Detail Behavior

File:

- `lib/features/offers/presentation/widgets/offer_detail_appointment_section.dart`

No functional change is required.

Current behavior:

- If no appointment exists, show `Musteri henuz randevu planlamadi.`
- If appointment exists, show `Randevu Detayina Git`.

The chat action should live outside this section so the provider can message the
customer even when no appointment has been planned.

### 6. Keep RPC Contract Intact

No database changes are required.

The existing RPC already validates the business rule:

- Job exists.
- Caller is the customer or the provider profile owner.
- Accepted offer exists for `job_id + provider_id`.
- Existing conversation is reused.
- Missing conversation is created.

Relevant files:

- `supabase/migrations/20260611110000_post_acceptance_flow.sql`
- `lib/features/chat/presentation/controllers/conversation_bootstrap_controller.dart`
- `lib/features/chat/data/chat_repository.dart`

### 7. Manual Test Plan

Use seeded local accounts:

| Role | Email | Password |
| --- | --- | --- |
| Customer | `e2e-customer@servio.test` | `Test1234!` |
| Provider | `e2e-provider@servio.test` | `Test1234!` |
| Stranger | `e2e-stranger@servio.test` | `Test1234!` |

Provider messages tab:

1. Log in as `e2e-provider@servio.test`.
2. Tap bottom nav `Mesajlar`.
3. Confirm the real `Mesajlar` screen opens.
4. Confirm `Yakinda...` is no longer shown.

Provider accepted offer detail:

1. Log in as `e2e-provider@servio.test`.
2. Open `Teklifler`.
3. Filter or locate the accepted offer.
4. Open offer detail.
5. Confirm `Musteriye Mesaj At` is visible.
6. Tap it.
7. Confirm chat detail opens.
8. Send a text message.

Customer receives message:

1. Log out.
2. Log in as `e2e-customer@servio.test`.
3. Open `Mesajlar`.
4. Confirm the same conversation is visible.
5. Open it and verify the provider message.
6. Reply to the provider.

Unauthorized user:

1. Log in as `e2e-stranger@servio.test`.
2. Confirm this user does not see the conversation.
3. If attempting direct chat access with a known conversation id, confirm RLS/RPC
   prevents message access or sending.

### 8. Automated Test Plan

Add or update widget tests:

- Provider home renders `ConversationsScreen` when provider nav index is `4`.
- Accepted offer detail shows the chat action.
- Pending, rejected, and cancelled offer details do not show the chat action.
- Chat action calls `openConversation` with `offer.jobId` and `offer.providerId`.
- Successful bootstrap navigates to `RoutePaths.chatDetail`.
- Failed bootstrap shows `Mesajlasma baslatilamadi.`.

Existing tests to consider:

- `test/features/jobs/presentation/widgets/job_accepted_action_panel_test.dart`
- `test/features/chat/presentation/controllers/chat_providers_test.dart`
- Offer detail tests if present; otherwise add focused coverage for the new
  action widget.

### 9. Verification Commands

Run after implementation:

```bash
flutter analyze
flutter test
```

If generated code is not touched, `build_runner` is not required.

## Risks

- Provider role may be stale in `profileSetupControllerProvider`, causing
  `ConversationsScreen` to query as customer and return an empty list.
- `Offer.providerId` is `provider_profiles.id`, not `profiles.id`. This is
  correct for `get_or_create_conversation_for_job` and must not be changed.
- Chat detail route currently expects `conversationId` through `extra`, so the
  new action must use `context.push(RoutePaths.chatDetail, extra: id)`.
- Existing local Supabase must be running and seeded for manual tests.

## Acceptance Criteria

- Provider `Mesajlar` tab no longer shows `Yakinda...`.
- Provider can open conversation list from the bottom nav.
- Accepted offer detail shows a message action.
- Message action opens or creates the correct conversation.
- Message action is hidden for non-accepted offers.
- Customer and provider can exchange messages in the same conversation.
- Stranger user cannot access or send messages in that conversation.
