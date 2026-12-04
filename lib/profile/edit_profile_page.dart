import 'dart:async';
import 'package:flutter/material.dart';
import 'models/user_profile.dart';

class EditProfilePage extends StatefulWidget {
  final UserProfile profile;
  final FutureOr<void> Function(UserProfile) onSave;

  const EditProfilePage({super.key, required this.profile, required this.onSave});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _notesController;
  bool _saving = false;

  ThemeData get _theme => Theme.of(context);
  ColorScheme get _scheme => _theme.colorScheme;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _usernameController = TextEditingController(text: widget.profile.username);
    _heightController = TextEditingController(text: widget.profile.height);
    _weightController = TextEditingController(text: widget.profile.weight);
    _notesController = TextEditingController(text: widget.profile.additionalNotes);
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

  Future<void> _saveProfile() async {
    if (_saving) return;
    if (_nameController.text.trim().isEmpty ||
        _usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Nama dan nama pengguna tidak boleh kosong'),
      ));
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
    setState(() => _saving = true);
    try {
      await widget.onSave(updatedProfile);
      if (!mounted) return;
      setState(() => _saving = false);
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Gagal menyimpan profil. Periksa koneksi dan coba lagi.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        backgroundColor: _theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Edit Profil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: _theme.scaffoldBackgroundColor,
          foregroundColor: _scheme.onSurface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 35),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildLabel('Nama Lengkap'),
              _buildField(_nameController, 'Masukkan nama lengkap'),
              _buildLabel('Nama Pengguna'),
              _buildField(_usernameController, 'Masukkan nama pengguna'),
              _buildLabel('Tinggi Badan (cm)'),
              _buildField(_heightController, 'Masukkan tinggi badan', keyboardType: TextInputType.number),
              _buildLabel('Berat Badan (kg)'),
              _buildField(_weightController, 'Masukkan berat badan', keyboardType: TextInputType.number),
              _buildLabel('Catatan Tambahan'),
              _buildField(_notesController, 'Tulis informasi tambahan', maxLines: 4),
              const SizedBox(height: 28),
              SizedBox(width: double.infinity, height: 52, child: FilledButton(
                onPressed: _saving ? null : _saveProfile,
                style: FilledButton.styleFrom(
                  backgroundColor: _scheme.primary, foregroundColor: _scheme.onPrimary,
                  elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: _saving
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Simpan Perubahan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              )),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(label, style: TextStyle(color: _scheme.onSurface, fontSize: 14, fontWeight: FontWeight.w600)),
  );

  Widget _buildField(TextEditingController controller, String hint, {
    TextInputType keyboardType = TextInputType.text, int maxLines = 1,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color, width: width),
    );
    return TextFormField(
      controller: controller, keyboardType: keyboardType, maxLines: maxLines,
      enabled: !_saving, cursorColor: _scheme.primary,
      style: TextStyle(color: _scheme.onSurface, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint, hintStyle: TextStyle(color: _scheme.onSurfaceVariant, fontSize: 13),
        filled: true, fillColor: _scheme.surface, contentPadding: const EdgeInsets.all(14),
        border: border(_scheme.outlineVariant), enabledBorder: border(_scheme.outlineVariant),
        focusedBorder: border(_scheme.primary, 1.5), errorBorder: border(_scheme.error),
        focusedErrorBorder: border(_scheme.error, 1.5),
      ),
    );
  }
}
