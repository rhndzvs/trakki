import 'package:material_ui/material_ui.dart';

import 'core/theme/app_spacing.dart';
import 'core/theme/app_text_styles.dart';
import 'core/theme/app_theme.dart';

class TrakkiApp extends StatelessWidget {
  const TrakkiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trakki',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Placeholder until navigation and screens arrive in Phase 3.
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Trakki', style: AppTextStyles.screenTitle),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Plan your internship allowance.',
                    style: AppTextStyles.label,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
