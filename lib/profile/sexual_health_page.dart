
import 'package:flutter/material.dart';

import 'theme/profile_colors.dart';
import 'widgets/custom_button.dart';
import 'widgets/onboarding_progress.dart';

class SexualHealthPage extends StatefulWidget {
  final ValueChanged<Map<String, String>> onContinue;

  const SexualHealthPage({
    super.key,
    required this.onContinue,
  });

  @override
  State<SexualHealthPage> createState() =>
      _SexualHealthPageState();
}

class _SexualHealthPageState extends State<SexualHealthPage> {
  String? sexualHistory;

  final List<Map<String, dynamic>> options = [
    {
      'title': 'Yes, I have',
      'subtitle': 'I have experienced sexual intercourse.',
      'icon': Icons.favorite_rounded,
    },
    {
      'title': 'No, I haven’t',
      'subtitle': 'I have never experienced sexual intercourse.',
      'icon': Icons.spa_rounded,
    },
    {
      'title': 'Prefer not to say',
      'subtitle': 'I would rather keep this information private.',
      'icon': Icons.lock_outline_rounded,
    },
  ];

  void continuePage() {
    widget.onContinue({
      'sexualHistory': sexualHistory ?? 'Not answered',
    });
  }

  Widget buildOptionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          sexualHistory = title;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: selected
              ? ProfileColors.primaryLight
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? ProfileColors.primary
                : ProfileColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white
                    : ProfileColors.surfacePink,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color: ProfileColors.primaryDark,
                size: 23,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: ProfileColors.textDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: ProfileColors.textSoft,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: selected
                  ? ProfileColors.primary
                  : ProfileColors.border,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 25,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: ProfileColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const OnboardingProgress(
                    currentStep: 3,
                    totalSteps: 5,
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'Your sexual health',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: ProfileColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Understanding your sexual health '
                    'history can help us provide more '
                    'relevant health information.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.7,
                      color: ProfileColors.textSoft,
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'Have you ever had sexual intercourse?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ProfileColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Choose the answer that feels comfortable for you.',
                    style: TextStyle(
                      fontSize: 12,
                      color: ProfileColors.textSoft,
                    ),
                  ),

                  const SizedBox(height: 20),

                  ...options.map((option) {
                    return buildOptionCard(
                      title: option['title'] as String,
                      subtitle: option['subtitle'] as String,
                      icon: option['icon'] as IconData,
                      selected:
                          sexualHistory == option['title'],
                    );
                  }),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ProfileColors.primaryLight,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: ProfileColors.primaryDark,
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your privacy matters. This question '
                            'is optional. Your answer will remain '
                            'private and you can choose not to '
                            'disclose this information.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.6,
                              color: ProfileColors.textMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextButton(
                    onPressed: () {
                      setState(() {
                        sexualHistory = null;
                      });
                    },
                    child: const Text(
                      'Clear my answer',
                      style: TextStyle(
                        color: ProfileColors.primaryDark,
                        fontSize: 12,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  CustomButton(
                    text: 'Continue',
                    icon: Icons.arrow_forward_rounded,
                    height: 54,
                    onPressed: continuePage,
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
