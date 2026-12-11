import 'package:material_ui/material_ui.dart';

import '../../domain/plan/plan_domain.dart';
import '../messages/issue_messages.dart';
import 'warning_banner.dart';

/// A budget issue in the alert banner style: what happened, then the next
/// step. Near-limit is a warning; everything else is an error. [result] is
/// the issue's month, which names its category.
class IssueBanner extends StatelessWidget {
  const IssueBanner({super.key, required this.issue, required this.result});

  final PlanIssue issue;
  final MonthResult result;

  @override
  Widget build(BuildContext context) {
    return WarningBanner(
      tone: issue.type == PlanIssueType.nearLimit
          ? BannerTone.warning
          : BannerTone.error,
      message: IssueMessages.headline(issue, result),
      detail: IssueMessages.nextStep(issue, result),
    );
  }
}
