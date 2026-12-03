import 'package:flutter/material.dart';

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
  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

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
      initialDate: selectedBirthDate ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      helpText: 'Pilih tanggal lahir',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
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

  // Local themed widgets preserve the onboarding layout until the shared
  // profile widgets have been migrated to the global theme.
  Widget _buildProgress() {
    const currentStep = 1;
    const totalSteps = 5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Langkah $currentStep dari $totalSteps',
              style: TextStyle(
                color: _scheme.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${((currentStep / totalSteps) * 100).round()}%',
              style: TextStyle(
                color: _scheme.primary,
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
            backgroundColor: _scheme.primaryContainer,
            color: _scheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    IconData? prefixIcon,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    OutlineInputBorder fieldBorder(Color color, {double width = 1}) {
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
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _scheme.onSurface,
          ),
        ),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          cursorColor: _scheme.primary,
          style: TextStyle(fontSize: 14, color: _scheme.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: _scheme.onSurfaceVariant,
              fontSize: 13,
            ),
            prefixIcon: prefixIcon == null
                ? null
                : Icon(prefixIcon, color: _scheme.primary, size: 20),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: _scheme.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: fieldBorder(_scheme.outlineVariant),
            enabledBorder: fieldBorder(_scheme.outlineVariant),
            focusedBorder: fieldBorder(_scheme.primary, width: 1.5),
            errorBorder: fieldBorder(_scheme.error),
            focusedErrorBorder: fieldBorder(_scheme.error, width: 1.5),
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
                      icon: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: _scheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildProgress(),

                    const SizedBox(height: 35),

                    Text(
                      'Yuk, kenali dirimu lebih dekat!',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _scheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Ceritakan sedikit tentang dirimu agar kami dapat '
                      'menyesuaikan pengalaman LunaCare untukmu.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: _scheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 30),

                    _buildField(
                      label: 'Nama Lengkap',
                      hint: 'Masukkan nama lengkap',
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

                    _buildField(
                      label: 'Nama Pengguna',
                      hint: 'Buat nama pengguna',
                      prefixIcon: Icons.alternate_email,
                      controller: _usernameController,
                      validator: (value) {
                        final username = value?.trim() ?? '';

                        if (username.isEmpty) {
                          return 'Nama pengguna wajib diisi';
                        }

                        if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$')
                            .hasMatch(username)) {
                          return 'Gunakan 3–20 karakter: huruf, angka, atau _';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    _buildField(
                      label: 'Tanggal Lahir',
                      hint: 'Pilih tanggal lahirmu',
                      prefixIcon: Icons.calendar_month_outlined,
                      suffixIcon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _scheme.onSurfaceVariant,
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

                    _buildField(
                      label: 'Usia',
                      hint: 'Dihitung secara otomatis',
                      prefixIcon: Icons.cake_outlined,
                      controller: _ageController,
                      readOnly: true,
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: _buildField(
                            label: 'Tinggi Badan (cm)',
                            hint: 'Contoh: 160',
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
                                  !number.isFinite ||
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
                          child: _buildField(
                            label: 'Berat Badan (kg)',
                            hint: 'Contoh: 50',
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
                                  !number.isFinite ||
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
                        color: _scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            color: _scheme.onPrimaryContainer,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Informasi pribadimu bersifat rahasia '
                              'dan hanya akan digunakan untuk '
                              'menyesuaikan profil LunaCare milikmu.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: _scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton.icon(
                        onPressed: continueToNextPage,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                        label: const Text(
                          'Lanjutkan',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _scheme.primary,
                          foregroundColor: _scheme.onPrimary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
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
