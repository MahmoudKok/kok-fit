import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/core/widgets/kok_visual_selectors.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/domain/record_time.dart';
import '../../../logging/presentation/logging_kind.dart';
import '../../../logging/presentation/logging_request.dart';
import '../../../logging/presentation/widgets/quick_log_actions.dart';
import '../../domain/health_records.dart';
import '../../domain/journal_search.dart';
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
        final entries = state.visibleEntries(categoryLabels: (entry) sync* {
          final category = journalCategory(entry);
          final localized = category == null ? null : _categoryChoice(entry.type, category.id);
          if (localized != null) yield localized.labelOf(context);
        }).toList();
        final filtering = state.filter != null || state.query.trim().isNotEmpty || state.categoryId != null;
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
                          _JournalWeekStrip(date: date, onSelected: (value) {
                            bloc.add(FeedDateSelected(value));
                          }),
                          QuickLogActions(onSelected: open, showAddBadge: false),
                          KokSectionHeader(title: context.tr(LocaleKeys.journal_records)),
                          _JournalSearchControls(state: state),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              spacing: KokSpace.s8,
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
                          ),
                          if (state.filter == HealthRecordType.meal || state.filter == HealthRecordType.activity)
                            _JournalCategoryFilter(state: state),
                          if (entries.isEmpty)
                            FeedStatus(
                              failed: state.dayFailed,
                              loading: state.day == null && !state.dayFailed,
                              emptyKey: filtering ? LocaleKeys.journal_no_results
                                  : state.range != null ? LocaleKeys.journal_empty_range : LocaleKeys.journal_empty_day,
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
                        child: HealthRecordTile(entry: entries[index], showDate: state.range != null,
                          repeatDate: date),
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

class _JournalSearchControls extends StatefulWidget {
  const _JournalSearchControls({required this.state});
  final HealthFeedState state;

  @override
  State<_JournalSearchControls> createState() => _JournalSearchControlsState();
}

class _JournalSearchControlsState extends State<_JournalSearchControls> {
  late final _search = TextEditingController(text: widget.state.query);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final bloc = context.read<HealthFeedBloc>();
    final state = widget.state;
    final initialStart = state.range == null ? state.date : parseCalendarDate(state.range!.start)!;
    final initialEnd = state.range == null ? state.date : parseCalendarDate(state.range!.end)!;
    final selected = await KokDialog.showDateRange(
      context, initialRange: DateTimeRange(start: initialStart, end: initialEnd),
    );
    if (selected != null && mounted) {
      bloc.add(FeedRangeSelected(RecordDateRange(selected.start, selected.end)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final bloc = context.read<HealthFeedBloc>();
    final date = DateFormat.yMMMd(context.locale.toLanguageTag());
    final selectedDay = date.format(state.date);
    final range = state.range;
    final scope = range == null
        ? selectedDay
        : context.tr(LocaleKeys.progress_date_range, namedArgs: {
            'start': date.format(parseCalendarDate(range.start)!),
            'end': date.format(parseCalendarDate(range.end)!),
          });
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      KokInput(
        label: context.tr(LocaleKeys.journal_search),
        kind: KokInputKind.search, controller: _search,
        onChanged: (value) => bloc.add(FeedSearchChanged(value)),
      ),
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: KokSpace.s8, children: [
        KokButton(
          label: context.tr(range == null ? LocaleKeys.journal_search_range : LocaleKeys.log_date),
          icon: KokIconRole.calendar, variant: KokButtonVariant.text, onPressed: _pickRange,
        ),
        if (range != null)
          IconButton(
            tooltip: context.tr(LocaleKeys.journal_clear_range),
            icon: const KokIcon(KokIconRole.close),
            onPressed: () => bloc.add(const FeedRangeSelected(null)),
          ),
      ]),
      Text(context.tr(LocaleKeys.journal_search_scope, namedArgs: {'dates': scope})),
      if (range != null)
        Text(context.tr(LocaleKeys.journal_log_scope, namedArgs: {'date': selectedDay}),
          style: Theme.of(context).textTheme.labelSmall),
    ]);
  }
}

KokSelectionCategory? _categoryChoice(HealthRecordType type, String id) => switch (type) {
  HealthRecordType.meal => KokMealTypeSelector.categoryFor(id),
  HealthRecordType.activity => KokActivityPicker.categoryFor(id),
  HealthRecordType.weight => null,
};

