/// User role/type selected during onboarding or edited in the Me tab.
enum UserType {
  individual,
  student,
  smallBusiness,
  team,
}

extension UserTypeX on UserType {
  String get label {
    switch (this) {
      case UserType.individual:
        return 'Individual';
      case UserType.student:
        return 'Student';
      case UserType.smallBusiness:
        return 'Small business';
      case UserType.team:
        return 'Team';
    }
  }

  String get description {
    switch (this) {
      case UserType.individual:
        return 'Personal accounts, phone, or banking safety';
      case UserType.student:
        return 'Learning cyber safety and protecting study accounts';
      case UserType.smallBusiness:
        return 'Shop, freelance, or small company customer data';
      case UserType.team:
        return 'Workplace or club coordinating a breach response';
    }
  }

  static UserType fromName(String? name) {
    return UserType.values.firstWhere(
      (UserType t) => t.name == name,
      orElse: () => UserType.individual,
    );
  }
}

/// Supported UI language codes (English active; Tamil & Hindi ready via map).
enum AppLanguage {
  en,
  ta,
  hi,
}

extension AppLanguageX on AppLanguage {
  String get label {
    switch (this) {
      case AppLanguage.en:
        return 'English';
      case AppLanguage.ta:
        return 'Tamil (coming soon)';
      case AppLanguage.hi:
        return 'Hindi (coming soon)';
    }
  }

  bool get isAvailable => this == AppLanguage.en;

  static AppLanguage fromName(String? name) {
    return AppLanguage.values.firstWhere(
      (AppLanguage l) => l.name == name,
      orElse: () => AppLanguage.en,
    );
  }
}

/// Text scale preference for accessibility.
enum AppTextScale {
  small,
  normal,
  large,
}

extension AppTextScaleX on AppTextScale {
  String get label {
    switch (this) {
      case AppTextScale.small:
        return 'Small';
      case AppTextScale.normal:
        return 'Normal';
      case AppTextScale.large:
        return 'Large';
    }
  }

  double get factor {
    switch (this) {
      case AppTextScale.small:
        return 0.92;
      case AppTextScale.normal:
        return 1.0;
      case AppTextScale.large:
        return 1.16;
    }
  }

  static AppTextScale fromName(String? name) {
    return AppTextScale.values.firstWhere(
      (AppTextScale s) => s.name == name,
      orElse: () => AppTextScale.normal,
    );
  }
}

/// Local offline user profile stored in SharedPreferences.
class UserProfile {
  const UserProfile({
    this.name = '',
    this.userType = UserType.individual,
    this.region = 'India',
    this.language = AppLanguage.en,
    this.onboardingDone = false,
    required this.createdAt,
  });

  final String name;
  final UserType userType;
  final String region;
  final AppLanguage language;
  final bool onboardingDone;
  final DateTime createdAt;

  static const List<String> regionOptions = <String>[
    'India',
    'United States',
    'United Kingdom',
    'European Union',
    'Singapore',
    'Australia',
    'Other',
  ];

  String get displayName => name.trim().isEmpty ? 'Friend' : name.trim();

  UserProfile copyWith({
    String? name,
    UserType? userType,
    String? region,
    AppLanguage? language,
    bool? onboardingDone,
  }) {
    return UserProfile(
      name: name ?? this.name,
      userType: userType ?? this.userType,
      region: region ?? this.region,
      language: language ?? this.language,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'userType': userType.name,
      'region': region,
      'language': language.name,
      'onboardingDone': onboardingDone,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: (json['name'] as String?) ?? '',
      userType: UserTypeX.fromName(json['userType'] as String?),
      region: (json['region'] as String?) ?? 'India',
      language: AppLanguageX.fromName(json['language'] as String?),
      onboardingDone: (json['onboardingDone'] as bool?) ?? false,
      createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
