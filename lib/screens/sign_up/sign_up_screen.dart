import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/validators.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/checkbox_row.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/section_header.dart';
import '../../app.dart' show Routes;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agreed = false;

  final Map<String, String?> _errors = {};

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _validate() {
    setState(() {
      _errors['name'] = Validators.fullName(_name.text);
      _errors['phone'] = Validators.ugPhone(_phone.text);
      _errors['email'] = Validators.email(_email.text);
      _errors['password'] = Validators.password(_password.text);
      _errors['confirm'] = Validators.confirmPassword(
        _confirm.text,
        _password.text,
      );
    });
  }

  Future<void> _submit() async {
    _validate();
    if (_errors.values.any((e) => e != null)) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms & Privacy Policy.'),
        ),
      );
      return;
    }
    final auth = context.read<AuthVM>();
    final error = await auth.signUp(
      fullName: _name.text.trim(),
      phone: _phone.text.replaceAll(RegExp(r'\D'), ''),
      email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    if (error != null) {
      // Duplicate identifiers surface against the most relevant field.
      setState(() {
        if (error.toLowerCase().contains('email')) {
          _errors['email'] = error;
        } else {
          _errors['phone'] = error;
        }
      });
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
    final linkStyle = text.bodyMedium?.copyWith(
      color: AppColors.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );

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
                AppDims.lg,
                AppDims.pagePadding,
                AppDims.xxl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton.outlined(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                          color: AppColors.ink,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            side: const BorderSide(color: AppColors.borderSoft),
                          ),
                        ),
                        const SizedBox(width: AppDims.md),
                        Expanded(
                          child: Text(
                            'Create account',
                            style: text.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const StepBadge(label: 'Takes a minute'),
                      ],
                    ),
                    const SizedBox(height: AppDims.xxl),
                    LabeledField(
                      label: 'Full name',
                      errorText: _errors['name'],
                      child: TextField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) {
                          if (_errors['name'] != null) _validate();
                        },
                        decoration: const InputDecoration(
                          hintText: 'e.g. Brian Kigozi',
                          prefixIcon: Icon(
                            Icons.badge_outlined,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDims.lg),
                    LabeledField(
                      label: 'Phone number',
                      hint: 'Uganda +256',
                      errorText: _errors['phone'],
                      child: PhoneField(
                        controller: _phone,
                        onChanged: (_) {
                          if (_errors['phone'] != null) _validate();
                        },
                      ),
                    ),
                    const SizedBox(height: AppDims.lg),
                    LabeledField(
                      label: 'Email',
                      hint: 'Optional',
                      errorText: _errors['email'],
                      child: TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) {
                          if (_errors['email'] != null) _validate();
                        },
                        decoration: const InputDecoration(
                          hintText: 'you@example.com',
                          prefixIcon: Icon(
                            Icons.alternate_email_rounded,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDims.lg),
                    PasswordField(
                      controller: _password,
                      label: 'Password',
                      hint: 'At least 8 characters',
                      errorText: _errors['password'],
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppDims.lg),
                    PasswordField(
                      controller: _confirm,
                      label: 'Confirm password',
                      errorText: _errors['confirm'],
                      onSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: AppDims.sm),
                    CheckboxRow(
                      checked: _agreed,
                      onChanged: (v) => setState(() => _agreed = v ?? false),
                      richLabel: TextSpan(
                        style: text.bodyMedium,
                        children: [
                          const TextSpan(text: 'I agree to the '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.baseline,
                            baseline: TextBaseline.alphabetic,
                            child: GestureDetector(
                              onTap: () =>
                                  _showLegal(context, 'Terms of Service'),
                              child: Text('Terms', style: linkStyle),
                            ),
                          ),
                          const TextSpan(text: ' & '),
                          WidgetSpan(
                            alignment: PlaceholderAlignment.baseline,
                            baseline: TextBaseline.alphabetic,
                            child: GestureDetector(
                              onTap: () =>
                                  _showLegal(context, 'Privacy Policy'),
                              child: Text('Privacy Policy', style: linkStyle),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppDims.lg),
                    PrimaryButton(
                      label: 'Create account',
                      trailingIcon: Icons.arrow_forward_rounded,
                      loading: auth.busy,
                      onPressed: auth.busy ? null : _submit,
                    ),
                    const SizedBox(height: AppDims.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Sign in'),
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

  void _showLegal(BuildContext context, String title) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: const SizedBox(
          height: 220,
          child: SingleChildScrollView(
            child: Text(
              'SupaWash provides laundry pickup, washing, pressing and '
              'delivery services in Kampala. By creating an account you agree '
              'to accurate contact details, fair use of promo codes, and our '
              'care policy: we treat every garment with eco-friendly products '
              'and replace or refund items damaged in our care when reported '
              'within 48 hours of delivery.\n\n'
              'This is a course demo build — all data stays on your device.',
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
