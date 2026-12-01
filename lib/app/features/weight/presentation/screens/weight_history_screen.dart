import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_feedback.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/core/widgets/kok_weight_ruler.dart' show KokWeightUnit;
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../logging/presentation/logging_kind.dart';
import '../../../logging/presentation/logging_request.dart';
import '../../../profile/domain/entities/personal_profile.dart';
import '../../domain/repositories/weight_repository.dart';
import '../bloc/weight_history_bloc.dart';
import '../bloc/weight_history_event.dart';
import '../bloc/weight_history_state.dart';

const weightHistoryPath = '/weight/history';

class WeightHistoryScreen extends StatelessWidget {
  const WeightHistoryScreen({super.key, required this.repository});

  final WeightRepository repository;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.tr(LocaleKeys.log_weight_history))),
    body: BlocProvider(
      create: (_) => WeightHistoryBloc(repository),
      child: BlocBuilder<WeightHistoryBloc, WeightHistoryState>(
        builder: (context, state) {
          final records = state.records;
          final locale = context.locale.toLanguageTag();
          final unit = context.select(
            (GoalsBloc bloc) => bloc.state.profile?.preferredWeightUnit,
          ) ?? ProfileWeightUnit.kilograms;
          return SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: state.loading || state.failed || records.isEmpty
                    ? KokStateView(
                        kind: state.loading ? KokStateKind.loading
                            : state.failed ? KokStateKind.error : KokStateKind.empty,
                        title: context.tr(state.loading ? LocaleKeys.kok_loading
                            : state.failed ? LocaleKeys.log_storage_error : LocaleKeys.log_empty),
                        action: state.failed ? KokButton(
                          label: context.tr(LocaleKeys.log_retry),
                          onPressed: () => context.read<WeightHistoryBloc>().add(const WeightHistoryRequested()),
                        ) : null,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(KokLayout.screenPadding),
                        itemCount: records.length,
                        separatorBuilder: (_, _) => const SizedBox(height: KokSpace.s8),
                        itemBuilder: (context, index) {
                          final entry = records[index];
                          return KokRecordListItem(
                            title: formatWeight(context, entry.draft.grams, unit),
                            icon: KokIconRole.weight,
                            tone: KokTone.weight,
                            detail: DateFormat.yMMMd(locale).add_jm().format(entry.draft.time.wallTime),
                            onTap: () => context.push(
                              LoggingKind.weight.path, extra: LoggingRequest(id: entry.id),
                            ),
                          );
                        },
                      ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

String formatWeight(BuildContext context, int grams, ProfileWeightUnit preference) {
  final prefersPounds = preference == ProfileWeightUnit.pounds;
  final unit = prefersPounds ? KokWeightUnit.pounds : KokWeightUnit.kilograms;
  return context.tr(
    LocaleKeys.weight_ruler_measurement,
    namedArgs: {
      'value': NumberFormat('#,##0.0##', context.locale.toLanguageTag())
          .format(grams / 1000 * unit.unitsPerKilogram),
      'unit': context.tr(prefersPounds ? LocaleKeys.weight_ruler_lb : LocaleKeys.weight_ruler_kg),
    },
  );
}
