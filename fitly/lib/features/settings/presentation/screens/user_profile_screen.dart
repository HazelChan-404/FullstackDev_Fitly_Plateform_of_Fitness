import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/shared/user_avatar.dart';
import '../widgets/shared/settings_card.dart';
import '../../data/models/user_profile_model.dart';

/// User profile screen
class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _bioController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();

  Gender? _selectedGender;
  ActivityLevel? _selectedActivityLevel;
  FitnessGoal? _selectedFitnessGoal;
  DateTime? _birthday;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  void _loadUserProfile() {
    final userProfile = ref.read(currentUserProfileProvider);
    if (userProfile != null) {
      _nameController.text = userProfile.name;
      _emailController.text = userProfile.email;
      _bioController.text = userProfile.bio ?? '';
      _heightController.text = userProfile.height.toString();
      _weightController.text = userProfile.currentWeight.toString();
      _targetWeightController.text = userProfile.targetWeight.toString();
      _selectedGender = userProfile.gender;
      _selectedActivityLevel = userProfile.activityLevel;
      _selectedFitnessGoal = userProfile.fitnessGoal;
      _birthday = userProfile.birthday;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProfileState = ref.watch(userProfileProvider);
    final isLoading = userProfileState.isSaving;
    final error = userProfileState.error;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        actions: [
          IconButton(
            onPressed: _saveProfile,
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (error != null) ...[
                _buildErrorCard(error),
                const SizedBox(height: 16),
              ],
              
              // Profile Photo Section
              _buildProfilePhotoSection(),
              const SizedBox(height: 24),
              
              // Personal Information
              _buildPersonalInformationSection(),
              const SizedBox(height: 24),
              
              // Physical Information
              _buildPhysicalInformationSection(),
              const SizedBox(height: 24),
              
              // Fitness Goals
              _buildFitnessGoalsSection(),
              const SizedBox(height: 32),
              
              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveProfile,
                  child: isLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 16),
                            Text('Saving...'),
                          ],
                        )
                      : const Text('Save Profile'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                error,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                ref.read(userProfileProvider.notifier).clearError();
              },
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfilePhotoSection() {
    final userProfile = ref.watch(currentUserProfileProvider);
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Profile Photo',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          UserAvatar(
            imageUrl: userProfile?.profilePictureUrl,
            name: userProfile?.name ?? 'User',
            size: 100,
            useGravatar: userProfile?.useGravatar ?? false,
            onTap: () => _showPhotoOptions(),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () => _showPhotoOptions(),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Change Photo'),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInformationSection() {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Name
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your name';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Email
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Bio
          TextFormField(
            controller: _bioController,
            decoration: const InputDecoration(
              labelText: 'Bio',
              prefixIcon: Icon(Icons.info),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          
          // Gender
          DropdownButtonFormField<Gender>(
            value: _selectedGender,
            decoration: const InputDecoration(
              labelText: 'Gender',
              prefixIcon: Icon(Icons.wc),
            ),
            items: Gender.values.map((gender) {
              return DropdownMenuItem(
                value: gender,
                child: Text(gender.displayName),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedGender = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhysicalInformationSection() {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Physical Information',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Height
          TextFormField(
            controller: _heightController,
            decoration: const InputDecoration(
              labelText: 'Height (cm)',
              prefixIcon: Icon(Icons.height),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your height';
              }
              final height = double.tryParse(value);
              if (height == null || height <= 0 || height > 300) {
                return 'Please enter a valid height';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Current Weight
          TextFormField(
            controller: _weightController,
            decoration: const InputDecoration(
              labelText: 'Current Weight (kg)',
              prefixIcon: Icon(Icons.monitor_weight),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your current weight';
              }
              final weight = double.tryParse(value);
              if (weight == null || weight <= 0 || weight > 500) {
                return 'Please enter a valid weight';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Target Weight
          TextFormField(
            controller: _targetWeightController,
            decoration: const InputDecoration(
              labelText: 'Target Weight (kg)',
              prefixIcon: Icon(Icons.flag),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your target weight';
              }
              final weight = double.tryParse(value);
              if (weight == null || weight <= 0 || weight > 500) {
                return 'Please enter a valid target weight';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Birthday
          ListTile(
            leading: const Icon(Icons.cake),
            title: Text(
              _birthday != null
                  ? 'Birthday: ${_formatDate(_birthday!)}'
                  : 'Select Birthday',
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: _selectBirthday,
          ),
        ],
      ),
    );
  }

  Widget _buildFitnessGoalsSection() {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fitness Goals',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Activity Level
          DropdownButtonFormField<ActivityLevel>(
            value: _selectedActivityLevel,
            decoration: const InputDecoration(
              labelText: 'Activity Level',
              prefixIcon: Icon(Icons.directions_run),
            ),
            items: ActivityLevel.values.map((level) {
              return DropdownMenuItem(
                value: level,
                child: Text(level.displayName),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedActivityLevel = value;
              });
            },
          ),
          const SizedBox(height: 16),
          
          // Fitness Goal
          DropdownButtonFormField<FitnessGoal>(
            value: _selectedFitnessGoal,
            decoration: const InputDecoration(
              labelText: 'Fitness Goal',
              prefixIcon: Icon(Icons.emoji_events),
            ),
            items: FitnessGoal.values.map((goal) {
              return DropdownMenuItem(
                value: goal,
                child: Text(goal.displayName),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedFitnessGoal = value;
              });
            },
          ),
        ],
      ),
    );
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Image picker coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Camera support coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Remove Photo'),
              onTap: () {
                Navigator.pop(context);
                ref.read(userProfileProvider.notifier).updateProfilePhotoUrl(null);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectBirthday() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 120)),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 13)),
    );
    if (picked != null && picked != _birthday) {
      setState(() {
        _birthday = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate required fields
    if (_selectedGender == null || 
        _selectedActivityLevel == null || 
        _selectedFitnessGoal == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill in all required fields')),
        );
      }
      return;
    }

    final notifier = ref.read(userProfileProvider.notifier);
    
    // Update all fields
    await notifier.updateName(_nameController.text.trim());
    await notifier.updateGender(_selectedGender!);
    await notifier.updateActivityLevel(_selectedActivityLevel!);
    await notifier.updateFitnessGoal(_selectedFitnessGoal!);
    
    // Update height and weight
    final height = double.tryParse(_heightController.text);
    if (height != null) {
      await notifier.updateHeight(height, HeightUnit.cm);
    }
    
    final currentWeight = double.tryParse(_weightController.text);
    if (currentWeight != null) {
      await notifier.updateWeight(currentWeight, WeightUnit.kg);
    }

    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved successfully')),
      );
    }
  }
}
