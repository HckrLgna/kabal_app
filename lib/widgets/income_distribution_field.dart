import 'package:flutter/material.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/themes/app_theme.dart';

class IncomeDistributionField extends StatelessWidget {
  const IncomeDistributionField({
    required this.templates,
    required this.selectedTemplateId,
    required this.preserveExistingAllocations,
    required this.savedAllocations,
    required this.onChanged,
    super.key,
  });

  final List<BudgetTemplate> templates;
  final String? selectedTemplateId;
  final bool preserveExistingAllocations;
  final List<IncomeAllocation> savedAllocations;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = preserveExistingAllocations
        ? '_saved_'
        : selectedTemplateId ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Distribución del ingreso',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
            color: AppColors.mutedForeground,
          ),
        ),
        const SizedBox(height: 8),
        if (templates.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Puedes crear una plantilla porcentual desde la pestaña Plan.',
              style: TextStyle(color: AppColors.mutedForeground),
            ),
          )
        else
          DropdownButtonFormField<String>(
            initialValue: value,
            decoration: const InputDecoration(hintText: 'Sin distribución'),
            items: [
              const DropdownMenuItem(
                value: '',
                child: Text('Dejar ingreso sin distribuir'),
              ),
              if (preserveExistingAllocations)
                DropdownMenuItem(
                  value: '_saved_',
                  child: Text(
                    'Conservar distribución '
                    '(${savedAllocations.length} sobres)',
                  ),
                ),
              for (final template in templates)
                DropdownMenuItem(
                  value: template.id,
                  child: Text(
                    '${template.name} · '
                    '${template.totalPercentage.toStringAsFixed(0)}%',
                  ),
                ),
            ],
            onChanged: onChanged,
          ),
      ],
    );
  }
}
