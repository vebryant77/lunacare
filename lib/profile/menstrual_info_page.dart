import 'package:flutter/material.dart';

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
  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

  final _formKey = GlobalKey<FormState>();

  final _lastPeriodController = TextEditingController();
  final _cycleLengthController = TextEditingController();
  final _periodDurationController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? lastPeriodDate;
  String? cycleRegularity;

  final List<String> regularityOptions = [
    'Teratur',
    'Terkadang tidak teratur',
    'Tidak teratur',
    'Tidak yakin',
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
    );

    if (picked != null && mounted) {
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
              ? _scheme.primaryContainer
              : _scheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? _scheme.primary
                : _scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 13,
                  color: selected ? _scheme.onPrimaryContainer : _scheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: selected
                  ? _scheme.primary
                  : _scheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // Local themed widgets preserve the onboarding layout until the shared
  // profile widgets have been migrated to the global theme.
  Widget _buildProgress() {
    const currentStep = 4;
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
                      'Mari kenali siklus menstruasimu',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: _scheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      'Ceritakan tentang siklus menstruasimu '
                      'untuk melengkapi profil kesehatan LunaCare.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: _scheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 30),

                    _buildField(
                      label: 'Menstruasi Terakhir',
                      hint: 'Pilih hari pertama menstruasi terakhir',
                      prefixIcon: Icons.calendar_month_outlined,
                      suffixIcon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _scheme.onSurfaceVariant,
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

                    _buildField(
                      label: 'Rata-rata Panjang Siklus (hari)',
                      hint: 'Contoh: 28',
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

                    _buildField(
                      label: 'Durasi Menstruasi (hari)',
                      hint: 'Contoh: 5',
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

                    Text(
                      'Seberapa teratur siklus menstruasimu?',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _scheme.onSurface,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      'Pilih jawaban yang paling menggambarkan '
                      'siklus menstruasimu.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _scheme.onSurfaceVariant,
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

                    _buildField(
                      label: 'Catatan Tambahan (Opsional)',
                      hint: 'Tuliskan informasi tambahan di sini...',
                      prefixIcon: Icons.edit_note_rounded,
                      controller: _notesController,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 20),

                    Container(
                      padding: const EdgeInsets.all(15),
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
                            size: 21,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              'Informasi menstruasimu bersifat pribadi. '
                              'Data ini hanya akan digunakan untuk '
                              'menyesuaikan pengalamanmu menggunakan '
                              'LunaCare.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.6,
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
                        onPressed: continuePage,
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
