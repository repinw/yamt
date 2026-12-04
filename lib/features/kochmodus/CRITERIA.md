# Kochmodus – acceptance criteria

Criteria for the cooking mode. This file covers only the parts listed below;
the rest of Kochmodus has no criteria yet.

Source "built rule" means: the behavior on master fd983367e, taken over as a
criterion by the caller on 2026-11-18 (no mock or user decision behind it yet).

## Zutaten unter einem Schritt

User decision 2026-11-18 ("Erstmal raus"): the app does not match a step's
text to the recipe lines at all. Any later automatic assignment runs
machine-based without fixed word lists (issue #994). K1–K8 are retired; K9
replaces them.

### K1 – A step shows the lines it names
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K2 – The step names the food by the whole word, in either number
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K3 – A step word that ends the food's compound names it
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K4 – Short and long name of the same food name each other
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K5 – A step word that starts a different food does not name it
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K6 – A food word inside a longer step word does not name it
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K7 – Words that are not the food never name it
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K8 – Lines set to ignore stay hidden, except the not-counted ones
Retired 2026-11-18: no ingredient lines under a step any more (user decision 2026-11-18, issue #994); see K9.

### K9 – A step shows its sentence and no recipe lines
Source: user decision 2026-11-18 ("Erstmal raus"); issue #994.
Given: a recipe with the lines "1 Zwiebel" and "2 Knoblauchzehen", and the
step "Zwiebel und Knoblauch im selben Topf andünsten".
When: I am on the tab "Kochen" at that step.
Then: the step shows its sentence, with its timers and "Noch zu wiegen" as
before.
And: no line of the recipe stands below the step, neither "1 Zwiebel" nor
"2 Knoblauchzehen", nor any other line; the cook reads the ingredient list.

## Erlaubnis für genaue Wecker beim Kochstart

Exact alarms exist only on Android; there, asking for them opens the system
screen "Alarms & reminders". The timer hint in a cooking step reads "Ohne
Erlaubnis für genaue Wecker kann der Timer ein paar Minuten später klingeln."
with the button "Erlauben".

"Declined" means: the cook came back from that system screen without
allowing exact alarms.

### W1 – Starting to cook asks for exact alarms
Source: user phone report 2026-11-18 ("Es gibt immer noch keine wecker
Berechtigungsabfrage beim start eines kochvorgangs"); PR #981 decision
2026-11-15 (permissions are asked at the start of cooking, not mid-step);
user decision 2026-11-18 ("Nach Ablehnen nie wieder").
Given: an Android phone where exact alarms are not allowed and the cook has
never declined them.
When: I start cooking a recipe.
Then: the system screen for exact alarms opens.
And: this happens at every start of cooking, as long as exact alarms are not
allowed and I have not declined.
And: it does not open in the middle of a step.
Phone only: that the real Android screen "Alarms & reminders" opens.

### W2 – After one decline the start never asks again
Source: user decision 2026-11-18 ("Nach Ablehnen nie wieder").
Given: at a start of cooking the exact alarm screen opened, and I came back
without allowing.
When: I start cooking again, also after the app was closed and opened again.
Then: the exact alarm screen does not open at the start.
And: the timer hint "Ohne Erlaubnis für genaue Wecker kann der Timer ein paar
Minuten später klingeln." with "Erlauben" still stands at the timer.

### W3 – Allowed exact alarms are not asked
Source: user decision 2026-11-18 (ask only while not allowed).
Given: exact alarms are allowed on the Android phone.
When: I start cooking.
Then: the exact alarm screen does not open.

### W4 – The exact alarm ask does not depend on the notification ask
Source: user phone report 2026-11-18; user decision 2026-11-18.
Given: an Android phone where the notification permission was already asked
earlier (allowed or denied, also by an older app version), exact alarms are
not allowed, and I have never declined them.
When: I start cooking.
Then: the exact alarm screen opens (W1).
And: denying notifications does not count as declining exact alarms.

### W5 – The notification permission is asked only once
Source: caller 2026-11-18 (the notification ask stays as built); PR #981
decision 2026-11-15 (asked at the start of cooking).
Given: the notification permission was asked once, at an earlier start of
cooking.
When: I start cooking again.
Then: the notification permission is not asked again.

### W6 – No exact alarm ask on iOS
Source: caller 2026-11-18 (exact alarms are always allowed on iOS).
Given: an iPhone.
When: I start cooking.
Then: nothing about exact alarms is asked.

## Jedes Kochen ist ein eigener Kochvorgang

A cooking ends when it is finished or discarded; its stored cooking is then
gone. A change made offline waits on the device until it is online again.
These criteria fix the finding "queued-update-overwrites-next-cooking-same-id"
(recipe-page sandbox review, sections D and E): the user said yes to fixing it
on 2026-12-04 and picked fix B the same day ("Nimm B").

Fix B: a household keeps one stored cooking per recipe, under the same id as
before ("recipe-<recipe id>"). Every cooking also gets its own generation, a
random value stored in plain text next to the encrypted content when the
cooking is created. A change of a cooking carries the generation of the
cooking it was made on, and the server refuses a change whose generation is
not the stored one. Old stored cookings without a generation and old app
versions that send none keep working (the rules only widen).

Tests: R1b, R2b and R3 run against the Firestore rules emulator
(functions/test/rules/*.rules.ts). R1a, R2a and R4 are Dart tests. R1 as a
whole (two devices, one offline) is Phone only.

The first draft of this section (2026-12-04, fix A: a fresh id per cooking,
a page bound to its cooking's id) was never on master and is replaced by the
criteria below.

### R1 – A waiting change of an ended cooking never changes a later cooking
Source: finding "queued-update-overwrites-next-cooking-same-id"; user
decision 2026-12-04 (fix it); user decision 2026-12-04 ("Nimm B").
Given: the household cooks the recipe "Linsensuppe". Device 1 is offline and
changes that cooking (for example marks a step done or fills a line); the
change waits on device 1.
And: device 2 finishes that cooking (or discards it), then starts
"Linsensuppe" again and fills a line in the new cooking.
When: device 1 comes online and its waiting change is sent.
Then: the new cooking of "Linsensuppe" is unchanged: it keeps what device 2
put in, and nothing of the old cooking appears in it.
And: the waiting change of the ended cooking is refused and not applied
anywhere; the ended cooking does not come back on device 1 or device 2.
And (source: review 2026-12-04, within "Nimm B"): when device 1 already
shows the new cooking and its refused waiting change comes back, the page
keeps showing the stored new cooking. It does not turn it into an unsaved
draft, and no later tap tries to store it anew.
Phone only: two devices, one of them offline with a queued change.

Testable split:

- **R1a (Dart):** a change of a cooking sends the generation of the stored
  cooking it was made on. A cooking read with generation "g1" sends "g1" with
  every change, even when another cooking of the same recipe with generation
  "g2" has been stored since.
- **R1b (rules):** the server refuses a change of a stored cooking that has
  a generation when the change carries a different generation. (Stored
  cookings without a generation: see R3.)

| Stored cooking          | The change carries | Result  |
| ----------------------- | ------------------ | ------- |
| generation "g2"         | generation "g1"    | refused |
| generation "g2"         | generation "g2"    | allowed |
| none (cooking ended)    | generation "g1"    | refused |

### R2 – Every cooking has its own generation, and changes keep it
Source: user decision 2026-12-04 ("Nimm B").

- **R2a (Dart):** starting a cooking stores a new generation with it. Two
  cookings of "Linsensuppe", one finished (or discarded) and the next one
  started, have different generations. Every change of a cooking (fill a
  line, mark a step done, any other change of the cooking) keeps the
  generation it had; only a new start brings a new one, and so does
  "Rückgängig" (see the note below).
- **R2b (rules):** a new cooking may be stored with a generation; the
  generation is stored in plain text next to the encrypted content, and the
  rest stays encrypted as before.

| Write                                         | Result  |
| --------------------------------------------- | ------- |
| new cooking with generation "g1"              | allowed |
| change of a cooking with "g1", carrying "g1"  | allowed |
| change of a cooking with "g1", carrying "g2"  | refused |

Note (caller decision 2026-12-04): "Rückgängig" after "Verwerfen" stores the
cooking again with a new generation, so a waiting change of the discarded
cooking is refused and does not land on the restored one.

### R3 – Old cookings and old app versions keep working
Source: user decision 2026-12-04 ("Nimm B": old documents without a
generation and old app versions that send none keep working; the rules only
widen); caller 2026-12-04 (within "Nimm B": a run without a generation keeps
none; a change may not remove or alter a stored generation).

| Stored cooking   | The write                                   | Result  | Stored generation afterwards |
| ---------------- | ------------------------------------------- | ------- | ---------------------------- |
| no generation    | change without a generation (old app)       | allowed | none                         |
| no generation    | change by the new app (sends none, as read) | allowed | none                         |
| generation "g1"  | change without a generation (old app)       | allowed | "g1", unchanged              |
| none             | new cooking without a generation (old app)  | allowed | none                         |
| generation "g1"  | change that removes the generation          | refused | "g1", unchanged              |
| generation "g1"  | change that sets generation "g2"            | refused | "g1", unchanged              |

Note: an old app that sends no generation is not protected; its waiting
change can still land on a later cooking. Likewise, a cooking stored
without a generation (started on the previous app version) stays unprotected
even when the new app changes it, because it keeps having none. R1 holds only
for cookings that have a generation and for app versions that send it.

### R4 – Opening a recipe opens the household's one cooking of it
Source: user decision 2026-12-04 ("Nimm B": the id stays, a household still
has one cooking per recipe, and "Zuweisen" finds it by that id).
Given: the household's stored cookings as in the table.
When: I open "Zuweisen" for "Linsensuppe".
Then: the cooking in the right column opens; a stored cooking opens with what
was already filled in, and no second cooking of "Linsensuppe" is started.

| Stored cookings of the household          | Opening "Linsensuppe" opens                  |
| ----------------------------------------- | -------------------------------------------- |
| none                                      | a new draft, id "recipe-<recipe id>"         |
| one of "Linsensuppe", with a generation   | that cooking                                 |
| one of "Linsensuppe", without a generation (older app version) | that cooking            |
| one of "Chili" only                       | a new draft, id "recipe-<recipe id>"         |
