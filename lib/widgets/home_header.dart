import 'package:flutter/material.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/utils/greeting.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({required this.onNotificationsTap, super.key});

  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          const SizedBox(width: 40),
          Expanded(
            child: Text(
              greetingForTime(DateTime.now()),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(
            width: 40,
            child: IconButton(
              tooltip: 'Notificaciones',
              onPressed: onNotificationsTap,
              icon: const Icon(Icons.notifications_none_rounded),
              color: AppColors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
