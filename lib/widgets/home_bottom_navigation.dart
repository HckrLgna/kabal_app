import 'package:flutter/material.dart';
import 'package:kabal/themes/app_theme.dart';

enum HomeDestination { dashboard, movements, qrGallery, plan }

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
      (HomeDestination.qrGallery, 'QR', Icons.qr_code_2_rounded),
      (HomeDestination.plan, 'Plan', Icons.savings_outlined),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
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
                  width: 58,
                  child: Center(
                    child: Tooltip(
                      message: 'Agregar movimiento',
                      child: FloatingActionButton(
                        heroTag: 'add-transaction-navigation',
                        onPressed: onAddTransaction,
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.selectedForeground,
                        elevation: 2,
                        shape: const CircleBorder(),
                        child: const Icon(Icons.add_rounded, size: 28),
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
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          decoration: BoxDecoration(
            color: selected ? AppColors.selected : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                destination.$3,
                size: 22,
                color: selected
                    ? AppColors.selectedForeground
                    : AppColors.mutedForeground,
              ),
              const SizedBox(height: 4),
              Text(
                destination.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? AppColors.selectedForeground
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
