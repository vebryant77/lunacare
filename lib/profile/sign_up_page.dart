
import 'package:flutter/material.dart';

import 'theme/profile_colors.dart';
import 'widgets/custom_text_field.dart';
import 'widgets/custom_button.dart';

class SignUpPage extends StatefulWidget {
  final ValueChanged<Map<String, String>> onContinue;
  final VoidCallback onSignIn;

  const SignUpPage({
    super.key,
    required this.onContinue,
    required this.onSignIn,
  });

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _agreeToPrivacy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _continueRegistration() {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeToPrivacy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan setujui kebijakan privasi terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    widget.onContinue({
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
                    // BACK BUTTON
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: ProfileColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // LOGO
                    const Center(
                      child: Icon(
                        Icons.spa_rounded,
                        color: ProfileColors.primary,
                        size: 48,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Center(
                      child: Text(
                        'Create Your Account',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: ProfileColors.textDark,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Center(
                      child: Text(
                        'Join LunaCare and start your personal wellness journey.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: ProfileColors.textSoft,
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // EMAIL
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

                    // PASSWORD
                    CustomTextField(
                      label: 'Password',
                      hint: 'Create your password',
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
                          color: ProfileColors.textSoft,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password wajib diisi';
                        }

                        if (value.length < 8) {
                          return 'Password minimal 8 karakter';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    // CONFIRM PASSWORD
                    CustomTextField(
                      label: 'Confirm Password',
                      hint: 'Re-enter your password',
                      prefixIcon: Icons.lock_outline,
                      controller: _confirmPasswordController,
                      obscureText: !_showConfirmPassword,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _showConfirmPassword =
                                !_showConfirmPassword;
                          });
                        },
                        icon: Icon(
                          _showConfirmPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: ProfileColors.textSoft,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Konfirmasi password wajib diisi';
                        }

                        if (value != _passwordController.text) {
                          return 'Password tidak sama';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    // PRIVACY AGREEMENT
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _agreeToPrivacy,
                          activeColor: ProfileColors.primary,
                          onChanged: (value) {
                            setState(() {
                              _agreeToPrivacy = value ?? false;
                            });
                          },
                        ),
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text(
                              'I agree to the Terms of Service and '
                              'Privacy Policy of LunaCare.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: ProfileColors.textMedium,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // CONTINUE BUTTON
                    CustomButton(
                      text: 'Continue',
                      icon: Icons.arrow_forward_rounded,
                      height: 54,
                      onPressed: _continueRegistration,
                    ),

                    const SizedBox(height: 25),

                    // SIGN IN
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          const Text(
                            'Already have an account? ',
                            style: TextStyle(
                              color: ProfileColors.textSoft,
                              fontSize: 13,
                            ),
                          ),
                          GestureDetector(
                            onTap: widget.onSignIn,
                            child: const Text(
                              'Sign In',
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

                    const SizedBox(height: 20),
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
