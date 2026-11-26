import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/validators.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/checkbox_row.dart';
import '../../widgets/labeled_field.dart';
import '../../app.dart' show Routes;
import 'phone_or_email_field.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _remember = true;
  String? _identifierError;
  String? _passwordError;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = context.read<AuthVM>();
    // Read synchronously before any await: the web engine can rebuild and
    // clear controllers mid-gesture, which would empty these fields.
    final id = _identifier.text.trim();
    final pw = _password.text;
    final identifier = Validators.isEmail(id)
        ? id
        : id.replaceAll(RegExp(r'\D'), '');
    final idErr = Validators.isEmail(identifier)
        ? Validators.email(identifier)
        : Validators.ugPhone(identifier);
    final pwErr = Validators.password(pw);
    setState(() {
      _identifierError = idErr;
      _passwordError = pwErr;
    });
    if (idErr != null || pwErr != null) return;

    final error = await auth.signIn(identifier, pw);
    if (!mounted) return;
    if (error != null) {
      setState(() => _passwordError = error);
      return;
    }
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamedAndRemoveUntil(Routes.splash, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthVM>();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgGradientTop, AppColors.bgGradientBottom],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppDims.pagePadding,
                AppDims.xl,
                AppDims.pagePadding,
                AppDims.xxl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.cardShadow,
                              blurRadius: 24,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.local_laundry_service_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDims.lg),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDims.lg,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppDims.pill),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: Text(
                          'SUPAWASH · Freshness, Delivered',
                          style: text.labelSmall?.copyWith(letterSpacing: 0.6),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDims.xxl),
                    Text(
                      'Welcome back',
                      textAlign: TextAlign.center,
                      style: text.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sign in to order your laundry',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                    const SizedBox(height: AppDims.xxxl),
                    LabeledField(
                      label: 'Phone or email',
                      errorText: _identifierError,
                      child: PhoneOrEmailField(
                        controller: _identifier,
                        onChanged: (_) {
                          if (_identifierError != null) {
                            setState(() => _identifierError = null);
                          }
                        },
                        onSubmitted: (_) => _submit(),
                      ),
                    ),
                    const SizedBox(height: AppDims.lg),
                    PasswordField(
                      controller: _password,
                      label: 'Password',
                      errorText: _passwordError,
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: AppDims.xs),
                    Row(
                      children: [
                        Expanded(
                          child: CheckboxRow(
                            label: 'Keep me signed in',
                            checked: _remember,
                            onChanged: (v) =>
                                setState(() => _remember = v ?? false),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'We\'ll SMS a password reset link to your phone.',
                                ),
                              ),
                            );
                          },
                          child: const Text('Forgot password?'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDims.lg),
                    PrimaryButton(
                      label: 'Sign in',
                      trailingIcon: Icons.arrow_forward_rounded,
                      loading: auth.busy,
                      onPressed: auth.busy ? null : _submit,
                    ),
                    const SizedBox(height: AppDims.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'New to SupaWash?',
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.of(context).pushNamed(Routes.signUp),
                          child: const Text('Create account'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
