import 'package:flutter/material.dart';
import 'package:kabal/models/budget_plan.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/transaction_type.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/envelope_overview_card.dart';
import 'package:kabal/widgets/month_navigation.dart';
import 'package:kabal/widgets/plan_banks_tab.dart';
import 'package:kabal/widgets/plan_categories_tab.dart';
import 'package:kabal/widgets/plan_templates_tab.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({
    required this.categories,
    required this.qrs,
    required this.templates,
    required this.envelopes,
    required this.currentMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSaveCategory,
    required this.onDeleteCategory,
    required this.onManageQrs,
    required this.onSaveTemplate,
    required this.onDeleteTemplate,
    super.key,
  });

  final List<Category> categories;
  final List<CategoryQr> qrs;
  final List<BudgetTemplate> templates;
  final List<EnvelopeSummary> envelopes;
  final DateTime currentMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final Future<void> Function(Category) onSaveCategory;
  final Future<bool> Function(String) onDeleteCategory;
  final Future<void> Function(Category) onManageQrs;
  final Future<void> Function(BudgetTemplate) onSaveTemplate;
  final Future<void> Function(String) onDeleteTemplate;

  @override
  Widget build(BuildContext context) {
    final envelopeCategories = categories
        .where(
          (category) =>
              !category.isArchived &&
              category.type == TransactionType.expense &&
              category.usesEnvelope,
        )
        .toList(growable: false);
    final qrCounts = <String, int>{};
    for (final qr in qrs) {
      qrCounts.update(qr.categoryId, (count) => count + 1, ifAbsent: () => 1);
    }

    return DefaultTabController(
      length: 4,
      initialIndex: 0,
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Plan',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Organiza tus sobres, categorías, plantillas y bancos.',
                        style: TextStyle(color: AppColors.mutedForeground),
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedBuilder(
                animation: tabController,
                builder: (context, _) {
                  const labels = [
                    'Sobres',
                    'Categorías',
                    'Plantillas',
                    'Bancos',
                  ];
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        for (var index = 0; index < labels.length; index++)
                          Padding(
                            padding: EdgeInsets.only(
                              right: index == labels.length - 1 ? 0 : 8,
                            ),
                            child: ChoiceChip(
                              label: Text(labels[index]),
                              selected: tabController.index == index,
                              onSelected: (_) => tabController.animateTo(index),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _EnvelopesTab(
                      envelopes: envelopes,
                      currentMonth: currentMonth,
                      onPreviousMonth: onPreviousMonth,
                      onNextMonth: onNextMonth,
                    ),
                    PlanCategoriesTab(
                      categories: categories,
                      qrCounts: qrCounts,
                      onSave: onSaveCategory,
                      onDelete: onDeleteCategory,
                      onManageQrs: onManageQrs,
                    ),
                    PlanTemplatesTab(
                      templates: templates,
                      categories: envelopeCategories,
                      allCategories: categories,
                      onSave: onSaveTemplate,
                      onDelete: onDeleteTemplate,
                    ),
                    const PlanBanksTab(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EnvelopesTab extends StatelessWidget {
  const _EnvelopesTab({
    required this.envelopes,
    required this.currentMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final List<EnvelopeSummary> envelopes;
  final DateTime currentMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
      children: [
        MonthNavigation(
          month: currentMonth,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 12),
        EnvelopeOverviewCard(envelopes: envelopes),
      ],
    );
  }
}
