# Household – Acceptance Criteria

Feature: the household key that the household lists are read with. This file
holds the fix for a start without network: the Vorrat, the Kochbuch and the
Einkaufsliste show what this phone has loaded before, load by themselves once
there is network. Nothing is deleted, created or replaced on a guess.

Not part of this fix: what a list shows while the household key is still
unknown. Until the key is there, a list can still show its empty state, as
before. Entschieden 2026-12-28: this comes after release 3.12 with the
branch `fix/household-lists-loading-finish`, because it changes every list
and must not hold up the protection against data loss. Its criteria, OS3 to
OS5, wait there with their tests (branch `test/household-unknown-lists`); the
numbers stay reserved.

Sources used in this file:

- **Phone test 2026-12-28, finding 1** (release 3.12, debug build of
  7e032e992): after a start in flight mode the Vorrat said "Noch keine
  Vorratsartikel vorhanden", the Kochbuch "Noch keine Rezepte", the number at
  the cart was missing; about 45 s after the network came back everything was
  still empty and the diary showed "Fehlt im Vorrat". Only a restart with
  network helped; nothing was lost.
- **Caller brief 2026-12-28** (the orchestrator session; not a statement by
  the user), points 1 to 4:
  1. data cached on the phone appears without network, also after a full
     close and restart of the app;
  2. as soon as there is network, everything loads by itself, without a
     restart or a tap;
  3. the "nothing here" texts never show for Vorrat, Kochbuch and
     Einkaufsliste while the data is loading or could not be loaded; a really
     empty household still shows its empty state; scope: these three places
     and what reads them directly (the cart number, the diary's "Fehlt im
     Vorrat");
  4. encryption and key protection are not loosened; "not in the cache"
     means "unknown", never "does not exist"; unknown never creates, replaces
     or deletes a key, never wipes household data, never re-encrypts
     anything; once there is network the check runs against the server, so a
     requested key restore and a removal from the household still take
     effect.
- **Caller follow-up 2026-12-28** (the orchestrator session; not a statement
  by the user): the household page only watches a member's restore request (OS7);
  the rule that only a server answer counts, including a connected network
  that does not answer (OS8); no delete queued offline (OS10); the time
  until the app notices that no server answers (OS1). Reason given: offline,
  the database answers a query from the phone's copy without an error,
  possibly empty (note start-ohne-netz-firestore.md of 2026-12-28).
- K16 and K123 in `lib/features/inventory/CRITERIA.md` stay as they are. K16
  decides what happens when the server confirms that my membership ended;
  K123 is the model for "the page does not wait for the server".
- Criteria H1 to H6 of the branch `fix/household-lists-loading-finish` (not on
  master yet) are the model for the wording and name the existing error
  views. The criteria here are numbered OS1, OS2, … so they never clash with
  H numbers. Where an OS criterion touches an H criterion, it says so.

Not sources: the code and the tests. Lines marked "proposal 2026-12-28, user
may object" are small choices made while writing these criteria.

Words used below:

- **Loaded earlier**: this phone has opened the place once with a connection,
  in the same household, before the app was closed.
- **The app's tries**: the time in which the app keeps trying by itself before
  a place shows its error view (H4: about 38 seconds, as today).
- **Error view**: the existing error view of the place with "Erneut
  versuchen" (H4 table: Vorrat, Kochbuch "Das Kochbuch konnte nicht geladen
  werden.", Einkaufsliste).
- **Empty state**: "Noch keine Vorratsartikel vorhanden. Scanne einen Beleg
  oder füge Lebensmittel manuell hinzu." (Vorrat), "Noch keine Rezepte.
  Fotografier eins ab, füg es ein, tipp es oder nimm einen Link." (Kochbuch),
  "Noch nichts auf der Liste." (Einkaufsliste).
- **No network**: WLAN and mobile data off (flight mode), or a network that
  is connected but where the server does not answer.
- **Server answer**: an answer that comes from the server. An answer from the
  phone's copy is not a server answer, also when it comes without an error
  and also when it is empty.

Common setup for OS1 to OS10, unless a criterion says otherwise: the shown
household has the food "Skyr" (300 g) and the meal "Linsensuppe" in the
Vorrat, the recipe "Linsensuppe" in the Kochbuch, and "Hafermilch" on the
Einkaufsliste. The diary has a plan of "Skyr" (100 g) for today; there is
enough "Skyr" for it.

No criterion in this file adds a text, a button or a step.

### OS1 – A start without network shows what this phone has loaded before
Touches H2 and H4.
Source: phone test 2026-12-28, finding 1; caller brief 2026-12-28, points 1
and 3; caller follow-up 2026-12-28 (up to 10 seconds on a connected network
without an answer). Not waiting for the app's tries: K123 as the model;
proposal 2026-12-28, user may object. The row "added offline": caller brief
2026-12-28, point 1 (it is cached on the phone).
Given: each place below was loaded earlier; then I turn the network off,
close the app fully and open it again.
When: I open each place.
Then: it shows its content without waiting for the app's tries:

| Place                                  | Shows                                        |
| -------------------------------------- | -------------------------------------------- |
| Vorrat, foods                          | "Skyr", 300 g                                |
| Vorrat, meals                          | "Linsensuppe"                                |
| Kochbuch, recipes                      | "Linsensuppe"                                |
| Einkaufsliste                          | "Hafermilch"                                 |
| number at the cart                     | 1                                            |
| diary, today, plan of "Skyr"           | the plan without "Fehlt im Vorrat"           |

| Kind of "no network"                                  | Until the content shows                          |
| ----------------------------------------------------- | ------------------------------------------------ |
| flight mode                                           | at once                                          |
| connected network, the server does not answer         | up to 10 seconds                                 |

And: a food I added to the Vorrat without network before closing the app
(e.g. "Quark") shows after the restart, still without network.
Must not: the content stays away while it is on the phone; "Fehlt im Vorrat"
on the plan of "Skyr" once the content shows.
Phone only: the real phone in flight mode after a force stop; the connected
network without a server answer.

### OS2 – When the network comes back, everything loads by itself
Touches H4 and H5.
Source: phone test 2026-12-28, finding 1 (still empty about 45 s after the
network came back); caller brief 2026-12-28, point 2. The row "another
member added": caller brief 2026-12-28, point 2 ("everything loads").
Given: the app is open without network, on each place below.
When: the network comes back, at each time of this table:

| Network comes back                         | The place showed before          |
| ------------------------------------------ | -------------------------------- |
| during the app's tries                     | no content, or its content       |
| after the app's tries ended                | no content, or its content       |

Then: each place shows its real content by itself, without a tap and
without a restart of the app:

| Place                         | Shows afterwards                       |
| ----------------------------- | -------------------------------------- |
| Vorrat                        | "Skyr" and "Linsensuppe"               |
| Kochbuch                      | "Linsensuppe"                          |
| Einkaufsliste                 | "Hafermilch"                           |
| number at the cart            | 1                                      |
| diary, today, plan of "Skyr"  | the plan without "Fehlt im Vorrat"     |

And: what another member changed on the server while I had no network shows
too (e.g. another member added "Brot" to the Vorrat: "Brot" shows).
Must not: a place that stays without its content until I tap or restart.

### OS6 – Key not in the cache but on the server: nothing is created or wiped
Source: caller brief 2026-12-28, point 4.
Given: the household key exists on the server; this phone has it not in its
cache; there is no network.
When: I open the app and the Vorrat, the Kochbuch and the Einkaufsliste.
Then: they show no content.
When: the network comes back.
Then: the app uses the key from the server; "Skyr", "Linsensuppe" and
"Hafermilch" show as before, nothing is lost.
Must not, offline or afterwards: a new household key is created; the key on
the server is replaced or deleted; any household data is wiped or deleted;
anything is encrypted again with another key; "Du hast neu gestartet, darum
ist der Vorrat dieses Haushalts gesperrt. …" shows; a key restore is
requested.
Phone only: that the other members still read the Vorrat afterwards (only a
second account sees it).

### OS7 – My own restore request known only from the cache decides nothing
Source: caller brief 2026-12-28, point 4; caller follow-up 2026-12-28 (the
household page only watches another member's request, so only my own request
is a case here).
Given: there is no network, and this phone's cache differs from the server:

| Case | Cache on this phone                                              | Server                                                  |
| ---- | ---------------------------------------------------------------- | ------------------------------------------------------- |
| b    | I started fresh and asked for a restore                          | another member has released the Vorrat for me meanwhile |
| d    | I started fresh and asked for a restore; it knows no other member | other members share the household                      |

When: the app runs without network, also after a full close and start.
Then: no key, restore request or household data is created, changed or
deleted because of what the cache says.
Must not, in case d: household data is wiped; a key is deleted; a key is
created.
When: the network comes back.
Then: the server decides, without a tap and without a restart:

| Case | Afterwards                                                                                       |
| ---- | ------------------------------------------------------------------------------------------------ |
| b    | I read the Vorrat again ("Skyr"), as after a release today                                        |
| d    | the household data stays; my restore request stays until another member releases the Vorrat, as today |

Phone only: the release itself by a second account.

### OS8 – Only a server answer may lead to a wipe or a key change
Source: caller brief 2026-12-28, point 4; caller follow-up 2026-12-28 (the
general rule and the connected network without an answer).
Rule: before household data is wiped or a key is deleted, created or
replaced, each of "restore requested", "no key" and "no other members" must
come from a server answer; an answer from the phone's copy, also an empty
one without an error, does not count.
Given: the household has me and "Anna" as members on the server; this
phone's copy knows only me.

| Network                                            |
| -------------------------------------------------- |
| flight mode                                        |
| connected network, the server does not answer      |

When: the app runs, opened and closed again, for each network above.
Then: nothing is done as if I were the only member, as if there were no key,
or as if a restore were requested.
Must not: a new key for fewer members; Anna's access to the key is removed;
a key is deleted or replaced; the household or its data is wiped or deleted;
anything is encrypted again.
When: the server answers.
Then: the members come from the server; Anna is still a member, and the
Vorrat, Kochbuch and Einkaufsliste are the same as before.
Phone only: that Anna still reads the Vorrat (only her account sees it); the
connected network without a server answer.

### OS9 – Removed from the household while offline: K16 once the server says so
Touches H3. K16 unchanged.
Source: caller brief 2026-12-28, point 4; K16 ("not confirmed by the
server" rows and the dialog).
Given: the shown household is a shared household; while my phone had no
network, the admin removed me on the server.
When: the app runs without network, also after a full close and start.
Then: as K16 for "not confirmed by the server": no dialog, no switch; the
shared household stays the shown one, with the content of OS1.
And: nothing is wiped, deleted, created or encrypted again on this phone
because of the missing network.
When: the network comes back.
Then: the server confirms the end of my membership, and K16 applies: the
dialog "Nicht mehr im Haushalt" shows once, my own household is the shown
one, and nothing of the shared household is offered anywhere (H3).
Must not: the removal never takes effect because the phone was offline
first; the dialog shows while there is no network.
Phone only: the removal by a second account.

### OS10 – A fresh start pending while offline waits for the server
Source: caller brief 2026-12-28, point 4; caller follow-up 2026-12-28 (no
delete queued offline); the existing fresh start ("Ohne alte Daten neu
starten" → "Löschen und neu starten") as today.
Given: I confirmed "Löschen und neu starten"; the fresh start of the
household part has not finished (e.g. the app was closed before); there is
no network when the app starts.
When: the app runs without network.
Then: the household part of the fresh start waits.
Must not, while offline: household data is wiped or deleted; a delete of
household data or of a key is queued to be sent later; a new key is
created; a key is replaced or deleted; anything is encrypted again; the
decision whether other members share the household is taken from the cache.
When: the network comes back.
Then: the fresh start finishes against the server, by itself, as today:

| Server                                   | Afterwards                                                                                     |
| ---------------------------------------- | ---------------------------------------------------------------------------------------------- |
| other members share the household        | the household data stays; "Du hast neu gestartet, darum ist der Vorrat dieses Haushalts gesperrt. …" shows; a restore is requested |
| I am the only member                     | the household data is deleted as the dialog said; each place shows its empty state             |

Phone only: the force stop in the middle of the fresh start.
