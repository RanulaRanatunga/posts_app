import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_sign_in_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
          AuthLoginSubmitted(
            username: _identifierController.text,
            password: _passwordController.text,
          ),
        );
  }

  String? _validateIdentifier(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Email address is required';
    if (input.length < 3) return 'Enter at least 3 characters';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 4) return 'Password must be at least 4 characters';
    return null;
  }

  void _comingSoon(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon.')));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final heroHeight = (media.size.height * 0.32).clamp(200.0, 300.0);

    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: true,
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.failure != current.failure && current.failure != null,
        listener: (context, state) {
          final failure = state.failure;
          if (failure == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(failure.message),
                backgroundColor: AppColors.critical,
              ),
            );
        },
        builder: (context, state) {
          final isSubmitting = state.isSubmitting;

          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: <Widget>[
              SliverToBoxAdapter(child: _Hero(height: heroHeight)),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.xl,
                        AppSpacing.xl,
                        AppSpacing.lg,
                      ),
                      child: _LoginForm(
                        formKey: _formKey,
                        identifierController: _identifierController,
                        passwordController: _passwordController,
                        obscurePassword: _obscurePassword,
                        rememberMe: _rememberMe,
                        isSubmitting: isSubmitting,
                        onToggleObscure: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                        onToggleRemember: (value) =>
                            setState(() => _rememberMe = value ?? false),
                        onSubmit: _submit,
                        onComingSoon: _comingSoon,
                        validateIdentifier: _validateIdentifier,
                        validatePassword: _validatePassword,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppGradients.hero),
      child: const SafeArea(
        bottom: false,
        child: Center(child: BrandMark()),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.formKey,
    required this.identifierController,
    required this.passwordController,
    required this.obscurePassword,
    required this.rememberMe,
    required this.isSubmitting,
    required this.onToggleObscure,
    required this.onToggleRemember,
    required this.onSubmit,
    required this.onComingSoon,
    required this.validateIdentifier,
    required this.validatePassword,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController identifierController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool rememberMe;
  final bool isSubmitting;
  final VoidCallback onToggleObscure;
  final ValueChanged<bool?> onToggleRemember;
  final VoidCallback onSubmit;
  final void Function(String feature) onComingSoon;
  final String? Function(String?) validateIdentifier;
  final String? Function(String?) validatePassword;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Center(child: Text('Welcome Back', style: AppTextStyles.heading)),
          const SizedBox(height: AppSpacing.xl),

          AuthTextField(
            controller: identifierController,
            hint: 'Email Address',
            enabled: !isSubmitting,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.username],
            validator: validateIdentifier,
          ),
          const SizedBox(height: AppSpacing.sm),

          AuthTextField(
            controller: passwordController,
            hint: 'Password',
            enabled: !isSubmitting,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.password],
            onFieldSubmitted: (_) => onSubmit(),
            validator: validatePassword,
            suffix: IconButton(
              onPressed: onToggleObscure,
              tooltip: obscurePassword ? 'Show password' : 'Hide password',
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),

          Row(
            children: <Widget>[
              Checkbox(
                value: rememberMe,
                onChanged: isSubmitting ? null : onToggleRemember,
              ),
              const SizedBox(width: AppSpacing.xxs),
              const Text('Remember me', style: AppTextStyles.meta),
              const Spacer(),
              TextButton(
                onPressed:
                    isSubmitting ? null : () => onComingSoon('Password recovery'),
                child: const Text('Forgot password?'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          FilledButton(
            onPressed: isSubmitting ? null : onSubmit,
            child: isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.white,
                    ),
                  )
                : const Text('Login'),
          ),
          const SizedBox(height: AppSpacing.md),

          const Center(child: Text('or', style: AppTextStyles.meta)),
          const SizedBox(height: AppSpacing.md),

          GoogleSignInButton(
            onPressed: isSubmitting ? null : () => onComingSoon('Google sign-in'),
          ),
          const SizedBox(height: AppSpacing.md),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text('Not a member? ', style: AppTextStyles.meta),
              TextButton(
                onPressed: isSubmitting ? null : () => onComingSoon('Registration'),
                child: const Text('Sign up'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
