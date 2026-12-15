import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_elevation.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/money/money.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/money_text.dart';

/// Temporary screen to eyeball the theme. Replaced by the real dashboard.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Trakki', style: AppTextStyles.headline),
              SizedBox(height: AppSpacing.sectionGap),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Commute', style: AppTextStyles.title),
                    SizedBox(height: AppSpacing.sm),
                    MoneyText(Money(176000), style: AppTextStyles.headline),
                    SizedBox(height: AppSpacing.md),
                    AppCard(
                      level: AppSurfaceLevel.two,
                      child: Text(
                        'Level 2 surface inside a card',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
