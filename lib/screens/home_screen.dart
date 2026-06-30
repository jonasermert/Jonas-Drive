import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:mime/mime.dart';
import 'package:uuid/uuid.dart';

import '../models/drive_file.dart';
import '../services/local_file_store.dart';
import '../services/s3_config.dart';
import '../services/s3_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/file_row.dart';
import '../widgets/upload_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _store = LocalFileStore();
  final _uuid = const Uuid();
  late final S3Config _config;
  late final S3Service _s3;

  int _selectedIndex = 0;
  bool _uploading = false;
  List<DriveFile> _files = [];

  int get _usedBytes => _files.fold(0, (sum, file) => sum + file.size);

  @override
  void initState() {
    super.initState();
    _config = S3Config.fromEnv();
    _s3 = S3Service(_config);
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    final files = await _store.readFiles();
    if (mounted) setState(() => _files = files);
  }

  Future<void> _pickAndUpload() async {
    final missingEnv = _config.missingEnvMessage;
    if (missingEnv != null) {
      _showSnack(missingEnv);
      return;
    }

    final result = await FilePicker.platform
        .pickFiles(allowMultiple: true, withData: true);
    if (result == null || result.files.isEmpty) return;

    final selectedBytes =
        result.files.fold<int>(0, (sum, file) => sum + file.size);
    if (_usedBytes + selectedBytes > _config.storageLimitBytes) {
      _showSnack('Upload would exceed your configured storage limit.');
      return;
    }

    setState(() => _uploading = true);

    var uploadedCount = 0;
    try {
      for (final picked in result.files) {
        final bytes = picked.bytes;
        if (bytes == null) {
          throw Exception(
              'Die Datei ${picked.name} konnte nicht gelesen werden.');
        }
        await _uploadSingleFile(picked.name, bytes);
        uploadedCount++;
      }

      if (mounted) {
        _showSnack(uploadedCount == 1
            ? 'File uploaded'
            : '$uploadedCount files uploaded');
        setState(() => _selectedIndex = 1);
      }
    } catch (error) {
      _showSnack(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _uploadSingleFile(String name, Uint8List bytes) async {
    final id = _uuid.v4();
    final key = _config.keyFor(id, name);
    final contentType =
        lookupMimeType(name, headerBytes: bytes) ?? 'application/octet-stream';
    await _s3.upload(key: key, bytes: bytes, contentType: contentType);

    final driveFile = DriveFile(
      id: id,
      name: name,
      key: key,
      size: bytes.length,
      uploadedAt: DateTime.now(),
    );

    _files = [driveFile, ..._files];
    await _store.saveFiles(_files);
    if (mounted) setState(() {});
  }

  Future<void> _deleteFile(DriveFile file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Really delete this file?'),
        content: Text(file.name),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );

    if (confirmed != true) return;

    var s3Deleted = true;
    try {
      await _s3.delete(file.key);
    } catch (_) {
      s3Deleted = false;
    }

    _files = _files.where((item) => item.id != file.id).toList();
    await _store.saveFiles(_files);

    if (mounted) {
      setState(() {});
      _showSnack(s3Deleted
          ? 'File was deleted'
          : 'Local entry removed. S3 delete failed.');
    }
  }

  String _createShareLink(DriveFile file) => _s3.shareUrl(file.key);

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      selectedIndex: _selectedIndex,
      onSelect: (index) => setState(() => _selectedIndex = index),
      usedBytes: _usedBytes,
      storageLimitBytes: _config.storageLimitBytes,
      children: [
        _HomeContent(onStart: () => setState(() => _selectedIndex = 1)),
        _FilesContent(
          files: _files,
          uploading: _uploading,
          warning: _config.missingEnvMessage,
          onPickFile: _pickAndUpload,
          onDelete: _deleteFile,
          onCreateShareLink: _createShareLink,
        ),
      ],
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 34),
          decoration: BoxDecoration(
            color: AppTheme.gray200,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text('Jonas Drive 👋',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const Text(
                'Instantly upload files, share them with anyone.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.gray500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(
            child: FilledButton(
                onPressed: onStart, child: const Text('Go to uploader'))),
      ],
    );
  }
}

class _FilesContent extends StatelessWidget {
  const _FilesContent({
    required this.files,
    required this.uploading,
    required this.warning,
    required this.onPickFile,
    required this.onDelete,
    required this.onCreateShareLink,
  });

  final List<DriveFile> files;
  final bool uploading;
  final String? warning;
  final VoidCallback onPickFile;
  final ValueChanged<DriveFile> onDelete;
  final String Function(DriveFile file) onCreateShareLink;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        UploadCard(
            loading: uploading, warning: warning, onPickFile: onPickFile),
        const SizedBox(height: 32),
        const Text('Your files',
            style: TextStyle(
                fontWeight: FontWeight.w800, color: AppTheme.gray800)),
        const SizedBox(height: 8),
        Container(height: 2, color: AppTheme.gray100),
        if (files.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text('There are no files here right now',
                style: TextStyle(fontSize: 14)),
          )
        else
          ...files.map(
            (file) => FileRow(
              file: file,
              onDelete: () => onDelete(file),
              onCreateShareLink: onCreateShareLink,
            ),
          ),
      ],
    );
  }
}
