
import 'package:flutter/material.dart';

import 'theme/profile_colors.dart';
import 'widgets/custom_button.dart';
import 'widgets/custom_text_field.dart';
import 'widgets/onboarding_progress.dart';

class MenstrualInfoPage extends StatefulWidget {
  final ValueChanged<Map<String, String>> onContinue;

  const MenstrualInfoPage({
    super.key,
    required this.onContinue,
  });

  @override
  State<MenstrualInfoPage> createState() =>
      _MenstrualInfoPageState();
}

class _MenstrualInfoPageState extends State<MenstrualInfoPage> {
  final _formKey = GlobalKey<FormState>();

  final _lastPeriodController = TextEditingController();
  final _cycleLengthController = TextEditingController();
  final _periodDurationController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? lastPeriodDate;
  String? cycleRegularity;

  final List<String> regularityOptions = [
    'Regular',
    'Sometimes irregular',
    'Irregular',
    'Not sure',
  ];

  @override
  void dispose() {
    _lastPeriodController.dispose();
    _cycleLengthController.dispose();
    _periodDurationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> selectLastPeriod() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: lastPeriodDate ?? DateTime.now(),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      helpText: 'Tanggal hari pertama menstruasi terakhir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ProfileColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: ProfileColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        lastPeriodDate = picked;
        _lastPeriodController.text = formatDate(picked);
      });
    }
  }

  void continuePage() {
    if (!_formKey.currentState!.validate()) return;

    widget.onContinue({
      'lastPeriodDate': lastPeriodDate?.toIso8601String() ?? '',
      'cycleLength': _cycleLengthController.text.trim(),
      'periodDuration': _periodDurationController.text.trim(),
      'cycleRegularity': cycleRegularity ?? 'Not answered',
      'additionalNotes': _notesController.text.trim(),
    });
  }

  Widget buildRegularityOption(String option) {
    final selected = cycleRegularity == option;

    return InkWell(
      onTap: () {
        setState(() {
          cycleRegularity = option;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: selected
              ? ProfileColors.primaryLight
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? ProfileColors.primary
                : ProfileColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option,
                style: const TextStyle(
                  fontSize: 13,
                  color: ProfileColors.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: selected
                  ? ProfileColors.primary
                  : ProfileColors.textSoft,
              size: 20,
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
              child: Form(
                key: _formKey,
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
                      currentStep: 4,
                      totalSteps: 5,
                    ),

                    const SizedBox(height: 35),

                    const Text(
                      'Let’s understand your cycle',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: ProfileColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Tell us about your menstrual cycle '
                      'to complete your LunaCare health profile.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: ProfileColors.textSoft,
                      ),
                    ),

                    const SizedBox(height: 30),

                    CustomTextField(
                      label: 'Last Menstrual Period',
                      hint: 'Select the first day of your last period',
                      prefixIcon: Icons.calendar_month_outlined,
                      suffixIcon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: ProfileColors.textSoft,
                      ),
                      controller: _lastPeriodController,
                      readOnly: true,
                      onTap: selectLastPeriod,
                      validator: (value) {
                        if (lastPeriodDate == null) {
                          return 'Tanggal menstruasi wajib dipilih';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    CustomTextField(
                      label: 'Average Cycle Length (days)',
                      hint: 'Example: 28',
                      prefixIcon: Icons.autorenew_rounded,
                      controller: _cycleLengthController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final number = int.tryParse(value ?? '');

                        if (number == null ||
                            number < 10 ||
                            number > 90) {
                          return 'Masukkan panjang siklus yang valid';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 22),

                    CustomTextField(
                      label: 'Period Duration (days)',
                      hint: 'Example: 5',
                      prefixIcon: Icons.water_drop_outlined,
                      controller: _periodDurationController,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final number = int.tryParse(value ?? '');

                        if (number == null ||
                            number < 1 ||
                            number > 15) {
                          return 'Masukkan durasi yang valid';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'How regular is your cycle?',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: ProfileColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Choose the option that best describes your cycle.',
                      style: TextStyle(
                        fontSize: 12,
                        color: ProfileColors.textSoft,
                      ),
                    ),

                    const SizedBox(height: 15),

                    ...regularityOptions.map(
                      (option) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: buildRegularityOption(option),
                      ),
                    ),

                    const SizedBox(height: 20),

                    CustomTextField(
                      label: 'Additional Notes (Optional)',
                      hint: 'Write anything you want us to know...',
                      prefixIcon: Icons.edit_note_rounded,
                      controller: _notesController,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(15),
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
                            size: 21,
                          ),
                          SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              'Your menstrual information is private. '
                              'It will only be used to personalize '
                              'your LunaCare experience.',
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
      ),
    );
  }
}
