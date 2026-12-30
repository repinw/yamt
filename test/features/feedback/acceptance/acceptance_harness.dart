import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/device_force.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/app_version_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/core/provider/firebase_storage_provider.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/core/widgets/home_shell_menu_button.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/feedback/data/feedback_picture_picker.dart';
import 'package:yamt/features/feedback/presentation/feedback_reports_page.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_shake_listener.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_shake_question.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_sheet.dart';
import 'package:yamt/features/feedback/presentation/widgets/feedback_sheet_fields.dart';
import 'package:yamt/features/home/home_page.dart';
import 'package:yamt/features/home/presentation/widgets/home_menu_panel.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/failing_firestore.dart';
import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/memory_app_preferences.dart';

/// The color that fills the page Vorrat, and the one of Tagebuch.
const vorratColor = Color(0xFFFF0000);
const tagebuchColor = Color(0xFF0000FF);

/// The keys the criteria speak of.
final Finder sheet = find.byType(FeedbackSheet);
final Finder question = find.byType(FeedbackShakeQuestion);
final Finder textField = find.byKey(FeedbackSheetFields.textKey);
final Finder sendButton = find.byKey(FeedbackSheet.sendKey);
final Finder attachPage = find.byKey(FeedbackSheetFields.attachPageKey);
final Finder attachGallery = find.byKey(FeedbackSheetFields.attachGalleryKey);

/// A gallery picture in one [color].
Uint8List pictureOf(Color color, {int width = 60, int height = 80}) =>
    img.encodePng(
      img.fill(
        img.Image(width: width, height: height),
        color: img.ColorRgb8(
          (color.r * 255).round(),
          (color.g * 255).round(),
          (color.b * 255).round(),
        ),
      ),
    );

/// The app around the feedback feature: the real side menu and the real shake
/// listener over plain pages, with a fake server.
class FeedbackHarness {
  new _(this.tester, this.container, this.router);

