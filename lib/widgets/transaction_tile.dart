import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';
import 'package:kabal/widgets/transaction_details_sheet.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.transaction,
    required this.isLast,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final TransactionEntry transaction;
  final bool isLast;
  final VoidCallback onEdit;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final accent = transaction.type == TransactionType.income
        ? AppColors.income
        : AppColors.expense;

    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(transaction.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 18),
        color: AppColors.expense.withOpacity(0.12),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.expense,
        ),
      ),
      child: Column(
        children: [
          Material(
            color: AppColors.card,
            child: ListTile(
              onTap: () => _showDetails(context),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              leading: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  categoryEmoji[transaction.category] ??
                      (transaction.type == TransactionType.income
                          ? '💰'
                          : '💸'),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      transaction.description.isEmpty
                          ? transaction.category
                          : transaction.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (transaction.qrImagePath != null)
                    IconButton(
                      tooltip: 'Ver código QR',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _showDetails(context),
                      icon: const Icon(Icons.qr_code_rounded, size: 20),
                    ),
                ],
              ),
              subtitle: Text(
                '${longDayLabel(transaction.date)} · ${transaction.category}',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.mutedForeground,
                  fontFamily: 'JetBrains Mono',
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${transaction.type == TransactionType.income ? '+' : '−'}${formatCopCompact(transaction.amount)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: accent,
                      fontFamily: 'JetBrains Mono',
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Acciones del movimiento',
                    onSelected: (action) {
                      if (action == 'edit') onEdit();
                      if (action == 'delete') _confirmDelete(context);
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
                ],
              ),
            ),
          ),
          if (!isLast) const Divider(height: 1, color: AppColors.border),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar movimiento'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) onDelete(transaction.id);
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailsSheet(transaction: transaction),
    );
  }
}
