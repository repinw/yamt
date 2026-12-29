# Feedback admin

The web app where the developer reads the Meldungen that users send from the
app, sets their state, and answers. Its criteria are W1 to W6 in
`lib/features/feedback/CRITERIA.md`.

It is a package of its own, so the app does not carry it. Access needs a
Google account with the custom claim `admin: true`; `firestore.rules` and
`storage.rules` enforce it, not this page.

```bash
cd tools/feedback_admin
flutter test
flutter run -d chrome
flutter build web
```

The build lands in `build/web`, which `firebase.json` names for Hosting. The headers
there leave out `/__/`, because the Google sign-in frames a page below it. With
App Check enforced for Firestore or Storage, build with
`--dart-define=FIREBASE_APP_CHECK_WEB_RECAPTCHA_SITE_KEY=<key>`.
