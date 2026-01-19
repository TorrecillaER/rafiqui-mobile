class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String assignedZone;
  final String role;
  final String? avatarUrl;
  final UserPreferences preferences;

  UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.assignedZone,
    required this.role,
    this.avatarUrl,
    required this.preferences,
  });

  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.substring(0, 2).toUpperCase();
  }

  // Factory constructor for API response
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      assignedZone: json['assignedZone'] as String,
      role: json['role'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      preferences: UserPreferences.fromJson(
        json['preferences'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'assignedZone': assignedZone,
      'role': role,
      'avatarUrl': avatarUrl,
      'preferences': preferences.toJson(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? assignedZone,
    String? role,
    String? avatarUrl,
    UserPreferences? preferences,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      assignedZone: assignedZone ?? this.assignedZone,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      preferences: preferences ?? this.preferences,
    );
  }
}

class UserPreferences {
  final bool pushNotifications;
  final String language;
  final bool biometricEnabled;

  UserPreferences({
    this.pushNotifications = true,
    this.language = 'Español',
    this.biometricEnabled = false,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      language: json['language'] as String? ?? 'Español',
      biometricEnabled: json['biometricEnabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pushNotifications': pushNotifications,
      'language': language,
      'biometricEnabled': biometricEnabled,
    };
  }

  UserPreferences copyWith({
    bool? pushNotifications,
    String? language,
    bool? biometricEnabled,
  }) {
    return UserPreferences(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      language: language ?? this.language,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }
}
