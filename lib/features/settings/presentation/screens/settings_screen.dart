import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_palette.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_info.dart';
import '../../../../core/money/currencies.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/app_list_tile.dart';
import '../../../../shared/widgets/display/section_header.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../../../dashboard/presentation/screens/profile_screen.dart';
import '../providers/settings_providers.dart';
import '../widgets/appearance_section.dart';
import '../widgets/currency_sheet.dart';
import '../widgets/data_section.dart';
import '../widgets/start_day_sheet.dart';

/// Settings: the profile, budget setup, preferences, appearance, data, and
/// the app version (DESIGN.md section 10). Opened by Home's profile circle.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const String path = '/settings';
  static const String categoriesPath = '/settings/categories';
  static const String incomePath = '/settings/income';

  /// Under "Profile" while there is no name.
  static const String noNameLabel = 'Add your name';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsStreamProvider);
    return AppScaffold(
      title: 'Settings',
      leading: AppIconButton(
        icon: AppIcons.arrowLeft,
        semanticLabel: 'Back',
        onPressed: () => context.pop(),
      ),
      body: switch (settings) {
        AsyncValue(:final value?) => _SettingsList(settings: value),
        AsyncValue(hasError: true) => EmptyState(
          icon: AppIcons.warning,
          message: "We couldn't load your settings. Please try again.",
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(settingsStreamProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _SettingsList extends ConsumerWidget {
  const _SettingsList({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Null until first loaded: the rows then keep an empty subtitle line,
    // so nothing below them moves when the counts arrive.
    final categories = ref.watch(activeCategoryCountProvider).value;
    final sources = ref.watch(activeIncomeSourceCountProvider).value;
    final currency = Currencies.byCode(settings.currencyCode);
    final chevron = AppIcon(
      AppIcons.caretRight,
      size: AppIconSize.inline,
      color: context.colors.textSecondary,
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        AppCard(
          child: AppListTile(
            leading: const AppIcon(AppIcons.user),
            title: 'Profile',
            subtitle: settings.profileName ?? SettingsScreen.noNameLabel,
            trailing: chevron,
            onTap: () {
              // "Name saved" from a moment ago could cover the buttons.
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              context.push(ProfileScreen.path);
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        const SectionHeader(title: 'Budget'),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            children: [
              AppListTile(
                leading: const AppIcon(AppIcons.wallet),
                title: 'Income sources',
                subtitle: sources == null ? null : '$sources active',
                reserveSubtitle: true,
                trailing: chevron,
                onTap: () => context.push(SettingsScreen.incomePath),
              ),
              AppListTile(
                leading: const AppIcon(AppIcons.squaresFour),
                title: 'Categories',
                subtitle: categories == null ? null : '$categories active',
                reserveSubtitle: true,
                trailing: chevron,
                onTap: () => context.push(SettingsScreen.categoriesPath),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        const SectionHeader(title: 'Preferences'),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            children: [
              AppListTile(
                leading: const AppIcon(AppIcons.coins),
                title: 'Currency',
                subtitle: currency.codeAndSymbol,
                trailing: chevron,
                onTap: () => CurrencySheet.open(context),
              ),
              AppListTile(
                leading: const AppIcon(AppIcons.calendarBlank),
                title: 'Month starts on',
                subtitle: 'Day ${settings.periodStartDay}',
                trailing: chevron,
                onTap: () => StartDaySheet.open(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        AppearanceSection(selected: settings.themeMode),
        const SizedBox(height: AppSpacing.sectionGap),
        const DataSection(),
        const SizedBox(height: AppSpacing.sectionGap),
        const SectionHeader(title: 'About'),
        const SizedBox(height: AppSpacing.sm),
        AppCard(child: AppListTile(title: AppInfo.versionLabel)),
      ],
    );
  }
}
