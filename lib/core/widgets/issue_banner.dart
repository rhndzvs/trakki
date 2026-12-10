import 'package:material_ui/material_ui.dart';

import '../../domain/domain.dart';
import '../messages/issue_messages.dart';
import 'warning_banner.dart';

/// A budget issue in the alert banner style: what happened, then the next
/// step. Near-limit is a warning; everything else is an error.
class IssueBanner extends StatelessWidget {
  const IssueBanner({super.key, required this.issue});

  final BudgetIssue issue;

  @override
  Widget build(BuildContext context) {
    return WarningBanner(
      tone: issue.type == IssueType.nearLimit
          ? BannerTone.warning
          : BannerTone.error,
      message: IssueMessages.headline(issue),
      detail: IssueMessages.nextStep(issue),
    );
  }
}
