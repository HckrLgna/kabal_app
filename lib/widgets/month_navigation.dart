import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class MonthNavigation extends StatelessWidget {
  const MonthNavigation({
    required this.month,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final monoStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w800,
      fontFamily: 'JetBrains Mono',
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _HeaderAction(icon: Icons.chevron_left_rounded, onTap: onPrevious),
        Text(monthLabel(month), style: monoStyle),
        _HeaderAction(icon: Icons.chevron_right_rounded, onTap: onNext),
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, size: 18, color: AppColors.mutedForeground),
      ),
    );
  }
}
