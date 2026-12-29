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
    super.key,
  });

  final List<CategoryQr> qrs;
  final List<Category> categories;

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
    final categoryIds = widget.qrs.map((qr) => qr.categoryId).toSet().toList()
      ..sort((a, b) {
        final nameA = categoriesById[a]?.name ?? a;
        final nameB = categoriesById[b]?.name ?? b;
        return nameA.toLowerCase().compareTo(nameB.toLowerCase());
      });
    final banks =
        widget.qrs
            .map((qr) => qr.bank)
            .whereType<String>()
            .where((bank) => bank.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    final filteredQrs =
        widget.qrs.where((qr) {
          return (_selectedCategoryId == null ||
                  qr.categoryId == _selectedCategoryId) &&
              (_selectedBank == null || qr.bank == _selectedBank);
        }).toList()..sort(
          (a, b) => a.alias.toLowerCase().compareTo(b.alias.toLowerCase()),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
      children: [
        const Text(
          'Mis códigos QR',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Códigos guardados en sus categorías.',
          style: TextStyle(color: AppColors.mutedForeground),
        ),
        if (widget.qrs.isEmpty)
          _EmptyQrGallery()
        else ...[
          const SizedBox(height: 16),
          _CategoryFilters(
            selectedId: _selectedCategoryId,
            categoryIds: categoryIds,
            categoriesById: categoriesById,
            onSelected: (id) => setState(() => _selectedCategoryId = id),
          ),
          if (banks.isNotEmpty) ...[
            const SizedBox(height: 8),
            _BankFilters(
              banks: banks,
              selectedBank: _selectedBank,
              onSelected: (bank) => setState(() => _selectedBank = bank),
            ),
          ],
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

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({
    required this.selectedId,
    required this.categoryIds,
    required this.categoriesById,
    required this.onSelected,
  });

  final String? selectedId;
  final List<String> categoryIds;
  final Map<String, Category> categoriesById;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text('Todas'),
            selected: selectedId == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final id in categoryIds)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: FilterChip(
                label: Text(_categoryLabel(id)),
                selected: selectedId == id,
                onSelected: (_) => onSelected(id),
              ),
            ),
        ],
      ),
    );
  }

  String _categoryLabel(String id) {
    final category = categoriesById[id];
    return category == null ? id : '${category.emoji} ${category.name}';
  }
}

class _BankFilters extends StatelessWidget {
  const _BankFilters({
    required this.banks,
    required this.selectedBank,
    required this.onSelected,
  });

  final List<String> banks;
  final String? selectedBank;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text('Todos los bancos'),
            selected: selectedBank == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final bank in banks)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: FilterChip(
                label: Text(bank),
                selected: selectedBank == bank,
                onSelected: (_) => onSelected(bank),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyQrGallery extends StatelessWidget {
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
            'Agrega QRs desde las categorías en Plan.',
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
        ? AppColors.amber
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
