import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kabal/models/transaction_entry.dart';
import 'package:kabal/themes/app_theme.dart';

class QrAttachmentField extends StatelessWidget {
  const QrAttachmentField({
    required this.imagePath,
    required this.expirationDate,
    required this.onSelectImage,
    required this.onSelectExpiration,
    required this.onRemove,
    super.key,
  });

  final String? imagePath;
  final DateTime? expirationDate;
  final VoidCallback onSelectImage;
  final VoidCallback onSelectExpiration;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Código QR (opcional)',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (imagePath == null)
            OutlinedButton.icon(
              onPressed: onSelectImage,
              icon: const Icon(Icons.qr_code_rounded),
              label: const Text('Seleccionar imagen'),
            )
          else ...[
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(imagePath!),
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(
                      width: 72,
                      height: 72,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onSelectExpiration,
                    icon: const Icon(Icons.event_outlined),
                    label: Text(
                      expirationDate == null
                          ? 'Definir vigencia *'
                          : 'Vigente hasta ${longDayLabel(expirationDate!)}',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Cambiar QR',
                  onPressed: onSelectImage,
                  icon: const Icon(Icons.photo_library_outlined),
                ),
                IconButton(
                  tooltip: 'Quitar QR',
                  onPressed: onRemove,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            if (expirationDate == null)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'La fecha de vigencia es obligatoria al adjuntar un QR.',
                  style: TextStyle(color: AppColors.expense, fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
