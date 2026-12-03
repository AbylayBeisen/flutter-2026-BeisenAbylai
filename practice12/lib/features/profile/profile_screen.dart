import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _avatarKey = 'avatar_path';

  final _picker = ImagePicker();
  final _prefs = SharedPreferencesAsync();

  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    _loadSavedAvatar();
  }

  Future<void> _loadSavedAvatar() async {
    final savedPath = await _prefs.getString(_avatarKey);
    if (savedPath == null || savedPath.isEmpty) return;
    final file = File(savedPath);
    if (!await file.exists() || !mounted) return;
    setState(() {
      _avatarPath = savedPath;
    });
  }

  Future<void> _savePickedFile(XFile picked) async {
    final dir = await getApplicationDocumentsDirectory();
    final targetPath = '${dir.path}/avatar.jpg';
    await picked.saveTo(targetPath);
    await _prefs.setString(_avatarKey, targetPath);
    if (!mounted) return;
    setState(() {
      _avatarPath = targetPath;
    });
  }

  Future<void> _pickFromGallery() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;
    await _savePickedFile(picked);
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        final picked = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1024,
          imageQuality: 85,
        );
        if (picked == null) return;
        await _savePickedFile(picked);
      case PermissionStatus.permanentlyDenied:
      case PermissionStatus.restricted:
        await _showPermanentlyDeniedDialog();
      case PermissionStatus.denied:
      case PermissionStatus.provisional:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera permission is needed to take a photo'),
          ),
        );
    }
  }

  Future<void> _showPermanentlyDeniedDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission required'),
        content: const Text(
          'Camera access was permanently denied. Enable it in system settings to take a photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await openAppSettings();
            },
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _avatarPath != null && File(_avatarPath!).existsSync();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 52,
                backgroundImage:
                hasPhoto ? FileImage(File(_avatarPath!)) : null,
                child: hasPhoto
                    ? null
                    : const Text(
                  'A',
                  style: TextStyle(fontSize: 32),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take photo'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Choose photo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}