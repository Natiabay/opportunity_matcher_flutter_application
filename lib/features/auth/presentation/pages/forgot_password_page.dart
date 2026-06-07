import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/utils/validators.dart';
import 'package:scholarpath/features/auth/presentation/providers/auth_provider.dart';
import 'package:scholarpath/shared/widgets/auth_shell.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';
import 'package:scholarpath/shared/widgets/sp_text_field.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendReset() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authControllerProvider.notifier)
        .resetPassword(_emailController.text.trim());
    if (mounted && ref.read(authControllerProvider).hasError == false) {
      setState(() => _emailSent = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return AuthShell(
      subtitle: _emailSent
          ? 'Check your inbox'
          : 'We\'ll send you a reset link',
      child: _emailSent ? _buildSuccess() : _buildForm(isLoading),
    );
  }

  Widget _buildForm(bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SPTextField(
            controller: _emailController,
            label: 'Email Address',
            hint: 'Enter your email',
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            validator: AppValidators.email,
          ),
          const SizedBox(height: 28),
          SPButton(
            label: 'Send Reset Link',
            onPressed: _sendReset,
            isLoading: isLoading,
          ),
          const SizedBox(height: 24),
          Center(
            child: TextButton(
              onPressed: () => context.go('/auth/login'),
              child: const Text(
                'Back to Sign In',
                style: TextStyle(color: AppColors.teal),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.mark_email_read_outlined,
          size: 56,
          color: AppColors.teal,
        ),
        const SizedBox(height: 20),
        Text(
          'We sent a password reset link to ${_emailController.text}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 32),
        SPButton(
          label: 'Back to Sign In',
          onPressed: () => context.go('/auth/login'),
          variant: SPButtonVariant.outlined,
        ),
      ],
    );
  }
}
