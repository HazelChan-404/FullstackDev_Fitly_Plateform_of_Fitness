class UserProfileModel {
  final String id;
  final String name;
  final String email;
  final String? profilePictureUrl;
  final Gender gender;
  final String? bio;
  final DateTime? birthday;
  final double currentWeight;
  final double targetWeight;
  final int height;
  final ActivityLevel activityLevel;
  final FitnessGoal fitnessGoal;
  final UnitsSystem unitsSystem;
  final bool useGravatar;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.profilePictureUrl,
    this.gender = Gender.male,
    this.bio,
    this.birthday,
    this.currentWeight = 0.0,
    this.targetWeight = 0.0,
    this.height = 0,
    this.activityLevel = ActivityLevel.moderate,
    this.fitnessGoal = FitnessGoal.maintenance,
    this.unitsSystem = UnitsSystem.metric,
    this.useGravatar = true,
    this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profilePictureUrl': profilePictureUrl,
      'gender': gender.name,
      'bio': bio,
      'birthday': birthday?.toIso8601String(),
      'currentWeight': currentWeight,
      'targetWeight': targetWeight,
      'height': height,
      'activityLevel': activityLevel.name,
      'fitnessGoal': fitnessGoal.name,
      'unitsSystem': unitsSystem.name,
      'useGravatar': useGravatar,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      profilePictureUrl: json['profilePictureUrl'] as String?,
      gender: Gender.values.firstWhere(
        (e) => e.name == json['gender'],
        orElse: () => Gender.male,
      ),
      bio: json['bio'] as String?,
      birthday: json['birthday'] != null
          ? DateTime.parse(json['birthday'] as String)
          : null,
      currentWeight: (json['currentWeight'] as num?)?.toDouble() ?? 0.0,
      targetWeight: (json['targetWeight'] as num?)?.toDouble() ?? 0.0,
      height: json['height'] as int? ?? 0,
      activityLevel: ActivityLevel.values.firstWhere(
        (e) => e.name == json['activityLevel'],
        orElse: () => ActivityLevel.moderate,
      ),
      fitnessGoal: FitnessGoal.values.firstWhere(
        (e) => e.name == json['fitnessGoal'],
        orElse: () => FitnessGoal.maintenance,
      ),
      unitsSystem: UnitsSystem.values.firstWhere(
        (e) => e.name == json['unitsSystem'],
        orElse: () => UnitsSystem.metric,
      ),
      useGravatar: json['useGravatar'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  UserProfileModel copyWithUpdatedFields({
    String? name,
    String? email,
    String? profilePictureUrl,
    Gender? gender,
    String? bio,
    DateTime? birthday,
    double? currentWeight,
    double? targetWeight,
    int? height,
    ActivityLevel? activityLevel,
    FitnessGoal? fitnessGoal,
    UnitsSystem? unitsSystem,
    bool? useGravatar,
  }) {
    return UserProfileModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      gender: gender ?? this.gender,
      bio: bio ?? this.bio,
      birthday: birthday ?? this.birthday,
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      height: height ?? this.height,
      activityLevel: activityLevel ?? this.activityLevel,
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      unitsSystem: unitsSystem ?? this.unitsSystem,
      useGravatar: useGravatar ?? this.useGravatar,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

class MeasurementUnits {
  final WeightUnit weight;
  final DistanceUnit distance;
  final HeightUnit height;
  final TemperatureUnit temperature;

  const MeasurementUnits({
    this.weight = WeightUnit.kg,
    this.distance = DistanceUnit.km,
    this.height = HeightUnit.cm,
    this.temperature = TemperatureUnit.celsius,
  });

  Map<String, dynamic> toJson() {
    return {
      'weight': weight.name,
      'distance': distance.name,
      'height': height.name,
      'temperature': temperature.name,
    };
  }

  factory MeasurementUnits.fromJson(Map<String, dynamic> json) {
    return MeasurementUnits(
      weight: WeightUnit.values.firstWhere(
        (e) => e.name == json['weight'],
        orElse: () => WeightUnit.kg,
      ),
      distance: DistanceUnit.values.firstWhere(
        (e) => e.name == json['distance'],
        orElse: () => DistanceUnit.km,
      ),
      height: HeightUnit.values.firstWhere(
        (e) => e.name == json['height'],
        orElse: () => HeightUnit.cm,
      ),
      temperature: TemperatureUnit.values.firstWhere(
        (e) => e.name == json['temperature'],
        orElse: () => TemperatureUnit.celsius,
      ),
    );
  }
}

enum Gender {
  male,
  female,
  other,
  preferNotToSay;

  String get displayName {
    switch (this) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.other:
        return 'Other';
      case Gender.preferNotToSay:
        return 'Prefer not to say';
    }
  }
}

enum ActivityLevel {
  sedentary,
  lightlyActive,
  moderate,
  veryActive,
  extraActive;

  String get displayName {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Sedentary';
      case ActivityLevel.lightlyActive:
        return 'Lightly Active';
      case ActivityLevel.moderate:
        return 'Moderate';
      case ActivityLevel.veryActive:
        return 'Very Active';
      case ActivityLevel.extraActive:
        return 'Extra Active';
    }
  }

  String get description {
    switch (this) {
      case ActivityLevel.sedentary:
        return 'Little or no exercise';
      case ActivityLevel.lightlyActive:
        return 'Light exercise 1-3 days/week';
      case ActivityLevel.moderate:
        return 'Moderate exercise 3-5 days/week';
      case ActivityLevel.veryActive:
        return 'Hard exercise 6-7 days/week';
      case ActivityLevel.extraActive:
        return 'Very hard exercise, physical job';
    }
  }
}

enum FitnessGoal {
  weightLoss,
  muscleGain,
  maintenance,
  performance,
  endurance;

  String get displayName {
    switch (this) {
      case FitnessGoal.weightLoss:
        return 'Weight Loss';
      case FitnessGoal.muscleGain:
        return 'Muscle Gain';
      case FitnessGoal.maintenance:
        return 'Maintenance';
      case FitnessGoal.performance:
        return 'Performance';
      case FitnessGoal.endurance:
        return 'Endurance';
    }
  }
}

enum UnitsSystem {
  metric,
  imperial;

  String get displayName {
    switch (this) {
      case UnitsSystem.metric:
        return 'Metric';
      case UnitsSystem.imperial:
        return 'Imperial';
    }
  }
}

enum WeightUnit {
  kg,
  lbs,
  stones;

  String get displayName {
    switch (this) {
      case WeightUnit.kg:
        return 'kg';
      case WeightUnit.lbs:
        return 'lbs';
      case WeightUnit.stones:
        return 'stones';
    }
  }
}

enum DistanceUnit {
  km,
  miles;

  String get displayName {
    switch (this) {
      case DistanceUnit.km:
        return 'km';
      case DistanceUnit.miles:
        return 'miles';
    }
  }
}

enum HeightUnit {
  cm,
  ftIn;

  String get displayName {
    switch (this) {
      case HeightUnit.cm:
        return 'cm';
      case HeightUnit.ftIn:
        return 'ft/in';
    }
  }
}

enum TemperatureUnit {
  celsius,
  fahrenheit;

  String get displayName {
    switch (this) {
      case TemperatureUnit.celsius:
        return '°C';
      case TemperatureUnit.fahrenheit:
        return '°F';
    }
  }
}

// Extension methods for user profile
extension UserProfileModelExtensions on UserProfileModel {
  int? get age {
    if (birthday == null) return null;
    final now = DateTime.now();
    int age = now.year - birthday!.year;
    if (now.month < birthday!.month ||
        (now.month == birthday!.month && now.day < birthday!.day)) {
      age--;
    }
    return age;
  }

  double get weightDifference => currentWeight - targetWeight;
  
  bool get isAtGoalWeight => (currentWeight - targetWeight).abs() < 1.0;
  
  bool get hasCompleteProfile {
    return name.isNotEmpty &&
           email.isNotEmpty &&
           birthday != null &&
           currentWeight > 0 &&
           targetWeight > 0 &&
           height > 0;
  }

  String get gravatarUrl {
    if (!useGravatar || email.isEmpty) return '';
    
    // Simple Gravatar URL construction (in production, you'd want to hash the email)
    final cleanEmail = email.toLowerCase().trim();
    return 'https://www.gravatar.com/avatar/${cleanEmail.hashCode}?s=200&d=identicon';
  }
}
