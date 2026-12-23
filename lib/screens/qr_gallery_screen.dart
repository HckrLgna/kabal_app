import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class QrGalleryScreen extends StatelessWidget {
  const QrGalleryScreen({required this.transactions, super.key});

  final List<TransactionEntry> transactions;

  @override
  Widget build(BuildContext context) {
    final qrTransactions =
        transactions
            .where((transaction) => transaction.qrImagePath != null)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
      children: [
        const Text(
          'Mis códigos QR',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Tus códigos asociados y sus fechas de vigencia.',
          style: TextStyle(color: AppColors.mutedForeground),
        ),
        const SizedBox(height: 20),
        if (qrTransactions.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.qr_code_2_rounded,
                  size: 40,
                  color: AppColors.mutedForeground,
                ),
                SizedBox(height: 12),
                Text(
                  'Todavía no tienes QRs guardados',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Text(
                  'Adjunta un QR al crear o editar un movimiento para verlo aquí.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.mutedForeground),
                ),
              ],
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 560 ? 3 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: qrTransactions.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
                itemBuilder: (context, index) {
                  final transaction = qrTransactions[index];
                  return _QrGalleryCard(
                    transaction: transaction,
                    onTap: () => _showQr(context, transaction),
                  );
                },
              );
            },
          ),
      ],
    );
  }

  void _showQr(BuildContext context, TransactionEntry transaction) {
    final path = transaction.qrImagePath!;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          transaction.description.isEmpty
              ? transaction.category
              : transaction.description,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractiveViewer(
              child: _QrImage(path: path, width: 260, height: 260),
            ),
            const SizedBox(height: 12),
            Text(
              transaction.qrExpirationDate == null
                  ? 'Vigencia no disponible'
                  : 'Vigente hasta ${longDayLabel(transaction.qrExpirationDate!)}',
              style: const TextStyle(color: AppColors.mutedForeground),
            ),
          ],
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
}

class _QrGalleryCard extends StatelessWidget {
  const _QrGalleryCard({required this.transaction, required this.onTap});

  final TransactionEntry transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final expiration = transaction.qrExpirationDate;
    final expired = expiration != null && DateTime.now().isAfter(expiration);

    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _QrImage(
                    path: transaction.qrImagePath!,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                transaction.description.isEmpty
                    ? transaction.category
                    : transaction.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                expiration == null
                    ? 'Vigencia no disponible'
                    : expired
                    ? 'Venció ${dayLabel(expiration)}'
                    : 'Vence ${dayLabel(expiration)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: expired
                      ? AppColors.expense
                      : AppColors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QrImage extends StatelessWidget {
  const _QrImage({
    required this.path,
    required this.width,
    required this.height,
  });

  final String path;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(path),
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: AppColors.muted,
        alignment: Alignment.center,
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined, color: AppColors.mutedForeground),
            SizedBox(height: 6),
            Text(
              'QR no disponible',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}
