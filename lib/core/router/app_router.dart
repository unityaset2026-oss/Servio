import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../constants/route_paths.dart';
import 'route_guards.dart';
import '../../features/auth/domain/auth_session.dart';
import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/auth/presentation/controllers/auth_providers.dart';
import '../../features/auth/presentation/controllers/onboarding_controller.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/catalog/presentation/screens/customer_home_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/catalog/presentation/screens/provider_home_screen.dart';
import '../../features/profile/presentation/controllers/profile_setup_controller.dart';
import '../../features/profile/presentation/screens/profile_setup_select_screen.dart';
import '../../features/profile/presentation/screens/customer_profile_setup_screen.dart';
import '../../features/profile/presentation/screens/provider_profile_setup_screen.dart';
import '../../features/profile/presentation/screens/application_success_screen.dart';
import '../../features/profile/presentation/screens/provider_application_status_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/provider_profile_screen.dart';
import '../../features/profile/presentation/screens/corporate_profile_screen.dart';
import '../../features/profile/presentation/screens/profile_edit_screen.dart';
import '../../features/provider_portfolio/presentation/screens/portfolio_edit_screen.dart';
import '../../features/profile/domain/corporate_profile.dart';
import '../../features/profile/domain/profile.dart';
import '../../features/jobs/domain/job.dart';
import '../../features/jobs/presentation/screens/job_create_screen.dart';
import '../../features/jobs/presentation/screens/my_jobs_screen.dart';
import '../../features/jobs/presentation/screens/job_detail_screen.dart';
import '../../features/jobs/presentation/screens/provider_available_jobs_screen.dart';
import '../../features/offers/presentation/screens/offer_create_screen.dart';
import '../../features/offers/presentation/screens/my_offers_screen.dart';
import '../../features/offers/presentation/screens/offer_detail_screen.dart';
import '../../features/offers/domain/offer.dart';
import '../../features/appointments/domain/appointment.dart';
import '../../features/appointments/presentation/screens/appointment_create_screen.dart';
import '../../features/appointments/presentation/screens/appointment_detail_screen.dart';
import '../../features/appointments/presentation/screens/appointments_list_screen.dart';
import '../../features/chat/domain/conversation.dart';
import '../../features/chat/presentation/screens/conversations_screen.dart';
import '../../features/chat/presentation/screens/chat_detail_screen.dart';
import '../../features/reviews/presentation/screens/review_create_screen.dart';
import '../../features/profile/presentation/screens/public_provider_profile_screen.dart';
import '../../features/catalog/presentation/screens/provider_search_screen.dart';
import '../../features/favorites/presentation/screens/favorite_providers_screen.dart';
import '../../features/emergency/presentation/screens/emergency_request_screen.dart';
import '../../features/emergency/presentation/screens/emergency_location_picker_screen.dart';
import '../../features/emergency/presentation/screens/provider_emergency_jobs_screen.dart';
import '../../features/emergency/presentation/screens/live_tracking_screen.dart';
import '../../features/auth/presentation/navigation/auth_redirector.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(
        path: RoutePaths.home,
        name: 'home',
        builder: (context, state) => const CustomerHomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.providerHome,
        name: 'provider-home',
        builder: (context, state) => const ProviderHomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RoutePaths.welcome,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.otp,
        name: 'otp',
        builder: (context, state) {
          final phone = state.extra is String ? state.extra as String : null;
          return OtpVerificationScreen(phoneNumber: phone ?? '5XX XXX XX XX');
        },
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.resetPassword,
        name: 'reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.admin,
        name: 'admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: RoutePaths.profileSetup,
        name: 'profile-setup',
        builder: (context, state) => const ProfileSetupSelectScreen(),
      ),
      GoRoute(
        path: RoutePaths.customerProfileSetup,
        name: 'customer-profile-setup',
        builder: (context, state) => const CustomerProfileSetupScreen(),
      ),
      GoRoute(
        path: RoutePaths.providerProfileSetup,
        name: 'provider-profile-setup',
        builder: (context, state) => const ProviderProfileSetupScreen(),
      ),
      GoRoute(
        path: RoutePaths.applicationSuccess,
        name: 'application-success',
        builder: (context, state) => const ApplicationSuccessScreen(),
      ),
      GoRoute(
        path: RoutePaths.providerApplicationStatus,
        name: 'provider-application-status',
        builder: (context, state) => const ProviderApplicationStatusScreen(),
      ),
      GoRoute(
        path: RoutePaths.profile,
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.providerProfile,
        name: 'provider-profile',
        builder: (context, state) => const ProviderProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.corporateProfile,
        name: 'corporate-profile',
        builder: (context, state) => const CorporateProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.profileEdit,
        name: 'profile-edit',
        builder: (context, state) {
          final (Profile profile, CorporateProfile? corporateProfile) =
              state.extra as (Profile, CorporateProfile?);
          return ProfileEditScreen(
            profile: profile,
            corporateProfile: corporateProfile,
          );
        },
      ),
      GoRoute(
        path: RoutePaths.portfolioEdit,
        name: 'portfolio-edit',
        builder: (context, state) {
          final providerId = state.extra as String;
          return PortfolioEditScreen(providerId: providerId);
        },
      ),
      GoRoute(
        path: RoutePaths.jobCreate,
        name: 'job-create',
        builder: (context, state) => const JobCreateScreen(),
      ),
      GoRoute(
        path: RoutePaths.myJobs,
        name: 'my-jobs',
        builder: (context, state) => const MyJobsScreen(),
      ),
      GoRoute(
        path: RoutePaths.jobDetail,
        name: 'job-detail',
        builder: (context, state) {
          final job = state.extra as Job;
          return JobDetailScreen(job: job);
        },
      ),
      GoRoute(
        path: RoutePaths.providerJobs,
        name: 'provider-jobs',
        builder: (context, state) => const ProviderAvailableJobsScreen(),
      ),
      GoRoute(
        path: RoutePaths.offerCreate,
        name: 'offer-create',
        builder: (context, state) {
          final job = state.extra as Job;
          return OfferCreateScreen(job: job);
        },
      ),
      GoRoute(
        path: RoutePaths.myOffers,
        name: 'my-offers',
        builder: (context, state) => const MyOffersScreen(),
      ),
      GoRoute(
        path: RoutePaths.offerDetail,
        name: 'offer-detail',
        builder: (context, state) {
          final offer = state.extra as Offer;
          return OfferDetailScreen(offer: offer);
        },
      ),
      GoRoute(
        path: RoutePaths.appointmentCreate,
        name: 'appointment-create',
        builder: (context, state) {
          final (Job job, Offer offer) = state.extra as (Job, Offer);
          return AppointmentCreateScreen(job: job, offer: offer);
        },
      ),
      GoRoute(
        path: RoutePaths.appointmentDetail,
        name: 'appointment-detail',
        builder: (context, state) {
          final appointment = state.extra as Appointment;
          return AppointmentDetailScreen(appointment: appointment);
        },
      ),
      GoRoute(
        path: RoutePaths.appointmentsList,
        name: 'appointments-list',
        builder: (context, state) => const AppointmentsListScreen(),
      ),
      GoRoute(
        path: RoutePaths.conversations,
        name: 'conversations',
        builder: (context, state) => const ConversationsScreen(),
      ),
      GoRoute(
        path: RoutePaths.chatDetail,
        name: 'chat-detail',
        builder: (context, state) {
          final conversation = state.extra as Conversation;
          return ChatDetailScreen(conversation: conversation);
        },
      ),
      GoRoute(
        path: RoutePaths.reviewCreate,
        name: 'review-create',
        builder: (context, state) {
          final (String jobId, String customerId, String providerId, String providerName) =
              state.extra as (String, String, String, String);
          return ReviewCreateScreen(
            jobId: jobId,
            customerId: customerId,
            providerId: providerId,
            providerName: providerName,
          );
        },
      ),
      GoRoute(
        path: RoutePaths.providerPublicProfile,
        name: 'provider-public-profile',
        builder: (context, state) {
          final providerId = state.extra as String;
          return PublicProviderProfileScreen(providerId: providerId);
        },
      ),
      GoRoute(
        path: RoutePaths.providerSearch,
        name: 'provider-search',
        builder: (context, state) => const ProviderSearchScreen(),
      ),
      GoRoute(
        path: RoutePaths.favorites,
        name: 'favorites',
        builder: (context, state) => const FavoriteProvidersScreen(),
      ),
      GoRoute(
        path: RoutePaths.emergencyRequest,
        name: 'emergency-request',
        builder: (context, state) => const EmergencyRequestScreen(),
      ),
      GoRoute(
        path: RoutePaths.emergencyLocationPicker,
        name: 'emergency-location-picker',
        builder: (context, state) => const EmergencyLocationPickerScreen(),
      ),
      GoRoute(
        path: RoutePaths.providerEmergencyJobs,
        name: 'provider-emergency-jobs',
        builder: (context, state) => const ProviderEmergencyJobsScreen(),
      ),
      GoRoute(
        path: RoutePaths.emergencyLiveTracking,
        name: 'emergency-live-tracking',
        builder: (context, state) {
          final (Appointment appointment, String jobId, String providerId) =
              state.extra as (Appointment, String, String);
          return LiveTrackingScreen(
            appointment: appointment,
            jobId: jobId,
            providerId: providerId,
          );
        },
      ),
    ],
    errorBuilder: (context, state) {
      debugPrint('Router error at ${state.uri}: ${state.error}');
      return _RouteErrorScreen(
        fallbackLocation: _fallbackLocation(ref),
        isAuthenticated: ref.read(authControllerProvider).isAuthenticated,
      );
    },
  );
});

