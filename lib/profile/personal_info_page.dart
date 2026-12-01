
import 'package:flutter/material.dart';

import 'theme/profile_colors.dart';
import 'widgets/custom_text_field.dart';
import 'widgets/custom_button.dart';
import 'widgets/onboarding_progress.dart';

class PersonalInfoPage extends StatefulWidget {
  final ValueChanged<Map<String, String>> onContinue;

  const PersonalInfoPage({
    super.key,
    required this.onContinue,
  });

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  DateTime? selectedBirthDate;

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _birthDateController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  int calculateAge(DateTime birthDate) {
    final today = DateTime.now();

    int age = today.year - birthDate.year;

    if (today.month < birthDate.month ||
        (today.month == birthDate.month &&
            today.day < birthDate.day)) {
      age--;
    }

    return age;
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

  Future<void> selectBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      helpText: 'Pilih tanggal lahir',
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
        selectedBirthDate = picked;
        _birthDateController.text = formatDate(picked);
        _ageController.text = calculateAge(picked).toString();
      });
    }
  }

  void continueToNextPage() {
    if (!_formKey.currentState!.validate()) return;

    widget.onContinue({
      'fullName': _nameController.text.trim(),
      'username': _usernameController.text.trim(),
      'birthDate': selectedBirthDate!.toIso8601String(),
      'age': _ageController.text,
      'height': _heightController.text.trim(),
      'weight': _weightController.text.trim(),
    });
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
                      currentStep: 1,
                      totalSteps: 5,
                    ),

                    const SizedBox(height: 35),

                    const Text(
                      'Let’s get to know you!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: ProfileColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Tell us a little about yourself so we can '
                      'personalize your LunaCare experience.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: ProfileColors.textSoft,
                      ),
                    ),

                    const SizedBox(height: 30),

                    CustomTextField(
                      label: 'Full Name',
                      hint: 'Enter your full name',
                      prefixIcon: Icons.person_outline,
                      controller: _nameController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama lengkap wajib diisi';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    CustomTextField(
                      label: 'Username',
                      hint: 'Create your username',
                      prefixIcon: Icons.alternate_email,
                      controller: _usernameController,
                      validator: (value) {
                        final username = value?.trim() ?? '';

                        if (username.isEmpty) {
                          return 'Username wajib diisi';
                        }

                        if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$')
                            .hasMatch(username)) {
                          return 'Gunakan 3–20 karakter: huruf, angka, atau _';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    CustomTextField(
                      label: 'Date of Birth',
                      hint: 'Select your birth date',
                      prefixIcon: Icons.calendar_month_outlined,
                      suffixIcon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: ProfileColors.textSoft,
                      ),
                      controller: _birthDateController,
                      readOnly: true,
                      onTap: selectBirthDate,
                      validator: (value) {
                        if (selectedBirthDate == null) {
                          return 'Tanggal lahir wajib dipilih';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    CustomTextField(
                      label: 'Age',
                      hint: 'Automatically calculated',
                      prefixIcon: Icons.cake_outlined,
                      controller: _ageController,
                      readOnly: true,
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Height (cm)',
                            hint: 'e.g. 160',
                            prefixIcon: Icons.height_rounded,
                            controller: _heightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (value) {
                              final number = double.tryParse(
                                value?.replaceAll(',', '.') ?? '',
                              );

                              if (number == null ||
                                  number <= 0 ||
                                  number > 250) {
                                return 'Tinggi tidak valid';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: CustomTextField(
                            label: 'Weight (kg)',
                            hint: 'e.g. 50',
                            prefixIcon: Icons.monitor_weight_outlined,
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (value) {
                              final number = double.tryParse(
                                value?.replaceAll(',', '.') ?? '',
                              );

                              if (number == null ||
                                  number <= 0 ||
                                  number > 500) {
                                return 'Berat tidak valid';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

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
                              'Your personal information is private '
                              'and will only be used to personalize '
                              'your LunaCare profile.',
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
                      onPressed: continueToNextPage,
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
