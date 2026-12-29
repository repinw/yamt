import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:feedback_admin/src/access.dart';
import 'package:feedback_admin/src/admin_app.dart';
import 'package:feedback_admin/src/firebase_options.dart';
import 'package:feedback_admin/src/report_store.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/widgets.dart';

const _siteKey = String.fromEnvironment(
  'FIREBASE_APP_CHECK_WEB_RECAPTCHA_SITE_KEY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseWebOptions);
  if (_siteKey.isNotEmpty) {
    await FirebaseAppCheck.instance.activate(
      providerWeb: ReCaptchaV3Provider(_siteKey),
    );
  }
  runApp(
    AdminApp(
      gate: FirebaseAccessGate(FirebaseAuth.instance),
      store: ReportStore(
        firestore: FirebaseFirestore.instance,
        pictureUrl: (path) =>
            FirebaseStorage.instance.ref(path).getDownloadURL(),
      ),
    ),
  );
}
