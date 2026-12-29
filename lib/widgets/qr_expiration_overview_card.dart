import 'package:flutter/material.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/themes/app_theme.dart';

class QrExpirationOverviewCard extends StatelessWidget {
  const QrExpirationOverviewCard({
    required this.qrs,
    required this.categories,
    required this.onViewGallery,
    super.key,
  });

  final List<CategoryQr> qrs;
  final List<Category> categories;
  final VoidCallback onViewGallery;

  @override
  Widget build(BuildContext context) {
    final categoriesById = {for (final category in categories) category.id: category};
    final today = DateUtils.dateOnly(DateTime.now());
    final expiring = qrs.where((qr) {
      final expiration = qr.expirationDate;
      return expiration != null &&
          DateUtils.dateOnly(expiration).difference(today).inDays <= 7;
    }).toList()..sort((a, b) {
      final expirationA = a.expirationDate!;
      final expirationB = b.expirationDate!;
      return expirationA.compareTo(expirationB);
    });

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'QRs por vencer',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: onViewGallery,
                child: const Text('Ver álbum'),
              ),
            ],
          ),
          if (expiring.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No hay códigos próximos a vencer.',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
            )
          else
            for (var index = 0; index < expiring.length && index < 2; index++)
              _QrExpirationRow(
                qr: expiring[index],
                category: categoriesById[expiring[index].categoryId],
                today: today,
                showDivider: index == 0 && expiring.length > 1,
                onTap: onViewGallery,
              ),
        ],
      ),
    );
  }
}

class _QrExpirationRow extends StatelessWidget {
  const _QrExpirationRow({
    required this.qr,
    required this.category,
    required this.today,
    required this.showDivider,
    required this.onTap,
  });

  final CategoryQr qr;
  final Category? category;
  final DateTime today;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final expiration = DateUtils.dateOnly(qr.expirationDate!);
    final daysLeft = expiration.difference(today).inDays;
    final expired = daysLeft < 0;
    final label = expired
        ? 'Vencido'
        : daysLeft == 0
        ? 'Vence hoy'
        : 'En $daysLeft días';
    final statusColor = expired ? AppColors.expense : AppColors.warning;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.selected,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.qr_code_2_rounded,
                    color: AppColors.leaf,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        qr.alias,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        category?.name ?? 'Categoría',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1, color: AppColors.border),
      ],
    );
  }
}
