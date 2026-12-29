import 'package:flutter/material.dart';

void showPlanError(BuildContext context, Object error) {
  showPlanMessage(context, 'No se pudo completar la operación: $error');
}

void showPlanMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
