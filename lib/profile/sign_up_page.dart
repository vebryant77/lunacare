import 'package:flutter/material.dart';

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

  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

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

    FocusScope.of(context).unfocus();

    widget.onContinue({
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
    });
  }

  // Input mengikuti ColorScheme global (Light dan Dark Mode).
  Widget _buildField({
    required String label,
    required String hint,
    required IconData prefixIcon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    ValueChanged<String>? onFieldSubmitted,
  }) {
    OutlineInputBorder inputBorder(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _scheme.onSurface,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          validator: validator,
          onFieldSubmitted: onFieldSubmitted,
          autocorrect: false,
          enableSuggestions: false,
          cursorColor: _scheme.primary,
          style: TextStyle(color: _scheme.onSurface, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: _scheme.onSurfaceVariant,
              fontSize: 13,
            ),
            prefixIcon: Icon(prefixIcon, color: _scheme.primary, size: 22),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: _scheme.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            border: inputBorder(_scheme.outlineVariant),
            enabledBorder: inputBorder(_scheme.outlineVariant),
            focusedBorder: inputBorder(_scheme.primary, 1.5),
            errorBorder: inputBorder(_scheme.error),
            focusedErrorBorder: inputBorder(_scheme.error, 1.5),
            errorStyle: TextStyle(color: _scheme.error, fontSize: 11),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _theme.scaffoldBackgroundColor,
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
                    // TOMBOL KEMBALI
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: _scheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // LOGO
                    Center(
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: _scheme.primaryContainer,
                          shape: BoxShape.circle,
                          border: Border.all(color: _scheme.outlineVariant),
                        ),
                        child: Icon(
                          Icons.nightlight_round,
                          color: _scheme.onPrimaryContainer,
                          size: 55,
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Center(
                      child: Text(
                        'Buat Akun Kamu',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: _scheme.onSurface,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Center(
                      child: Text(
                        'Bergabunglah dengan LunaCare dan mulai '
                        'perjalanan kesehatan pribadimu.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: _scheme.onSurfaceVariant,
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // EMAIL
                    _buildField(
                      label: 'Alamat Email',
                      hint: 'Masukkan alamat email',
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
                    _buildField(
                      label: 'Kata Sandi',
                      hint: 'Buat kata sandi',
                      prefixIcon: Icons.lock_outline,
                      controller: _passwordController,
                      obscureText: !_showPassword,
                      suffixIcon: IconButton(
                        tooltip: _showPassword
                            ? 'Sembunyikan kata sandi'
                            : 'Tampilkan kata sandi',
                        onPressed: () {
                          setState(() {
                            _showPassword = !_showPassword;
                          });
                        },
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: _scheme.onSurfaceVariant,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kata sandi wajib diisi';
                        }

                        if (value.length < 8) {
                          return 'Kata sandi minimal 8 karakter';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    // KONFIRMASI PASSWORD
                    _buildField(
                      label: 'Konfirmasi Kata Sandi',
                      hint: 'Masukkan kembali kata sandi',
                      prefixIcon: Icons.lock_outline,
                      controller: _confirmPasswordController,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _continueRegistration(),
                      obscureText: !_showConfirmPassword,
                      suffixIcon: IconButton(
                        tooltip: _showConfirmPassword
                            ? 'Sembunyikan konfirmasi kata sandi'
                            : 'Tampilkan konfirmasi kata sandi',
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
                          color: _scheme.onSurfaceVariant,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Konfirmasi kata sandi wajib diisi';
                        }

                        if (value != _passwordController.text) {
                          return 'Kata sandi tidak sama';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    // PERSETUJUAN PRIVASI
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _agreeToPrivacy,
                          activeColor: _scheme.primary,
                          checkColor: _scheme.onPrimary,
                          side: BorderSide(color: _scheme.outline),
                          onChanged: (value) {
                            setState(() {
                              _agreeToPrivacy = value ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              'Saya menyetujui Ketentuan Layanan dan '
                              'Kebijakan Privasi LunaCare.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: _scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // TOMBOL LANJUTKAN
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _continueRegistration,
                        style: FilledButton.styleFrom(
                          backgroundColor: _scheme.primary,
                          foregroundColor: _scheme.onPrimary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Lanjutkan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 10),
                            Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // MASUK
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Sudah punya akun? ',
                            style: TextStyle(
                              color: _scheme.onSurfaceVariant,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: widget.onSignIn,
                            style: TextButton.styleFrom(
                              foregroundColor: _scheme.primary,
                            ),
                            child: const Text(
                              'Masuk',
                              style: TextStyle(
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
