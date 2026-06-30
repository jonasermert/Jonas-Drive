import 'package:flutter/material.dart';

import '../services/file_size_formatter.dart';
import '../theme/app_theme.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.usedBytes,
    required this.storageLimitBytes,
    required this.children,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final int usedBytes;
  final int storageLimitBytes;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(height: 4, color: AppTheme.indigo),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _NavBar(
                        selectedIndex: selectedIndex,
                        onSelect: onSelect,
                        usedBytes: usedBytes,
                        storageLimitBytes: storageLimitBytes,
                      ),
                      const SizedBox(height: 28),
                      Expanded(child: children[selectedIndex]),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.selectedIndex,
    required this.onSelect,
    required this.usedBytes,
    required this.storageLimitBytes,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final int usedBytes;
  final int storageLimitBytes;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _NavItem(
                title: 'Home',
                textColor: Colors.deepOrange,
                selected: selectedIndex == 0,
                onTap: () => onSelect(0)),
            _NavItem(
                title: 'Your files',
                selected: selectedIndex == 1,
                onTap: () => onSelect(1)),
          ],
        ),
        _UsageBadge(usedBytes: usedBytes, storageLimitBytes: storageLimitBytes),
        const Text(
          'Jonas Drive ✨',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _UsageBadge extends StatelessWidget {
  const _UsageBadge({required this.usedBytes, required this.storageLimitBytes});

  final int usedBytes;
  final int storageLimitBytes;

  @override
  Widget build(BuildContext context) {
    final used = FileSizeFormatter.format(usedBytes);
    final total = FileSizeFormatter.format(storageLimitBytes);
    final percent = FileSizeFormatter.percent(usedBytes, storageLimitBytes);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
          color: AppTheme.gray200, borderRadius: BorderRadius.circular(10)),
      child: Text(
        'Usage: $used / $total ($percent%)',
        style: const TextStyle(
            fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.gray800),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.title,
    required this.selected,
    required this.onTap,
    this.textColor,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final dynamic textColor;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor:
            textColor ?? (selected ? AppTheme.indigo : AppTheme.gray800),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      child: Text(title),
    );
  }
}
