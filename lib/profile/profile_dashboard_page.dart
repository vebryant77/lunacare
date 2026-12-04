
import 'package:flutter/material.dart';

import 'models/user_profile.dart';

class ProfileDashboardPage extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onEditProfile;
  final VoidCallback onSettings;

  const ProfileDashboardPage({
    super.key,
    required this.profile,
    required this.onEditProfile,
    required this.onSettings,
  });

  // ======================================================
  // BUILD HALAMAN PROFIL
  // ======================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,

        actions: [
          IconButton(
            onPressed: onSettings,
            tooltip: 'Pengaturan Akun',
            icon: Icon(
              Icons.settings_outlined,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            20,
            20,
            32,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ==========================================
              // HEADER PROFIL
              // ==========================================

              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),

                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.primary,
                          width: 1.5,
                        ),
                      ),

                      child: CircleAvatar(
                        radius: 48,
                        backgroundColor: scheme.primaryContainer,

                        child: Icon(
                          Icons.person_rounded,
                          size: 50,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      profile.fullName.trim().isEmpty
                          ? 'Nama Kamu'
                          : profile.fullName,

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      profile.username.trim().isEmpty
                          ? '-'
                          : '@${profile.username}',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ==========================================
              // INFORMASI PRIBADI
              // ==========================================

              _sectionTitle(
                context,
                title: 'Informasi Pribadi',
                icon: Icons.person_outline_rounded,
              ),

              _infoCard(
                context,
                [
                  _infoRow(
                    context,
                    'Tanggal Lahir',
                    _formatDate(profile.birthDate),
                  ),

                  _infoRow(
                    context,
                    'Usia',
                    _withUnit(profile.age, 'tahun'),
                  ),

                  _infoRow(
                    context,
                    'Tinggi Badan',
                    _withUnit(profile.height, 'cm'),
                  ),

                  _infoRow(
                    context,
                    'Berat Badan',
                    _withUnit(profile.weight, 'kg'),
                  ),

                  _infoRow(
                    context,
                    'Status Pernikahan',
                    profile.maritalStatus,
                  ),

                  _infoRow(
                    context,
                    'Hubungan',
                    profile.relationshipStatus,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ==========================================
              // INFORMASI MENSTRUASI
              // ==========================================

              _sectionTitle(
                context,
                title: 'Informasi Menstruasi',
                icon: Icons.water_drop_outlined,
              ),

              _infoCard(
                context,
                [
                  _infoRow(
                    context,
                    'Menstruasi Terakhir',
                    _formatDate(profile.lastPeriodDate),
                  ),

                  _infoRow(
                    context,
                    'Panjang Siklus',
                    _withUnit(profile.cycleLength, 'hari'),
                  ),

                  _infoRow(
                    context,
                    'Durasi Menstruasi',
                    _withUnit(profile.periodDuration, 'hari'),
                  ),

                  _infoRow(
                    context,
                    'Keteraturan Siklus',
                    profile.cycleRegularity,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ==========================================
              // TOMBOL EDIT PROFIL
              // ==========================================

              SizedBox(
                width: double.infinity,
                height: 52,

                child: FilledButton.icon(
                  onPressed: onEditProfile,

                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 20,
                  ),

                  label: const Text(
                    'Edit Profil',

                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Format tanggal untuk tampilan saja, tanpa mengubah data Firebase.
  String _formatDate(String value) {
    final text = value.trim();
    if (text.isEmpty || text == '-') return '-';

    // Ambil tanggal kalender tanpa menggeser zona waktu.
    final match = RegExp(r'^\d{4}-\d{2}-\d{2}(?=$|[Tt ])').firstMatch(text);
    if (match == null) return text;
    final date = DateTime.tryParse(match.group(0)!);
    if (date == null) return text;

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

  // ======================================================
  // FORMAT DATA DENGAN SATUAN
  // ======================================================

  String _withUnit(Object? value, String unit) {
    final text = value?.toString().trim() ?? '';

    if (text.isEmpty || text == '-') {
      return '-';
    }

    return '$text $unit';
  }

  // ======================================================
  // JUDUL SECTION
  // ======================================================

  Widget _sectionTitle(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: scheme.primary,
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              title,

              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // KARTU INFORMASI
  // ======================================================

  Widget _infoCard(
    BuildContext context,
    List<Widget> children,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),

      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: scheme.outlineVariant,
        ),
      ),

      child: Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],

            if (i < children.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: scheme.outlineVariant,
              ),
          ],
        ],
      ),
    );
  }

  // ======================================================
  // BARIS INFORMASI PROFIL
  // ======================================================

  Widget _infoRow(
    BuildContext context,
    String label,
    String value,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,

              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Flexible(
            child: Text(
              value.trim().isEmpty ? '-' : value,

              textAlign: TextAlign.end,

              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
