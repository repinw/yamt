import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/diary/domain/diary_day_type.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Icon shown for a diary day type.
IconData diaryDayTypeIcon(DiaryDayType type) {
  return switch (type) {
    DiaryDayType.training => Icons.fitness_center_rounded,
    DiaryDayType.normal => Icons.radio_button_unchecked_rounded,
    DiaryDayType.pause => Icons.pause_rounded,
  };
}

/// Localized name of a diary day type.
String diaryDayTypeLabel(DiaryDayType type, AppLocalizations l10n) {
  return switch (type) {
    DiaryDayType.training => l10n.diaryDayTypeTraining,
    DiaryDayType.normal => l10n.diaryDayTypeNormal,
    DiaryDayType.pause => l10n.diaryDayTypePause,
  };
}

/// Short name of a diary day type, for the pressed day type button.
String diaryDayTypeShortLabel(DiaryDayType type, AppLocalizations l10n) {
  return switch (type) {
    DiaryDayType.training => l10n.diaryDayTypeTrainingShort,
    DiaryDayType.normal => l10n.diaryDayTypeNormalShort,
    DiaryDayType.pause => l10n.diaryDayTypePauseShort,
  };
}
