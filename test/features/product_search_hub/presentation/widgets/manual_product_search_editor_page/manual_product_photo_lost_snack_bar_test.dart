import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/manual_product_photo_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/manual_product_photo_state.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/manual_product_search_editor_page/manual_product_search_editor_support.dart';
import 'package:yamt/l10n/app_localizations.dart';

class _FakePhotos extends Fake implements ManualProductPhotoController {
  new(this.pending);

  final Completer<ManualProductPhotoOutcome> pending;

  @override
  Future<ManualProductPhotoOutcome> takeFrontPhoto() => pending.future;

  @override
  Future<ManualProductPhotoOutcome> takeNutritionTablePhoto() =>
      pending.future;
}

typedef _Take =
    Future<void> Function({
      required ManualProductPhotoController photos,
      required BuildContext context,
      required void Function(String message, {AppSnackBarAction? action})
      onShowSnackBar,
    });

void main() {
  final takers = <String, _Take>{
    'front photo': takeEditorFrontPhoto,
    'nutrition table photo': takeEditorNutritionTablePhoto,
  };

  for (final entry in takers.entries) {
    for (final pageGone in [false, true]) {
      testWidgets(
        '#764: lost ${entry.key} shows the error snack bar'
        '${pageGone ? ' after the page is gone' : ''}',
        (tester) async {
          final pageShown = ValueNotifier(true);
          addTearDown(pageShown.dispose);
          final pending = Completer<ManualProductPhotoOutcome>();
          var routed = <String>[];
          Future<void>? running;

          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('de'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: ValueListenableBuilder<bool>(
                  valueListenable: pageShown,
                  builder: (context, shown, _) => shown
                      ? Builder(
                          builder: (context) {
                            running ??= entry.value(
                              photos: _FakePhotos(pending),
                              context: context,
                              onShowSnackBar: (message, {action}) =>
                                  routed = [...routed, message],
                            );
                            return const SizedBox.shrink();
                          },
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          );

          if (pageGone) {
            pageShown.value = false;
            await tester.pump();
          }
          pending.complete(ManualProductPhotoOutcome.photoLost);
          await running;
          await tester.pump();

          final l10n = await AppLocalizations.delegate.load(
            const Locale('de'),
          );
          expect(find.text(l10n.productEditorPhotoLost), findsOneWidget);
          expect(routed, isEmpty);
        },
      );
    }
  }
}
