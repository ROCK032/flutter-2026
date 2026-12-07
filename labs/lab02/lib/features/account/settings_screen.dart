import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/ui/route_names.dart';
import 'about_screen.dart';
import 'session_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _takingPhoto = false;

  void _message(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _camera() async {
    if (_takingPhoto) return;
    final settings = context.read<SettingsModel>();
    setState(() => _takingPhoto = true);
    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      if (status.isPermanentlyDenied) {
        await _offerSettings();
        return;
      }
      if (!status.isGranted && !status.isLimited) {
        _message(
          status.isRestricted
              ? 'Camera is restricted on this device.'
              : 'Allow camera access to take a profile photo.',
        );
        return;
      }
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 900,
      );
      if (photo != null) await settings.savePhoto(photo);
    } on PlatformException {
      _message('The camera is unavailable.');
    } on FileSystemException {
      _message('Could not save the photo.');
    } finally {
      if (mounted) setState(() => _takingPhoto = false);
    }
  }

  Future<void> _offerSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Enable camera access'),
        content: const Text(
          'Allow camera access in your phone settings to take a profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final session = context.watch<SessionModel>();
    final photo = settings.photoPath;
    final sessionError = session.error;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: photo == null
              ? const CircleAvatar(child: Icon(Icons.person_outline))
              : CircleAvatar(
                  foregroundImage: FileImage(File(photo)),
                  child: const Icon(Icons.person_outline),
                ),
          title: const Text('Profile photo'),
          trailing: _takingPhoto
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.photo_camera_outlined),
          onTap: _takingPhoto ? null : _camera,
        ),
        SwitchListTile(
          title: const Text('Dark mode'),
          value: settings.dark,
          onChanged: (value) async => settings.setDark(value),
        ),
        ListTile(
          title: const Text('Default catalogue'),
          subtitle: Text(
            settings.defaultQuery.isEmpty ? 'Classics' : settings.defaultQuery,
          ),
          trailing: DropdownButton<String>(
            value: settings.defaultQuery,
            items: const [
              DropdownMenuItem(value: '', child: Text('Classics')),
              DropdownMenuItem(value: 'fantasy', child: Text('Fantasy')),
              DropdownMenuItem(value: 'history', child: Text('History')),
            ],
            onChanged: (value) async {
              if (value != null) await settings.setDefaultQuery(value);
            },
          ),
        ),
        ListTile(
          title: const Text('About'),
          leading: const Icon(Icons.info_outline),
          onTap: () async => Navigator.of(context).push<void>(
            MaterialPageRoute(
              settings: const RouteSettings(name: RouteNames.about),
              builder: (context) => const AboutScreen(),
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          subtitle: sessionError == null ? null : Text(sessionError),
          enabled: !session.busy,
          onTap: session.signOut,
        ),
      ],
    );
  }
}