class _JournalCategoryFilter extends StatelessWidget {
  const _JournalCategoryFilter({required this.state});
  final HealthFeedState state;

  @override
  Widget build(BuildContext context) {
    final type = state.filter!;
    final selectedId = state.categoryId;
    final choices = <String, String>{};
    for (final entry in state.day?.timeline ?? const <HealthEntry>[]) {
      if (entry.type != type) continue;
      final category = journalCategory(entry);
      if (category != null) {
        choices.putIfAbsent(category.id, () => _categoryChoice(type, category.id)?.labelOf(context)
            ?? category.label);
      }
    }
    if (selectedId != null) {
      choices.putIfAbsent(selectedId, () => _categoryChoice(type, selectedId)?.labelOf(context)
          ?? context.tr(LocaleKeys.journal_selected_category));
    }
    final bloc = context.read<HealthFeedBloc>();
    return DropdownButtonFormField<String>(
      key: ValueKey((type, selectedId)),
      decoration: InputDecoration(labelText: context.tr(LocaleKeys.log_category_name)),
      initialValue: selectedId ?? '',
      isExpanded: true,
      items: [
        DropdownMenuItem(value: '', child: Text(context.tr(LocaleKeys.journal_all_categories))),
        for (final entry in choices.entries)
          DropdownMenuItem(value: entry.key, child: Text(entry.value, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: (value) => bloc.add(FeedCategorySelected(value == '' ? null : value)),
    );
  }
}

class _JournalWeekStrip extends StatelessWidget {
  const _JournalWeekStrip({required this.date, required this.onSelected});

  final DateTime date;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toLanguageTag();
    final first = DateTime.utc(1);
    final last = DateTime.utc(9999, 12, 31);
    const weekLength = DateTime.daysPerWeek;
    const week = Duration(days: weekLength);
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final offset = (date.weekday % weekLength - firstWeekday) % weekLength;
    final start = date.subtract(Duration(days: offset));
    final end = start.add(const Duration(days: weekLength - 1));
    final previous = date.subtract(week);
    final next = date.add(week);

    return KokSurfaceCard(
      padding: const EdgeInsets.all(KokSpace.s8),
      child: Column(
        spacing: KokSpace.s4,
        children: [
          Row(
            children: [
              KokIconButton(
                icon: KokIconRole.back,
                label: context.tr(LocaleKeys.journal_previous_week),
                onPressed: start.isAfter(first)
                    ? () => onSelected(previous.isBefore(first) ? first : previous)
                    : null,
              ),
              Expanded(
                child: KokButton(
                  label: DateFormat.yMMMd(locale).format(date),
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
                label: context.tr(LocaleKeys.journal_next_week),
                onPressed: end.isBefore(last)
                    ? () => onSelected(next.isAfter(last) ? last : next)
                    : null,
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
              final columns = constraints.maxWidth >= weekLength * KokSpace.s40 * scale
                  ? weekLength
                  : 4;
              final days = List<Widget>.generate(weekLength, (index) {
                final day = start.add(Duration(days: index));
                if (day.isBefore(first) || day.isAfter(last)) return const SizedBox.shrink();
                return _JournalDayButton(
                  date: day,
                  selected: day == date,
                  onPressed: () => onSelected(day),
                );
              });
              return Table(
                children: [
                  for (var row = 0; row < weekLength; row += columns)
                    TableRow(
                      children: [
                        for (var index = row; index < row + columns; index++)
                          index < days.length ? days[index] : const SizedBox.shrink(),
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _JournalDayButton extends StatelessWidget {
  const _JournalDayButton({
    required this.date,
    required this.selected,
    required this.onPressed,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toLanguageTag();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.onPrimary : scheme.onSurface;
    return Semantics(
      label: DateFormat.yMMMMEEEEd(locale).format(date),
      selected: selected,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, KokLayout.minTarget),
          padding: const EdgeInsets.symmetric(vertical: KokSpace.s8, horizontal: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KokRadius.r12)),
          backgroundColor: selected ? scheme.primary : null,
          foregroundColor: foreground,
          animationDuration: KokMotion.durationOf(context, KokMotion.fast),
          splashFactory: MediaQuery.disableAnimationsOf(context) ? NoSplash.splashFactory : null,
        ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: KokSpace.s4,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  DateFormat.E(locale).format(date),
                  style: theme.textTheme.labelSmall?.copyWith(color: foreground),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  DateFormat.d(locale).format(date),
                  style: theme.textTheme.titleSmall?.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
