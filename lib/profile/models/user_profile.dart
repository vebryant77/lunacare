class UserProfile {
  final String fullName;
  final String username;
  final String email;
  final String birthDate;
  final String age;
  final String height;
  final String weight;

  final String maritalStatus;
  final String relationshipStatus;
  final String sexualHistory;

  final String lastPeriodDate;
  final String cycleLength;
  final String periodDuration;
  final String cycleRegularity;
  final String additionalNotes;

  final String? profileImage;

  const UserProfile({
    required this.fullName,
    required this.username,
    required this.email,
    required this.birthDate,
    required this.age,
    required this.height,
    required this.weight,
    required this.maritalStatus,
    required this.relationshipStatus,
    required this.sexualHistory,
    required this.lastPeriodDate,
    required this.cycleLength,
    required this.periodDuration,
    required this.cycleRegularity,
    required this.additionalNotes,
    this.profileImage,
  });

  UserProfile copyWith({
    String? fullName,
    String? username,
    String? email,
    String? birthDate,
    String? age,
    String? height,
    String? weight,
    String? maritalStatus,
    String? relationshipStatus,
    String? sexualHistory,
    String? lastPeriodDate,
    String? cycleLength,
    String? periodDuration,
    String? cycleRegularity,
    String? additionalNotes,
    String? profileImage,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      email: email ?? this.email,
      birthDate: birthDate ?? this.birthDate,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      relationshipStatus: relationshipStatus ?? this.relationshipStatus,
      sexualHistory: sexualHistory ?? this.sexualHistory,
      lastPeriodDate: lastPeriodDate ?? this.lastPeriodDate,
      cycleLength: cycleLength ?? this.cycleLength,
      periodDuration: periodDuration ?? this.periodDuration,
      cycleRegularity: cycleRegularity ?? this.cycleRegularity,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      profileImage: profileImage ?? this.profileImage,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'username': username,
      'email': email,
      'birthDate': birthDate,
      'age': age,
      'height': height,
      'weight': weight,
      'maritalStatus': maritalStatus,
      'relationshipStatus': relationshipStatus,
      'sexualHistory': sexualHistory,
      'lastPeriodDate': lastPeriodDate,
      'cycleLength': cycleLength,
      'periodDuration': periodDuration,
      'cycleRegularity': cycleRegularity,
      'additionalNotes': additionalNotes,
      'profileImage': profileImage,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      fullName: map['fullName']?.toString() ?? '',
      username: map['username']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      birthDate: map['birthDate']?.toString() ?? '',
      age: map['age']?.toString() ?? '',
      height: map['height']?.toString() ?? '',
      weight: map['weight']?.toString() ?? '',
      maritalStatus: map['maritalStatus']?.toString() ?? '',
      relationshipStatus: map['relationshipStatus']?.toString() ?? '',
      sexualHistory: map['sexualHistory']?.toString() ?? 'Not answered',
      lastPeriodDate: map['lastPeriodDate']?.toString() ?? '',
      cycleLength: map['cycleLength']?.toString() ?? '',
      periodDuration: map['periodDuration']?.toString() ?? '',
      cycleRegularity: map['cycleRegularity']?.toString() ?? 'Not answered',
      additionalNotes: map['additionalNotes']?.toString() ?? '',
      profileImage: map['profileImage']?.toString(),
    );
  }
}
