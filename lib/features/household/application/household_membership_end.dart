import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart' show Ref;
import 'package:yamt/features/household/application/household_access_lost_notice.dart';
import 'package:yamt/features/household/data/household_member_repository.dart';
import 'package:yamt/features/household/data/household_repository.dart';

const _logName = 'HouseholdMembershipEnd';

/// Leaves [householdId] when the server ends the membership: a shared one
/// for the own one, with a notice; the own one for a new, empty one. It
/// watches as long as the build behind [ref] lasts.
///
/// Must only be called directly inside a provider's build method.
void leaveHouseholdWhenMembershipEnds(
  Ref ref,
  HouseholdMemberRepository members,
  HouseholdRepository households, {
  required String householdId,
  required String ownHouseholdId,
}) {
  final subscription = members
      .watchMembershipEnded(householdId)
      .listen(
        (_) => unawaited(
          _leaveEndedHousehold(
            households,
            ref.read(householdAccessLostNoticeProvider.notifier),
            householdId: householdId,
            ownHouseholdId: ownHouseholdId,
          ),
        ),
        onError: (Object error, StackTrace stackTrace) => log(
          'Failed to watch the membership in $householdId.',
          name: _logName,
          error: error,
          stackTrace: stackTrace,
        ),
      );
  ref.onDispose(() => unawaited(subscription.cancel()));
}

Future<void> _leaveEndedHousehold(
  HouseholdRepository households,
  HouseholdAccessLostNotice notice, {
  required String householdId,
  required String ownHouseholdId,
}) async {
  try {
    if (householdId == ownHouseholdId) {
      await households.replaceOwnHousehold(ownHouseholdId);
    } else {
      await households.returnToOwnHousehold(ownHouseholdId);
      notice.raiseUnlessLeft(householdId);
    }
  } on Object catch (error, stackTrace) {
    log(
      'Failed to leave $householdId after the membership ended.',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
