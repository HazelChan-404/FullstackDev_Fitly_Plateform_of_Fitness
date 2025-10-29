/// Validation severity levels
enum ValidationSeverity {
  error,
  warning,
  info;

  String get displayName {
    switch (this) {
      case ValidationSeverity.error:
        return 'Error';
      case ValidationSeverity.warning:
        return 'Warning';
      case ValidationSeverity.info:
        return 'Info';
    }
  }
}

/// Represents a specific validation error
class ValidationError {
  /// Name of the field that failed validation
  final String fieldName;
  
  /// Human-readable error message
  final String message;
  
  /// The invalid value that caused the error
  final dynamic invalidValue;
  
  /// Severity level of the error
  final ValidationSeverity severity;
  
  /// Error code for programmatic handling
  final String code;

  const ValidationError({
    required this.fieldName,
    required this.message,
    required this.invalidValue,
    required this.severity,
    required this.code,
  });

  @override
  String toString() {
    return 'ValidationError($fieldName: $message [$code])';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ValidationError &&
        other.fieldName == fieldName &&
        other.message == message &&
        other.invalidValue == invalidValue &&
        other.severity == severity &&
        other.code == code;
  }

  @override
  int get hashCode {
    return fieldName.hashCode ^
        message.hashCode ^
        invalidValue.hashCode ^
        severity.hashCode ^
        code.hashCode;
  }
}

/// Represents a validation warning (non-blocking issue)
class ValidationWarning {
  /// Name of the field with the warning
  final String fieldName;
  
  /// Human-readable warning message
  final String message;
  
  /// The suspicious value that triggered the warning
  final dynamic suspiciousValue;
  
  /// Suggested fix or action
  final String? suggestion;

  const ValidationWarning({
    required this.fieldName,
    required this.message,
    required this.suspiciousValue,
    this.suggestion,
  });

  @override
  String toString() {
    final suggestionStr = suggestion != null ? ' (Suggestion: $suggestion)' : '';
    return 'ValidationWarning($fieldName: $message$suggestionStr)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ValidationWarning &&
        other.fieldName == fieldName &&
        other.message == message &&
        other.suspiciousValue == suspiciousValue &&
        other.suggestion == suggestion;
  }

  @override
  int get hashCode {
    return fieldName.hashCode ^
        message.hashCode ^
        suspiciousValue.hashCode ^
        suggestion.hashCode;
  }
}

/// Comprehensive validation result containing errors, warnings, and context
class ValidationResult {
  /// Overall validity (true if no errors)
  final bool isValid;
  
  /// List of blocking validation errors
  final List<ValidationError> errors;
  
  /// List of non-blocking validation warnings
  final List<ValidationWarning> warnings;
  
  /// Context information about what was validated
  final String context;

  const ValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
    required this.context,
  });

  /// Factory for successful validation
  factory ValidationResult.success({String context = 'validation'}) {
    return const ValidationResult(
      isValid: true,
      errors: [],
      warnings: [],
      context: 'validation',
    );
  }

  /// Factory for error-only validation result
  factory ValidationResult.error({
    required List<ValidationError> errors,
    String context = 'validation',
  }) {
    return ValidationResult(
      isValid: false,
      errors: errors,
      warnings: [],
      context: context,
    );
  }

  /// Factory for warning-only validation result
  factory ValidationResult.warning({
    required List<ValidationWarning> warnings,
    String context = 'validation',
  }) {
    return ValidationResult(
      isValid: true,
      errors: [],
      warnings: warnings,
      context: context,
    );
  }

  /// Factory for mixed errors and warnings
  factory ValidationResult.mixed({
    required List<ValidationError> errors,
    required List<ValidationWarning> warnings,
    String context = 'validation',
  }) {
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
      context: context,
    );
  }

  /// Check if there are any errors
  bool get hasErrors => errors.isNotEmpty;

  /// Check if there are any warnings
  bool get hasWarnings => warnings.isNotEmpty;

  /// Get all validation issues (errors + warnings)
  List<Object> get allIssues => [...errors, ...warnings];

  /// Get errors for a specific field
  List<ValidationError> errorsForField(String fieldName) {
    return errors.where((error) => error.fieldName == fieldName).toList();
  }

  /// Get warnings for a specific field
  List<ValidationWarning> warningsForField(String fieldName) {
    return warnings.where((warning) => warning.fieldName == fieldName).toList();
  }

  /// Count of total issues
  int get totalIssues => errors.length + warnings.length;

  @override
  String toString() {
    final errorStr = hasErrors ? '${errors.length} error(s)' : '';
    final warningStr = hasWarnings ? '${warnings.length} warning(s)' : '';
    final separator = (hasErrors && hasWarnings) ? ', ' : '';
    
    return 'ValidationResult($isValid: ${errorStr}$separator$warningStr)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ValidationResult &&
        other.isValid == isValid &&
        other.errors.toString() == errors.toString() &&
        other.warnings.toString() == warnings.toString() &&
        other.context == context;
  }

  @override
  int get hashCode {
    return isValid.hashCode ^
        errors.hashCode ^
        warnings.hashCode ^
        context.hashCode;
  }
}
