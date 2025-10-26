import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/user_profile_model.dart';
import 'settings_card.dart';

/// User avatar widget with Gravatar support
class UserAvatar extends ConsumerWidget {
  final String? imageUrl;
  final String name;
  final double size;
  final bool useGravatar;
  final VoidCallback? onTap;
  final bool showEditOverlay;

  const UserAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.size = 60,
    this.useGravatar = false,
    this.onTap,
    this.showEditOverlay = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            // Avatar circle
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).shadowColor.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: _buildAvatarImage(),
              ),
            ),
            
            // Edit overlay
            if (showEditOverlay && onTap != null) ...[
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: size * 0.3,
                  height: size * 0.3,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.edit,
                    size: size * 0.15,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarImage() {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildInitialsAvatar();
        },
        loadingBuilder: (context, child, loadingProgress) {
          return Container(
            color: Theme.of(context).colorScheme.surface.withOpacity(0.5),
            child: Center(
              child: SizedBox(
                width: double.infinity,
                height: double.infinity,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
    
    return _buildInitialsAvatar();
  }

  Widget _buildInitialsAvatar() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: _generateBackgroundColor(name),
      child: Center(
        child: Text(
          _getInitials(name),
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }

  Color _generateBackgroundColor(String name) {
    if (name.isEmpty) return Colors.grey;
    
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.pink,
      Colors.teal,
      Colors.red,
      Colors.indigo,
      Colors.amber,
    ];
    
    final hash = name.hashCode;
    final index = hash.abs() % colors.length;
    return colors[index];
  }
}

/// Profile photo upload widget
class ProfilePhotoUpload extends ConsumerWidget {
  final String? currentPhotoUrl;
  final String name;
  final bool useGravatar;
  final Function(String?) onPhotoChanged;

  const ProfilePhotoUpload({
    super.key,
    this.currentPhotoUrl,
    required this.name,
    required this.useGravatar,
    required this.onPhotoChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile Photo',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          
          // Avatar with edit option
          Center(
            child: UserAvatar(
              imageUrl: currentPhotoUrl,
              name: name,
              size: 120,
              useGravatar: useGravatar,
              onTap: () => _showPhotoOptions(context),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Photo options
          _buildPhotoOptions(context),
        ],
      ),
    );
  }

  Widget _buildPhotoOptions(BuildContext context) {
    return Column(
      children: [
        // Use Gravatar toggle
        SettingsToggleCard(
          title: 'Use Gravatar',
          subtitle: 'Automatically use profile picture from Gravatar',
          value: useGravatar,
          onChanged: (value) {
            // TODO: Implement Gravatar toggle
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Gravatar integration coming soon')),
            );
          },
          icon: Icons.public,
        ),
        
        const SizedBox(height: 16),
        
        // Action buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(context),
                icon: const Icon(Icons.photo_library),
                label: const Text('Choose Photo'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _removePhoto(),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove Photo'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showPhotoOptions(BuildContext context) {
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
                _pickImage(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement camera picker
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
                _removePhoto();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _pickImage(BuildContext context) {
    // TODO: Implement image picker
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Image picker coming soon')),
    );
  }

  void _removePhoto() {
    onPhotoChanged(null);
  }
}
