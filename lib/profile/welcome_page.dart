import 'package:flutter/material.dart';
import 'theme/profile_colors.dart';
import 'widgets/custom_button.dart';



class WelcomePage extends StatelessWidget {
  final VoidCallback onSignUp;
  final VoidCallback onSignIn;

  const WelcomePage({
    super.key,
    required this.onSignUp,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 800;

          if (isDesktop) {
            return Row(
              children: [
                Expanded(
                  flex: 6,
                  child: _buildHeroSection(),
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
                  height: 390,
                  child: _buildHeroSection(),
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
    );
  }

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: ProfileColors.backgroundGradient,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 55,
            left: 55,
            child: _decorationCircle(90),
          ),
          Positioned(
            bottom: 75,
            right: 55,
            child: _decorationCircle(125),
          ),
          Padding(
            padding: const EdgeInsets.all(45),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 105,
                  height: 105,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: ProfileColors.primary.withValues(alpha: 0.12),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.spa_rounded,
                    size: 55,
                    color: ProfileColors.primary,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'LunaCare',
                  style: TextStyle(
                    fontSize: 39,
                    fontWeight: FontWeight.bold,
                    color: ProfileColors.textDark,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Understand your body,\nembrace yourself.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    height: 1.6,
                    color: ProfileColors.textMedium,
                  ),
                ),
                const SizedBox(height: 35),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_rounded,
                        color: ProfileColors.primary,
                        size: 18,
                      ),
                      SizedBox(width: 9),
                      Text(
                        'Your body, your journey',
                        style: TextStyle(
                          color: ProfileColors.textDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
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

  Widget _decorationCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ProfileColors.primary.withValues(alpha: 0.07),
      ),
    );
  }

  Widget _buildFormSection(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(55),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: _buildWelcomeContent(context),
        ),
      ),
    );
  }

  Widget _buildWelcomeContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'WELCOME TO LUNACARE',
          style: TextStyle(
            color: ProfileColors.primaryDark,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 17),
        const Text(
          'A little care\nfor yourself.',
          style: TextStyle(
            color: ProfileColors.textDark,
            fontSize: 37,
            height: 1.25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 17),
        const Text(
          'Get to know your body better and start '
          'your personal wellness journey with LunaCare.',
          style: TextStyle(
            color: ProfileColors.textSoft,
            fontSize: 14,
            height: 1.8,
          ),
        ),
        const SizedBox(height: 38),
        CustomButton(
          text: 'Create an Account',
          icon: Icons.arrow_forward_rounded,
          onPressed: onSignUp,
          height: 56,
        ),
        const SizedBox(height: 16),
        CustomButton(
          text: 'Sign In',
          onPressed: onSignIn,
          isOutlined: true,
          height: 56,
        ),
        const SizedBox(height: 28),
        const Center(
          child: Text(
            'Your privacy matters. Your journey is personal.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: ProfileColors.textSoft,
            ),
          ),
        ),
      ],
    );
  }
}
