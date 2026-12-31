import 'package:flutter/material.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/budget_template_editor_dialog.dart';
import 'package:kabal/widgets/plan_action_button.dart';
import 'package:kabal/widgets/plan_feedback.dart';

class PlanTemplatesTab extends StatelessWidget {
  const PlanTemplatesTab({
    required this.templates,
    required this.categories,
    required this.allCategories,
    required this.onSave,
    required this.onDelete,
    super.key,
  });

  final List<BudgetTemplate> templates;
  final List<Category> categories;
  final List<Category> allCategories;
  final Future<void> Function(BudgetTemplate) onSave;
  final Future<void> Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
      children: [
        const Text(
          'Plantillas de distribución',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Una plantilla reparte el ingreso sin crear otros movimientos.',
          style: TextStyle(color: AppColors.mutedForeground),
        ),
        const SizedBox(height: 12),
        PlanActionButton(
          label: 'Plantilla',
          icon: Icons.add_rounded,
          onTap: () => _editTemplate(context),
        ),
        const SizedBox(height: 10),
        if (templates.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Text(
              'Crea una plantilla para repartir cada ingreso entre tus sobres.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.mutedForeground),
            ),
          ),
        for (final template in templates) ...[
          _TemplateTile(
            template: template,
            onView: () => _showTemplate(context, template),
            onEdit: () => _editTemplate(context, template),
            onDelete: () => _confirmDelete(context, template),
            onDeleteWithUndo: () => _deleteWithUndo(context, template),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Future<void> _editTemplate(
    BuildContext context, [
    BudgetTemplate? template,
  ]) async {
    if (categories.isEmpty) {
      showPlanMessage(
        context,
        'Primero crea una categoría de egreso con sobre.',
      );
      return;
    }
    final result = await showModalBottomSheet<BudgetTemplate>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BudgetTemplateEditorDialog(
        categories: categories,
        template: template,
      ),
    );
    if (result == null) return;
    try {
      await onSave(result);
    } on Exception catch (error) {
      if (!context.mounted) return;
      showPlanError(context, error);
    }
  }

  Future<void> _deleteWithUndo(
    BuildContext context,
    BudgetTemplate template,
  ) async {
    try {
      await onDelete(template.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Se eliminó “${template.name}”.'),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => _restoreTemplate(context, template),
          ),
        ),
      );
    } on Exception catch (error) {
      if (!context.mounted) return;
      showPlanError(context, error);
    }
  }

  Future<void> _restoreTemplate(
    BuildContext context,
    BudgetTemplate template,
  ) async {
    try {
      await onSave(template);
      if (!context.mounted) return;
      showPlanMessage(context, 'Plantilla restaurada.');
    } on Exception catch (error) {
      if (!context.mounted) return;
      showPlanError(context, error);
    }
  }

  void _showTemplate(BuildContext context, BudgetTemplate template) {
    final categoriesById = {for (final item in allCategories) item.id: item};
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(template.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${template.totalPercentage.toStringAsFixed(0)}% asignado · '
                '${template.allocations.length} sobres',
                style: const TextStyle(color: AppColors.mutedForeground),
              ),
              const SizedBox(height: 12),
              for (final allocation in template.allocations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${categoriesById[allocation.categoryId]?.emoji ?? ''} '
                          '${categoriesById[allocation.categoryId]?.name ?? 'Categoría'}',
                        ),
                      ),
                      Text(
                        '${allocation.percentage.toStringAsFixed(0)}%',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              Text(
                '${(100 - template.totalPercentage).toStringAsFixed(1)}% sin asignar',
                style: const TextStyle(color: AppColors.mutedForeground),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    BudgetTemplate template,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar plantilla'),
        content: Text('¿Eliminar “${template.name}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await onDelete(template.id);
    } on Exception catch (error) {
      if (!context.mounted) return;
      showPlanError(context, error);
    }
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
    required this.onDeleteWithUndo,
  });

  final BudgetTemplate template;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDeleteWithUndo;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('template-${template.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.expense.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(Icons.delete_outline_rounded, color: AppColors.expense),
            SizedBox(width: 8),
            Text(
              'Eliminar',
              style: TextStyle(
                color: AppColors.expense,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      onDismissed: (_) => onDeleteWithUndo(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(
              Icons.folder_open_outlined,
              size: 28,
              color: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: onView,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        template.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${template.totalPercentage.toStringAsFixed(0)}% asignado · '
                        '${template.allocations.length} sobres',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: onEdit, child: const Text('Editar')),
            PopupMenuButton<String>(
              tooltip: 'Más acciones de ${template.name}',
              onSelected: (action) {
                if (action == 'view') onView();
                if (action == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'view',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.visibility_outlined),
                    title: Text('Ver plantilla'),
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.delete_outline_rounded),
                    title: Text('Eliminar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
