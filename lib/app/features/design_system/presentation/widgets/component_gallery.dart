import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_feedback.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_optional_fields.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/core/widgets/kok_progress.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';

part 'gallery_controls.dart';
part 'gallery_surfaces_feedback.dart';

class _Sample extends StatelessWidget {
  const _Sample({required this.title, required this.child, this.description});

  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: KokSpace.s12,
    children: [
      KokSectionHeader(
        title: context.tr(title),
        description: description == null ? null : context.tr(description!),
      ),
      child,
    ],
  );
}

class _SampleStack extends StatelessWidget {
  const _SampleStack({required this.children, this.panel = true});

  final List<Widget> children;
  final bool panel;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: panel ? KokSpace.s12 : KokSpace.s32,
      children: children,
    );
    return panel ? KokSurfaceCard(child: column) : column;
  }
}

class _SampleColumns extends StatelessWidget {
  const _SampleColumns({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = KokSpace.s12;
      final width = constraints.maxWidth >= 560
          ? (constraints.maxWidth - gap) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
