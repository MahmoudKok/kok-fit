import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../domain/analytics_period.dart';

typedef ChartSample = ({int day, double? value, double? trend, String description});
typedef ChartReference = ({int start, int end, double value});

/// Draws observations against calendar position. Missing days leave gaps.
class PeriodChart extends StatefulWidget {
  const PeriodChart({
    super.key, required this.period, required this.samples, required this.color,
    required this.axisLabel, required this.bars, this.references = const [],
  });
  final AnalyticsPeriod period;
  final List<ChartSample> samples;
  final List<ChartReference> references;
  final Color color;
  final String Function(num) axisLabel;
  final bool bars;

  @override
  State<PeriodChart> createState() => _PeriodChartState();
}

class _PeriodChartState extends State<PeriodChart> {
  int? _index;

  @override
  void didUpdateWidget(PeriodChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.period != oldWidget.period) _index = null;
  }

  @override
  Widget build(BuildContext context) {
    final samples = widget.samples;
    final values = [
      for (final sample in samples) ...[?sample.value, ?sample.trend],
      for (final reference in widget.references) reference.value,
      if (widget.bars) 0.0,
    ];
    if (values.isEmpty || (samples.isEmpty && widget.references.isEmpty)) {
      return Text(context.tr(LocaleKeys.progress_no_samples));
    }
    final min = values.reduce(math.min);
    final max = values.reduce(math.max);
    final lower = min == max && !widget.bars ? min - 1 : min;
    final upper = min == max ? max + 1 : max;
    final colors = KokColors.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final index = samples.isEmpty ? null : (_index ?? samples.length - 1).clamp(0, samples.length - 1).toInt();
    final selected = index == null ? null : samples[index];
    final date = DateFormat.MMMd(context.locale.toLanguageTag());

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(widget.axisLabel(upper), style: Theme.of(context).textTheme.labelSmall),
      LayoutBuilder(builder: (context, constraints) {
        void inspect(double offset) {
          if (samples.isEmpty) return;
          final ratio = (offset / constraints.maxWidth).clamp(0, 1).toDouble();
          final day = (rtl ? 1 - ratio : ratio) * widget.period.days - .5;
          var low = 0;
          var high = samples.length - 1;
          while (low < high) {
            final mid = (low + high) ~/ 2;
            if (samples[mid].day < day) {
              low = mid + 1;
            } else {
              high = mid;
            }
          }
          if (low > 0 && (samples[low - 1].day - day).abs() <= (samples[low].day - day).abs()) low--;
          setState(() => _index = low);
        }

        return ExcludeSemantics(child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (event) => inspect(event.localPosition.dx),
          onHorizontalDragUpdate: (event) => inspect(event.localPosition.dx),
          child: SizedBox(
            height: 148,
            width: double.infinity,
            child: CustomPaint(painter: _Plot(
              days: widget.period.days, samples: samples, references: widget.references,
              selected: selected?.day, min: lower, max: upper, rtl: rtl, bars: widget.bars,
              actual: widget.color, average: colors.weightTrend, goal: colors.weightGoal,
              grid: colors.chartGrid,
            )),
          ),
        ));
      }),
      Text(widget.axisLabel(lower), style: Theme.of(context).textTheme.labelSmall),
      Row(children: [
        Flexible(child: Text(date.format(widget.period.start))),
        if (widget.period.days > 1) ...[
          const Spacer(),
          Flexible(child: Text(date.format(widget.period.end), textAlign: TextAlign.end)),
        ],
      ]),
      if (selected != null)
        Row(children: [
          if (samples.length > 1)
            IconButton(
              tooltip: context.tr(LocaleKeys.progress_previous_sample),
              icon: const KokIcon(KokIconRole.back, size: KokIconSize.compact),
              onPressed: index! == 0 ? null : () => setState(() => _index = index! - 1),
            ),
          Expanded(child: Semantics(liveRegion: true, child: Text(selected.description,
            textAlign: TextAlign.center))),
          if (samples.length > 1)
            IconButton(
              tooltip: context.tr(LocaleKeys.progress_next_sample),
              icon: const KokIcon(KokIconRole.forward, size: KokIconSize.compact),
              onPressed: index == samples.length - 1 ? null : () => setState(() => _index = index! + 1),
            ),
        ]),
    ]);
  }
}

class _Plot extends CustomPainter {
  const _Plot({
    required this.days, required this.samples, required this.references,
    required this.selected, required this.min, required this.max, required this.rtl,
    required this.bars, required this.actual, required this.average, required this.goal,
    required this.grid,
  });
  final int days;
  final List<ChartSample> samples;
  final List<ChartReference> references;
  final int? selected;
  final double min;
  final double max;
  final bool rtl;
  final bool bars;
  final Color actual;
  final Color average;
  final Color goal;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final plot = Rect.fromLTWH(0, 4, size.width, size.height - 8);
    final step = size.width / days;
    double x(double boundary) => rtl ? size.width - boundary * step : boundary * step;
    double y(double value) => plot.bottom - plot.height * (value - min) / (max - min);
    final paint = Paint()..strokeWidth = 1;
    for (final factor in [0.0, .5, 1.0]) {
      final height = plot.top + factor * plot.height;
      canvas.drawLine(Offset(0, height), Offset(size.width, height), paint..color = grid);
    }
    for (final line in references) {
      final a = x(line.start.toDouble());
      final b = x(line.end + 1.0);
      final height = y(line.value);
      for (var left = math.min(a, b); left < math.max(a, b); left += 8) {
        canvas.drawLine(Offset(left, height), Offset(math.min(left + 4, math.max(a, b)), height),
          paint..color = goal..strokeWidth = 2);
      }
    }
    if (selected != null) {
      final selectedX = x(selected! + .5);
      canvas.drawLine(Offset(selectedX, plot.top), Offset(selectedX, plot.bottom),
        paint..color = actual.withValues(alpha: .38)..strokeWidth = 1);
    }
    void drawSeries(Color color, double? Function(ChartSample) select, {required bool drawBars}) {
      Offset? previous;
      int? previousDay;
      for (final sample in samples) {
        final value = select(sample);
        if (value == null) continue;
        final point = Offset(x(sample.day + .5), y(value));
        paint.color = color;
        paint.strokeWidth = 2;
        if (drawBars) {
          final width = math.min(20.0, step * .7);
          canvas.drawRect(Rect.fromLTRB(point.dx - width / 2, math.min(point.dy, plot.bottom - 2),
            point.dx + width / 2, plot.bottom), paint);
        } else {
          if (previous != null && previousDay == sample.day - 1) {
            canvas.drawLine(previous, point, paint);
          }
          canvas.drawCircle(point, sample.day == selected ? 4 : 2.5, paint);
        }
        previous = point;
        previousDay = sample.day;
      }
    }

    if (!bars) drawSeries(average, (sample) => sample.trend, drawBars: false);
    drawSeries(actual, (sample) => sample.value, drawBars: bars);
  }

  @override
  bool shouldRepaint(_Plot oldDelegate) => oldDelegate.days != days ||
      oldDelegate.samples != samples || oldDelegate.references != references ||
      oldDelegate.selected != selected || oldDelegate.min != min ||
      oldDelegate.max != max || oldDelegate.rtl != rtl || oldDelegate.bars != bars ||
      oldDelegate.actual != actual || oldDelegate.average != average ||
      oldDelegate.goal != goal || oldDelegate.grid != grid;
}
