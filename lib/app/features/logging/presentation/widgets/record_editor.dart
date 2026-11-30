import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_feedback.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../domain/record_time.dart';
import '../bloc/record_editor_bloc.dart';
import '../bloc/record_editor_event.dart';
import '../bloc/record_editor_state.dart';

String recordIssueKey(RecordIssue issue) => switch (issue) {
  RecordIssue.invalid => LocaleKeys.log_invalid,
  RecordIssue.missing => LocaleKeys.log_missing,
  RecordIssue.storage => LocaleKeys.log_storage_error,
};

class RecordEditor<D, R> extends StatelessWidget {
  const RecordEditor({
    super.key,
    required this.create,
    required this.builder,
    required this.onComplete,
    required this.onSaving,
  });

  final RecordEditorBloc<D, R> Function() create;
  final Widget Function(BuildContext, RecordEditorState<R>) builder;
  final VoidCallback onComplete;
  final ValueChanged<bool> onSaving;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => create(),
    child: BlocConsumer<RecordEditorBloc<D, R>, RecordEditorState<R>>(
      listener: (context, state) {
        onSaving(state.saving);
        if (state.complete) onComplete();
      },
      builder: (context, state) {
        if (state.loading) {
          return Center(child: KokStateView(
            kind: KokStateKind.loading,
            title: context.tr(LocaleKeys.kok_loading),
          ));
        }
        final bloc = context.read<RecordEditorBloc<D, R>>();
        if (bloc.id != null && state.record == null) {
          return Center(child: KokStateView(
            kind: KokStateKind.error,
            title: context.tr(recordIssueKey(state.issue ?? RecordIssue.storage)),
            action: KokButton(
              label: context.tr(LocaleKeys.log_retry),
              onPressed: () => bloc.add(EditorOpened<D>()),
            ),
          ));
        }
        return builder(context, state);
      },
    ),
  );
}

class RecordEditorActions<D, R> extends StatelessWidget {
  const RecordEditorActions({
    super.key, required this.state, this.onSave, this.showSave = true,
  });

  final RecordEditorState<R> state;
  final VoidCallback? onSave;
  final bool showSave;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RecordEditorBloc<D, R>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KokSpace.s8,
      children: [
        if (state.issue case final issue?)
          Semantics(
            liveRegion: true,
            child: Text(
              context.tr(recordIssueKey(issue)),
              style: TextStyle(color: KokColors.of(context).error),
            ),
          ),
        if (showSave)
          KokButton(
            label: context.tr(LocaleKeys.log_save),
            loading: state.saving,
            onPressed: onSave,
          ),
        if (bloc.id != null)
          KokButton(
            label: context.tr(LocaleKeys.log_delete),
            variant: KokButtonVariant.text,
            onPressed: state.saving ? null : () async {
              final confirmed = await KokDialog.show<bool>(
                context,
                title: context.tr(LocaleKeys.log_delete),
                body: (context) => Text(context.tr(LocaleKeys.log_delete_question)),
                actions: (dialog) => [
                  KokButton(
                    label: dialog.tr(LocaleKeys.kok_close),
                    variant: KokButtonVariant.text,
                    onPressed: () => Navigator.of(dialog).pop(false),
                  ),
                  KokButton(
                    label: dialog.tr(LocaleKeys.log_delete),
                    onPressed: () => Navigator.of(dialog).pop(true),
                  ),
                ],
              );
              if (confirmed == true && context.mounted) bloc.add(EditorDeleted<D>());
            },
          ),
      ],
    );
  }
}
