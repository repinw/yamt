// Source: F1 and F7 of lib/core/theme/CRITERIA.md (issue #1021), the parts
// added after the phone test of 2026-12-29: "Was fehlt?", "Packungsgröße" and
// the Vorrat search are as high as the buttons beside them, and an empty
// barcode is seen as missing.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/core/widgets/text_voice_search_bar/text_voice_search_bar.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_view_preferences.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_list_top_controls_sliver.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/manual_product_photo_state.dart';
import 'package:yamt/features/product_search_hub/presentation/models/manual_product_form_field.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/manual_product_search_form/manual_product_editor_header.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/manual_product_search_form/manual_product_photo_section.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_tray_input.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_voice_search_service.dart';
import 'acceptance_harness.dart';

/// The filled box of a field, which can be smaller than the field itself.
Rect _box(WidgetTester tester, Finder field) => tester.getRect(
  find.descendant(
    of: find.descendant(of: field, matching: find.byType(InputDecorator)),
    // The icons inside a field paint too; only the border has this painter.
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          '${widget.foregroundPainter.runtimeType}' == '_InputBorderPainter',
    ),
  ),
);

InputBorder? _line(WidgetTester tester, Finder field) => tester
    .widget<InputDecorator>(
      find.descendant(of: field, matching: find.byType(InputDecorator)),
    )
    .decoration
    .enabledBorder;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('F1: "Was fehlt?" is as high as the button beside it, its text '
      'level with the middle', (tester) async {
    final text = TextEditingController();
    final focus = FocusNode();
    addTearDown(text.dispose);
    addTearDown(focus.dispose);
    await pumpGerman(
      tester,
      ShoppingTrayInput(
        controller: text,
        focusNode: focus,
        isTyping: false,
        onChanged: (_) {},
        onSubmit: () {},
        onImport: () {},
      ),
    );

    final field = _box(tester, find.byKey(ShoppingListPageKeys.trayInput));
    final button = tester.getRect(
      find.byKey(ShoppingListPageKeys.importButton),
    );
    expect(field.top, closeTo(button.top, 0.5));
    expect(field.bottom, closeTo(button.bottom, 0.5));
    expect(
      tester.getCenter(find.text('Was fehlt? z. B. Hack 500 g')).dy,
      closeTo(button.center.dy, 1),
    );
  });

  testWidgets('F1: the unit button of an own product is as high as '
      '"Packungsgröße" beside it', (tester) async {
    final texts = {
      for (final field in ManualProductFormField.values)
        field: TextEditingController(),
    };
    final nodes = {
      for (final field in ManualProductFormField.values) field: FocusNode(),
    };
    addTearDown(() {
      for (final text in texts.values) {
        text.dispose();
      }
      for (final node in nodes.values) {
        node.dispose();
      }
    });
    await pumpGerman(
      tester,
      ManualProductEditorHeader(
        imageUrl: null,
        texts: texts,
        focusNodes: nodes,
        weightUnit: null,
        onFieldChanged: (_, _) {},
        onFieldSubmitted: (_) {},
        onWeightUnitChanged: (_) {},
      ),
    );

    final field = _box(
      tester,
      find.byKey(ManualProductFormField.weightAmount.key),
    );
    final button = tester.getRect(
      find.descendant(
        of: find.byKey(ManualProductEditorHeader.weightUnitKey),
        matching: find.byType(Material),
      ),
    );
    expect(button.top, closeTo(field.top, 0.5));
    expect(button.bottom, closeTo(field.bottom, 0.5));
    // A grey button like "Scannen": its fill is the one of a tonal button.
    final unitFill = tester
        .widget<Material>(
          find.descendant(
            of: find.byKey(ManualProductEditorHeader.weightUnitKey),
            matching: find.byType(Material),
          ),
        )
        .color;
    expect(unitFill, AppTheme.light().colorScheme.secondaryContainer);
  });

  testWidgets('F1: "Barcode" has the line of a missing field only while it is '
      'empty', (tester) async {
    final barcode = TextEditingController();
    final focus = FocusNode();
    addTearDown(barcode.dispose);
    addTearDown(focus.dispose);
    Future<BorderSide> line({required bool hasNoBarcode}) async {
      await pumpGerman(
        tester,
        SingleChildScrollView(
          child: ManualProductPhotoSection(
            photoState: const ManualProductPhotoState(),
            barcode: barcode,
            barcodeFocusNode: focus,
            barcodeOrigin: null,
            hasNoBarcode: hasNoBarcode,
            onTakeFrontPhoto: () {},
            onTakeNutritionTablePhoto: () {},
            onBarcodeChanged: (_) {},
            onScanBarcode: () {},
            onNoBarcodeChanged: (_) {},
          ),
        ),
        theme: AppTheme.light(),
      );
      final field = find.byKey(ManualProductFormField.barcode.key);
      if (hasNoBarcode) {
        expect(tester.widget<TextField>(field).enabled, isFalse);
        return tester
            .widget<InputDecorator>(
              find.descendant(of: field, matching: find.byType(InputDecorator)),
            )
            .decoration
            .disabledBorder!
            .borderSide;
      }
      return _line(tester, field)!.borderSide;
    }

    const missing = Color(0xFFB6E21F);
    expect((await line(hasNoBarcode: false)).color, missing);
    expect((await line(hasNoBarcode: true)).color, isNot(missing));
    barcode.text = '4006381333931';
    expect((await line(hasNoBarcode: false)).color, isNot(missing));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('F7: the buttons beside the Vorrat search are as high as the '
        'field at text size $scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final text = TextEditingController();
      addTearDown(text.dispose);
      await pumpGerman(
        tester,
        Builder(
          builder: (context) => CustomScrollView(
            slivers: [
              InventoryListTopControlsSliver(
                showSearch: true,
                searchController: text,
                enabled: true,
                onSearchChanged: (_) {},
                onShowSort: () {},
                viewMode: InventoryListViewMode.list,
                onToggleViewMode: () {},
                voiceSearchService: FakeVoiceSearchService(),
                voiceSearchController: TextVoiceSearchController(),
                l10n: AppLocalizations.of(context)!,
              ),
            ],
          ),
        ),
      );

      final field = _box(
        tester,
        find.byKey(const Key('inventory_list_search_field')),
      );
      expect(field.height, scale == 1 ? closeTo(52, 0.5) : greaterThan(60));
      for (final key in [
        'inventory_list_sort_button',
        'inventory_list_view_mode_button',
      ]) {
        final button = tester.getRect(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(Material),
          ),
        );
        expect(button.top, closeTo(field.top, 0.5), reason: key);
        expect(button.bottom, closeTo(field.bottom, 0.5), reason: key);
        expect(button.width, 52, reason: key);
      }
    });
  }
}
