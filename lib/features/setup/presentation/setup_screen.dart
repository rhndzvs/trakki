import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/messages/validation_messages.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/allocation_section.dart';
import '../../../core/widgets/commute_settings_section.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/daily_rate_section.dart';
import '../../../core/widgets/internship_dates_section.dart';
import '../../../core/widgets/settings_controllers.dart';
import '../../../data/providers/repository_providers.dart';
import '../../../data/providers/today_provider.dart';
import '../../../domain/plan/plan_domain.dart';
import 'setup_progress.dart';
import 'setup_review.dart';
import 'setup_step.dart';

/// First-run setup, one question per step, for an Intern plan. Uses the
/// same fields and checks as the Settings form. Saving creates the plan and
/// its months; the router then shows the welcome screen.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();

  /// The Intern preset, starting today. Its name and income mode are kept.
  late final PlanDraft _preset;
  late final SettingsControllers _fields;
  SetupStep _step = SetupStep.values.first;
  bool _saving = false;

  /// Which way the last step change went, for the slide direction.
  bool _forward = true;

  /// Whether the optional daily rate is still empty (spaces count as empty,
  /// as when it is saved). The button then reads "Skip for now".
  bool _rateEmpty = true;

  @override
  void initState() {
    super.initState();
    _preset = presetDraft(PlanPreset.intern, ref.read(todayProvider));
    _fields = SettingsControllers.forDraft(_preset);
    _rateEmpty = _fields.dailyRate.text.trim().isEmpty;
    _fields.dailyRate.addListener(_onRateChanged);
  }

  void _onRateChanged() {
    final empty = _fields.dailyRate.text.trim().isEmpty;
    if (empty != _rateEmpty) setState(() => _rateEmpty = empty);
  }

  /// The main button's label for [step].
  String _nextLabel(SetupStep step) {
    if (step.isLast) return 'Start planning';
    if (step == SetupStep.dailyRate && _rateEmpty) return 'Skip for now';
    return 'Next';
  }

  @override
  void dispose() {
    _fields.dailyRate.removeListener(_onRateChanged);
    _fields.dispose();
    super.dispose();
  }

  /// The domain check for everything a step asks.
  bool _stepValid(SetupStep step) {
    final input = _fields.input;
    return switch (step) {
      SetupStep.dates => input.datesOk,
      SetupStep.dailyRate => input.dailyRateOk,
      SetupStep.commute => input.perDayOk,
      SetupStep.split => input.splitOk,
      SetupStep.review => input.isValid,
    };
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _goTo(SetupStep step) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _forward = step.index > _step.index;
      _step = step;
    });
  }

  /// The previous step; on the first step, the intro slides again. They
  /// open on top of setup, so what was typed here is still here after.
  void _back() {
    if (_step.isFirst) {
      context.push(AppRoutes.setupIntro);
    } else {
      _goTo(SetupStep.values[_step.index - 1]);
    }
  }

  void _next() {
    // Shows the messages under this step's fields.
    final fieldsOk = _formKey.currentState!.validate();
    if (!fieldsOk || !_stepValid(_step)) {
      return _showSnack(ValidationMessages.fixFields);
    }
    _goTo(SetupStep.values[_step.index + 1]);
  }

  Future<void> _finish() async {
    final draft = _fields.input.toPlanDraft(_preset);
    if (draft == null) {
      // Only reachable if a step was skipped; send the user to fix it.
      _goTo(SetupStep.values.firstWhere((s) => !_stepValid(s)));
      return _showSnack(ValidationMessages.fixFields);
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(planSetupRepositoryProvider)
          .create(draft, today: ref.read(todayProvider));
    } catch (_) {
      if (mounted) _showSnack(ValidationMessages.settingsNotSaved);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _content() => switch (_step) {
    SetupStep.dates => InternshipDatesSection(
      title: null,
      framed: false,
      start: _fields.start,
      end: _fields.end,
      onStartChanged: (d) => setState(() => _fields.start = d),
      onEndChanged: (d) => setState(() => _fields.end = d),
    ),
    SetupStep.dailyRate => DailyRateSection(
      title: null,
      framed: false,
      controller: _fields.dailyRate,
      prominent: true,
    ),
    SetupStep.commute => CommuteSettingsSection(
      title: null,
      framed: false,
      fields: _fields,
    ),
    SetupStep.split => AllocationSection(
      title: null,
      framed: false,
      fields: _fields,
    ),
    // Every earlier step was checked before reaching this one.
    SetupStep.review => SetupReview(
      draft: _fields.input.toPlanDraft(_preset)!,
      onEdit: _goTo,
    ),
  };

  /// Slides the new step in from the right going forward and from the left
  /// going back; the old step leaves the other way.
  Widget _slide(Widget child, Animation<double> animation) {
    final incoming = child.key == ValueKey(_step);
    final from = (_forward == incoming) ? 1.0 : -1.0;
    return SlideTransition(
      position: Tween(
        begin: Offset(from, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: AppMotion.curve)),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = _step;
    final padding = ContentWidth.padding(context);
    return PopScope(
      // System back goes to the previous step.
      canPop: step.isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        // The body (and so the Next button at its foot) shrinks to sit above
        // the keyboard.
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  // The arrow's own 12 px inset lines its icon up with the
                  // content edge.
                  padding: EdgeInsets.fromLTRB(
                    padding.left - AppSpacing.md,
                    AppSpacing.sm,
                    padding.right,
                    0,
                  ),
                  child: SetupProgress(
                    step: step.index,
                    count: SetupStep.values.length,
                    onBack: _saving ? null : _back,
                  ),
                ),
                Expanded(
                  child: ClipRect(
                    child: AnimatedSwitcher(
                      duration: AppMotion.of(context, AppMotion.step),
                      // A new closure each build, so the step on its way out is rebuilt
                      // with the current direction.
                      transitionBuilder: (child, animation) =>
                          _slide(child, animation),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...previous, ?current],
                      ),
                      child: SingleChildScrollView(
                        key: ValueKey(step),
                        padding: padding.copyWith(
                          top: AppSpacing.xl,
                          bottom: AppSpacing.xl,
                        ),
                        child: _page(step),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: padding.copyWith(top: AppSpacing.sm),
                  child: FilledButton(
                    onPressed: _saving ? null : (step.isLast ? _finish : _next),
                    child: _saving
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_nextLabel(step)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(SetupStep step) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(step.question, style: AppTextStyles.screenTitle),
      ),
      if (step.description != null) ...[
        const SizedBox(height: AppSpacing.sm),
        Text(
          step.description!,
          style: AppTextStyles.body.copyWith(color: AppColors.mutedOnTint),
        ),
      ],
      const SizedBox(height: AppSpacing.xl),
      _content(),
    ],
  );
}
