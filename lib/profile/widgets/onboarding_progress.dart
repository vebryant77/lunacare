
import 'package:flutter/material.dart';
import '../theme/profile_colors.dart';

class OnboardingProgress extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const OnboardingProgress({
    super.key,
    required this.currentStep,
    this.totalSteps = 5,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Langkah $currentStep dari $totalSteps',
              style: const TextStyle(
                color: ProfileColors.textMedium,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${((currentStep / totalSteps) * 100).round()}%',
              style: const TextStyle(
                color: ProfileColors.primaryDark,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: currentStep / totalSteps,
            minHeight: 7,
            backgroundColor: ProfileColors.primaryLight,
            valueColor: const AlwaysStoppedAnimation<Color>(
              ProfileColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
