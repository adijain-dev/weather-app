import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../domain/entities/register_params.dart';
import '../bloc/auth_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      context.read<AuthBloc>().add(
            AuthRegisterRequested(
              RegisterParams(
                firstName: _firstNameController.text.trim(),
                lastName: _lastNameController.text.trim(),
                username: _usernameController.text.trim(),
                email: _emailController.text.trim(),
                password: _passwordController.text,
              ),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: BlocConsumer<AuthBloc, AuthState>(
                listenWhen: (previous, current) =>
                    previous.status != current.status,
                listener: (context, state) {
                  final messenger = ScaffoldMessenger.of(context);
                  if (state.status == AuthStatus.failure &&
                      state.errorMessage != null) {
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(state.errorMessage!)),
                      );
                  } else if (state.status == AuthStatus.registered) {
                    // DummyJSON registration is simulated: send the user to
                    // the login screen, which explains the limitation.
                    context.go('/login');
                  }
                },
                builder: (context, state) {
                  final isLoading = state.status == AuthStatus.loading;
                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: _firstNameController,
                          label: 'First Name',
                          prefixIcon: Icons.badge_outlined,
                          validator: (v) =>
                              Validators.requiredField(v, fieldName: 'First name'),
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _lastNameController,
                          label: 'Last Name',
                          prefixIcon: Icons.badge_outlined,
                          validator: (v) =>
                              Validators.requiredField(v, fieldName: 'Last name'),
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _usernameController,
                          label: 'Username',
                          prefixIcon: Icons.person_outline,
                          validator: Validators.username,
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _emailController,
                          label: 'Email',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.email,
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _passwordController,
                          label: 'Password',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          validator: Validators.password,
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          controller: _confirmController,
                          label: 'Confirm Password',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: (v) => Validators.confirmPassword(
                            v,
                            _passwordController.text,
                          ),
                          onFieldSubmitted: (_) => _submit(),
                          enabled: !isLoading,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Note: DummyJSON only simulates registration, so the '
                          'new account cannot be used to sign in afterwards.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 24),
                        LoadingButton(
                          label: 'Register',
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed:
                              isLoading ? null : () => context.go('/login'),
                          child: const Text('Already have an account? Sign In'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
