import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

abstract interface class QrImageStorage {
  Future<String> save(String sourcePath, String transactionId);

  Future<bool> delete(String? imagePath);
}

class AppQrImageStorage implements QrImageStorage {
  @override
  Future<String> save(String sourcePath, String transactionId) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('No se encontró la imagen QR', source.path);
    }

    final directory = await _directory();
    await directory.create(recursive: true);

    final fileName = source.uri.pathSegments.last;
    final dotIndex = fileName.lastIndexOf('.');
    final extension = dotIndex < 0
        ? 'img'
        : fileName.substring(dotIndex + 1).toLowerCase();
    final safeExtension = RegExp(r'^[a-z0-9]{1,8}$').hasMatch(extension)
        ? extension
        : 'img';
    final safeId = transactionId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final target = File(
      '${directory.path}${Platform.pathSeparator}'
      '${safeId}_${DateTime.now().microsecondsSinceEpoch}.$safeExtension',
    );

    await source.copy(target.path);
    return target.path;
  }

  @override
  Future<bool> delete(String? imagePath) async {
    if (imagePath == null) return true;

    try {
      final file = File(imagePath);
      if (await file.exists()) await file.delete();
      return true;
    } on FileSystemException catch (error) {
      debugPrint('No se pudo borrar la imagen QR: $error');
      return false;
    }
  }

  Future<Directory> _directory() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}${Platform.pathSeparator}qrs');
  }
}
