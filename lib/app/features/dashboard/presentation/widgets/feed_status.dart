import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_feedback.dart';
import '../../../logging/presentation/widgets/record_editor.dart';
import '../bloc/health_feed_bloc.dart';
import '../bloc/health_feed_event.dart';
import '../bloc/health_feed_state.dart';

class FeedStatus extends StatelessWidget {
  const FeedStatus({super.key, this.failed = false, this.loading = false, this.emptyKey});

  final bool failed;
  final bool loading;
  final String? emptyKey;

  @override
  Widget build(BuildContext context) => KokStateView(
    kind: failed ? KokStateKind.error : loading ? KokStateKind.loading : KokStateKind.empty,
    title: context.tr(failed ? LocaleKeys.log_storage_error
        : loading ? LocaleKeys.kok_loading : emptyKey ?? LocaleKeys.log_empty),
    action: failed ? KokButton(
      label: context.tr(LocaleKeys.log_retry),
      onPressed: () => context.read<HealthFeedBloc>().add(const FeedRefreshRequested()),
    ) : null,
  );
}

class FeedDeleteFeedback extends StatelessWidget {
  const FeedDeleteFeedback({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<HealthFeedBloc, HealthFeedState>(
    listenWhen: (previous, current) => current.deleteIssue != null && previous.deleting,
    listener: (context, state) => KokFeedback.showToast(
      context,
      message: context.tr(recordIssueKey(state.deleteIssue!)),
      kind: KokFeedbackKind.error,
    ),
    child: child,
  );
}
