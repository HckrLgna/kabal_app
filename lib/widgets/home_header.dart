import 'package:flutter/material.dart';
import 'package:kabal/themes/app_theme.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({required this.onNotificationsTap, super.key});

  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          const Expanded(child: _Brand()),
          IconButton(
            tooltip: 'Notificaciones',
            onPressed: onNotificationsTap,
            icon: const Icon(Icons.notifications_none_rounded),
            color: AppColors.foreground,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.card,
              side: const BorderSide(color: AppColors.border),
              minimumSize: const Size(44, 44),
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.forest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            size: 21,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: 9),
        Text(
          'kabal',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
          ),
        ),
        Text(
          '.',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.leaf,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
