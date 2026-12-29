import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kabal/models/category.dart';
import 'package:kabal/models/category_qr.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class QrGalleryScreen extends StatefulWidget {
  const QrGalleryScreen({
    required this.qrs,
    required this.categories,
    required this.onAddQr,
    super.key,
  });

  final List<CategoryQr> qrs;
  final List<Category> categories;
  final VoidCallback onAddQr;

  @override
  State<QrGalleryScreen> createState() => _QrGalleryScreenState();
}

class _QrGalleryScreenState extends State<QrGalleryScreen> {
  String? _selectedCategoryId;
  String? _selectedBank;

  @override
  Widget build(BuildContext context) {
    final categoriesById = {
      for (final item in widget.categories) item.id: item,
    };
    final categories =
        widget.categories.where((category) => !category.isArchived).toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
    final banks =
        widget.qrs
            .map((qr) => qr.bank)
            .whereType<String>()
            .where((bank) => bank.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final selectedCategoryId =
        categories.any((category) => category.id == _selectedCategoryId)
        ? _selectedCategoryId
        : null;
    final selectedBank = banks.contains(_selectedBank) ? _selectedBank : null;
    final filteredQrs =
        widget.qrs.where((qr) {
          return (selectedCategoryId == null ||
                  qr.categoryId == selectedCategoryId) &&
              (selectedBank == null || qr.bank == selectedBank);
        }).toList()..sort(
          (a, b) => a.alias.toLowerCase().compareTo(b.alias.toLowerCase()),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Álbum de QRs',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: widget.onAddQr,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Agregar QR'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Códigos guardados en sus categorías.',
          style: TextStyle(color: AppColors.mutedForeground),
        ),
        if (widget.qrs.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  initialValue: selectedBank,
                  hint: const Text('Todos los bancos'),
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Banco',
                    prefixIcon: Icon(Icons.account_balance_outlined),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text(
                        'Todos los bancos',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final bank in banks)
                      DropdownMenuItem<String?>(
                        value: bank,
                        child: Text(bank, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (bank) => setState(() => _selectedBank = bank),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String?>(
                  initialValue: selectedCategoryId,
                  hint: const Text('Todas las categorías'),
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text(
                        'Todas las categorías',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final category in categories)
                      DropdownMenuItem<String?>(
                        value: category.id,
                        child: Text(
                          '${category.emoji} ${category.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (categoryId) =>
                      setState(() => _selectedCategoryId = categoryId),
                ),
              ),
            ],
          ),
        ],
        if (widget.qrs.isEmpty)
          const _EmptyQrGallery()
        else ...[
          const SizedBox(height: 14),
          if (filteredQrs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Text(
                'No hay QRs para estos filtros.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedForeground),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 560 ? 3 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredQrs.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (context, index) {
                    final qr = filteredQrs[index];
                    return _QrGalleryCard(
                      qr: qr,
                      category: categoriesById[qr.categoryId],
                      onTap: () =>
                          _showQr(context, qr, categoriesById[qr.categoryId]),
                    );
                  },
                );
              },
            ),
        ],
      ],
    );
  }

  void _showQr(BuildContext context, CategoryQr qr, Category? category) {
    final expiration = qr.expirationDate;
    final expired =
        expiration != null &&
        DateUtils.dateOnly(
          expiration,
        ).isBefore(DateUtils.dateOnly(DateTime.now()));
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(qr.alias),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractiveViewer(
              child: _QrImage(path: qr.imagePath, width: 260, height: 260),
            ),
            const SizedBox(height: 12),
            Text(
              [?category?.emoji, ?category?.name, ?qr.bank].join(' · '),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              expiration == null
                  ? 'Sin vencimiento'
                  : expired
                  ? 'Venció ${longDayLabel(expiration)}'
                  : 'Vigente hasta ${longDayLabel(expiration)}',
              style: TextStyle(
                color: expired ? AppColors.expense : AppColors.mutedForeground,
              ),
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

class _EmptyQrGallery extends StatelessWidget {
  const _EmptyQrGallery();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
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
            'Usa “Agregar QR” para elegir una categoría y guardar su código.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

class _QrGalleryCard extends StatelessWidget {
  const _QrGalleryCard({
    required this.qr,
    required this.category,
    required this.onTap,
  });

  final CategoryQr qr;
  final Category? category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final expiration = qr.expirationDate;
    final daysUntilExpiration = expiration == null
        ? null
        : DateUtils.dateOnly(
            expiration,
          ).difference(DateUtils.dateOnly(DateTime.now())).inDays;
    final expired = daysUntilExpiration != null && daysUntilExpiration < 0;
    final expiringSoon =
        daysUntilExpiration != null &&
        daysUntilExpiration >= 0 &&
        daysUntilExpiration <= 7;
    final statusColor = expired
        ? AppColors.expense
        : expiringSoon
        ? AppColors.warning
        : AppColors.income;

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
                color: AppColors.cardShadow,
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
                    path: qr.imagePath,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                qr.alias,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                [?category?.emoji, ?category?.name, ?qr.bank].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.mutedForeground,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                expiration == null
                    ? 'Sin vencimiento'
                    : expired
                    ? 'Venció ${dayLabel(expiration)}'
                    : expiringSoon
                    ? 'Vence pronto · ${dayLabel(expiration)}'
                    : 'Vence ${dayLabel(expiration)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: statusColor),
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
