
import 'package:flutter/material.dart';

import 'models/user_profile.dart';
import 'theme/profile_colors.dart';
import 'widgets/custom_button.dart';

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

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.profile.fullName);
    _usernameController = TextEditingController(text: widget.profile.username);
    _heightController = TextEditingController(text: widget.profile.height);
    _weightController = TextEditingController(text: widget.profile.weight);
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

  void _saveProfile() {
    if (_nameController.text.trim().isEmpty ||
        _usernameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name and username cannot be empty')),
      );
      return;
    }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        centerTitle: true,
        backgroundColor: ProfileColors.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Full Name'),
            _buildField(_nameController, 'Enter your full name'),

            _buildLabel('Username'),
            _buildField(_usernameController, 'Enter your username'),

            _buildLabel('Height (cm)'),
            _buildField(
              _heightController,
              'Enter your height',
              keyboardType: TextInputType.number,
            ),

            _buildLabel('Weight (kg)'),
            _buildField(
              _weightController,
              'Enter your weight',
              keyboardType: TextInputType.number,
            ),

            _buildLabel('Additional Notes'),
            _buildField(
              _notesController,
              'Write additional information',
              maxLines: 4,
            ),

            const SizedBox(height: 28),

            CustomButton(
              text: 'Save Changes',
              onPressed: _saveProfile,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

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
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
