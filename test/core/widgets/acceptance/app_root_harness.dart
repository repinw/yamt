// Starts the REAL app root `YAMT` (lib/app.dart) over the household of
// icon_choice_harness.dart, so that a test proves the wiring of the app root
// and not a copy of it. Only the data layer, the icon server and the platform
// are faked; the router is the real route tree. A test may change the signed-in
// account while the app runs.
import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/app.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/device/device_force.dart';
import 'package:yamt/core/router/app_route_definitions.dart';
import 'package:yamt/core/router/app_route_observer.dart';
import 'package:yamt/core/router/app_router.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/fake_signed_in_user.dart';
import 'icon_choice_harness.dart';

class _SwitchingAuth extends Fake implements FirebaseAuth {
  @override
  User? currentUser;
}

/// The phone that runs the real app root.
class AppRootPhone {
  new _(this.container, this._auth, this._users);

  /// The container of the app.
  final ProviderContainer container;

  final _SwitchingAuth _auth;
  final StreamController<User?> _users;

  /// Puts [items] into the household's Vorrat through the real repository
  /// of the running app (once the app holds the household key).
  Future<void> addVorrat(WidgetTester tester, List<InventoryItem> items) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 100; i++) {
        if (container.read(householdCipherProvider) != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await container.read(inventoryItemRepositoryProvider).appendAll(items);
    });
    await settle(tester);
  }

  /// Another account signs in on this phone (`null`: signs out).
  Future<void> signInAs(WidgetTester tester, String? uid) async {
    final user = uid == null ? null : FakeSignedInUser(uid);
    _auth.currentUser = user;
    _users.add(user);
    await settle(tester);
  }
}

/// Starts `YAMT` for the member [uid] of [world] at [location]. [extra] are
/// further overrides (they win over the household's).
Future<AppRootPhone> startAppRoot(
  WidgetTester tester,
  IconWorld world, {
  String uid = 'user-1',
  String location = AppRoutes.homeInventory,
  List<Override> extra = const [],
}) async {
  tester.view
    ..physicalSize = const Size(1200, 2600)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger
    ..setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    )
    ..setMockMethodCallHandler(
      const MethodChannel('de.yamt.app/theme_mode'),
      (call) async => null,
    )
    // The streams of the platform that the app root listens to.
    ..setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
      (call) async => null,
    )
    ..setMockMethodCallHandler(
      const MethodChannel('file_share_intent/events-media'),
      (call) async => null,
    );
  final auth = _SwitchingAuth()..currentUser = FakeSignedInUser(uid);
  final users = StreamController<User?>()..add(FakeSignedInUser(uid));
  addTearDown(users.close);
  world.navigatorKey = GlobalKey<NavigatorState>();
  final observer = RouteObserver<ModalRoute<void>>();
  final container = ProviderContainer(
    overrides: [
      ...world.overridesFor(uid, withAuth: false),
      authStateChangesProvider.overrideWith((ref) => users.stream),
      // Tests have no motion sensor.
      deviceForceProvider.overrideWithValue(const Stream.empty()),
      firebaseAuthProvider.overrideWithValue(auth),
      navigatorKeyProvider.overrideWithValue(world.navigatorKey),
      appRouteObserverProvider.overrideWithValue(observer),
      appRouterProvider.overrideWith(
        (ref) => GoRouter(
          navigatorKey: world.navigatorKey,
          observers: [observer],
          initialLocation: location,
          routes: buildAppRoutes(ref),
        ),
      ),
      ...extra,
    ],
  );
  addTearDown(container.dispose);
  world
    ..container = container
    ..router = container.read(appRouterProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      key: UniqueKey(),
      container: container,
      child: const YAMT(),
    ),
  );
  await settle(tester);
  return AppRootPhone._(container, auth, users);
}
