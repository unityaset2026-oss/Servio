import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../controllers/auth_providers.dart';
import '../navigation/auth_redirector.dart';
import '../widgets/auth_info_card.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_screen_header.dart';
import '../widgets/auth_shell.dart';
import '../widgets/otp_code_fields.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({
    super.key,
    this.phoneNumber = '+1 555 123 4567',
  });

  final String phoneNumber;

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  static const _otpLength = 6;
  static const _resendSeconds = 45;

  final _focusNodes = List.generate(_otpLength, (_) => FocusNode());
  final _controllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );

  Timer? _timer;
  var _remainingSeconds = _resendSeconds;
  var _hasError = false;

  bool get _canVerify => _controllers.every((c) => c.text.length == 1);

  bool get _canResend => _remainingSeconds == 0;

  String get _displayPhoneNumber {
    return formatPhoneNumberForDisplay(widget.phoneNumber);
  }

  String get _formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    for (final node in _focusNodes) {
      node.dispose();
    }
    for (final controller in _controllers) {
      controller.dispose();
    }
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _remainingSeconds = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  void _onChanged(int index, String value) {
    // Clear the error state as soon as the user edits the code.
    if (_hasError) setState(() => _hasError = false);

    if (value.length == 1 && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    // Hide the keyboard once every code box has a digit.
    if (_controllers.every((c) => c.text.length == 1)) {
      FocusScope.of(context).unfocus();
    }
    setState(() {}); // update button state
  }

  void _onBackspaceOnEmpty(int index) {
    if (index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
  }

  Future<void> _handleVerify() async {
    final code = _controllers.map((c) => c.text).join();
    if (code.length != _otpLength) return;

    setState(() => _hasError = false);
    final success = await ref
        .read(authControllerProvider.notifier)
        .verifyPhoneOtp(
          phone: normalizePhoneNumber(widget.phoneNumber),
          token: code,
        );
    if (!mounted) return;

    if (success) {
      await AuthRedirector.goAfterAuth(context: context, ref: ref);
      return;
    }
    setState(() => _hasError = true);
    _showAuthFailure();
  }

  Future<void> _handleResend() async {
    if (!_canResend) return;
    final success = await ref
        .read(authControllerProvider.notifier)
        .requestPhoneOtp(
          phone: normalizePhoneNumber(widget.phoneNumber),
          isResend: true,
        );
    if (!mounted) return;
    if (!success) {
      _showAuthFailure();
      return;
    }
    for (final controller in _controllers) {
      controller.clear();
    }
    _hasError = false;
    _focusNodes.first.requestFocus();
    setState(() {});
    _startTimer();
  }

  void _showAuthFailure() {
    final failure = ref.read(authControllerProvider).failure;
    if (failure == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failure.localizedMessage(context.l10n)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final l10n = context.l10n;

    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.login,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthScreenHeader(
            title: l10n.verifyPhoneTitle,
            subtitle: l10n.verifyPhoneSubtitle(_displayPhoneNumber),
          ),
          const SizedBox(height: AppSpacing.xl),
          OtpCodeFields(
            controllers: _controllers,
            focusNodes: _focusNodes,
            onChanged: _onChanged,
            onBackspaceOnEmpty: _onBackspaceOnEmpty,
            hasError: _hasError,
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: Text(
              _canResend
                  ? l10n.requestNewCodeAvailable
                  : l10n.resendCodeWithTime(_formattedTime),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: TextButton(
              onPressed: _canResend && !authState.isResendingOtp
                  ? _handleResend
                  : null,
              child: Text(
                authState.isResendingOtp ? l10n.sendingCode : l10n.resendCode,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthInfoCard(message: l10n.otpInfo),
          const SizedBox(height: AppSpacing.xl),
          AuthLoadingButton(
            label: l10n.verify,
            isLoading: authState.isLoading,
            onPressed: _canVerify ? _handleVerify : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: TextButton(
              onPressed: () => context.go(RoutePaths.login),
              child: Text(l10n.changePhoneNumber),
            ),
          ),
        ],
      ),
    );
  }
}
