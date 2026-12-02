import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'core/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Datas e moeda no padrão brasileiro.
  await initializeDateFormatting('pt_BR');
  Intl.defaultLocale = 'pt_BR';

  await configureDependencies();
  runApp(const App());
}
