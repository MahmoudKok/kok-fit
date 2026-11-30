import 'package:flutter/material.dart';

import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/kok_tokens.dart';
import 'kok_progress.dart';
import 'kok_surfaces.dart';

enum KokFeedbackKind {
  information(KokIconRole.information, KokTone.information),
  success(KokIconRole.confirm, KokTone.success),
  warning(KokIconRole.warning, KokTone.warning),
  error(KokIconRole.error, KokTone.error);

  const KokFeedbackKind(this.icon, this.tone);

  final KokIconRole icon;
  final KokTone tone;
}

abstract final class KokFeedback {
  static void showSnackbar(
    BuildContext context, {
    required String message,
    KokFeedbackKind kind = KokFeedbackKind.information,
    ({String label, VoidCallback onPressed})? action,
  }) => _show(context, message, kind, const Duration(seconds: 4), action);

  static void showToast(
    BuildContext context, {
    required String message,
    KokFeedbackKind kind = KokFeedbackKind.information,
  }) => _show(
    context,
    message,
    kind,
    Duration(seconds: MediaQuery.accessibleNavigationOf(context) ? 6 : 2),
    null,
  );

  static void _show(
    BuildContext context,
    String message,
    KokFeedbackKind kind,
    Duration duration,
    ({String label, VoidCallback onPressed})? action,
  ) {
    final theme = Theme.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        action: action == null
            ? null
            : SnackBarAction(
                label: action.label,
                onPressed: action.onPressed,
                textColor: kind.tone.foreground(context),
                disabledTextColor: KokColors.of(context).disabledText,
              ),
        backgroundColor: kind.tone.surface(context),
        content: Row(
          children: [
            KokIcon(kind.icon, color: kind.tone.foreground(context)),
            const SizedBox(width: KokSpace.s12),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface),
              ),
            ),
          ],
        ),
      ),
      snackBarAnimationStyle: KokMotion.styleOf(context, duration: KokMotion.fast),
    );
  }
}

enum KokStateKind {
  empty(KokIconRole.empty, KokTone.neutral),
  loading(KokIconRole.loading, KokTone.information),
  error(KokIconRole.error, KokTone.error),
  success(KokIconRole.confirm, KokTone.success);

  const KokStateKind(this.icon, this.tone);

  final KokIconRole icon;
  final KokTone tone;
}

class KokStateView extends StatelessWidget {
  const KokStateView({
    super.key,
    required this.kind,
    required this.title,
    this.description,
    this.action,
  });

  final KokStateKind kind;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KokSpace.s24, horizontal: KokSpace.s16),
      child: Column(
        children: [
          if (kind == KokStateKind.loading)
            Padding(
              padding: const EdgeInsets.all(KokSpace.s12),
              child: ExcludeSemantics(
                child: KokProgress.circular(label: title, color: kind.tone.foreground(context)),
              ),
            )
          else
            KokSemanticIcon(icon: kind.icon, tone: kind.tone),
          const SizedBox(height: KokSpace.s12),
          Semantics(
            header: true,
            liveRegion: kind != KokStateKind.empty,
            child: Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
          ),
          if (description != null) ...[
            const SizedBox(height: KokSpace.s4),
            Text(
              description!,
              style: theme.textTheme.bodyMedium?.copyWith(color: KokColors.of(context).mutedText),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: KokSpace.s16), action!],
        ],
      ),
    );
  }
}
