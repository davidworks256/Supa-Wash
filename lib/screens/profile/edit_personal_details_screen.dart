import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';
import '../../utils/validators.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/phone_field.dart';

class EditPersonalDetailsScreen extends StatefulWidget {
  const EditPersonalDetailsScreen({super.key});

  @override
  State<EditPersonalDetailsScreen> createState() =>
      _EditPersonalDetailsScreenState();
}

class _EditPersonalDetailsScreenState extends State<EditPersonalDetailsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthVM>().user!;
    _nameController = TextEditingController(text: user.fullName);
    _phoneController = TextEditingController(text: user.phone);
    _emailController = TextEditingController(text: user.email ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    final emailText = _emailController.text.trim();
    final nameError = Validators.fullName(name);
    final phoneError = Validators.ugPhone(phone);
    final emailError = Validators.email(emailText);
    setState(() {
      _nameError = nameError;
      _phoneError = phoneError;
      _emailError = emailError;
    });
    if (nameError != null || phoneError != null || emailError != null) return;

    setState(() => _saving = true);
    try {
      final error = await context.read<AuthVM>().updatePersonalDetails(
        fullName: name,
        phone: phone,
        email: emailText.isEmpty ? null : emailText,
      );
      if (error != null) {
        setState(() {
          if (error.toLowerCase().contains('email')) {
            _emailError = error;
          } else {
            _phoneError = error;
          }
        });
        return;
      }
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        title: const Text('Personal details'),
        backgroundColor: AppColors.surface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDims.pagePadding),
        children: [
          LabeledField(
            label: 'Full name',
            errorText: _nameError,
            child: TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(
                    () =>
                        _nameError = Validators.fullName(_nameController.text),
                  );
                }
              },
              decoration: const InputDecoration(hintText: 'e.g. Brian Kigozi'),
            ),
          ),
          const SizedBox(height: AppDims.lg),
          LabeledField(
            label: 'Phone number',
            hint: 'Uganda +256',
            errorText: _phoneError,
            child: PhoneField(
              controller: _phoneController,
              onChanged: (value) {
                if (_phoneError != null) {
                  setState(() => _phoneError = Validators.ugPhone(value));
                }
              },
            ),
          ),
          const SizedBox(height: AppDims.lg),
          LabeledField(
            label: 'Email',
            hint: 'Optional',
            errorText: _emailError,
            child: TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              onChanged: (value) {
                if (_emailError != null) {
                  setState(() => _emailError = Validators.email(value));
                }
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
          const SizedBox(height: AppDims.xl),
          PrimaryButton(
            label: 'Save changes',
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
