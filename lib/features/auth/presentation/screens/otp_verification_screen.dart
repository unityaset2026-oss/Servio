import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../widgets/auth_info_card.dart';
import '../widgets/auth_loading_button.dart';
import '../widgets/auth_shell.dart';
import '../widgets/otp_code_fields.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({super.key, this.phoneNumber = '5XX XXX XX XX'});

  final String phoneNumber;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  static const _otpLength = 6;
  static const _resendSeconds = 45;

  final _focusNodes = List.generate(_otpLength, (_) => FocusNode());
  final _controllers = List.generate(
    _otpLength,
    (_) => TextEditingController(),
  );

  Timer? _timer;
  var _remainingSeconds = _resendSeconds;
  var _isLoading = false;
  var _hasError = false;

  bool get _canVerify => _controllers.every((c) => c.text.length == 1);

  bool get _canResend => _remainingSeconds == 0;

  String get _displayPhoneNumber {
    final digits = widget.phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11 && digits.startsWith('0')) {
      final local = digits.substring(1);
      return '${local.substring(0, 3)} ${local.substring(3, 6)} ${local.substring(6, 8)} ${local.substring(8)}';
    }
    return widget.phoneNumber;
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

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    // TODO: Integrate Supabase auth verification.
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    // Development stub: only 000000 succeeds until real verification lands.
    final isValid = code == '000000';

    setState(() {
      _isLoading = false;
      _hasError = !isValid;
    });

    if (isValid) {
      context.go(RoutePaths.home);
    }
  }

  void _handleResend() {
    if (!_canResend) return;
    _startTimer();
    for (final controller in _controllers) {
      controller.clear();
    }
    _hasError = false;
    _focusNodes.first.requestFocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      showLogoInAppBar: true,
      fallbackRoute: RoutePaths.login,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Telefonunu Doğrula',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '+90 $_displayPhoneNumber numarasına gönderilen 6 haneli kodu girin.',
            style: Theme.of(context).textTheme.bodyLarge,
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
                  ? 'Yeni kod isteyebilirsiniz'
                  : 'Kodu tekrar gönder: $_formattedTime',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: TextButton(
              onPressed: _canResend ? _handleResend : null,
              child: const Text('Kodu Tekrar Gönder'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const AuthInfoCard(
            message:
                'Kod hatalıysa süre dolduktan sonra yeni kod isteyebilirsiniz.',
          ),
          const SizedBox(height: AppSpacing.xl),
          AuthLoadingButton(
            label: 'Doğrula',
            isLoading: _isLoading,
            onPressed: _canVerify ? _handleVerify : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: TextButton(
              onPressed: () => context.go(RoutePaths.login),
              child: const Text('Telefon numarasını değiştir'),
            ),
          ),
        ],
      ),
    );
  }
}
