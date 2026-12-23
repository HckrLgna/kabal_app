import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kabal/repositories/category_qr_repository.dart';
import 'package:kabal/repositories/planning_repository.dart';
import 'package:kabal/repositories/sqlite_category_qr_repository.dart';
import 'package:kabal/repositories/sqlite_planning_repository.dart';
import 'package:kabal/repositories/sqlite_transaction_repository.dart';
import 'package:kabal/repositories/transaction_repository.dart';
import 'package:kabal/screens/home_screen.dart';

import 'themes/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es', null);
  runApp(
    KabalBootstrap(
      transactionRepository: SqliteTransactionRepository(),
      planningRepository: SqlitePlanningRepository(),
      categoryQrRepository: SqliteCategoryQrRepository(),
    ),
  );
}

class KabalBootstrap extends StatelessWidget {
  const KabalBootstrap({
    required this.transactionRepository,
    required this.planningRepository,
    required this.categoryQrRepository,
    super.key,
  });

  final TransactionRepository transactionRepository;
  final PlanningRepository planningRepository;
  final CategoryQrRepository categoryQrRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kabal casero',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es', 'BO'),
      supportedLocales: const [Locale('es', 'BO')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildAppTheme(),
      home: KabalApp(
        transactionRepository: transactionRepository,
        planningRepository: planningRepository,
        categoryQrRepository: categoryQrRepository,
      ),
    );
  }
}
