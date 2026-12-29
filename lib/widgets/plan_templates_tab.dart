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
        PlanActionButton(
          label: 'Crear plantilla porcentual',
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
            categories: allCategories,
            onEdit: () => _editTemplate(context, template),
            onDelete: () => _confirmDelete(context, template),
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
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  final BudgetTemplate template;
  final List<Category> categories;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final categoriesById = {for (final item in categories) item.id: item};
    final assigned = template.allocations
        .map((allocation) {
          final category = categoriesById[allocation.categoryId];
          return '${category?.emoji ?? ''} ${category?.name ?? 'Categoría'} '
              '${allocation.percentage.toStringAsFixed(0)}%';
        })
        .join('  ·  ');

    return Container(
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
      child: ListTile(
        title: Text(template.name),
        subtitle: Text(
          '${template.totalPercentage.toStringAsFixed(0)}% asignado · '
          '${(100 - template.totalPercentage).toStringAsFixed(1)}% sin asignar\n'
          '$assigned',
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          tooltip: 'Acciones de ${template.name}',
          onSelected: (action) {
            if (action == 'edit') onEdit();
            if (action == 'delete') onDelete();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.edit_outlined),
                title: Text('Editar'),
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
      ),
    );
  }
}
