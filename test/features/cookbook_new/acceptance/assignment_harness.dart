// Shared setup of the Z tests (AI assignment of symbols and steps). It adds
// to acceptance_harness.dart what only the Z criteria need: the fake AI
// client behind recipeAssignmentTemplateClientProvider, the notice listener
// that the real app puts above its pages, and the controller that fills in
// the assignment. These names come from the build plan ("Namen für Tests");
// until the builder adds them, every file that imports this one does not
// compile, and that is the red of the Z files.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/local_image_store.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_assignments_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_assignment_listener.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';

import '../../../helpers/fake_connectivity.dart';
import '../../../helpers/fake_recipe_assignment_client.dart';
import 'acceptance_harness.dart';
import 'picture_fakes.dart' show fakeImageGeneratorOverride;

export '../../../helpers/fake_recipe_assignment_client.dart';
export 'acceptance_harness.dart';

/// The household of a Z test with the fake AI of the assignment on top.
class AssignmentAcceptance {
  new _(this.app, this.ai);

  /// Opens the household with [recipes] in the Kochbuch.
  static Future<AssignmentAcceptance> open({
    List<PreparedMeal> recipes = const [],
    List<InventoryItem> stock = const [],
  }) async {
    final app = await CookbookAcceptance.open(recipes: recipes, stock: stock);
    final ai = FakeRecipeAssignmentClient();
    final acceptance = AssignmentAcceptance._(app, ai);
    app
      ..extraOverrides = [
        // The sweep waits for the update status.
        appUpdateStatusProvider.overrideWith(
          (ref) => Stream.value(const AppUpToDate()),
        ),
        // The listener also starts the AI pictures, which wait for the network.
        connectivityProvider.overrideWithValue(FakeConnectivity()),
        recipeAssignmentTemplateClientProvider.overrideWithValue(ai.request),
        preparedMealImagePickerProvider.overrideWithValue(_FakeImagePicker()),
        localImageStoreProvider.overrideWithValue(_MemoryImageStore()),
        fakeImageGeneratorOverride(),
      ]
      ..appBuilder = ((context, child) =>
          RecipeAssignmentListener(child: child!))
      // The app starts the controller that asks for what is missing; a test
      // that starts the app starts it here.
      ..onStarted = (container) {
        container.listen(recipeAssignmentsControllerProvider, (_, _) {});
      };
    return acceptance;
  }

  /// The household and the app.
  final CookbookAcceptance app;

  /// The AI of the assignment.
  final FakeRecipeAssignmentClient ai;

  /// The saved recipe [id] as the Kochbuch holds it now.
  PreparedMeal recipe(String id) =>
      app.templates.templates.firstWhere((recipe) => recipe.id == id);

  /// The assignment of the saved recipe [id], or `null`.
  RecipeAiAssignment? assignment(String id) => recipe(id).recipeAiAssignment;

  /// The key of the notice that the AI did not answer.
  Finder get notice => find.byKey(RecipeAssignmentListener.noticeKey);
}

/// An answer that gives line `i` the symbol `symbols[i]` and uses `uses` per
/// step (`(line, mention)` pairs).
Map<String, Object?> Function(Map<String, Object?>) answerWith({
  required List<String> symbols,
  List<List<(int, String)>> uses = const [],
}) =>
    (inputs) => {
      'lines': [
        for (final symbol in symbols) {'symbol': symbol},
      ],
      'steps': [
        for (var i = 0; i < (inputs['steps']! as List).length; i++)
          {
            'lines': [
              for (final (line, mention)
                  in i < uses.length ? uses[i] : const <(int, String)>[])
                {'line': line, 'mention': mention},
            ],
          },
      ],
    };

/// An answer that gives every line the symbol [symbol] and no step a line.
Map<String, Object?> Function(Map<String, Object?>) allSymbols(String symbol) =>
    (inputs) => {
      'lines': [
        for (final _ in inputs['lines']! as List) {'symbol': symbol},
      ],
      'steps': [
        for (final _ in inputs['steps']! as List) {'lines': <Object?>[]},
      ],
    };

/// A photo picker that always takes the same picture from the files.
class _FakeImagePicker implements PreparedMealImagePicker {
  @override
  bool get supportsCamera => false;

  @override
  Future<Uint8List?> pickFromCamera() async => null;

  @override
  Future<Uint8List?> pickFromFile() async => Uint8List.fromList([1, 2, 3]);
}

class _MemoryImageStore implements LocalImageStore {
  final _bytes = <LocalImageRef, Uint8List>{};

  @override
  Future<void> saveBytes({
    required LocalImageRef imageRef,
    required Uint8List bytes,
  }) async => _bytes[imageRef] = bytes;

  @override
  Future<Uint8List?> readBytes(LocalImageRef imageRef) async =>
      _bytes[imageRef];

  @override
  Future<void> deleteImage(LocalImageRef imageRef) async =>
      _bytes.remove(imageRef);

  @override
  Future<void> copyImage({
    required LocalImageRef sourceRef,
    required LocalImageRef targetRef,
  }) async {
    final bytes = _bytes[sourceRef];
    if (bytes != null) _bytes[targetRef] = bytes;
  }
}
