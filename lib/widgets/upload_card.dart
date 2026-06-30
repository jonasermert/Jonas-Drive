import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class UploadCard extends StatelessWidget {
  const UploadCard({
    super.key,
    required this.loading,
    required this.onPickFile,
    this.warning,
  });

  final bool loading;
  final VoidCallback onPickFile;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.gray200,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_upload_rounded, size: 56, color: AppTheme.indigo),
          const SizedBox(height: 12),
          const Text('Drop files here in spirit — or pick them manually.', textAlign: TextAlign.center),
          const SizedBox(height: 8),
          const Text(
            'Die Dateien werden direkt in deinen S3 Bucket hochgeladen.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppTheme.gray500),
          ),
          if (warning != null) ...[
            const SizedBox(height: 14),
            _WarningBox(message: warning!),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: loading ? null : onPickFile,
            icon: loading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.add_rounded),
            label: Text(loading ? 'Just a sec...' : 'Upload files'),
          ),
        ],
      ),
    );
  }
}

class _WarningBox extends StatelessWidget {
  const _WarningBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.gray100, width: 2),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, color: AppTheme.gray800, fontWeight: FontWeight.w600),
      ),
    );
  }
}
