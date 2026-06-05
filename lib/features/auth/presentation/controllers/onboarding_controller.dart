import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingController extends StateNotifier<bool> {
  OnboardingController() : super(false);

  void complete() {
    state = true;
  }
}

final onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, bool>((ref) {
      return OnboardingController();
    });
