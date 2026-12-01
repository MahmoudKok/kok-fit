import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../generated/locale_keys.g.dart';
import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/kok_tokens.dart';
import 'kok_button.dart';

enum KokInputKind { text, number, search, multiline }

class KokInput extends StatelessWidget {
  const KokInput({
    super.key,
    required this.label,
    this.kind = KokInputKind.text,
    this.controller,
    this.focusNode,
    this.hint,
    this.suffixText,
    this.helperText,
    this.errorText,
    this.successText,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.inputFormatters,
    this.enabled = true,
    this.autofocus = false,
    this.allowDecimals = true,
    this.allowNegative = false,
    this.multilineMaxLines = 5,
  }) : assert(multilineMaxLines >= 3);

  final String label;
  final KokInputKind kind;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? suffixText;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final bool autofocus;
  final bool allowDecimals;
  final bool allowNegative;
  final int multilineMaxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    final editingController = controller;
    final searching = kind == KokInputKind.search;
    final multiline = kind == KokInputKind.multiline;
    final showSuccess = enabled && successText != null && errorText == null;

    return TextFormField(
      controller: editingController,
      focusNode: focusNode,
      enabled: enabled,
      autofocus: autofocus,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      validator: validator,
      forceErrorText: errorText,
      inputFormatters: inputFormatters,
      minLines: multiline ? 3 : 1,
      maxLines: multiline ? multilineMaxLines : 1,
      keyboardType: switch (kind) {
        KokInputKind.number => TextInputType.numberWithOptions(
          decimal: allowDecimals,
          signed: allowNegative,
        ),
        KokInputKind.multiline => TextInputType.multiline,
        _ => TextInputType.text,
      },
      textInputAction: switch (kind) {
        KokInputKind.search => TextInputAction.search,
        KokInputKind.multiline => TextInputAction.newline,
        _ => null,
      },
      textDirection: kind == KokInputKind.number ? TextDirection.ltr : null,
      textAlign: kind == KokInputKind.number && Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.start,
      autocorrect: kind != KokInputKind.number && !searching,
      enableSuggestions: kind != KokInputKind.number && !searching,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffixText,
        suffixStyle: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        helperText: showSuccess ? null : helperText,
        helper: showSuccess
            ? Semantics(
                liveRegion: true,
                child: Row(
                  spacing: KokSpace.s4,
                  children: [
                    KokIcon(
                      KokIconRole.confirm,
                      size: KokIconSize.compact,
                      color: colors.success,
                    ),
                    Expanded(
                      child: Text(
                        successText!,
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.success),
                      ),
                    ),
                  ],
                ),
              )
            : null,
        helperMaxLines: 4,
        errorMaxLines: 4,
        enabledBorder: showSuccess
            ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(KokRadius.r16),
                borderSide: BorderSide(color: colors.success),
              )
            : null,
        prefixIcon: searching
            ? const Center(
                widthFactor: 1,
                heightFactor: 1,
                child: KokIcon(KokIconRole.search, size: KokIconSize.compact),
              )
            : null,
        suffixIcon: searching && enabled && editingController != null
            ? ValueListenableBuilder<TextEditingValue>(
                valueListenable: editingController,
                builder: (context, value, child) => value.text.isEmpty
                    ? const SizedBox.shrink()
                    : MergeSemantics(
                        child: KokIconButton(
                          icon: KokIconRole.close,
                          label: context.tr(LocaleKeys.kok_clear_search),
                          showTooltip: false,
                          onPressed: () {
                            editingController.clear();
                            onChanged?.call('');
                          },
                        ),
                      ),
              )
            : null,
      ),
    );
  }
}
