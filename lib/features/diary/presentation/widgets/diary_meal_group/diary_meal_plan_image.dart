import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/data/item_icon_repository.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/initial_of.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_dashed_frame_painter.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';

/// A plan in the image row: a small pale picture inside a dashed frame in the
/// plan colour. When no photo can be shown (none, stored on another phone, or
/// failed to load), its drawn icon stands there, else the first letter of its
/// name in the plan colour.
class DiaryMealPlanImage extends ConsumerStatefulWidget {
  /// Creates the image of [plan].
  const new({required this.plan, super.key});

  /// The planned entry.
  final DiaryMealEntry plan;

  @override
  ConsumerState<DiaryMealPlanImage> createState() => _DiaryMealPlanImageState();
}

class _DiaryMealPlanImageState extends ConsumerState<DiaryMealPlanImage> {
  var _failed = false;

  @override
  void didUpdateWidget(DiaryMealPlanImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final plan = widget.plan;
    final old = oldWidget.plan;
    if (plan.id != old.id ||
        plan.imageUrl != old.imageUrl ||
        plan.imageAssetId != old.imageAssetId) {
      _failed = false;
    }
  }

  void _onFailed() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_failed) {
        setState(() => _failed = true);
      }
    });
  }

  Widget? _picture() {
    final plan = widget.plan;
    final imageRef = maybeLocalImageAssetRef(plan.imageAssetId);
    final bytes = imageRef == null
        ? null
        : ref.watch(localImageBytesProvider(imageRef)).asData?.value;
    final imageUrl = plan.imageUrl;
    if (bytes != null) {
      return Image.memory(bytes, fit: BoxFit.cover);
    }
    if (imageUrl == null || _failed) {
      return _drawing();
    }
    return AppCachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) {
        _onFailed();
        return const SizedBox.shrink();
      },
    );
  }

  /// The drawn icon once its drawing is there, else null: until then the
  /// letter stands in the plan colour, never a grey one.
  Widget? _drawing() {
    final plan = widget.plan;
    final icon = plan.icon?.name;
    if (icon == null) return null;
    final isThere = ref.watch(
      itemIconDrawingsProvider.select(
        (drawings) => drawings.value?.containsKey(icon) ?? false,
      ),
    );
    return isThere
        ? AppItemPicture(name: plan.name, icon: icon, iconRadius: AppRadius.sm)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.plan;
    final color = FoodLabelColors.of(context).plan;
    final picture = _picture();
    return SizedBox.square(
      key: DiaryMealBarKeys.image(plan.id),
      dimension: AppMealView.thumbSize,
      child: CustomPaint(
        key: DiaryMealBarKeys.imageFrame(plan.id),
        painter: DiaryDashedFramePainter(color: color, radius: AppRadius.sm),
        child: Center(
          // A plan is pale and small inside its frame: it is not eaten yet.
          child: picture != null
              ? Opacity(
                  opacity: AppMealView.planPictureOpacity,
                  child: SizedBox.square(
                    key: DiaryMealBarKeys.imagePicture(plan.id),
                    dimension: AppMealView.planPictureSize,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: picture,
                    ),
                  ),
                )
              // Where large text does not fit inside the dashes, the letter
              // gets smaller.
              : Padding(
                  key: DiaryMealBarKeys.imageLetter(plan.id),
                  padding: const EdgeInsets.all(AppGraphit.dashedFrameWidth),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      initialOf(plan.name),
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: color),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
