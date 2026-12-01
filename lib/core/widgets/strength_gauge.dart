import 'package:dashed_circular_progress_bar/dashed_circular_progress_bar.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Team strength as a 270° gauge ("Example 3 – more complex progress bar"
/// from `dashed_circular_progress_bar`). [value] is out of [max] (default 100).
class StrengthGauge extends StatefulWidget {
  const StrengthGauge(this.value, {super.key, this.max = 100, this.size = 42, this.color, this.label = 'STRENGTH'});

  final double value;
  final double max;
  final double size;
  final Color? color;
  final String label;

  @override
  State<StrengthGauge> createState() => _StrengthGaugeState();
}

class _StrengthGaugeState extends State<StrengthGauge> {
  final _shown = ValueNotifier<double>(0);

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final track = AppColors.overlay;
    return Semantics(
      label: '${widget.label.toLowerCase()} ${widget.value.round()} out of ${widget.max.round()}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: DashedCircularProgressBar.aspectRatio(
          aspectRatio: 1,
          valueNotifier: _shown,
          progress: widget.value,
          maxProgress: widget.max,
          startAngle: 225,
          sweepAngle: 270,
          foregroundColor: widget.color ?? AppColors.brand,
          backgroundColor: track,
          foregroundStrokeWidth: widget.size * 0.09,
          backgroundStrokeWidth: widget.size * 0.09,
          animation: true,
          animationDuration: const Duration(milliseconds: 900),
          animationCurve: Curves.easeOutCubic,
          seekSize: widget.size * 0.065,
          seekColor: AppColors.textPrimary,
          ltr: Directionality.of(context) == TextDirection.ltr,
          child: Center(
            child: ValueListenableBuilder<double>(
              valueListenable: _shown,
              builder: (_, v, _) => Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${v.round()}',
                    style: AppText.displayM.copyWith(fontSize: widget.size * (widget.size < 60 ? 0.3 : 0.28), height: 1)),
                if (widget.size >= 60) ...[
                  const SizedBox(height: 2),
                  Text(widget.label, style: AppText.overline.tertiary.copyWith(fontSize: 8, letterSpacing: 0.6)),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
