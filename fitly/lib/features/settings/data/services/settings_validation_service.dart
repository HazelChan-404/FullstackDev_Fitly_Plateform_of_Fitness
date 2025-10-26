import '../models/user_profile_model.dart';
import '../models/settings_preferences_model.dart';

/// Service for validating settings data and user input
class SettingsValidationService {
  /// Validate user profile data
  ValidationResult validateUserProfile(UserProfileModel profile) {
    final errors = <ValidationErrorMessage>[];
    
    // Validate name
    final nameResult = validateName(profile.name);
    if (!nameResult.isValid) {
      errors.addAll(nameResult.errors);
    }
    
    // Validate email
    final emailResult = validateEmail(profile.email);
    if (!emailResult.isValid) {
      errors.addAll(emailResult.errors);
    }
    
    // Validate age if birthday is provided
    if (profile.birthday != null) {
      final ageResult = validateAge(profile.age ?? 0);
      if (!ageResult.isValid) {
        errors.addAll(ageResult.errors);
      }
    }
    
    // Validate weight
    if (profile.currentWeight > 0) {
      final weightResult = validateWeight(profile.currentWeight);
      if (!weightResult.isValid) {
        errors.addAll(weightResult.errors);
      }
    }
    
    if (profile.targetWeight > 0) {
      final targetWeightResult = validateWeight(profile.targetWeight);
      if (!targetWeightResult.isValid) {
        errors.addAll(targetWeightResult.errors);
      }
    }
    
    // Validate height
    if (profile.height > 0) {
      final heightResult = validateHeight(profile.height);
      if (!heightResult.isValid) {
        errors.addAll(heightResult.errors);
      }
    }
    
    // Validate bio length
    if (profile.bio != null && profile.bio!.isNotEmpty) {
      final bioResult = validateBio(profile.bio!);
      if (!bioResult.isValid) {
        errors.addAll(bioResult.errors);
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate name input
  ValidationResult validateName(String name) {
    final errors = <ValidationErrorMessage>[];
    
    if (name.trim().isEmpty) {
      errors.add(ValidationErrorMessage(
        field: 'name',
        message: 'Name is required',
        type: ValidationType.required,
      ));
    } else {
      if (name.trim().length < 2) {
        errors.add(ValidationErrorMessage(
          field: 'name',
          message: 'Name must be at least 2 characters long',
          type: ValidationType.tooShort,
        ));
      }
      
      if (name.trim().length > 50) {
        errors.add(ValidationErrorMessage(
          field: 'name',
          message: 'Name must be less than 50 characters',
          type: ValidationType.tooLong,
        ));
      }
      
      // Simple validation - check if name contains only basic characters
      final cleanName = name.trim();
      final hasInvalidChars = cleanName.contains(RegExp(r'[^\w\s\-\.]'));
      if (hasInvalidChars) {
        errors.add(ValidationErrorMessage(
          field: 'name',
          message: 'Name can only contain letters, numbers, spaces, hyphens, and periods',
          type: ValidationType.invalidFormat,
        ));
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate email input
  ValidationResult validateEmail(String email) {
    final errors = <ValidationErrorMessage>[];
    
    if (email.trim().isEmpty) {
      errors.add(ValidationErrorMessage(
        field: 'email',
        message: 'Email is required',
        type: ValidationType.required,
      ));
    } else {
      final emailPattern = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
      if (!emailPattern.hasMatch(email.trim())) {
        errors.add(ValidationErrorMessage(
          field: 'email',
          message: 'Please enter a valid email address',
          type: ValidationType.invalidFormat,
        ));
      }
      
      if (email.trim().length > 254) {
        errors.add(ValidationErrorMessage(
          field: 'email',
          message: 'Email address is too long',
          type: ValidationType.tooLong,
        ));
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate age input
  ValidationResult validateAge(int age) {
    final errors = <ValidationErrorMessage>[];
    
    if (age < 13) {
      errors.add(ValidationErrorMessage(
        field: 'age',
        message: 'You must be at least 13 years old to use this app',
        type: ValidationType.invalidRange,
      ));
    }
    
    if (age > 120) {
      errors.add(ValidationErrorMessage(
        field: 'age',
        message: 'Please enter a valid age',
        type: ValidationType.invalidRange,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate weight input
  ValidationResult validateWeight(double weight) {
    final errors = <ValidationErrorMessage>[];
    
    if (weight <= 0) {
      errors.add(ValidationErrorMessage(
        field: 'weight',
        message: 'Weight must be greater than 0',
        type: ValidationType.invalidRange,
      ));
    }
    
    if (weight > 1000) {
      errors.add(ValidationErrorMessage(
        field: 'weight',
        message: 'Weight seems too high. Please check the value.',
        type: ValidationType.invalidRange,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate height input
  ValidationResult validateHeight(int height) {
    final errors = <ValidationErrorMessage>[];
    
    if (height <= 0) {
      errors.add(ValidationErrorMessage(
        field: 'height',
        message: 'Height must be greater than 0',
        type: ValidationType.invalidRange,
      ));
    }
    
    if (height > 300) {
      errors.add(ValidationErrorMessage(
        field: 'height',
        message: 'Height seems too high. Please check the value.',
        type: ValidationType.invalidRange,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate bio input
  ValidationResult validateBio(String bio) {
    final errors = <ValidationErrorMessage>[];
    
    if (bio.length > 500) {
      errors.add(ValidationErrorMessage(
        field: 'bio',
        message: 'Bio must be less than 500 characters',
        type: ValidationType.tooLong,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate measurement preferences
  ValidationResult validateMeasurementPreferences(MeasurementPreferencesModel preferences) {
    final errors = <ValidationErrorMessage>[];
    
    // Validate decimal places
    if (preferences.decimalPlaces < 0 || preferences.decimalPlaces > 3) {
      errors.add(ValidationErrorMessage(
        field: 'decimalPlaces',
        message: 'Decimal places must be between 0 and 3',
        type: ValidationType.invalidRange,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate notification settings
  ValidationResult validateNotificationSettings(NotificationSettingsModel settings) {
    final errors = <ValidationErrorMessage>[];
    
    // Validate workout reminder time
    final timePattern = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
    if (!timePattern.hasMatch(settings.workoutReminderTime)) {
      errors.add(ValidationErrorMessage(
        field: 'workoutReminderTime',
        message: 'Invalid time format. Please use HH:MM format',
        type: ValidationType.invalidFormat,
      ));
    }
    
    // Validate workout days
    if (settings.workoutDays.isEmpty) {
      errors.add(ValidationErrorMessage(
        field: 'workoutDays',
        message: 'Please select at least one workout day',
        type: ValidationType.required,
      ));
    }
    
    final validDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    for (final day in settings.workoutDays) {
      if (!validDays.contains(day)) {
        errors.add(ValidationErrorMessage(
          field: 'workoutDays',
          message: 'Invalid workout day: $day',
          type: ValidationType.invalidFormat,
        ));
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate privacy settings
  ValidationResult validatePrivacySettings(PrivacySettingsModel settings) {
    final errors = <ValidationErrorMessage>[];
    
    // Validate auto-lock minutes
    if (settings.autoLockMinutes < 0 || settings.autoLockMinutes > 480) {
      errors.add(ValidationErrorMessage(
        field: 'autoLockMinutes',
        message: 'Auto-lock time must be between 0 and 480 minutes',
        type: ValidationType.invalidRange,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate appearance settings
  ValidationResult validateAppearanceSettings(AppearanceSettingsModel settings) {
    final errors = <ValidationErrorMessage>[];
    
    // Validate accent color (should be a valid hex color)
    if (settings.accentColor < 0xFF000000 || settings.accentColor > 0xFFFFFFFF) {
      errors.add(ValidationErrorMessage(
        field: 'accentColor',
        message: 'Invalid accent color value',
        type: ValidationType.invalidFormat,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate integration settings
  ValidationResult validateIntegrationSettings(IntegrationSettingsModel settings) {
    final errors = <ValidationErrorMessage>[];
    
    // Validate sync interval (should be reasonable)
    if (settings.syncInterval.inMinutes < 5 || settings.syncInterval.inHours > 24) {
      errors.add(ValidationErrorMessage(
        field: 'syncInterval',
        message: 'Sync interval must be between 5 minutes and 24 hours',
        type: ValidationType.invalidRange,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate complete settings preferences
  ValidationResult validateSettingsPreferences(SettingsPreferencesModel settings) {
    final errors = <ValidationErrorMessage>[];
    
    // Validate user profile
    final profileResult = validateUserProfile(settings.userProfile);
    if (!profileResult.isValid) {
      errors.addAll(profileResult.errors);
    }
    
    // Validate measurement preferences
    if (settings.measurementPreferences != null) {
      final measurementResult = validateMeasurementPreferences(settings.measurementPreferences!);
      if (!measurementResult.isValid) {
        errors.addAll(measurementResult.errors);
      }
    }
    
    // Validate notification settings
    if (settings.notificationSettings != null) {
      final notificationResult = validateNotificationSettings(settings.notificationSettings!);
      if (!notificationResult.isValid) {
        errors.addAll(notificationResult.errors);
      }
    }
    
    // Validate privacy settings
    if (settings.privacySettings != null) {
      final privacyResult = validatePrivacySettings(settings.privacySettings!);
      if (!privacyResult.isValid) {
        errors.addAll(privacyResult.errors);
      }
    }
    
    // Validate appearance settings
    if (settings.appearanceSettings != null) {
      final appearanceResult = validateAppearanceSettings(settings.appearanceSettings!);
      if (!appearanceResult.isValid) {
        errors.addAll(appearanceResult.errors);
      }
    }
    
    // Validate integration settings
    if (settings.integrationSettings != null) {
      final integrationResult = validateIntegrationSettings(settings.integrationSettings!);
      if (!integrationResult.isValid) {
        errors.addAll(integrationResult.errors);
      }
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Validate unit conversion
  ValidationResult validateUnitConversion(double value, String fromUnit, String toUnit) {
    final errors = <ValidationErrorMessage>[];
    
    if (value <= 0) {
      errors.add(ValidationErrorMessage(
        field: 'value',
        message: 'Value must be greater than 0',
        type: ValidationType.invalidRange,
      ));
    }
    
    // Validate units
    final validWeightUnits = ['kg', 'lbs', 'stones'];
    final validDistanceUnits = ['km', 'miles'];
    final validHeightUnits = ['cm', 'ft', 'in'];
    
    if (validWeightUnits.contains(fromUnit) && !validWeightUnits.contains(toUnit)) {
      errors.add(ValidationErrorMessage(
        field: 'toUnit',
        message: 'Invalid target weight unit',
        type: ValidationType.invalidFormat,
      ));
    }
    
    if (validDistanceUnits.contains(fromUnit) && !validDistanceUnits.contains(toUnit)) {
      errors.add(ValidationErrorMessage(
        field: 'toUnit',
        message: 'Invalid target distance unit',
        type: ValidationType.invalidFormat,
      ));
    }
    
    if (validHeightUnits.contains(fromUnit) && !validHeightUnits.contains(toUnit)) {
      errors.add(ValidationErrorMessage(
        field: 'toUnit',
        message: 'Invalid target height unit',
        type: ValidationType.invalidFormat,
      ));
    }
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
    );
  }
  
  /// Get user-friendly error message for a field
  String getErrorMessageForField(String field, List<ValidationErrorMessage> errors) {
    final fieldErrors = errors.where((error) => error.field == field);
    if (fieldErrors.isEmpty) return '';
    
    return fieldErrors.first.message;
  }
  
  /// Check if a specific field has errors
  bool fieldHasErrors(String field, List<ValidationErrorMessage> errors) {
    return errors.any((error) => error.field == field);
  }
}

/// Validation result containing validity status and error messages
class ValidationResult {
  final bool isValid;
  final List<ValidationErrorMessage> errors;
  
  const ValidationResult({
    required this.isValid,
    required this.errors,
  });
  
  /// Get error message for a specific field
  String? getErrorForField(String field) {
    final fieldError = errors.where((error) => error.field == field).firstOrNull;
    return fieldError?.message;
  }
  
  /// Check if a specific field has errors
  bool hasErrorForField(String field) {
    return errors.any((error) => error.field == field);
  }
  
  /// Get all error messages as a single string
  String get allErrorsMessage {
    if (errors.isEmpty) return '';
    return errors.map((error) => error.message).join('\n');
  }
}

/// Individual validation error message
class ValidationErrorMessage {
  final String field;
  final String message;
  final ValidationType type;
  
  const ValidationErrorMessage({
    required this.field,
    required this.message,
    required this.type,
  });
  
  @override
  String toString() => 'ValidationErrorMessage(field: $field, message: $message, type: $type)';
}

/// Types of validation errors
enum ValidationType {
  required,
  tooShort,
  tooLong,
  invalidFormat,
  invalidRange,
  weakPassword,
  duplicateEmail,
  invalidDate,
  futureDate,
  pastDate,
}

/// Extension methods for validation types
extension ValidationTypeExtensions on ValidationType {
  String get displayName {
    switch (this) {
      case ValidationType.required:
        return 'Required';
      case ValidationType.tooShort:
        return 'Too Short';
      case ValidationType.tooLong:
        return 'Too Long';
      case ValidationType.invalidFormat:
        return 'Invalid Format';
      case ValidationType.invalidRange:
        return 'Invalid Range';
      case ValidationType.weakPassword:
        return 'Weak Password';
      case ValidationType.duplicateEmail:
        return 'Email Already Exists';
      case ValidationType.invalidDate:
        return 'Invalid Date';
      case ValidationType.futureDate:
        return 'Future Date';
      case ValidationType.pastDate:
        return 'Past Date';
    }
  }
}
