enum UserRole {
  collector, // Recolector
  inspector, // Inspector
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.collector:
        return 'Recolector';
      case UserRole.inspector:
        return 'Inspector';
    }
  }

  String get routeName {
    switch (this) {
      case UserRole.collector:
        return '/collector';
      case UserRole.inspector:
        return '/inspector';
    }
  }
}
