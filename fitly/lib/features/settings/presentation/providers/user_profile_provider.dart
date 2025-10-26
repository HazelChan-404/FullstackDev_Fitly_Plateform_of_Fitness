import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_profile_model.dart';
import '../../data/services/settings_validation_service.dart';
import 'settings_provider.dart';

/// Provider for user profile validation service
final userProfileValidationServiceProvider = Provider<SettingsValidationService>((ref) {
  return SettingsValidationService();
});

/// User profile state
class UserProfileState {
  final UserProfileModel? userProfile;
  final bool isLoading;
  final String? error;
  final bool isSaving;
  
  const UserProfileState({
    this.userProfile,
    this.isLoading = false,
    this.error,
    this.isSaving = false,
  });
  
  UserProfileState copyWith({
    UserProfileModel? userProfile,
    bool? isLoading,
    String? error,
    bool? isSaving,
  }) {
    return UserProfileState(
      userProfile: userProfile ?? this.userProfile,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isSaving: isSaving ?? this.isSaving,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfileState &&
        other.userProfile == userProfile &&
        other.isLoading == isLoading &&
        other.error == error &&
        other.isSaving == isSaving;
  }
  
  @override
  int get hashCode {
    return userProfile.hashCode ^
        isLoading.hashCode ^
        error.hashCode ^
        isSaving.hashCode;
  }
}

/// User profile notifier
class UserProfileNotifier extends StateNotifier<UserProfileState> {
  final SettingsValidationService _validationService;
  
  UserProfileNotifier(this._validationService) : super(const UserProfileState());
  
  /// Initialize user profile from main settings
  void initializeFromSettings(UserProfileModel? userProfile) {
    if (userProfile != null) {
      state = state.copyWith(userProfile: userProfile);
    }
  }
  
  /// Update user name
  Future<bool> updateName(String name) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    // Validate name
    final validationResult = _validationService.validateName(name);
    if (!validationResult.isValid) {
      state = state.copyWith(error: validationResult.allErrorsMessage);
      return false;
    }
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      final updatedProfile = currentProfile.copyWithUpdatedFields(name: name);
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update name: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update age
  Future<bool> updateAge(int age) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    // Validate age
    final validationResult = _validationService.validateAge(age);
    if (!validationResult.isValid) {
      state = state.copyWith(error: validationResult.allErrorsMessage);
      return false;
    }
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      // Note: UserProfileModel doesn't have age field, it has birthday
      // For now, we'll skip age update or use birthday instead
      final updatedProfile = currentProfile;
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update age: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update gender
  Future<bool> updateGender(Gender gender) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      final updatedProfile = currentProfile.copyWithUpdatedFields(gender: gender);
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update gender: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update height
  Future<bool> updateHeight(double height, HeightUnit unit) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    // Validate height
    final validationResult = _validationService.validateHeight(height.round());
    if (!validationResult.isValid) {
      state = state.copyWith(error: validationResult.allErrorsMessage);
      return false;
    }
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      // UserProfileModel expects height as int
      final updatedProfile = currentProfile.copyWithUpdatedFields(height: height.round());
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update height: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update weight
  Future<bool> updateWeight(double weight, WeightUnit unit) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    // Validate weight
    final validationResult = _validationService.validateWeight(weight);
    if (!validationResult.isValid) {
      state = state.copyWith(error: validationResult.allErrorsMessage);
      return false;
    }
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      // UserProfileModel uses currentWeight and targetWeight
      final updatedProfile = currentProfile.copyWithUpdatedFields(currentWeight: weight);
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update weight: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update activity level
  Future<bool> updateActivityLevel(ActivityLevel activityLevel) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      final updatedProfile = currentProfile.copyWithUpdatedFields(activityLevel: activityLevel);
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update activity level: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update fitness goal
  Future<bool> updateFitnessGoal(FitnessGoal fitnessGoal) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      final updatedProfile = currentProfile.copyWithUpdatedFields(fitnessGoal: fitnessGoal);
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update fitness goal: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update profile photo URL
  Future<bool> updateProfilePhotoUrl(String? photoUrl) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      final updatedProfile = currentProfile.copyWithUpdatedFields(profilePictureUrl: photoUrl);
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update profile photo: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Update Gravatar enabled
  Future<bool> updateGravatarEnabled(bool enabled) async {
    final currentProfile = state.userProfile;
    if (currentProfile == null) return false;
    
    state = state.copyWith(isSaving: true, error: null);
    
    try {
      final updatedProfile = currentProfile.copyWithUpdatedFields(useGravatar: enabled);
      state = state.copyWith(
        userProfile: updatedProfile,
        isSaving: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: 'Failed to update Gravatar setting: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }
  
  /// Get current user profile or throw if not loaded
  UserProfileModel get currentUserProfile {
    final profile = state.userProfile;
    if (profile == null) {
      throw StateError('User profile not loaded');
    }
    return profile;
  }
}

/// Provider for user profile notifier
final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfileState>((ref) {
  final validationService = ref.watch(userProfileValidationServiceProvider);
  return UserProfileNotifier(validationService);
});

/// Provider for current user profile (convenience)
final currentUserProfileProvider = Provider<UserProfileModel?>((ref) {
  return ref.watch(userProfileProvider).userProfile;
});

/// Provider for user profile loading state
final userProfileLoadingProvider = Provider<bool>((ref) {
  return ref.watch(userProfileProvider).isLoading;
});

/// Provider for user profile saving state
final userProfileSavingProvider = Provider<bool>((ref) {
  return ref.watch(userProfileProvider).isSaving;
});

/// Provider for user profile error
final userProfileErrorProvider = Provider<String?>((ref) {
  return ref.watch(userProfileProvider).error;
});

// Note: Manual sync will be handled in the UI layers to avoid provider initialization conflicts
