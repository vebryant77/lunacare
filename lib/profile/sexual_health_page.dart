
import 'package:flutter/material.dart';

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

  // ======================================================
  // GLOBAL THEME
  // ======================================================

  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

  // ======================================================
  // PILIHAN JAWABAN
  // ======================================================

  final List<Map<String, dynamic>> options = [
    {
      'title': 'Ya, pernah',
      'subtitle': 'Saya pernah melakukan hubungan seksual.',
      'icon': Icons.favorite_rounded,
    },
    {
      'title': 'Tidak, belum pernah',
      'subtitle': 'Saya belum pernah melakukan hubungan seksual.',
      'icon': Icons.spa_rounded,
    },
    {
      'title': 'Tidak ingin menjawab',
      'subtitle':
          'Saya memilih untuk menjaga informasi ini tetap pribadi.',
      'icon': Icons.lock_outline_rounded,
    },
  ];

  // ======================================================
  // LANJUT KE HALAMAN BERIKUTNYA
  // ======================================================

  void continuePage() {
    widget.onContinue({
      'sexualHistory': sexualHistory ?? 'Not answered',
    });
  }

  // ======================================================
  // PROGRESS ONBOARDING
  // ======================================================

  Widget _buildProgress() {
    const currentStep = 3;
    const totalSteps = 5;
    const progress = currentStep / totalSteps;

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
                fontWeight: FontWeight.w500,
              ),
            ),

            Text(
              '${(progress * 100).round()}%',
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
            value: progress,
            minHeight: 7,
            backgroundColor: _scheme.primaryContainer,
            valueColor: AlwaysStoppedAnimation<Color>(
              _scheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  // ======================================================
  // KARTU PILIHAN
  // ======================================================

  Widget buildOptionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
  }) {
    final titleColor = selected
        ? _scheme.onPrimaryContainer
        : _scheme.onSurface;

    final subtitleColor = selected
        ? _scheme.onPrimaryContainer
        : _scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 13),

      child: Semantics(
        selected: selected,
        button: true,

        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),

          child: InkWell(
            onTap: () {
              setState(() {
                sexualHistory = title;
              });
            },

            borderRadius: BorderRadius.circular(16),

            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),

              padding: const EdgeInsets.all(17),

              decoration: BoxDecoration(
                color: selected
                    ? _scheme.primaryContainer
                    : _scheme.surface,

                borderRadius: BorderRadius.circular(16),

                border: Border.all(
                  color: selected
                      ? _scheme.primary
                      : _scheme.outlineVariant,

                  width: selected ? 1.5 : 1,
                ),
              ),

              child: Row(
                children: [

                  // IKON PILIHAN

                  Container(
                    width: 48,
                    height: 48,

                    decoration: BoxDecoration(
                      color: selected
                          ? _scheme.surface
                          : _scheme.primaryContainer,

                      borderRadius: BorderRadius.circular(13),
                    ),

                    child: Icon(
                      icon,
                      color: selected
                          ? _scheme.primary
                          : _scheme.onPrimaryContainer,
                      size: 23,
                    ),
                  ),

                  const SizedBox(width: 14),

                  // JUDUL DAN DESKRIPSI

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          title,

                          style: TextStyle(
                            color: titleColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          subtitle,

                          style: TextStyle(
                            color: subtitleColor,
                            fontSize: 11,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // INDIKATOR PILIHAN

                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,

                    color: selected
                        ? _scheme.onPrimaryContainer
                        : _scheme.onSurfaceVariant,

                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ======================================================
  // KARTU INFORMASI PRIVASI
  // ======================================================

  Widget _buildPrivacyCard() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: _scheme.primaryContainer,

        borderRadius: BorderRadius.circular(15),

        border: Border.all(
          color: _scheme.outlineVariant,
        ),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            Icons.shield_outlined,
            color: _scheme.onPrimaryContainer,
            size: 22,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Privasi kamu sangat penting bagi kami. '
              'Pertanyaan ini bersifat opsional. '
              'Kamu dapat memilih untuk tidak membagikan '
              'informasi ini.',

              style: TextStyle(
                fontSize: 12,
                height: 1.6,
                color: _scheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // TOMBOL LANJUTKAN
  // ======================================================

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,

      child: FilledButton(
        onPressed: continuePage,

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
            Text(
              'Lanjutkan',

              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(width: 10),

            Icon(
              Icons.arrow_forward_rounded,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // BUILD HALAMAN
  // ======================================================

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
              constraints: const BoxConstraints(
                maxWidth: 520,
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  // TOMBOL KEMBALI

                  IconButton(
                    onPressed: () => Navigator.pop(context),

                    tooltip: 'Kembali',

                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: _scheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // PROGRESS ONBOARDING

                  _buildProgress(),

                  const SizedBox(height: 35),

                  // JUDUL HALAMAN

                  Text(
                    'Kesehatan seksualmu',

                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: _scheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Memahami riwayat kesehatan seksualmu '
                    'dapat membantu kami memberikan informasi '
                    'kesehatan yang lebih relevan.',

                    style: TextStyle(
                      fontSize: 13,
                      height: 1.7,
                      color: _scheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // PERTANYAAN

                  Text(
                    'Apakah kamu pernah melakukan hubungan seksual?',

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _scheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Pilih jawaban yang membuatmu nyaman.',

                    style: TextStyle(
                      fontSize: 12,
                      color: _scheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // DAFTAR PILIHAN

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

                  // INFORMASI PRIVASI

                  _buildPrivacyCard(),

                  const SizedBox(height: 15),

                  // HAPUS JAWABAN

                  TextButton(
                    onPressed: sexualHistory == null
                        ? null
                        : () {
                            setState(() {
                              sexualHistory = null;
                            });
                          },

                    style: TextButton.styleFrom(
                      foregroundColor: _scheme.primary,
                    ),

                    child: const Text(
                      'Hapus jawaban saya',

                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // LANJUTKAN

                  _buildContinueButton(),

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
