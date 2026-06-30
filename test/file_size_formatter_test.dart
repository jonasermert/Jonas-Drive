import 'package:flutter_test/flutter_test.dart';
import 'package:jonas_drive/services/file_size_formatter.dart';

void main() {
  test('formats byte sizes', () {
    expect(FileSizeFormatter.format(0), '0 B');
    expect(FileSizeFormatter.format(1024), '1.0 KB');
    expect(FileSizeFormatter.format(1024 * 1024), '1.0 MB');
  });

  test('formats usage percentage', () {
    expect(FileSizeFormatter.percent(50, 100), '50.00');
    expect(FileSizeFormatter.percent(50, 0), '0.00');
  });
}
