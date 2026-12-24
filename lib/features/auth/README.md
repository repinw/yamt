# Auth Feature

## Ownership

Auth owns:

- Firebase authentication access and auth-state providers.
- Email and Google sign-in controllers. There is no registration form:
  the guest account is created when onboarding finishes, not here, and
  becomes a real account when the user links it in the account settings.
- Persisted user profile model and Firestore profile document normalization.
- Auth entry pages and auth-specific presentation widgets.
- The per-user data key that encrypts private health data in Firestore, its
  recovery-key backup, and the pages that show or ask for the recovery key.
  Guests keep the key only on the device. A real account also stores the key,
  wrapped with the recovery key, in `users/{uid}/private/data_key`, and backs
  up the recovery key with the platform (`lib/core/device/key_backup.dart`:
  Google Block Store; iOS syncs through the iCloud Keychain instead).
- The list of private collections that the data key encrypts, used to delete
  them when a user starts fresh.

Auth does not own:

- Household membership workflows beyond exposing the current profile and profile
  document helpers.
- Settings account management UI beyond reusable auth controllers and error
  message mapping.
- App routing decisions.

## Public Edge

Other features may import these concrete files directly:

- `data/auth_service.dart` for `firebaseAuthProvider`,
  `authStateChangesProvider`, and `userProfileProvider`.
- `userProfileProvider` loads the profile again only when the account
  changes (uid, email, name, anonymous), not with every new sign-in token of
  Firebase: while it loads, no household is known and every list reads empty. A
  failed load tries again with the next `User`; a loaded profile stays.
- `data/auth_repository.dart` for tests and auth-owned controller overrides.
- `data/user_profile_dto.dart` for features that read user profile
  documents from Firestore.
- `domain/user_profile.dart` for profile-aware UI and household member lists.
- `presentation/controllers/google_auth_controller.dart` for account-linking
  flows.
- `presentation/auth_error_message_mapper.dart` for auth error messages.
- `application/session_sign_out_service.dart` for `sessionSignOutServiceProvider`,
  which pauses the Firestore-backed streams and signs out (account settings,
  load-failed gate).
- `presentation/welcome_page.dart` for app routing.
- `data/user_data_key_session.dart` for `userDataCipherProvider`, which
  repositories of private data watch, and `userDataKeySessionProvider` for the
  app routing gate.
- `data/user_data_key_repository.dart` for deleting the local keys when an
  account is deleted.
- `presentation/data_key_page.dart` and `presentation/recovery_key_page.dart`
  for app routing.
- `presentation/widgets/recovery_key_tile.dart` for the account settings.

Widgets under `presentation/widgets/` are auth presentation internals unless a
test imports them directly.

## Providers

- `data/auth_service.dart`
  - `firebaseAuthProvider`
  - `authStateChangesProvider`
  - `userProfileProvider`
- `data/auth_repository.dart`
  - `authRepositoryProvider`
- `data/google_sign_in_provider.dart`
  - `googleSignInProvider`
- `presentation/auth_error_message_mapper.dart`
  - `authErrorMessageMapperProvider`
- `presentation/controllers/auth_form_controller.dart`
  - `authFormControllerProvider`
- `presentation/controllers/google_auth_controller.dart`
  - `googleAuthControllerProvider`

## Accepted Dependencies

- `core` for Firebase infrastructure, preferences, app theme controllers, and
  reusable UI primitives.
- `features/shared` for shared credential-form widgets and layout constants.
- `settings` may use auth providers/controllers for account-linking actions.
- `household` may use `UserProfile`, profile decoding helpers, and auth state to
  scope household membership.
- `inventory`, `calories`, `shoppinglist`, `kitchen_utensils`, `activity`,
  `diary`, and `onboarding` may use auth state to scope user-owned data.

## Tests

Auth tests live under `test/features/auth/` with the same broad layer split as
the feature:

- `data/`
- `presentation/`
- `presentation/controllers/`
- `presentation/widgets/`

Shared credential-form widget tests live under `test/features/shared/widgets/`.

## Migration Notes

Auth was migrated from the legacy feature-level `provider/` and `widgets/`
folders into the architecture layers. Do not add new auth files to those legacy
folders.
