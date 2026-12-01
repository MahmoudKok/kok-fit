import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../goals/presentation/goals_screen.dart';
import '../../../logging/presentation/logging_kind.dart';
import '../../../logging/presentation/widgets/quick_log_actions.dart';
import '../bloc/health_feed_bloc.dart';
import '../bloc/health_feed_event.dart';
import '../bloc/health_feed_state.dart';
import '../widgets/feed_status.dart';
import '../widgets/health_record_tile.dart';
import '../widgets/overview_header.dart';
import '../widgets/today_summaries.dart';

class DailyOverviewScreen extends StatefulWidget {
  const DailyOverviewScreen({super.key, required this.onViewJournal});

  final VoidCallback onViewJournal;

  @override
  State<DailyOverviewScreen> createState() => _DailyOverviewScreenState();
}

class _DailyOverviewScreenState extends State<DailyOverviewScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        context.read<HealthFeedBloc>().add(const FeedRefreshRequested());
        context.read<GoalsBloc>().add(GoalsOpened());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FeedDeleteFeedback(
    child: BlocBuilder<HealthFeedBloc, HealthFeedState>(
      builder: (context, state) {
        final goals = context.watch<GoalsBloc>().state;
        final day = state.day;
        final recent = state.recent;
        final records = recent?.timeline.take(2);
        void open(LoggingKind kind) => context.push(kind.path);

        return SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(KokLayout.screenPadding),
                children: [
                  OverviewHeader(date: state.date, headingKey: LocaleKeys.today_heading),
                  const SizedBox(height: KokSpace.s16),
                  DailyCalorieHero(
                    day: day, failed: state.dayFailed, onAdd: () => open(LoggingKind.meal),
                    goals: goals, onGoals: () => context.push(goalsPath),
                  ),
                  const SizedBox(height: KokSpace.s16),
                  KokSectionHeader(title: context.tr(LocaleKeys.log_quick_heading)),
                  const SizedBox(height: KokSpace.s8),
                  QuickLogActions(onSelected: open),
                  const SizedBox(height: KokSpace.s16),
                  TodaySummaryCards(
                    day: day, recent: recent, dayFailed: state.dayFailed,
                    recentFailed: state.recentFailed, onSelected: open, goals: goals,
                  ),
                  if (state.dayFailed) const FeedStatus(failed: true),
                  const SizedBox(height: KokSpace.s16),
                  KokSectionHeader(
                    title: context.tr(LocaleKeys.today_recent_records),
                    action: KokButton(
                      label: context.tr(LocaleKeys.today_view_all),
                      variant: KokButtonVariant.text,
                      onPressed: widget.onViewJournal,
                    ),
                  ),
                  if (records == null || records.isEmpty)
                    FeedStatus(failed: state.recentFailed, loading: records == null && !state.recentFailed)
                  else
                    for (final entry in records) ...[
                      const SizedBox(height: KokSpace.s8),
                      HealthRecordTile(entry: entry, showDate: true),
                    ],
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
