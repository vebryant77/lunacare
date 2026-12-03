
import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  final VoidCallback onSignUp;
  final VoidCallback onSignIn;

  const WelcomePage({
    super.key,
    required this.onSignUp,
    required this.onSignIn,
  });

  // ======================================================
  // BUILD HALAMAN
  // ======================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 800;

            if (isDesktop) {
              return Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: _buildHeroSection(context),
                  ),

                  Expanded(
                    flex: 5,
                    child: _buildFormSection(context),
                  ),
                ],
              );
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: _buildHeroSection(context),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 35,
                    ),

                    child: _buildWelcomeContent(context),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ======================================================
  // HERO SECTION
  // ======================================================

  Widget _buildHeroSection(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,

      constraints: const BoxConstraints(
        minHeight: 390,
      ),

      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            scheme.primaryContainer,
            Color.lerp(
              scheme.primaryContainer,
              scheme.surface,
              0.5,
            )!,
            theme.scaffoldBackgroundColor,
          ],
        ),
      ),

      child: Stack(
        alignment: Alignment.center,

        children: [

          // ==============================================
          // DEKORASI BACKGROUND
          // ==============================================

          Positioned(
            top: 45,
            left: 35,

            child: _decorationCircle(
              context,
              90,
            ),
          ),

          Positioned(
            bottom: 45,
            right: 35,

            child: _decorationCircle(
              context,
              125,
            ),
          ),

          Positioned(
            top: 35,
            right: 40,

            child: Icon(
              Icons.auto_awesome_rounded,
              size: 25,
              color: scheme.primary.withValues(
                alpha: 0.35,
              ),
            ),
          ),

          Positioned(
            bottom: 45,
            left: 45,

            child: Icon(
              Icons.auto_awesome_outlined,
              size: 20,
              color: scheme.primary.withValues(
                alpha: 0.25,
              ),
            ),
          ),

          // ==============================================
          // KONTEN HERO
          // ==============================================

          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 32,
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                // ========================================
                // LOGO LUNACARE
                // ========================================

                Container(
                  width: 105,
                  height: 105,

                  decoration: BoxDecoration(
                    color: scheme.surface,

                    borderRadius: BorderRadius.circular(35),

                    border: Border.all(
                      color: scheme.outlineVariant,
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withValues(
                          alpha: isDark ? 0.08 : 0.15,
                        ),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),

                  child: Icon(
                    Icons.nightlight_round,
                    size: 58,
                    color: scheme.primary,
                  ),
                ),

                const SizedBox(height: 25),

                // ========================================
                // NAMA APLIKASI
                // ========================================

                Text(
                  'LunaCare',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 39,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 12),

                // ========================================
                // TAGLINE
                // ========================================

                Text(
                  'Kenali tubuhmu,\nsayangi dirimu.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 19,
                    height: 1.6,
                    color: scheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 28),

                // ========================================
                // BADGE HERO
                // ========================================

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 13,
                  ),

                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(
                      alpha: 0.9,
                    ),

                    borderRadius: BorderRadius.circular(30),

                    border: Border.all(
                      color: scheme.outlineVariant,
                    ),
                  ),

                  child: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Icon(
                        Icons.favorite_rounded,
                        color: scheme.primary,
                        size: 18,
                      ),

                      const SizedBox(width: 9),

                      Flexible(
                        child: Text(
                          'Tubuhmu, perjalananmu',

                          style: TextStyle(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // DEKORASI LINGKARAN
  // ======================================================

  Widget _decorationCircle(
    BuildContext context,
    double size,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,

      decoration: BoxDecoration(
        shape: BoxShape.circle,

        color: scheme.primary.withValues(
          alpha: 0.08,
        ),
      ),
    );
  }

  // ======================================================
  // FORM SECTION DESKTOP
  // ======================================================

  Widget _buildFormSection(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(55),

        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 420,
          ),

          child: _buildWelcomeContent(context),
        ),
      ),
    );
  }

  // ======================================================
  // TOMBOL BUAT AKUN
  // ======================================================

  Widget _buildSignUpButton(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 56,

      child: FilledButton(
        onPressed: onSignUp,

        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Text(
              'Buat Akun',

              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(width: 12),

            Icon(
              Icons.arrow_forward_rounded,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // TOMBOL MASUK
  // ======================================================

  Widget _buildSignInButton(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 56,

      child: OutlinedButton(
        onPressed: onSignIn,

        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,

          side: BorderSide(
            color: scheme.primary,
            width: 1.5,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        child: const Text(
          'Masuk',

          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ======================================================
  // KONTEN SELAMAT DATANG
  // ======================================================

  Widget _buildWelcomeContent(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,

      children: [

        // ==============================================
        // LABEL SELAMAT DATANG
        // ==============================================

        Text(
          'SELAMAT DATANG DI LUNACARE',

          style: TextStyle(
            color: scheme.primary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),

        const SizedBox(height: 17),

        // ==============================================
        // HEADLINE
        // ==============================================

        Text(
          'Sedikit perhatian\nuntuk dirimu.',

          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 37,
            height: 1.25,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 17),

        // ==============================================
        // DESKRIPSI
        // ==============================================

        Text(
          'Kenali tubuhmu lebih baik dan mulai '
          'perjalanan kesehatan pribadimu bersama LunaCare.',

          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontSize: 14,
            height: 1.8,
          ),
        ),

        const SizedBox(height: 38),

        // ==============================================
        // BUAT AKUN
        // ==============================================

        _buildSignUpButton(context),

        const SizedBox(height: 16),

        // ==============================================
        // MASUK
        // ==============================================

        _buildSignInButton(context),

        const SizedBox(height: 28),

        // ==============================================
        // INFORMASI PRIVASI
        // ==============================================

        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [
              Icon(
                Icons.lock_outline_rounded,
                color: scheme.onSurfaceVariant,
                size: 15,
              ),

              const SizedBox(width: 7),

              Flexible(
                child: Text(
                  'Privasimu penting. '
                  'Perjalanan ini adalah milikmu.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 11,
                    height: 1.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
