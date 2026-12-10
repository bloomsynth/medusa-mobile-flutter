import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medusa_mobile/api/medusa_exception.dart';
import 'package:medusa_mobile/app/router/app_router.dart';
import 'package:medusa_mobile/customer/cubit/customer_cubit.dart';
import 'package:medusa_mobile/l10n/l10n.dart';
import 'package:medusa_mobile/shared/utils/validators.dart';
import 'package:medusa_mobile/shared/widgets/widgets.dart';
import 'package:medusa_mobile/theme/app_colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<CustomerCubit>().register(
        email: _email.text.trim(),
        password: _password.text,
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
      );
      router.go(AppRoutes.profile);
    } on MedusaException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) setState(() => _error = l10n.registrationFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    const gap = SizedBox(height: 16);
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Navbar(title: l10n.register),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_error != null) ...[
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.danger),
                        ),
                        gap,
                      ],
                      AppInput(
                        controller: _firstName,
                        label: l10n.firstName,
                        placeholder: l10n.enterYourFirstName,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            Validators.required(v, l10n.firstNameIsRequired),
                      ),
                      gap,
                      AppInput(
                        controller: _lastName,
                        label: l10n.lastName,
                        placeholder: l10n.enterYourLastName,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            Validators.required(v, l10n.lastNameIsRequired),
                      ),
                      gap,
                      AppInput(
                        controller: _email,
                        label: l10n.email,
                        placeholder: l10n.enterYourEmail,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => Validators.email(l10n, v),
                      ),
                      gap,
                      AppInput(
                        controller: _password,
                        label: l10n.password,
                        placeholder: l10n.enterYourPassword,
                        obscureText: true,
                        validator: (v) => Validators.password(l10n, v, 6),
                      ),
                      gap,
                      AppButton(
                        title: _loading
                            ? l10n.creatingAccount
                            : l10n.createAccount,
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () =>
                            context.pushReplacement(AppRoutes.signIn),
                        child: Text(
                          l10n.alreadyHaveAnAccount,
                          style: TextStyle(color: colors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
