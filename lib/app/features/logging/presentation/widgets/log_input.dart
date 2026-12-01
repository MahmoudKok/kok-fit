import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../src/core/widgets/kok_input.dart';

class LogInput extends StatefulWidget {
  const LogInput({
    super.key,
    required this.labelKey,
    required this.onChanged,
    this.initial,
    this.hint,
    this.suffix,
    this.kind = KokInputKind.text,
    this.enabled = true,
    this.allowDecimals = true,
  });

  final String labelKey;
  final String? initial;
  final String? hint;
  final String? suffix;
  final KokInputKind kind;
  final bool enabled;
  final bool allowDecimals;
  final ValueChanged<String> onChanged;

  @override
  State<LogInput> createState() => _LogInputState();
}

class _LogInputState extends State<LogInput> {
  late final _entry = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KokInput(
    label: context.tr(widget.labelKey),
    hint: widget.hint,
    suffixText: widget.suffix,
    controller: _entry,
    enabled: widget.enabled,
    kind: widget.kind,
    allowDecimals: widget.allowDecimals,
    onChanged: widget.onChanged,
  );
}

String? formatLogAmount(int? value, {int divisor = 1000}) {
  if (value == null) return null;
  return NumberFormat('0.###', 'en').format(value / divisor);
}
