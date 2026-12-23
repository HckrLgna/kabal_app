import 'package:flutter/material.dart';
import 'package:kabal/themes/app_theme.dart';

enum HomeDestination { dashboard, movements, qrGallery, analysis }

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    required this.selectedDestination,
    required this.onDestinationSelected,
    required this.onAddTransaction,
    super.key,
  });

  final HomeDestination selectedDestination;
  final ValueChanged<HomeDestination> onDestinationSelected;
  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    const destinations = [
      (HomeDestination.dashboard, 'Inicio', Icons.home_rounded),
      (HomeDestination.movements, 'Movimientos', Icons.receipt_long_outlined),
      (HomeDestination.qrGallery, 'Mis QRs', Icons.qr_code_2_rounded),
      (HomeDestination.analysis, 'Análisis', Icons.pie_chart_outline_rounded),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Row(
            children: [
              for (final destination in destinations.take(2))
                Expanded(
                  child: _NavigationItem(
                    destination: destination,
                    selected: selectedDestination == destination.$1,
                    onTap: () => onDestinationSelected(destination.$1),
                  ),
                ),
              SizedBox(
                width: 68,
                height: 68,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Transform.translate(
                    offset: const Offset(0, -12),
                    child: Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      elevation: 8,
                      shadowColor: Colors.black.withOpacity(0.28),
                      child: IconButton(
                        tooltip: 'Agregar movimiento',
                        onPressed: onAddTransaction,
                        icon: const Icon(Icons.add_rounded),
                        color: Colors.white,
                        iconSize: 34,
                      ),
                    ),
                  ),
                ),
              ),
              for (final destination in destinations.skip(2))
                Expanded(
                  child: _NavigationItem(
                    destination: destination,
                    selected: selectedDestination == destination.$1,
                    onTap: () => onDestinationSelected(destination.$1),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final (HomeDestination, String, IconData) destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: destination.$2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                destination.$3,
                size: 24,
                color: selected ? AppColors.primary : AppColors.mutedForeground,
              ),
              const SizedBox(height: 4),
              Text(
                destination.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? AppColors.primary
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
