import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/theme/app_system_bars.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSystemBars.enableEdgeToEdge();
  runApp(const ProviderScope(child: TrakkiApp(showSplash: true)));
}
