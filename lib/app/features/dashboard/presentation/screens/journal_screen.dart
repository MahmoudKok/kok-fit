import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/presentation/logging_kind.dart';
import '../../../logging/presentation/logging_request.dart';
import '../../../logging/presentation/widgets/quick_log_actions.dart';
import '../../domain/health_records.dart';
import '../bloc/health_feed_bloc.dart';
import '../bloc/health_feed_event.dart';
import '../bloc/health_feed_state.dart';
import '../widgets/feed_status.dart';
import '../widgets/health_record_tile.dart';
import '../widgets/overview_header.dart';

class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context) => FeedDeleteFeedback(
    child: BlocBuilder<HealthFeedBloc, HealthFeedState>(
      builder: (context, state) {
        final bloc = context.read<HealthFeedBloc>();
        final date = state.date;
        final entries = state.visibleEntries.toList();
        void open(LoggingKind kind) => context.push(kind.path, extra: LoggingRequest(date: date));
        return SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(KokLayout.screenPadding),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: KokSpace.s12,
                        children: [
                          OverviewHeader(date: date, headingKey: LocaleKeys.journal_heading),
                          _JournalDateSelector(date: date, onSelected: (value) {
                            bloc.add(FeedDateSelected(value));
                          }),
                          QuickLogActions(onSelected: open),
                          KokSectionHeader(title: context.tr(LocaleKeys.journal_records)),
                          Wrap(
                            spacing: KokSpace.s8,
                            runSpacing: KokSpace.s8,
                            children: [
                              KokSelectionChip(
                                label: context.tr(LocaleKeys.journal_all_records),
                                selected: state.filter == null,
                                allowDeselect: false,
                                onSelected: (_) => bloc.add(const FeedFilterSelected(null)),
                              ),
                              for (final type in HealthRecordType.values)
                                KokSelectionChip(
                                  label: context.tr(loggingKind(type).labelKey),
                                  icon: loggingKind(type).icon,
                                  selected: state.filter == type,
                                  onSelected: (selected) => bloc.add(
                                    FeedFilterSelected(selected ? type : null),
                                  ),
                                ),
                            ],
                          ),
                          if (entries.isEmpty)
                            FeedStatus(
                              failed: state.dayFailed,
                              loading: state.day == null && !state.dayFailed,
                              emptyKey: state.filter == null ? LocaleKeys.journal_empty_day
                                  : LocaleKeys.journal_empty_filter,
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: KokLayout.screenPadding),
                    sliver: SliverList.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: KokSpace.s8),
                        child: HealthRecordTile(entry: entries[index]),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _JournalDateSelector extends StatelessWidget {
  const _JournalDateSelector({required this.date, required this.onSelected});

  final DateTime date;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final first = DateTime.utc(1);
    final last = DateTime.utc(9999, 12, 31);
    return KokSurfaceCard(
      padding: const EdgeInsets.all(KokSpace.s8),
      child: Row(
        children: [
          KokIconButton(
            icon: KokIconRole.back,
            label: context.tr(LocaleKeys.journal_previous_day),
            onPressed: date.isAfter(first) ? () => onSelected(date.subtract(const Duration(days: 1))) : null,
          ),
          Expanded(
            child: KokButton(
              label: DateFormat.yMMMd(context.locale.toLanguageTag()).format(date),
              icon: KokIconRole.calendar,
              variant: KokButtonVariant.text,
              onPressed: () async {
                final selected = await showDatePicker(
                  context: context,
                  initialDate: DateTime(date.year, date.month, date.day),
                  firstDate: DateTime(1),
                  lastDate: DateTime(9999, 12, 31),
                );
                if (selected != null && context.mounted) onSelected(selected);
              },
            ),
          ),
          KokIconButton(
            icon: KokIconRole.forward,
            label: context.tr(LocaleKeys.journal_next_day),
            onPressed: date.isBefore(last) ? () => onSelected(date.add(const Duration(days: 1))) : null,
          ),
        ],
      ),
    );
  }
}
