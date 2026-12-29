# Progress Feature

## Purpose

Progress is the Fortschritt home tab. It shows how the current goal, the
week, and the longer trends are going, so the diary can stay focused on today.

## Owns

- The Fortschritt tab page: the goal choice ("Dieses Ziel", "Frühere", a menu
  of the ended goals, and "Alles") and one tile each for weight, Verbrauch,
  the current week, photos, and training days.
- The page behind each tile. "Gewicht" and "Verbrauch" share one chart that a
  finger reads day by day and whose period the user chooses.
- The way to the goal: its pace, its arrival, and the wedge around them.
- The range in which the real Verbrauch probably lies.
- The photo pages: before and after, all photos grouped by goal, the slider
  comparison, and one photo in full size with its edits (replace, move to
  another day or pose, delete).
- The weight list (`ProgressWeightsPage`), opened from the page "Gewicht"
  and from the profile's weight card: every weighing with day, time, weight,
  and source, grouped by 7-day runs, under the change of the trend and a chart
  with the goal weight. A tap on a weighing opens the edit sheet (own
  weighing: weight, day, time, delete) or the info sheet (ignore or count
  again; open in Health for other apps). An own Health weight saved by another
  device is view-only with a hint. Ignored weighings show greyed out and as
  hollow chart points. Chips switch between the current goal, the last four
  weeks, and all goals. Without Health, a card offers to connect it until the
  user dismisses it; then a small header icon does.
- The read models of these tiles and pages in `domain/` and the providers that build
  them from calorie and weight data in `application/`.
- The weight entry of the tab's action button: adds a weighing for today,
  filled with the newest single weighing (not the chart's last weigh-in). It saves through the diary weight flow of
  Activity, so everything that depends on the weight refreshes.

## Does Not Own

- Calorie entries, goal settings, weekly check-ins, and the learned TDEE
  (Calories). Which check-ins count as confirmed is decided by
  `CalorieTdeeHistory` in Calories.
- Weight data and the trend weight (Health).
- Storing, encrypting, and deleting progress photos (Health), the photo
  capture sheet and the photo frame (Diary).
- The goal list (Calories); Progress reads it for the "Frühere" menu.
- Home shell navigation chrome.
- The weight dialog and saving a weight (Activity).
- Storing, changing, and ignoring weighings (Health); Progress only starts
  these actions from the weight list.

## Public UI

- `presentation/progress_weight_entry_flow.dart` (`showProgressWeightEntry`):
  the weight entry that the home shell's action button opens on the
  Fortschritt tab.

## Rules

- A progress photo shows the weight typed with it, else the trend weight of
  its day; after the last weigh-in, the trend weight of the last weigh-in
  before it. A photo before the first weigh-in has no weight. Photos belong to the goal whose start is the latest one on or
  before their day; photos before the first goal form their own group.
- "Dieses Ziel" covers the current goal from its start, "Alles" all goals from
  the start of the first one, and an earlier goal its start to the day before
  the next goal. Only the current goal has a forecast and a week.
- The pace of the current goal is that of the last 14 days, and the forecast
  follows it. For an earlier goal, for all goals, and in the weight list the kg
  per week are the average change of the trend weight over the period: from the
  trend of the day before the period, or from the first weigh-in in it, to its
  last day or the last weigh-in before it. Under 7 days there is none.
- The range around the Verbrauch is an estimate for display. It never changes
  the Verbrauch or a goal.
- Averages count only days with entries that are no pause days, and never
  today; the week shows today alone while no other day of it counts. In the
  budget of the week a pause day and a past day without an entry neither add
  nor take away.
- Eating more than the goal is a warning only while losing or keeping the
  weight. While gaining, a finished day below the goal is one.