String _fallbackLocation(Ref ref) {
  return AuthRedirector.getTargetLocation(ref);
}

String? _redirect(Ref ref, GoRouterState state) {
  final location = state.uri.path;
  final authState = ref.read(authControllerProvider);
  final access = RouteGuards.accessFor(location);

  if (location == RoutePaths.splash) {
    return null;
  }

  // Authenticated users skip onboarding and auth screens
  if (authState.isAuthenticated) {
    // Ensure onboarding is marked as seen
    final hasSeenOnboarding = ref.read(onboardingControllerProvider);
    if (!hasSeenOnboarding) {
      ref.read(onboardingControllerProvider.notifier).complete();
    }

    final profileState = ref.read(profileSetupControllerProvider);

    if (RouteGuards.isGuestOnly(location) || location == RoutePaths.onboarding) {
      if (profileState.isStatusLoading) {
        return null;
      }
      return AuthRedirector.getTargetLocation(ref);
    }

    if (profileState.isStatusLoading) return null;

    final onProfileSetup = RouteGuards.isProfileSetupRoute(location);
    final isProviderPending =
        profileState.selectedRole == UserRole.provider &&
        profileState.providerVerificationStatus != null &&
        !profileState.isCompleted;

    if (isProviderPending &&
        !RouteGuards.isAllowedWhenProviderPending(location) &&
        !onProfileSetup) {
      return RoutePaths.providerApplicationStatus;
    }

    if (!profileState.isCompleted &&
        !onProfileSetup &&
        !(isProviderPending &&
            RouteGuards.isAllowedWhenProviderPending(location))) {
      // If profile is not completed and not on a setup route, redirect to setup
      // exception: provider status screen is a setup route
      return AuthRedirector.getTargetLocation(ref);
    }

    if (profileState.isCompleted &&
        onProfileSetup &&
        location != RoutePaths.applicationSuccess) {
      // Profile completed, should not be on setup routes
      return AuthRedirector.getTargetLocation(ref);
    }

    // Role-based home check
    if (profileState.selectedRole == UserRole.provider &&
        location == RoutePaths.home) {
      return RoutePaths.providerHome;
    }

    if (access == RouteAccess.admin &&
        profileState.selectedRole != UserRole.admin) {
      return AuthRedirector.getTargetLocation(ref);
    }
  } else {
    // Unauthenticated
    if (access != RouteAccess.public) {
      return AuthRedirector.getTargetLocation(ref);
    }

    // Onboarding/Guest only screens logic
    final hasSeenOnboarding = ref.read(onboardingControllerProvider);
    if (!hasSeenOnboarding &&
        location != RoutePaths.onboarding &&
        location != RoutePaths.register) {
      return RoutePaths.onboarding;
    }

    if (hasSeenOnboarding && location == RoutePaths.onboarding) {
      return RoutePaths.welcome;
    }
  }

  return null;
}

