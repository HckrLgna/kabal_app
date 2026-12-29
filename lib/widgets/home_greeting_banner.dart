import 'package:flutter/material.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/utils/greeting.dart';

class HomeGreetingBanner extends StatelessWidget {
  const HomeGreetingBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.selected,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCE8CD)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.waving_hand_rounded,
              color: AppColors.selectedForeground,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greetingForTime(DateTime.now()),
                  style: const TextStyle(
                    color: AppColors.selectedForeground,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Así van tus cuentas, tus sobres y tus QRs.',
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
