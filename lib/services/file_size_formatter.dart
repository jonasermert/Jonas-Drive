class FileSizeFormatter {
  static String format(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
    final gb = mb / 1024;
    return '${gb.toStringAsFixed(1)} GB';
  }

  static String percent(int used, int total) {
    if (total <= 0) return '0.00';
    return ((used / total) * 100).clamp(0, 999).toStringAsFixed(2);
  }
}
