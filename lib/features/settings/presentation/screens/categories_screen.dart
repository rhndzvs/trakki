import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/category.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/buttons/app_icon_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/display/app_icon.dart';
import '../../../../shared/widgets/display/app_icons.dart';
import '../../../../shared/widgets/display/app_list_tile.dart';
import '../../../../shared/widgets/display/category_icon.dart';
import '../../../../shared/widgets/feedback/app_snackbar.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/navigation/app_scaffold.dart';
import '../providers/settings_providers.dart';
import '../widgets/category_sheet.dart';

/// Every category: active ones in a list the user can reorder, then the
/// archived ones in a collapsed section with Restore.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(categoryListsProvider);
    return AppScaffold(
      title: 'Categories',
      leading: AppIconButton(
        icon: AppIcons.arrowLeft,
        semanticLabel: 'Back',
        onPressed: () => context.pop(),
      ),
      body: switch (lists) {
        AsyncValue(:final value?) => _CategoriesBody(lists: value),
        AsyncValue(hasError: true) => EmptyState(
          icon: AppIcons.warning,
          message: "We couldn't load your categories. Please try again.",
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(categoryListsProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _CategoriesBody extends ConsumerStatefulWidget {
  const _CategoriesBody({required this.lists});

  final CategoryLists lists;

  @override
  ConsumerState<_CategoriesBody> createState() => _CategoriesBodyState();
}

class _CategoriesBodyState extends ConsumerState<_CategoriesBody> {
  /// The order shown while a reorder is saving. Null shows the saved order,
  /// so a failed save snaps back on its own.
  List<Category>? _pending;
  bool _showArchived = false;

  Future<void> _onReorder(List<Category> shown, int from, int to) async {
    final moved = [...shown];
    // `onReorderItem` gives the target after the item is removed.
    moved.insert(to, moved.removeAt(from));
    setState(() => _pending = moved);
    try {
      await ref.read(categoryActionsProvider).reorder([
        for (final c in moved) c.id,
      ]);
      // On success the saved order streams in and replaces this
      // (didUpdateWidget), so the list never flickers back.
    } on Object catch (error) {
      debugPrint('Saving the order failed: $error');
      if (mounted) {
        setState(() => _pending = null);
        AppSnackbar.show(context, "Couldn't save the new order.");
      }
    }
  }

  @override
  void didUpdateWidget(_CategoriesBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.lists, widget.lists)) {
      _pending = null;
    }
  }

  Future<void> _restore(Category category) async {
    try {
      await ref.read(categoryActionsProvider).restore(category.id);
      if (mounted) {
        AppSnackbar.show(context, '${category.name} restored');
      }
    } on Object catch (error) {
      debugPrint('Restoring failed: $error');
      if (mounted) {
        AppSnackbar.show(context, "Couldn't restore it. Please try again.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lists = widget.lists;
    final active = _pending ?? lists.active;
    final add = AppButton(
      label: 'Add category',
      icon: AppIcons.plus,
      variant: AppButtonVariant.tonal,
      expand: true,
      onPressed: () => CategorySheet.open(context),
    );
    if (active.isEmpty && lists.archived.isEmpty) {
      return EmptyState(
        icon: AppIcons.squaresFour,
        message: 'No categories yet. Add one to start planning.',
        actionLabel: 'Add category',
        onAction: () => CategorySheet.open(context),
      );
    }
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: add),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        SliverReorderableList(
          itemCount: active.length,
          onReorderItem: (from, to) => _onReorder(active, from, to),
          itemBuilder: (context, index) {
            final category = active[index];
            return Padding(
              key: ValueKey(category.id),
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _ActiveRow(category: category, index: index),
            );
          },
        ),
        if (lists.archived.isNotEmpty)
          SliverToBoxAdapter(child: _archivedSection(lists.archived)),
        SliverToBoxAdapter(
          child: SizedBox(
            height:
                AppSpacing.sectionGap +
                AppScaffold.contentBottomPadding(context),
          ),
        ),
      ],
    );
  }

  Widget _archivedSection(List<Category> archived) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: AppCard(
        child: Column(
          children: [
            AppListTile(
              leading: const AppIcon(AppIcons.archive),
              title: 'Archived',
              subtitle: '${archived.length} hidden from new budgets',
              trailing: AppIcon(
                _showArchived ? AppIcons.caretUp : AppIcons.caretDown,
                size: AppIconSize.inline,
                color: AppColors.textSecondary,
              ),
              onTap: () => setState(() => _showArchived = !_showArchived),
            ),
            if (_showArchived)
              for (final category in archived)
                AppListTile(
                  leading: CategoryIcon(
                    iconKey: category.iconKey,
                    colorKey: category.colorKey,
                  ),
                  title: category.name,
                  subtitle: categoryKindLabel(category.kind),
                  trailing: AppButton(
                    label: 'Restore',
                    icon: AppIcons.arrowCounterClockwise,
                    variant: AppButtonVariant.text,
                    onPressed: () => _restore(category),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _ActiveRow extends StatelessWidget {
  const _ActiveRow({required this.category, required this.index});

  final Category category;
  final int index;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.only(left: AppSpacing.cardPadding),
      onTap: () => CategorySheet.open(context, existing: category),
      semanticLabel: category.name,
      child: AppListTile(
        leading: CategoryIcon(
          iconKey: category.iconKey,
          colorKey: category.colorKey,
        ),
        title: category.name,
        subtitle: categoryKindLabel(category.kind),
        trailing: ReorderableDragStartListener(
          index: index,
          child: Semantics(
            label: 'Reorder ${category.name}',
            child: const SizedBox.square(
              dimension: AppSpacing.minTouchTarget,
              child: Center(
                child: AppIcon(
                  AppIcons.dotsSixVertical,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
