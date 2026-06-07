import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scholarpath/core/constants/app_colors.dart';
import 'package:scholarpath/core/utils/validators.dart';
import 'package:scholarpath/features/auth/presentation/providers/auth_provider.dart';
import 'package:scholarpath/shared/widgets/auth_divider.dart';
import 'package:scholarpath/shared/widgets/auth_shell.dart';
import 'package:scholarpath/shared/widgets/google_sign_in_button.dart';
import 'package:scholarpath/shared/widgets/sp_button.dart';
import 'package:scholarpath/shared/widgets/sp_text_field.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _listenForAuthErrors() {
    ref.listen(authControllerProvider, (_, next) {
      next.whenOrNull(
        error: (e, _) {
          if (!mounted) return;
          final message = e.toString().replaceAll('Exception: ', '');
          if (message.contains('Redirecting to Google')) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        },
      );
    });
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }
    await ref.read(authControllerProvider.notifier).signUpWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
          displayName: _nameController.text.trim(),
        );
    if (mounted && ref.read(authControllerProvider).hasError == false) {
      context.go('/profile-setup/step1');
    }
  }

  Future<void> _signUpWithGoogle() async {
    await ref.read(authControllerProvider.notifier).signInWithGoogle();
    if (!mounted) return;
    if (ref.read(authControllerProvider).hasError) return;
    context.go('/profile-setup/step1');
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    _listenForAuthErrors();

    return AuthShell(
      title: 'Create Account',
      subtitle: 'Join ScholarPath and discover opportunities',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GoogleSignInButton(
              label: 'Sign up with Google',
              isLoading: isLoading,
              onPressed: _signUpWithGoogle,
            ),
            const SizedBox(height: 24),
            const AuthDivider(label: 'or sign up with email'),
            const SizedBox(height: 24),
            SPTextField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'Enter your full name',
              prefixIcon: Icons.person_outline_rounded,
              validator: (v) => AppValidators.required(v, field: 'Name'),
            ),
            const SizedBox(height: 20),
            SPTextField(
              controller: _emailController,
              label: 'Email Address',
              hint: 'Enter your email',
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: AppValidators.email,
            ),
            const SizedBox(height: 20),
            SPTextField(
              controller: _passwordController,
              label: 'Password',
              hint: 'Create a password (min. 6 characters)',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              validator: AppValidators.password,
            ),
            const SizedBox(height: 20),
            SPTextField(
              controller: _confirmController,
              label: 'Confirm Password',
              hint: 'Re-enter your password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: true,
              validator: (v) =>
                  AppValidators.required(v, field: 'Confirm password'),
            ),
            const SizedBox(height: 32),
            SPButton(
              label: 'Create Account',
              onPressed: _signUp,
              isLoading: isLoading,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                GestureDetector(
                  onTap: () => context.go('/auth/login'),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(
                      color: AppColors.teal,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
