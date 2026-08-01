# GEMINI.md

Servio — A mobile marketplace connecting service seekers with technical service providers in Turkey. Flutter + Supabase + Riverpod + go_router.

## Critical Rules

- **Never** commit `.env` files or secrets; **never** push directly to `main`; **never** force-push or bypass hooks
- **No unused code** — dead imports, variables, files get removed
- **No over-engineering** — only build what's asked, skip "might need later" code
- **No `Co-Authored-By`** in commits
- Run `flutter analyze` before every commit (0 errors)

## Language Rules

| Context | Language |
|---|---|
| Code, commits, variables, functions, classes, files, branches, PRs | English |
| UI strings shown to users | Turkish |

## Architecture

Feature-First + Clean Architecture. Every feature lives in `lib/features/<name>/`:

```
lib/features/<name>/
├── data/              # Repository — Supabase calls ONLY here
├── domain/            # freezed models + enums — NO UI/backend deps
└── presentation/
    ├── controllers/   # Riverpod providers
    ├── screens/       # Full-screen widgets
    └── widgets/       # Feature-specific sub-widgets
```

- `lib/shared/widgets/` — only widgets used by **2+ features**
- `lib/core/` — router, theme, config, services, error handling (cross-cutting)

## Tech Stack Summary

- **State:** `flutter_riverpod` — `ConsumerWidget` / `ConsumerStatefulWidget`, providers: `Provider<T>`, `FutureProvider<T>`, `StateProvider<T>`
- **Routing:** `go_router` — `GoRoute` pattern in `app_router.dart`, paths in `route_paths.dart`, guards: `public | authenticated | admin`
- **Models:** `freezed` + `json_serializable` — immutable, `snake_case` JSON keys, always regenerate after changes
- **Backend:** `supabase_flutter` — queries in repositories only, trust RLS
- **Media:** Cloudflare R2 via signed URLs
- **Notifications:** Firebase FCM only
- **Testing:** `flutter_test` + `mocktail` — min 50% coverage

## Code Examples

### freezed Model
```dart
// lib/features/jobs/domain/job.dart
@freezed
class Job with _$Job {
  const factory Job({
    required String id,
    required String title,
    @Default('pending') String status,
  }) = _Job;
  factory Job.fromJson(Map<String, dynamic> json) => _$JobFromJson(json);
}
```

### Repository
```dart
// lib/features/jobs/data/job_repository.dart
class JobRepository {
  final SupabaseClient _supabase;
  JobRepository(this._supabase);

  Future<List<Job>> list(String userId) async {
    final data = await _supabase.from('jobs').select().eq('customer_id', userId);
    return data.map((j) => Job.fromJson(j)).toList();
  }
}
```

### Riverpod Provider
```dart
// lib/features/jobs/presentation/controllers/job_providers.dart
final jobRepoProvider = Provider<JobRepository>((ref) {
  return JobRepository(ref.read(supabaseClientProvider));
});

final myJobsProvider = FutureProvider<List<Job>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  return ref.read(jobRepoProvider).list(userId!);
});
```

### Route Definition
```dart
// In app_router.dart
GoRoute(
  path: RoutePaths.jobDetail,
  builder: (context, state) => JobDetailScreen(jobId: state.pathParameters['id']!),
),
```

## Common Workflows

### Add a new feature
1. `lib/features/<name>/domain/` → freezed model
2. `lib/features/<name>/data/` → repository
3. `lib/features/<name>/presentation/controllers/` → providers
4. `lib/features/<name>/presentation/screens/` → screen widget
5. `lib/core/router/app_router.dart` → add route
6. `lib/core/constants/route_paths.dart` → add path constant
7. `dart run build_runner build --delete-conflicting-outputs`
8. `flutter analyze && flutter test`

### After any change to models or providers
```bash
dart run build_runner build --delete-conflicting-outputs
flutter analyze   # must be 0 errors
flutter test      # all green
```

## Git

```
main       → Production, merge from develop via PR only
develop    → Active development
feature/*  → New features (e.g. feature/job-creation)
fix/*      → Bug fixes
hotfix/*   → Production hotfix, branches off main
```

- Commits: `<type>: <description>` — `feat | fix | refactor | docs | test | chore | style | perf`
- English, imperative mood, max 72 chars
- All merges via GitHub PR (merge commit), no local merges
- Delete feature branches after merge

## Key Files

| File | Purpose |
|---|---|
| `lib/core/router/app_router.dart` | All route definitions |
| `lib/core/constants/route_paths.dart` | Route path constants |
| `lib/core/services/supabase_provider.dart` | Supabase client provider |
| `lib/core/config/app_config.dart` | dart-define reader |
| `lib/core/errors/app_exception.dart` | Error types |
| `pubspec.yaml` | Dependencies |
