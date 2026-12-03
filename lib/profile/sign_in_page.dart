
import 'package:flutter/material.dart';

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

  // ======================================================
  // GLOBAL THEME
  // ======================================================

  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ======================================================
  // PROSES LOGIN
  // ======================================================

  void _login() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    widget.onLogin({
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
    });
  }

  // ======================================================
  // LOGO LUNACARE
  // ======================================================

  Widget _buildLogo() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 92,
            height: 92,

            decoration: BoxDecoration(
              color: _scheme.primaryContainer,
              shape: BoxShape.circle,

              border: Border.all(
                color: _scheme.outlineVariant,
              ),
            ),

            child: Icon(
              Icons.nightlight_round,
              size: 55,
              color: _scheme.onPrimaryContainer,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            'LunaCare',

            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: _scheme.primary,
              letterSpacing: 0.5,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Pelacak Menstruasi dan Kesehatan',

            textAlign: TextAlign.center,

            style: TextStyle(
              color: _scheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // TEXT FIELD
  // ======================================================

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
    Iterable<String>? autofillHints,
    bool enableSuggestions = true,
    bool autocorrect = true,
  }) {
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
          autofillHints: autofillHints,
          enableSuggestions: enableSuggestions,
          autocorrect: autocorrect,

          cursorColor: _scheme.primary,

          style: TextStyle(
            color: _scheme.onSurface,
            fontSize: 14,
          ),

          decoration: InputDecoration(
            hintText: hint,

            hintStyle: TextStyle(
              color: _scheme.onSurfaceVariant,
              fontSize: 13,
            ),

            prefixIcon: Icon(
              prefixIcon,
              color: _scheme.primary,
              size: 22,
            ),

            suffixIcon: suffixIcon,

            filled: true,
            fillColor: _scheme.surface,

            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),

              borderSide: BorderSide(
                color: _scheme.outlineVariant,
              ),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),

              borderSide: BorderSide(
                color: _scheme.outlineVariant,
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),

              borderSide: BorderSide(
                color: _scheme.primary,
                width: 1.5,
              ),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),

              borderSide: BorderSide(
                color: _scheme.error,
              ),
            ),

            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),

              borderSide: BorderSide(
                color: _scheme.error,
                width: 1.5,
              ),
            ),

            errorStyle: TextStyle(
              color: _scheme.error,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  // ======================================================
  // TOMBOL MASUK
  // ======================================================

  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,

      child: FilledButton(
        onPressed: _login,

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
            Icon(
              Icons.login_rounded,
              size: 21,
            ),

            SizedBox(width: 10),

            Text(
              'Masuk',

              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // LINK DAFTAR AKUN
  // ======================================================

  Widget _buildSignUpLink() {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,

        children: [
          Text(
            'Belum punya akun?',

            style: TextStyle(
              color: _scheme.onSurfaceVariant,
              fontSize: 13,
            ),
          ),

          TextButton(
            onPressed: widget.onSignUp,

            style: TextButton.styleFrom(
              foregroundColor: _scheme.primary,
            ),

            child: const Text(
              'Daftar',

              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // BUILD HALAMAN LOGIN
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 460,
              ),

              child: AutofillGroup(
                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      // ==================================
                      // LOGO LUNACARE
                      // ==================================

                      _buildLogo(),

                      const SizedBox(height: 42),

                      // ==================================
                      // JUDUL HALAMAN
                      // ==================================

                      Text(
                        'Selamat Datang Kembali!',

                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: _scheme.onSurface,
                        ),
                      ),

                      const SizedBox(height: 9),

                      Text(
                        'Masuk untuk melanjutkan '
                        'perjalanan kesehatanmu.',

                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: _scheme.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ==================================
                      // INPUT EMAIL
                      // ==================================

                      _buildField(
                        label: 'Alamat Email',
                        hint: 'Masukkan alamat email',
                        prefixIcon: Icons.email_outlined,
                        controller: _emailController,
                        keyboardType:
                            TextInputType.emailAddress,

                        autofillHints: const [
                          AutofillHints.email,
                        ],

                        autocorrect: false,
                        enableSuggestions: false,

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

                      // ==================================
                      // INPUT PASSWORD
                      // ==================================

                      _buildField(
                        label: 'Kata Sandi',
                        hint: 'Masukkan kata sandi',
                        prefixIcon: Icons.lock_outline,
                        controller: _passwordController,
                        obscureText: !_showPassword,

                        textInputAction: TextInputAction.done,

                        autofillHints: const [
                          AutofillHints.password,
                        ],

                        autocorrect: false,
                        enableSuggestions: false,

                        onFieldSubmitted: (_) => _login(),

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
                            size: 21,
                          ),
                        ),

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kata sandi wajib diisi';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 30),

                      // ==================================
                      // TOMBOL MASUK
                      // ==================================

                      _buildLoginButton(),

                      const SizedBox(height: 20),

                      // ==================================
                      // DAFTAR AKUN
                      // ==================================

                      _buildSignUpLink(),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
