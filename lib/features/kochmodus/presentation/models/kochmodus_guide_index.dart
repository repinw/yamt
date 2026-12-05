import 'dart:math' show min;

import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';

/// The index in the guide of [view] of the step the guide shows: the run's
/// guide step, held at the last one. Only for a non-empty guide.
int kochmodusGuideIndex(KochmodusView view) =>
    min(view.run.guideStep, view.guide.length - 1);
