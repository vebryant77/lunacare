
import 'package:flutter/material.dart';

import 'models/user_profile.dart';

class EditProfilePage extends StatefulWidget {
  final UserProfile profile;
  final ValueChanged<UserProfile> onSave;

  const EditProfilePage({
    super.key,
    required this.profile,
    required this.onSave,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;

  // ======================================================
  // GLOBAL THEME
  // ======================================================

  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

  // ======================================================
  // INITIALIZE DATA
  // ======================================================

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.profile.fullName,
    );

    _usernameController = TextEditingController(
      text: widget.profile.username,
    );

    _heightController = TextEditingController(
      text: widget.profile.height,
    );

    _weightController = TextEditingController(
      text: widget.profile.weight,
    );

    _notesController = TextEditingController(
      text: widget.profile.additionalNotes,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  // ======================================================
  // SIMPAN PERUBAHAN PROFIL
  // ======================================================

  void _saveProfile() {
    if (_nameController.text.trim().isEmpty ||
        _usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nama dan nama pengguna tidak boleh kosong',
          ),
        ),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    final updatedProfile = widget.profile.copyWith(
      fullName: _nameController.text.trim(),
      username: _usernameController.text.trim(),
      height: _heightController.text.trim(),
      weight: _weightController.text.trim(),
      additionalNotes: _notesController.text.trim(),
    );

    widget.onSave(updatedProfile);

    Navigator.pop(context);
  }

  // ======================================================
  // BUILD HALAMAN
  // ======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'Edit Profil',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: _theme.scaffoldBackgroundColor,
        foregroundColor: _scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            12,
            20,
            35,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ==========================================
              // NAMA LENGKAP
              // ==========================================

              _buildLabel('Nama Lengkap'),

              _buildField(
                _nameController,
                'Masukkan nama lengkap',
              ),

              // ==========================================
              // NAMA PENGGUNA
              // ==========================================

              _buildLabel('Nama Pengguna'),

              _buildField(
                _usernameController,
                'Masukkan nama pengguna',
              ),

              // ==========================================
              // TINGGI BADAN
              // ==========================================

              _buildLabel('Tinggi Badan (cm)'),

              _buildField(
                _heightController,
                'Masukkan tinggi badan',
                keyboardType: TextInputType.number,
              ),

              // ==========================================
              // BERAT BADAN
              // ==========================================

              _buildLabel('Berat Badan (kg)'),

              _buildField(
                _weightController,
                'Masukkan berat badan',
                keyboardType: TextInputType.number,
              ),

              // ==========================================
              // CATATAN TAMBAHAN
              // ==========================================

              _buildLabel('Catatan Tambahan'),

              _buildField(
                _notesController,
                'Tulis informasi tambahan',
                maxLines: 4,
              ),

              const SizedBox(height: 28),

              // ==========================================
              // TOMBOL SIMPAN
              // ==========================================

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saveProfile,

                  style: FilledButton.styleFrom(
                    backgroundColor: _scheme.primary,
                    foregroundColor: _scheme.onPrimary,
                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  child: const Text(
                    'Simpan Perubahan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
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

  // ======================================================
  // LABEL INPUT
  // ======================================================

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 16,
        bottom: 8,
      ),

      child: Text(
        label,

        style: TextStyle(
          color: _scheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ======================================================
  // TEXT FORM FIELD
  // ======================================================

  Widget _buildField(
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,

      cursorColor: _scheme.primary,

      style: TextStyle(
        color: _scheme.onSurface,
        fontSize: 14,
      ),

      decoration: InputDecoration(
        hintText: hint,

        hintStyle: TextStyle(
          color: _scheme.onSurfaceVariant,
          fontSize: 13,
        ),

        filled: true,
        fillColor: _scheme.surface,

        contentPadding: const EdgeInsets.all(14),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _scheme.outlineVariant,
          ),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _scheme.outlineVariant,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _scheme.primary,
            width: 1.5,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _scheme.error,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: _scheme.error,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
