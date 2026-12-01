
import 'package:flutter/material.dart';

import 'models/user_profile.dart';
import 'theme/profile_colors.dart';
import 'widgets/custom_button.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
        backgroundColor: ProfileColors.background,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: onSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: ProfileColors.primary.withValues(
                      alpha: 0.15,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 50,
                      color: ProfileColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    profile.fullName.isEmpty
                        ? 'Your Name'
                        : profile.fullName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '@${profile.username}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            _sectionTitle('Personal Information'),
            _infoCard([
              _infoRow('Date of Birth', profile.birthDate),
              _infoRow('Age', '${profile.age} years'),
              _infoRow('Height', '${profile.height} cm'),
              _infoRow('Weight', '${profile.weight} kg'),
              _infoRow('Marital Status', profile.maritalStatus),
              _infoRow('Relationship', profile.relationshipStatus),
            ]),

            const SizedBox(height: 20),

            _sectionTitle('Menstrual Information'),
            _infoCard([
              _infoRow('Last Period', profile.lastPeriodDate),
              _infoRow('Cycle Length', '${profile.cycleLength} days'),
              _infoRow('Period Duration', '${profile.periodDuration} days'),
              _infoRow('Cycle Regularity', profile.cycleRegularity),
            ]),

            const SizedBox(height: 28),

            CustomButton(
              text: 'Edit Profile',
              onPressed: onEditProfile,
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value.isEmpty ? '-' : value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