@visibleForTesting
UserRole roleForAuthState(AuthControllerState authState) {
  return authState.session?.user.role ?? UserRole.customer;
}

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(this._ref) {
    _subscriptions = [
      _ref.listen<_RouterAuthSnapshot>(
        authControllerProvider.select<_RouterAuthSnapshot>(
          (state) => _RouterAuthSnapshot(
            userId: state.session?.user.id,
            role: state.session?.user.role,
          ),
        ),
        (previous, next) {
          final nextSession = _ref.read(authControllerProvider).session;
          if (nextSession == null) {
            _lastProfileStatusUserId = '';
            notifyListeners();
            return;
          }
          if (previous?.userId != next.userId) {
            _loadProfileStatus(nextSession);
          }
          notifyListeners();
        },
      ),
      _ref.listen(onboardingControllerProvider, (_, _) => notifyListeners()),
      _ref.listen(
        profileSetupControllerProvider.select(
          (state) => (
            selectedRole: state.selectedRole,
            isCompleted: state.isCompleted,
            providerVerificationStatus: state.providerVerificationStatus,
            isStatusLoading: state.isStatusLoading,
          ),
        ),
        (_, _) => notifyListeners(),
      ),
    ];

    final session = _ref.read(authControllerProvider).session;
    if (session != null) {
      _loadProfileStatus(session);
    }
  }

  final Ref _ref;
  late final List<ProviderSubscription<Object?>> _subscriptions;
  var _lastProfileStatusUserId = '';

  void _loadProfileStatus(AuthSession session) {
    if (_lastProfileStatusUserId == session.user.id) return;
    _lastProfileStatusUserId = session.user.id;
    unawaited(
      _ref
          .read(profileSetupControllerProvider.notifier)
          .loadProfileSetupStatus(
            userId: session.user.id,
            role: session.user.role,
          ),
    );
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    super.dispose();
  }
}

class _RouterAuthSnapshot {
  const _RouterAuthSnapshot({required this.userId, required this.role});

  final String? userId;
  final UserRole? role;

  @override
  bool operator ==(Object other) {
    return other is _RouterAuthSnapshot &&
        other.userId == userId &&
        other.role == role;
  }

  @override
  int get hashCode => Object.hash(userId, role);
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen({
    required this.fallbackLocation,
    required this.isAuthenticated,
  });

  final String fallbackLocation;
  final bool isAuthenticated;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servio')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.route_outlined, size: 40),
              const SizedBox(height: 16),
              const Text(
                'Sayfa açılamadı',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Güvenli başlangıç ekranına dönebilirsiniz.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => _recover(context),
                child: const Text('Devam Et'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _recover(BuildContext context) async {
    if (isAuthenticated) {
      final container = ProviderScope.containerOf(context, listen: false);
      await container.read(authControllerProvider.notifier).signOut();
      if (!context.mounted) return;
      context.go(RoutePaths.welcome);
      return;
    }

    context.go(fallbackLocation);
  }
}
