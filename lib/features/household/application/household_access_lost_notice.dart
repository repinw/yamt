import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/auth/data/auth_service.dart';

part 'household_access_lost_notice.g.dart';

/// What the notice knows: whether the user still has to be told about the
/// loss (`raised`) and which household they are leaving on this device
/// (`leavingHouseholdId`).
typedef HouseholdAccessLostState = ({bool raised, String? leavingHouseholdId});

/// Whether the user still has to be told that the server ended their
/// membership in a shared household and the app went back to the own one.
///
/// It is raised from the loss until [acknowledge]. It starts over for every
/// account: a notice or a leave marker of the account before is dropped. A
/// household that the user leaves on this device raises no notice: the leave
/// names it with [markLeaving] first.
@Riverpod(keepAlive: true)
class HouseholdAccessLostNotice extends _$HouseholdAccessLostNotice {
  @override
  HouseholdAccessLostState build() {
    ref.watch(
      authStateChangesProvider.select((user) => user.asData?.value?.uid),
    );
    return (raised: false, leavingHouseholdId: null);
  }

  /// Names [householdId] as the household that the user leaves on this
  /// device. The leave deletes the member entry, which the server then
  /// reports as ended; that report is no loss. Set before the leave starts.
  void markLeaving(String householdId) {
    state = (raised: state.raised, leavingHouseholdId: householdId);
  }

  /// Drops the leave marker: the leave failed or the user joins a household.
  void clearLeaving() {
    state = (raised: state.raised, leavingHouseholdId: null);
  }

  /// Raises the notice for the shared household [householdId] that the server
  /// reported as ended, unless the user left it on this device.
  void raiseUnlessLeft(String householdId) {
    if (state.leavingHouseholdId == householdId) {
      clearLeaving();
      return;
    }
    state = (raised: true, leavingHouseholdId: state.leavingHouseholdId);
  }

  /// The user has seen the notice.
  void acknowledge() {
    state = (raised: false, leavingHouseholdId: state.leavingHouseholdId);
  }
}
