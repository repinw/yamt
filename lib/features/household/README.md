# Household Feature

## Purpose

Household owns the households that share a pantry: who is a member, who
leads, which household is active, and the household key that encrypts the
shared data.

## Owns

- `households/{householdId}` with its `members`, `keys`, and `key_restores`,
  the `household_invites`, and the `householdId` and `ownHouseholdId` fields
  of the user profile.
- The household key session and the cipher that household repositories
  watch.
- The repository of the own icon choices (#967),
  `itemIconChoiceRepositoryProvider`: it holds the choices of the current
  household and of the user's private list, each sealed with its key. The app
  hands it to the icon list at the start, before any name is asked.
- Wiping and deleting the data and images of a household.
- The household page: members, invites, joining, leaving, and unlocking the
  key after a fresh start.
- The one-time hint when the server confirms that the membership in the
  shared household ended.

## Does Not Own

- The household data itself (inventory, shopping list, prepared meals,
  recipes, kitchen utensils). Those features store it under
  `households/{householdId}`.
- The user data key and the fresh start. Auth sets the pending flag that the
  household key session cleans up after.
- Account deletion.

## Public UI

- `HouseholdAccessLostListener`: wraps the app above its navigator
  (`lib/app.dart`). Shows the one-time dialog "Nicht mehr im Haushalt" on any
  screen.

## Rules

- Every user always has an own household. Joining another one pauses it,
  leaving goes back to it. A user removed from the own household gets a new,
  empty one.
- A household has exactly one admin. Whoever becomes admin replaces the admin
  in the same write.
- When the last member leaves, the Cloud Function `repairHouseholdOnMemberChange`
  deletes the household with its data. No client deletes a household: the
  rules cannot count its members. The same function names the member who
  joined first as admin when no admin is left.
- An invite lets one person in: the join deletes it in the same write.
- Without the server, the household key in the phone's copy opens the
  household. Whatever deletes, creates or replaces a key, a request or
  household data rests on server answers only (`Source.server`): the phone's
  copy answers a query "nobody" without an error. The session asks the
  server again by itself once there is network.
- Switching the active household runs in a transaction, so the profile never
  names a household before the membership there exists.
