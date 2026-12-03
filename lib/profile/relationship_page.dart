import 'package:flutter/material.dart';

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
  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

  String? maritalStatus;
  String? relationshipStatus;

  final List<Map<String, dynamic>> maritalOptions = [
    {
      'title': 'Lajang',
      'subtitle': 'Belum pernah menikah',
      'icon': Icons.person_outline_rounded,
    },
    {
      'title': 'Menikah',
      'subtitle': 'Sudah menikah',
      'icon': Icons.favorite_outline_rounded,
    },
    {
      'title': 'Bercerai',
      'subtitle': 'Sudah bercerai',
      'icon': Icons.heart_broken_outlined,
    },
    {
      'title': 'Janda/Duda',
      'subtitle': 'Kehilangan pasangan',
      'icon': Icons.spa_outlined,
    },
    {
      'title': 'Tidak ingin menjawab',
      'subtitle': 'Tidak ingin menjawab',
      'icon': Icons.more_horiz_rounded,
    },
  ];

  final List<Map<String, dynamic>> relationshipOptions = [
    {
      'title': 'Lajang',
      'subtitle': 'Tidak memiliki pasangan',
      'icon': Icons.person_outline_rounded,
    },
    {
      'title': 'Sedang menjalin hubungan',
      'subtitle': 'Sedang memiliki pasangan',
      'icon': Icons.favorite_rounded,
    },
    {
      'title': 'Bertunangan',
      'subtitle': 'Sudah bertunangan',
      'icon': Icons.diamond_outlined,
    },
    {
      'title': 'Tidak ingin menjawab',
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
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: _scheme.onSurface,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          description,
          style: TextStyle(
            fontSize: 12,
            color: _scheme.onSurfaceVariant,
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
              ? _scheme.primaryContainer
              : _scheme.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? _scheme.primary
                : _scheme.outlineVariant,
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
                    ? _scheme.surface
                    : _scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected
                    ? _scheme.primary
                    : _scheme.onPrimaryContainer,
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
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? _scheme.onPrimaryContainer
                          : _scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: selected
                          ? _scheme.onPrimaryContainer
                          : _scheme.onSurfaceVariant,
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
                  ? _scheme.onPrimaryContainer
                  : _scheme.onSurfaceVariant,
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

  Widget _buildProgress() {
    const currentStep = 2;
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
                    'Perjalanan hubunganmu',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: _scheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Kami ingin memahami latar belakang hubunganmu '
                    'agar dapat menyesuaikan pengalaman LunaCare untukmu.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: _scheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 30),

                  buildSectionTitle(
                    'Status Pernikahan',
                    'Bagaimana status pernikahanmu saat ini?',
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

                  Divider(color: _scheme.outlineVariant),

                  const SizedBox(height: 25),

                  buildSectionTitle(
                    'Status Hubungan',
                    'Apakah saat ini kamu sedang menjalin hubungan?',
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
                            'Jawabanmu bersifat pribadi dan hanya '
                            'akan digunakan untuk menyesuaikan '
                            'pengalaman LunaCare milikmu.',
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
                      onPressed: continuePage,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                      label: const Text(
                        'Lanjutkan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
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
    );
  }
}
