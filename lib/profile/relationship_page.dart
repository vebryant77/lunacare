
import 'package:flutter/material.dart';

import 'theme/profile_colors.dart';
import 'widgets/custom_button.dart';
import 'widgets/onboarding_progress.dart';

class RelationshipPage extends StatefulWidget {
  final ValueChanged<Map<String, String>> onContinue;

  const RelationshipPage({
    super.key,
    required this.onContinue,
  });

  @override
  State<RelationshipPage> createState() => _RelationshipPageState();
}

class _RelationshipPageState extends State<RelationshipPage> {
  String? maritalStatus;
  String? relationshipStatus;

  final List<Map<String, dynamic>> maritalOptions = [
    {
      'title': 'Single',
      'subtitle': 'Belum pernah menikah',
      'icon': Icons.person_outline_rounded,
    },
    {
      'title': 'Married',
      'subtitle': 'Sudah menikah',
      'icon': Icons.favorite_outline_rounded,
    },
    {
      'title': 'Divorced',
      'subtitle': 'Sudah bercerai',
      'icon': Icons.heart_broken_outlined,
    },
    {
      'title': 'Widowed',
      'subtitle': 'Kehilangan pasangan',
      'icon': Icons.spa_outlined,
    },
    {
      'title': 'Prefer not to say',
      'subtitle': 'Tidak ingin menjawab',
      'icon': Icons.more_horiz_rounded,
    },
  ];

  final List<Map<String, dynamic>> relationshipOptions = [
    {
      'title': 'Single',
      'subtitle': 'Tidak memiliki pasangan',
      'icon': Icons.person_outline_rounded,
    },
    {
      'title': 'In a relationship',
      'subtitle': 'Sedang memiliki pasangan',
      'icon': Icons.favorite_rounded,
    },
    {
      'title': 'Engaged',
      'subtitle': 'Sudah bertunangan',
      'icon': Icons.diamond_outlined,
    },
    {
      'title': 'Prefer not to say',
      'subtitle': 'Tidak ingin menjawab',
      'icon': Icons.more_horiz_rounded,
    },
  ];

  void continuePage() {
    if (maritalStatus == null || relationshipStatus == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih kedua informasi terlebih dahulu.'),
        ),
      );
      return;
    }

    widget.onContinue({
      'maritalStatus': maritalStatus!,
      'relationshipStatus': relationshipStatus!,
    });
  }

  Widget buildSectionTitle(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: ProfileColors.textDark,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          description,
          style: const TextStyle(
            fontSize: 12,
            color: ProfileColors.textSoft,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget buildOptionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? ProfileColors.primaryLight
              : Colors.white,
          borderRadius: BorderRadius.circular(15),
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
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white
                    : ProfileColors.surfacePink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: ProfileColors.primaryDark,
                size: 22,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ProfileColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: ProfileColors.textSoft,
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
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOptions({
    required List<Map<String, dynamic>> options,
    required String? selectedValue,
    required ValueChanged<String> onSelected,
  }) {
    return Column(
      children: options.map((option) {
        final title = option['title'] as String;

        return buildOptionCard(
          title: title,
          subtitle: option['subtitle'] as String,
          icon: option['icon'] as IconData,
          selected: selectedValue == title,
          onTap: () => onSelected(title),
        );
      }).toList(),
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
                    currentStep: 2,
                    totalSteps: 5,
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'Your relationship journey',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: ProfileColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'We would like to understand your relationship '
                    'background to personalize your experience.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: ProfileColors.textSoft,
                    ),
                  ),

                  const SizedBox(height: 30),

                  buildSectionTitle(
                    'Marital Status',
                    'What is your current marital status?',
                  ),

                  const SizedBox(height: 16),

                  buildOptions(
                    options: maritalOptions,
                    selectedValue: maritalStatus,
                    onSelected: (value) {
                      setState(() {
                        maritalStatus = value;
                      });
                    },
                  ),

                  const SizedBox(height: 25),

                  const Divider(color: ProfileColors.border),

                  const SizedBox(height: 25),

                  buildSectionTitle(
                    'Relationship Status',
                    'Are you currently in a relationship?',
                  ),

                  const SizedBox(height: 16),

                  buildOptions(
                    options: relationshipOptions,
                    selectedValue: relationshipStatus,
                    onSelected: (value) {
                      setState(() {
                        relationshipStatus = value;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ProfileColors.primaryLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          color: ProfileColors.primaryDark,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your answers are private and will '
                            'only be used to personalize your '
                            'LunaCare experience.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: ProfileColors.textMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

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
