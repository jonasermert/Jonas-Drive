import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/drive_file.dart';
import '../services/file_size_formatter.dart';
import '../theme/app_theme.dart';

class FileRow extends StatelessWidget {
  const FileRow({
    super.key,
    required this.file,
    required this.onDelete,
    required this.onCreateShareLink,
  });

  final DriveFile file;
  final VoidCallback onDelete;
  final String Function(DriveFile file) onCreateShareLink;

  @override
  Widget build(BuildContext context) {
    final uploaded = DateFormat('dd.MM.yyyy HH:mm').format(file.uploadedAt);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.gray100, width: 2))),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final actions = Wrap(
            spacing: 6,
            children: [
              TextButton(
                onPressed: () async {
                  try {
                    final url = onCreateShareLink(file);
                    await Clipboard.setData(ClipboardData(text: url));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied to clipboard!')));
                    }
                  } catch (error) {
                    if (context.mounted) {
                      final message = error.toString().replaceFirst('Exception: ', '');
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                    }
                  }
                },
                child: const Text('Get sharable link'),
              ),
              TextButton(
                onPressed: onDelete,
                style: TextButton.styleFrom(foregroundColor: AppTheme.pink),
                child: const Text('Delete'),
              ),
            ],
          );

          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.gray800),
              ),
              const SizedBox(height: 4),
              Text(
                '${FileSizeFormatter.format(file.size)} · $uploaded',
                style: const TextStyle(fontSize: 12, color: AppTheme.gray500),
              ),
            ],
          );

          if (constraints.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [details, const SizedBox(height: 8), actions],
            );
          }

          return Row(
            children: [
              Expanded(child: details),
              actions,
            ],
          );
        },
      ),
    );
  }
}
