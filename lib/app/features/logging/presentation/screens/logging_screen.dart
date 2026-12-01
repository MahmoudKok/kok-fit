import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../logging_kind.dart';
import '../logging_request.dart';

typedef LoggingEditorBuilder = Widget Function(
  LoggingKind kind,
  LoggingRequest request,
  VoidCallback onComplete,
  ValueChanged<bool> onSaving,
);

typedef LoggingAppBarActions = List<Widget> Function(
  BuildContext context,
  LoggingKind kind,
  LoggingRequest request,
  bool saving,
);

class LoggingScreen extends StatefulWidget {
  const LoggingScreen({
    super.key,
    required this.kind,
    required this.request,
    required this.buildEditor,
    this.actions,
  });

  final LoggingKind kind;
  final LoggingRequest request;
  final LoggingEditorBuilder buildEditor;
  final LoggingAppBarActions? actions;

  @override
  State<LoggingScreen> createState() => _LoggingScreenState();
}

class _LoggingScreenState extends State<LoggingScreen> {
  late LoggingKind _kind = widget.kind;
  late final _visited = <LoggingKind>{widget.kind};
  bool _saving = false;

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(
        title: Text(context.tr(widget.request.id == null ? _kind.actionKey : LocaleKeys.log_edit)),
        leading: Center(child: KokIconButton(
          icon: KokIconRole.close,
          label: context.tr(LocaleKeys.kok_close),
          onPressed: _saving ? null : _close,
        )),
        actions: widget.actions?.call(context, _kind, widget.request, _saving),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                if (widget.request.id == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: KokLayout.screenPadding),
                    child: KokSegmentedControl<LoggingKind>(
                      labels: {for (final option in LoggingKind.values) option: context.tr(option.labelKey)},
                      value: _kind,
                      onChanged: _saving ? null : (option) {
                        if (_saving) return;
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _kind = option;
                          _visited.add(option);
                        });
                      },
                    ),
                  ),
                Expanded(
                  child: IndexedStack(
                    index: _kind.index,
                    sizing: StackFit.expand,
                    children: [
                      for (final kind in LoggingKind.values)
                        if (_visited.contains(kind))
                          ExcludeFocus(
                            excluding: kind != _kind,
                            child: widget.buildEditor(
                              kind,
                              widget.request,
                              _close,
                              (value) {
                                if (_saving != value) setState(() => _saving = value);
                              },
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
