
import 'package:flutter/material.dart';

import 'theme/profile_colors.dart';
import 'widgets/custom_button.dart';
import 'widgets/custom_text_field.dart';

class SignInPage extends StatefulWidget {
  final ValueChanged<Map<String, String>> onLogin;
  final VoidCallback onSignUp;

  const SignInPage({
    super.key,
    required this.onLogin,
    required this.onSignUp,
  });

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showPassword = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;

    widget.onLogin({
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.nightlight_round,
                            size: 55,
                            color: ProfileColors.primary,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'LunaCare',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: ProfileColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Smart Menstrual & Wellness Tracker',
                            style: TextStyle(
                              color: ProfileColors.textSoft,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 45),

                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: ProfileColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Sign in to continue your wellness journey.',
                      style: TextStyle(
                        fontSize: 13,
                        color: ProfileColors.textSoft,
                      ),
                    ),

                    const SizedBox(height: 32),

                    CustomTextField(
                      label: 'Email Address',
                      hint: 'Enter your email address',
                      prefixIcon: Icons.email_outlined,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        final email = value?.trim() ?? '';

                        if (email.isEmpty) {
                          return 'Email wajib diisi';
                        }

                        if (!RegExp(
                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                        ).hasMatch(email)) {
                          return 'Format email tidak valid';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    CustomTextField(
                      label: 'Password',
                      hint: 'Enter your password',
                      prefixIcon: Icons.lock_outline,
                      controller: _passwordController,
                      obscureText: !_showPassword,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _showPassword = !_showPassword;
                          });
                        },
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password wajib diisi';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

                    CustomButton(
                      text: 'Sign In',
                      icon: Icons.login_rounded,
                      height: 54,
                      onPressed: _login,
                    ),

                    const SizedBox(height: 25),

                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account? ",
                            style: TextStyle(
                              color: ProfileColors.textSoft,
                              fontSize: 13,
                            ),
                          ),
                          GestureDetector(
                            onTap: widget.onSignUp,
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(
                                color: ProfileColors.primaryDark,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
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