  /// Pumps the app on the page [location] for the account [uid].
  ///
  /// With [size] null the app keeps the real screen of the device. A test on a
  /// device needs it as soon as the keyboard opens: the keyboard's height comes
  /// in real pixels and would fill a small fake screen.
  static Future<FeedbackHarness> pump(
    WidgetTester tester, {
    String location = AppRoutes.homeInventory,
    String uid = 'ada',
    String locale = 'de',
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size? size = const Size(420, 900),
    AppPreferences? preferences,
    FailingFirestore? firestore,
  }) async {
    if (size != null) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
    }
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final server = firestore ?? FailingFirestore();
    final storage = FakeFirebaseStorage();
    final force = StreamController<DeviceForce>.broadcast();
    addTearDown(force.close);
    late final FeedbackHarness harness;
    final user = FakeSignedInUser(uid, email: 'ada@example.test');
    final navigatorKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: location,
      routes: _routes,
    );
    addTearDown(router.dispose);
    final container = ProviderContainer(
      overrides: [
        navigatorKeyProvider.overrideWithValue(navigatorKey),
        appRouterProvider.overrideWithValue(router),
        appPreferencesProvider.overrideWithValue(
          preferences ?? MemoryAppPreferences(),
        ),
        appVersionProvider.overrideWithValue(const AsyncData('3.12.0+88')),
        firebaseAuthProvider.overrideWithValue(FakeSignedInAuth(user)),
        authStateChangesProvider.overrideWithValue(AsyncData<User?>(user)),
        userProfileProvider.overrideWithValue(const AsyncData(null)),
        firebaseFirestoreProvider.overrideWithValue(server),
        firebaseStorageProvider.overrideWithValue(storage),
        deviceForceProvider.overrideWithValue(force.stream),
        feedbackPicturePickerProvider.overrideWithValue(
          () => harness.pickPicture(),
        ),
      ],
    );
    addTearDown(container.dispose);
    harness = FeedbackHarness._(tester, container, router)
      ..firestore = server
      ..storage = storage
      .._force = force;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: Locale(locale),
          theme: ThemeData(brightness: brightness),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => FeedbackShakeListener(child: child!),
        ),
      ),
    );
    await harness.settle();
    return harness;
  }

  final WidgetTester tester;
  final ProviderContainer container;
  final GoRouter router;
  late final FailingFirestore firestore;
  late final FakeFirebaseStorage storage;
  late final StreamController<DeviceForce> _force;

  /// The time of the motion sensor.
  Duration _time = Duration.zero;

  /// What the gallery returns.
  Future<Uint8List?> Function() pickPicture = () async => null;

  /// Whether the app reads the motion sensor.
  bool get readsSensor => _force.hasListener;

  /// Lets real work (pictures, isolates) and animations finish.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  /// Waits until [finder] shows something.
  Future<void> waitFor(Finder finder) async {
    for (var i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
      await settle();
    }
    expect(finder, findsWidgets);
  }

  /// Taps [finder] and settles.
  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    // Lays the page out at its new scroll position before the tap.
    await tester.pump();
    await tester.tap(finder);
    await settle();
  }

  /// Three hard pushes within a second.
  Future<void> shake() async {
    for (var i = 0; i < 3; i++) {
      _time += const Duration(milliseconds: 200);
      _force
        ..add((force: 20, at: _time))
        ..add((force: 0, at: _time + const Duration(milliseconds: 50)));
    }
    await settle();
  }

  /// Opens the sheet by shaking.
  Future<void> openByShaking() async {
    await shake();
    await tap(find.byKey(FeedbackShakeQuestion.acceptKey));
    expect(sheet, findsOneWidget);
  }

  /// Opens the sheet from the side menu.
  Future<void> openFromMenu() async {
    await tap(find.byKey(HomeShellMenuButton.buttonKey));
    await tap(find.byKey(HomeMenuPanel.feedbackTileKey));
    expect(sheet, findsOneWidget);
  }

  /// Types [text] into the sheet.
  Future<void> type(String text) async {
    await tester.enterText(textField, text);
    await tester.pump();
  }

  /// Attaches [bytes] from the gallery.
  Future<void> attach(Uint8List bytes) async {
    pickPicture = () async => bytes;
    await tap(attachGallery);
  }

  /// The stored Meldungen.
  Future<List<Map<String, dynamic>>> stored() async => [
    for (final doc in (await firestore.collection('feedback').get()).docs)
      doc.data(),
  ];

  /// Stores a Meldung of [uid] as the server would.
  Future<void> seed(
    String id, {
    String uid = 'ada',
    int day = 1,
    String status = 'new',
    Map<String, dynamic> reply = const {},
  }) => firestore.doc('feedback/$id').set({
    'uid': uid,
    'text': 'Text $id',
    'pictures': <String>[],
    'app_version': '3.11.0',
    'platform': 'android',
    'page': '/home/inventory',
    'language': 'de',
    'created_at': DateTime(2026, 12, day),
    'status': status,
    ...reply,
  });

  /// The strings on the screen.
  AppLocalizations get l10n =>
      AppLocalizations.of(tester.element(find.byType(Navigator).first))!;
}

/// Whether the button under [finder] can be pressed.
bool isOn(WidgetTester tester, Finder finder) => tester
    .widget<ButtonStyleButton>(
      find.descendant(
        of: finder,
        matching: find.bySubtype<ButtonStyleButton>(),
        matchRoot: true,
      ),
    )
    .enabled;

Widget _page(Color color) => Scaffold(
  body: ColoredBox(
    color: color,
    child: const SizedBox.expand(
      child: Align(alignment: Alignment.topLeft, child: HomeShellMenuButton()),
    ),
  ),
);

GoRoute _route(String path, Widget page) =>
    GoRoute(path: path, builder: (_, _) => page);

final _routes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (_, _, shell) => HomePage(navigationShell: shell),
    branches: [
      for (final (path, color) in [
        (AppRoutes.homeInventory, vorratColor),
        (AppRoutes.homeDiary, tagebuchColor),
        (AppRoutes.homeInventoryTemplates, const Color(0xFF00FF00)),
        (AppRoutes.homeProgress, const Color(0xFF00FFFF)),
      ])
        StatefulShellBranch(routes: [_route(path, _page(color))]),
    ],
  ),
  _route(AppRoutes.homeFeedback, const FeedbackReportsPage()),
  for (final path in [
    AppRoutes.homeSettings,
    AppRoutes.homeRecipeEdit,
    AppRoutes.homeCook,
    AppRoutes.homeCookRun,
    AppRoutes.homeCookRunEdit,
    AppRoutes.homeFreeCooking,
    AppRoutes.welcome,
    AppRoutes.calorieGoalSetup,
    AppRoutes.updateRequired,
    AppRoutes.homeSettingsRecoveryKey,
  ])
    _route(path, const Scaffold()),
];
