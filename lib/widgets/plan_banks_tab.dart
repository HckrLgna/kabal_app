import 'package:flutter/material.dart';
import 'package:kabal/themes/app_theme.dart';

class PlanBanksTab extends StatelessWidget {
  const PlanBanksTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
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
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.account_balance_outlined,
                size: 32,
                color: AppColors.leaf,
              ),
              SizedBox(height: 12),
              Text(
                'Bancos y billeteras',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              Text(
                'TODO: implementar el catálogo y el CRUD de bancos para '
                'asociarlos a movimientos y QRs.',
                style: TextStyle(color: AppColors.mutedForeground),
              ),
              SizedBox(height: 16),
              FilledButton(onPressed: null, child: Text('Próximamente')),
            ],
          ),
        ),
      ],
    );
  }
}
