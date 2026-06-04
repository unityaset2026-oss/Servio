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
  const OtpVerificationScreen({super.key});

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

  bool get _canVerify => _controllers.every((c) => c.text.length == 1);

  bool get _canResend => _remainingSeconds == 0;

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
    if (value.length == 1 && index < _otpLength - 1) {
      _focusNodes[index + 1].requestFocus();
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

    setState(() => _isLoading = true);

    // TODO: Supabase auth entegrasyonu
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _isLoading = false);

    context.go(RoutePaths.home);
  }

  void _handleResend() {
    if (!_canResend) return;
    _startTimer();
    for (final controller in _controllers) {
      controller.clear();
    }
    _focusNodes.first.requestFocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Telefonunu Doğrula',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '+90 5XX XXX XX XX numarasına gönderilen 6 haneli kodu girin.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xl),
          OtpCodeFields(
            controllers: _controllers,
            focusNodes: _focusNodes,
            onChanged: _onChanged,
            onBackspaceOnEmpty: _onBackspaceOnEmpty,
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
