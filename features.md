# Features

Current feature map, derived from `lib/features`, app routes, localization keys,
and feature description docs. This is product-facing; architecture rules stay in
`architecture.md`.

## App Shell

- Startup flow with splash, welcome, and calorie-goal onboarding redirects.
  Without an account the app opens the onboarding intro: at startup, after a
  sign-out or account deletion, and when the session ends. The intro's login
  button opens the welcome page.
  When the app cannot tell whether a signed-in user has a goal (for example
  offline on a new device), it shows a "try again" page instead of sending the
  user into onboarding. An account can also sign out there, so settings that
  never load (for example a broken stored document) are no dead end; a guest
  gets no sign-out there, because it would lose its data.
- Home shell with bottom tabs for Inventory, Diary, Cookbook, and Settings.
  The tab header and the bottom navigation stay in place while a tab
  scrolls. The bottom bar is a floating capsule with the four tabs and a
  lime button on the right, the plus and its word. It opens
  the actions of the current tab, with a haptic pulse; its word changes per
  tab ("Hinzufügen", "Essen", "Kochen", "Erfassen").
  The actions open like the side menu, but mirrored: the page slides to the
  left and shrinks, and the actions stand at the bottom right, where the
  thumb is. The app counts on the device how often each action is tapped;
  the most used action of the panel gets an icon tile in the accent color.
  The order stays fixed.
- Vorrat actions, from top to bottom: a receipt as photo or upload (the photo
  only where a camera is available), then barcode, an own product, AI, and
  search. The shared ones follow the order of the diary menu.
- Back with the keyboard open: on Android the first back button or back
  gesture only closes the keyboard and keeps what was typed; the next back
  leaves the page, sheet, or dialog. Close buttons close at once.
- App updates: the release sets a minimum and a latest version in
  `config/app_version`. An app older than the minimum shows only an "Update
  yamt" page; while the check loads, fails, or no version is set, the app
  opens. Migrations added from now on wait for the check. An app older than the latest version
  shows a snackbar "yamt <version> is available" once per version. "Update"
  opens Google Play on Android and TestFlight on iOS.
- What's new: after an update, the app shows once per version a notice "New
  in <version>: <first new point>" as a snack bar, once the app is on its home
  pages. "See all" opens a sheet with what is new, improved, and fixed, in
  the device language. A fresh install shows nothing; a device counts as
  updated when an account finished the onboarding on it.
- Each device saves its app version, platform, and last start (at most once a
  day) in `users/{uid}/clients/{installId}`, so a release can count the
  devices that still run an old version before it removes a migration.
- Offline hint: while the device has no network connection (flight mode
  without Wi-Fi), a thin strip "Offline – keine Verbindung" stands under the
  status bar on every page; screen readers announce it. When the connection
  returns, the strip goes and a short snackbar "Wieder online" shows. A start
  with a connection shows nothing. The app reads the connections of the
  device (`connectivity_plus`), not whether a server answers: Wi-Fi without
  internet counts as online.
- Snack bars dock at the bottom: they grow out of the menu's frame, of the
  page's fixed bar or button, or of the edge of the screen. Over an open sheet
  or the keyboard without a bar they float. A logged food shows its picture,
  "<name> logged", its amount, and "Undo". A swipe down or four seconds close
  them. They never move over the screen: a new page, a sheet, the keyboard or
  a question fades them out. After a question, or when a page closes, they
  come back in their new place.
- Responsive page layouts for mobile and wider screens.
- English and German localization.

## Authentication And Account

- Email/password login and Google login. The welcome page has no
  registration form; a new user starts as a guest and creates an account by
  linking the guest account. Google login with a Google account the app does
  not know yet still creates a new account.
- Guest account, created only when the user finishes onboarding. Opening the
  app without finishing creates no Firebase user.
  Without a connection the last page says so and keeps every answer for
  another try.
- The app asks for a display name only when the user joins a household
  without one.
- Guest account linking with Google or email/password.
- Credential conflict handling when a sign-in method is already used.
- Account details, sign out, and account deletion.
- When a Firebase account is deleted (account deletion, or an account dropped
  in a sign-in conflict), a Cloud Function removes its data: the profile with
  all private data (diary, weight, goals, keys), its Storage files, its member
  and key entries in every household, and each household it was the last
  member of, with that household's images and invites. A shared household
  stays for the others; when the admin leaves, the member who joined first
  becomes admin. Contributions to the global food catalog (foods, votes,
  serving sizes, product photos) stay.
- Persisted user profile data for profile-aware UI and household membership.
- End-to-end encryption of private health data (diary entries, weight, calorie
  goals and body data, Burn Week state, own product corrections) with a
  per-user key. The server stores only ciphertext.
- Recovery key: a real account gets one after creation or after linking a
  guest. It is shown under Account, with a hint until the user saves it in the
  password manager (Android) or marks it as saved. It never blocks the app.
- A new device of the same platform account restores the key without asking:
  Google Block Store on Android, iCloud Keychain on iPhone. Only when that
  fails (platform switch, no backup) the app asks for the recovery key before
  anything else; without it the user can start fresh, which deletes the old
  private data. It also drops the user's household keys: a household where
  the user is alone loses its data and images and gets a new key; in a
  household with other members the data stays and one of them unlocks it
  again (see Household).

## Onboarding

- First-run intro with a welcome page offering start or login.
- Explaining pages for calories in against calories out, the first estimate, the
  weekly correction, why the correction reads the weekly trend, how the goal
  shifts the target, and what the kitchen features do.
- Input pages for gender and birthday, height and weight, target weight, goal
  pace, weekly activity level, and training days, with scroll wheels instead of
  keyboards. The birthday wheels end at 18 years, because yamt is for adults;
  the birthday in the profile and a typed age have the same limit.
- Weekly activity in four steps that count everyday movement and training
  together, like the activity levels in the calorie settings. Training days only
  spread the weekly budget: they get more, rest days less.
- Goal mode derived from target weight. Leaving the target wheel untouched keeps
  the current weight, and the pace page is skipped for maintain.
- Estimated day the target weight is reached, plus ambitious-pace and
  minimum-goal warnings.
- Summary with the calculated daily expenditure, the resulting intake target, and
  the targets of training and rest days.
- Start day choice on the summary: today, tomorrow, or another day up to two
  weeks ahead. Before noon today is proposed, from noon on tomorrow. The start
  day counts fully for learning. Days before a later start are practice days in
  the diary: the normal daily card with kcal and macros runs against the goal
  that starts later, marked with a "Practice day · counts from …" badge. Nothing
  counts yet, and Burn Week starts on the start day.
- Completion gate before the main app opens.

## Diary

- Daily diary page for meals, calorie balance, activity, and weight.
- Steps from Health Connect or Apple Health, only to look at: a narrow tile
  (by default under the week card) shows the steps of the day and one slot
  per day of the run week, which fill day by day. "Einstellungen" in the
  tile menu opens its menu
  with the "Schrittziel" (minus and plus in steps of 500, or 5.000, 7.500
  and 10.000 with one tap). With a goal the card names it ("2.142 von 5.100 Schritten"), a line fills up
  to it, a full slot is the goal, the card shines in gold foil once the day
  reaches it, and a flame shows at twice the goal. After a week whose seven
  days met the goal on average, today's card asks whether the goal goes up
  by 100 steps a day. Off until the user turns on "Schritte im Tagebuch" in
  the settings; turning it on connects Health when needed.
- Date selection and calendar strip navigation. Swiping the diary slides to
  the previous or next day. A tap on the date opens the month: one line says
  on how many of its past days the kcal hit the budget ("6 von 10 Tagen im
  Ziel", the same limit as the card's gold foil) and how many training days
  it had. Those days are filled with gold, a dumbbell or a pause sign stands
  under training and pause days up to today, a light surface lies behind the
  running 7-day section, and a dashed ring marks days with a plan, red when a
  past plan was never eaten. Today, pause days and days without entries do
  not count. The header shows a small line over the date
  ("Do, 19. Nov."): Heute, Gestern, Morgen, Übermorgen, otherwise "vor N
  Tagen" or "in N Tagen". Einkauf is the rightmost header tool: in Vorrat it
  always shows, in the diary (on today) and in Kochbuch only while the
  shopping lists have open items, with the count ("99+" from 100). On another
  day of the diary the Heute button takes its place. Header tool words are
  in normal case. The eaten number of a meal header turns orange when over
  the target, but not with the weight goal "Zunehmen". The macro numbers under each entry always show in the macro
  colors. They stand in fixed
  columns under each entry, planned rows and opened sub rows too: a grey
  letter (F, K, E) and the whole number in its color, with no "g", a thin line
  between F and K and between K and E. The details page keeps the
  decimals. The line does not grow above the normal text size, so the
  columns stay aligned. A row that stands for several entries (the same food
  eaten more than once in a meal, or a several-food entry) shows the count as
  a badge on its image, not as text; a small arrow right after the name shows
  that it opens.
- The diary opens with today again (#753): after the user comes back from
  another tab, and when the app returns after at least 5 minutes in the
  background or on a new date. A shorter absence, such as a camera photo or a
  permission prompt, keeps the chosen day, and a plan saved just now still
  opens its day.
- A normal day is the baseline. The training and pause buttons at the top
  right of the daily card toggle the shown day; no pressed button is a
  normal day ("Normaler Tag", formerly "Ruhetag"). The buttons show only
  while a calorie goal exists. The day type picked here is outside the plan:
  an extra training day gets one session (250 kcal by default) more, a
  planned training day made normal one session less, and the other days of
  the week keep their goals, so the week's total moves by one session.
- A day without logged food shows a short hint that points to the "Essen"
  button. On a future day the hint says that nothing is planned yet.
- Meal sections for breakfast, lunch, dinner, and snacks.
- Tapping a logged entry opens its item details in the food label look of
  the eat page: image, brand and name, the nutrition label per 100 g or ml
  and for the eaten amount, and the number and portion list of the eat page's
  dock. The main button
  "Nochmal eintragen" logs the food again; when the Vorrat holds the food (the
  entry's own pack, a pack with its barcode, or one with its name and
  brand), it first asks "Vom Vorrat abziehen?" with the packs to pick from,
  or "Nicht abziehen". A picked pack gives at most what it has left; when
  it runs empty the message says so, and the undo gives the stock back
  (#326). Once the amount changed the button reads
  "Speichern" and stores the amount, with totals from the entry's per-100
  values, and closes the page. An icon beside it removes the entry (an entry
  from the Vorrat asks whether its stock goes back); "Planen" at the
  top asks for a day in a date picker and plans the
  food again for it. A prepared
  meal's portions offer only removing. The top
  also says on which day and at which meal the entry is; "Verschieben" beside
  "Planen" moves it to another day or meal at once. A changed amount moves the stock
  of a Vorrat entry too, and every change offers an undo. Prepared meals and
  combined entries list their foods and have no amount field.
- Quick-eat flow from inventory, prepared meals, or AI/manual product entry.
  Its actions open from the "Essen" button of the bar: barcode
  first, then Vorrat, quick entry, AI, and search. On a future day a food
  found by barcode, AI, or search is saved as a plan with undo, and it does
  not go into the Vorrat.
- Quick entry ("Schnell" in the actions) logs calories typed in by hand, without
  a food or a Vorrat item, on a page in the food label look with day and meal
  top right. Only the calories are required; the name defaults to "Quick
  entry", and protein, carbs, and fat are optional and count as 0 g when left
  empty. While a macro is empty, a quiet hint points to the more precise AI
  estimate and opens it for the same day and meal. The entry shows no amount
  in the diary, moves between days and meals like any entry, and its amount
  cannot be edited. On a future day it saves a plan instead, with undo, and
  the AI hint is hidden. On today or a past day, the "Planen" button next to
  the day and meal plans it at once for that day, without a meal; it has no arrow
  for several days, and it stays disabled while the calories are empty. Accepting the plan makes it a normal
  quick entry; no Vorrat is taken.
- Tile dashboard (#930, #1061): the top of a diary day is a grid of four
  columns. The daily budget card, the week card, the steps card and the food
  list are tiles like the others. Tiles take sizes of 1×1, 2×1, 2×2, 4×1 or
  4×2 cells, or the full width at their own height (budget card, food list).
  A long press on any tile starts edit mode for every day and selects the
  tile: it gets a frame, and a menu floats over the dimmed tiles on the side
  that faces the middle of the page. The menu shows the tile's name and its
  actions: "Ansicht" (display mode and size), "Einstellungen" (the tile's own
  settings and the switch "Hintergrund"), "Stapel erstellen" or "Zum Stapel",
  and "Ausblenden". A tap on another tile selects it; holding and dragging
  moves a tile, and the others slide aside; the page scrolls at the top edge
  and above the edit bar. A small tile dropped under another small tile
  stays there. The four frame corners resize the tile to the closest size it
  offers. A stack holds tiles of one size: swipe sideways to change the
  front tile, dots show the place, and each tile keeps its own view. In edit
  mode a swipe does not turn the day, the edit bar with "Zurücksetzen" and
  "Fertig" takes the place of the bottom navigation, a hint line says "Kachel
  antippen für Optionen · halten zum Verschieben" until the first tap, and a
  "+" tile after the last tile adds hidden tiles back. The back key ends edit
  mode. The layout is saved per user on the device; a change that was not
  saved says so in a snack bar. A tile that a later version adds shows after
  the tile before it in the catalog, or starts hidden when it is not part of
  the default layout. The default layout shows the budget card, the week
  card, the steps card and the food list; the other tiles start hidden and
  come back through the "+" tile. A layout the user saved keeps its tiles.
  While the "Offene Pläne" tile shows, the overdue plans line below the
  dashboard hides.
- Daily budget card (#907), set in Geist: the kcal left as a big number
  with "kcal übrig" and a line with a goal marker, and next to it protein,
  carbs, and fat with the grams left and a thin line each. When the day's
  eaten plus open planned kcal land within ±5 % of the kcal target (#945),
  the card becomes a gold trophy: it tilts a little with the phone (held in
  the hand or lying on the table), fine gold glitter sparkles slowly and
  faster while the phone moves, and a gold sheen follows the light. Open
  plans count here even when "Nach Plan" is off. Never on a pause day or a
  day that does not count; Reduce Motion keeps the card still. The tile
  menu's "Einstellungen" opens its menu "Tagesbudget" (#928) with the switch
  "Soll-Strich" (on by default, saved on the device; the release that made it
  the default turned it on once for everyone). A line under the switch says
  that, off, the food list shows the list instead of the bars. While it is on,
  today's kcal line gets a small triangle with a thin stroke where the day
  should be by now, and each meal heading shows its
  counted kcal against its part of the day's goal ("420 / 500 kcal"); a
  meal set to 0 % and a pause day keep the plain heading. The marker jumps
  at the start of each part of the day to what is due by the end of that
  part, and stays there until the next part starts (6:00 = 500 of 2,000
  kcal, 11:00 = 1,200 by default); it does not rise evenly. Below the switch,
  while it is on, the menu shows the parts of the day that set the marker:
  handles on the borders of framed blocks move the meals' shares in whole
  percent (by default Frühstück 25 %, Mittagessen 35 %, Abendessen 30 %,
  Snack 10 %; a meal pushed to 0 % shows "Aus"), and "Tagesbeginn ab 06:00"
  and a "bis" time per meal (by default 11:00, 16:00, 20:00, 21:00) open a
  time picker; a time moved past its neighbours pushes them along. Nothing
  is due before the day starts, and each part's start frees the shares up to
  and including that part. Own times are kept; "Zurücksetzen" restores the
  default shares and times. Shares and times
  are saved on the device. Below them, also only while the marker is on,
  the switch "Meldung bei freien kcal" (#971, off by default, saved on the
  device; turning it on asks for the notification permission, and a
  blocked permission shows as the switch's hint) sends one notification at
  the start of Frühstück, Mittagessen and Abendessen, never for the snack:
  "Hey, du hast wieder 800 kcal frei". The number is what is due by the end
  of that part minus what was eaten today, rounded; no notice when it is 0
  or less. Plus "Versuch, mehr Eiweiß zu essen." for the macro with the
  largest share of its target left, but not while nothing is eaten today.
  At most one per part of the day and none on a pause day. Today's notices
  are planned after every diary change and when the app starts; a new entry
  moves or drops a pending one, a shown one stays, and one due before the
  app opens does not come late. Tomorrow's day-start notice is planned
  today with tomorrow's real budget (training day, carryover) and not for
  a pause day.
  Over the goal
  the number turns orange as "+N" with "kcal drüber", and so does the
  over part of the kcal bar; with the goal "Zunehmen" it stays plain. A
  macro over its target shows "+N g" in orange, as the over part of its line;
  with "Zunehmen" both stay plain, too. The big kcal number fills the kcal column, up
  to size 56, and shrinks only when it does not fit; the kcal bar is level
  with the Fett bar. The bars and the card move on springs; Reduce Motion
  keeps them still. Every macro bar has its macro color. On
  today and later days the number of the macro with the lowest share of its
  target takes its color, too. A pause day shows "Pausentag" in grey,
  "N kcal gegessen", and "Fürs Lernen ignoriert", with the eaten grams of
  the macros in grey. A practice day before the goal starts, and a day
  after a run ended before the new run starts, can be tracked but do not
  count: a note at the bottom of the card says so. A round arrow in the middle of
  the card's lower edge opens the details (it turns when open; not saved,
  closed after a restart). They show eaten of target per macro, a ledger
  (base, training or normal day, buffer, carryover, eaten, counted plans,
  and what is left) with the link "Alle Tage" to the budget sheet, the words
  "jetzt" and "Ziel" over the marks of the kcal bar, and the
  day types of the run week, where a tap on a day switches it between
  normal and training, past days included. Pause days show there too, but a
  tap leaves them alone: only the pause button at the top of the card sets
  and removes a pause.
- The main button of the eat page says "Ins Tagebuch", and "Einplanen" on a
  future day.
- The eat page has no ruler. A tap on a food opens the amount at once: a
  dock directly above the keyboard holds one number (selected, so typing
  replaces it), a portion list beside it, the bin where the page has one,
  and the main button. The top row with close, day and meal, and "Planen"
  stays in place. Below it scroll the picture with the kcal, the name, the
  three macros and the table; when the keyboard opens, the page moves so
  that the kcal and the macros stand above the dock.
  Tapping the main button saves at once; the first back closes only the
  keyboard. Opening a diary entry or a plan leaves the keyboard closed until
  a tap on the number.
- The portion list opens upwards: "Gramm" (or "Milliliter", "Stück"), the
  named portions and, for a known package size (never for an AI estimate),
  "¼ Packung", "½ Packung" and "Packung", all from small to large, then "Zuletzt", "Alles" and "+ Neue
  Portion". A portion counts the number in it: 2 × "Klein (90 g)" is 180 g.
  Rows with more than the Vorrat has are left out. The page starts with what
  was eaten last time in the portion it was counted in, else the smallest
  portion. A cooked meal counts in "Portion" (and grams when it was weighed).
- "+ Neue Portion" opens a name and an amount in the dock. A named portion
  is saved for the food, for the user only; the same name again replaces it.
  A food counted in pieces gets its weight per piece here.
- More than the Vorrat holds shows "Nur noch 97 g da" above the number and
  locks the main button. A food from the search that is not in the Vorrat has
  no limit. A drink without a package size reads "Je 100 ml" and counts in
  ml.
- A diary entry eaten as a named portion reads "2× 40 g Brotscheibe"; other
  entries show the sum.
- On a future day, a Vorrat item or a cooked meal is saved as a plan, with
  undo: it takes no stock and no portions until it is eaten. An item whose
  amount needs the calorie editor cannot be planned yet.
- The eat page of a Vorrat item, a cooked meal, or a found food has a plan
  button ("Planen") at the top. The day and the meal stand beside the close
  button as text, and "Ändern" beside "Planen" changes them; for a later day
  the day stands alone. "Planen" saves the food
  at once as a plan for that day, without a meal, also for today. Its arrow opens
  the sheet "Für welche Tage?" with the header "Nächste 14 Tage" and a grid
  of the next 14 days in two rows of seven, starting on today (ringed), with the
  weekday labels starting at today. The sheet names the food, shows no calories and
  no marks for days that already hold plans. Its button says "Tage wählen"
  until a day is picked, then "N Tage planen", and saves the food with the
  same amount on every picked day, with one message that names the food
  ("<Name> für 2 Tage geplant") and one undo. A plan for today alone says
  "<Name> für heute geplant".
  The day menu at the top also offers the next 14 days; a later day turns
  the main button into "Einplanen", hides the plan button, and leaves no
  meal at the top or in its menu.
  Adding a food to a meal has no plan button.
- A cooked meal with open rows cannot be eaten, but it can be planned as a
  reminder: the eat page says the plan counts only once every row is filled.
  The plan row says "kcal offen" instead of its kcal and macros, and it
  counts nowhere (head, stripes, "Nach Plan", future days), while its
  portions still count as "verplant". When the last row is filled or
  ignored on this phone, the meal's reminders get its values and count like
  any plan; when a row opens again, its plans turn back into reminders.
  Accepting a reminder eats the meal once its rows are filled (without
  portions left it logs the meal's values without stock, like any plan),
  else it says "Erst die offenen Zeilen des Gerichts füllen"; for a meal
  that is gone it says "Das Gericht ist nicht mehr im Vorrat" with "Aus
  Plan entfernen". "Alle annehmen" leaves reminders out, and the plan
  details show no kcal for them.
- A new plan belongs to a day and to no meal; planning asks only for the
  day. Such plans show in their own card "Geplant" before breakfast, in full
  colour; without any the section is gone. Its check asks "Zu welcher
  Mahlzeit?" with nothing chosen, and it has no "Alle essen".
- Holding a row lifts it to drag it to a meal. The meal under it gets a frame,
  and words on the row say what letting go does. A plan then belongs to that meal and stays
  planned; an eaten entry moves to that meal. Both offer an undo; letting go
  elsewhere changes nothing. The entry's page does the same without
  dragging, and a screen reader gets the meals as actions of the row.
- The first time the diary opens, the sheet "So geht dein Tagebuch" explains
  this in three rows, once per user on this device.
- Plans of a meal show below its eaten food, in full colour in a dashed frame
  with the word "Geplant".
  A plan of a cooked meal carries the tag "Vorgekocht". Tapping a plan opens
  its page: "Verschieben" at the top moves it to another meal or day at once,
  with undo, and the page stays open; a changed amount saves with "Plan
  speichern"; the bin beside the main button removes it at once, with undo
  and without a question. Plans are stored encrypted apart from eaten food,
  so the carryover, the weekly check-in, and the progress never count them,
  and a fresh start deletes them.
- From its day on, a plan has a check button: one tap logs it as planned,
  on its own day and meal (a plan without a meal asks for it), with undo. A Vorrat food takes its stock from a
  pack of the same food, opened packs first, then the oldest; a cooked meal
  takes its portions. When the Vorrat no longer has it, the food is logged
  without stock and the snackbar says "nicht mehr im Vorrat". A meal with
  more than one plan has a button in its heading that eats all of them at
  once, with one undo; its snackbar says when not all of them came from
  the Vorrat.
- Food list views (#1015): "Ansicht" in the food list's tile menu offers
  "Balken" (the default for everyone) and "Liste" (the meal headings with
  their rows; the kcal still planned stand behind the eaten ones, "240 +10 /
  781 kcal"); "Mit Bildern" and "Tabelle" show greyed and cannot be chosen
  yet. In "Balken" all meal times stand in one card, set apart by thin lines. A
  meal time with nothing eaten and nothing planned is a single line: name,
  arrow and "0 / 677". Any other shows a heading with the name, an arrow and
  the fat, carbs and protein of the meal, a thick kcal bar (what was eaten,
  the planned part in the plan colour with "Nach Plan", and "drüber" past the
  meal's part of the day, with "+N" in it where it fits), and a row of food images. A tap on the image row
  opens the meal time: the rows take the place of the images, under the
  word "Gegessen", "Geplant" when nothing was eaten, or "Gegessen und geplant"
  with both, and "Mahlzeit kopieren" with "Alle essen" beside it
  ends them; a tap on that word closes it again. A tap on the heading or
  the bar opens the page of the meal time: macro tiles, "Gegessen",
  "Geplant", the nutrition table, and a fixed button "Hinzufügen" that adds
  food to this meal time and day through the side add menu. The switch
  "Gegessen | Mit Geplantem" shows only with planned entries, the table only
  with entries; on another day than today the date stands under the title.
  That page has no bottom bar. "Balken" needs the "Soll-Strich": turning the Soll-Strich off switches
  the food list to "Liste", and choosing "Balken" or "Zurücksetzen" turns it
  on.
- Each meal heading has a copy icon. It opens "Als Plan kopieren" with that
  meal ticked; other meals of the day can be ticked too, so a whole day can
  be copied. The two-week calendar picks the days, and the button plans every
  food of the ticked meals once per day, in its own meal, with one undo for
  all copies. Copies are always plans, also of eaten food; a combined entry
  keeps no stock source.
- Future days are shown as a plan: the card reads "kcal übrig nach Plan"
  with the day's goal less its plans, drawn in the plan color; the macros
  count the plans too. Without the carryover the goal is the plain goal; with
  "Ausgleichen" it includes the preview of the carryover. The training and
  rest day split still applies. More
  than the goal shows in the error color like on other days. Future days
  show no weekly check-in and no budget details.
- The week balance is a setting ("Wochenbudget") with three modes:
  "Aus", "Nur anzeigen" and "Ausgleichen". It is saved per account, and every
  account starts with "Nur anzeigen". Open "Einstellungen" in the week tile's menu to change it in a menu
  with a line for each mode, or tap the row "Wochenbudget" in the settings next to "Schritte im
  Tagebuch", which opens the same menu. Switching recomputes the whole running run.
  - "Aus" and "Nur anzeigen": every day has only its own goal. The budget
    card, the macro targets, and the sheet "Alle Tage" never count what past
    days were over or under, the card shows nothing about the week, and
    there is no "<Wochentag> abschließen". "Aus" also hides the week card.
  - "Ausgleichen": what finished days of the run were over or under their
    budget moves the budget of the days left. The balance is spread over the
    days left in the run, today included, at most 20 % of the day's goal
    and 350 kcal either way, and never below 1.200 kcal. A pause day and a
    day without entries add nothing. What is left at the run's end is
    dropped. The budget, the macro targets, the widget, and the free kcal
    notices use the budget with the carryover. "Details" shows it as a chip
    ("2.200 − 125 aus der Woche") and a ledger row.
- The week card is a dashboard tile (after the budget card by default) in the modes
  "Nur anzeigen" and "Ausgleichen", with no title and no total: one field for
  each day of the run that holds the shown day, named "Mo" to "So", with
  "Heute" in bold and the shown day framed. A finished day's field fills like
  the kcal line against that day's budget, and only the part above the budget
  is orange; a pause day is hatched, a day without entries is an empty track,
  and coming days are dashed outlines. With "Details" open, numbers stand
  under the finished days: eaten minus that day's budget (+ more in orange, − less, from
  50 kcal off), "Pause", or "leer". A gain goal turns red when short, not
  when over. With the carryover, a day with less budget has a dark piece at
  the front of its field and a day with more has a dashed piece at the end;
  today and every coming day show a preview that assumes the days until then
  hit their budget. A tap on a day opens it in the diary. Without a goal run there is no card.
- "<Wochentag> abschließen" exists only with the carryover. On tomorrow's
  card the button names today's weekday and closes today: today then counts
  as a finished day for tomorrow and every later day of the run, in the
  week card and on the budget cards, also when today is under its budget.
  Tomorrow then counts like a started day: the card shows "kcal übrig" with
  the goal plus that carryover, like today; a snack bar offers undo, and
  "<Wochentag> abgeschlossen" reopens the day on a tap. The carryover stays
  live: food logged later today or edits to earlier days change it. When
  tomorrow starts a new 7-day run or is a pause day, there is no button.
  The closed day is saved on the device and counts only until midnight; a
  switch to another mode and back keeps it until then.
- A new goal starts a new 7-day run on its start day and cuts the old run
  short: the old run's balance reaches no day of the new run, the week card
  of the old run shows only its own days, and the budgets of the old run's
  past days stay as they were.
- Plans on today, or on a closed tomorrow, show in the plan color after the
  eaten share of the kcal and macro lines. The text "Nach Plan" above the big number shows only
  when the day has such plans; on by default, it counts them: the card then
  reads "kcal übrig nach Plan", the details add "<kcal> ohne Plan" and
  "· N geplant" per macro, and the ledger a row "Geplant · eingerechnet".
  Each macro shows the grams left after the plans. The budget sheet then
  lists "Offene Pläne" under what was eaten and ends with "Übrig nach
  Plan". The kcal totals of the meal headings count them too while it
  is on; a reminder without kcal is no counted row. A pause day offers
  it too, though nothing counts there. A practice day and a
  scheduled restart count no plans. The choice is saved on the
  device. Plans of past days never count.
- Plans of the last week that were never eaten or removed stay on their
  day. Today shows a line above the meals that names those days ("Offene
  Pläne vom <day>"); a tap opens the last of them, and the close button
  hides the line until a later day has plans left, saved on the device.
  Days before the first goal are left out, since the calendar cannot open
  them.
- Weekly check-in prompts and success/hint cards.
- Side menu from the menu button on the left of every tab header ("Menü"), at the same place on every tab. The page slides to the right as a
  shrunken card and the menu shows behind it: the user, then Profile,
  household (You), "Utensilien", shopping list (Kitchen),
  settings, appearance, about (App), and "Link account" for guests at the
  bottom. Appearance opens the settings scrolled to the Darstellung section.
  Tapping the card or back closes it.
- Profile page from the side menu:
  - who the user is (name or email, guest mode);
  - the trend weight as the main number, a 14-day chart with weigh-ins as
    dots and the trend as a line, the last weigh-in with its day ("today",
    "yesterday", "3 days ago"), the start weight of the goal, the weekly
    trend, and a button to weigh in;
  - tiles for height, age with birthday, sex, training days with the extra
    kcal, the macro weight with the day since it applies, and the daily
    expenditure (learned or estimated);
  - tapping height, birthday, or sex, or the start weight while no TDEE is
    learned, opens an editor. It shows what changes before it saves: with a
    learned TDEE the calorie goal stays and only the macros follow; without
    one the edit corrects the goal from its start and the calorie goal is
    calculated again.
  - the training tile shows the training days of the current 7-day run.
    Tapping it plans them for this run only, like the weekly check-in; the
    editor shows each changed day's calorie goal, the other days that give
    or take calories, and the run total before it saves. A plan drops the
    day types picked in the diary for that run, so the run total is the
    daily goal times seven again.

## Calories And Burn Week

- Manual calorie entry create, edit, details, and delete flows.
- Amount changes on a logged entry, with undo. An entry logged from the
  inventory moves the stock with it when the item is measured in grams or
  milliliters.
- Barcode-based calorie entry lookup.
- Nutrition label scan handoff when barcode products are missing nutrition.
- Calorie goal setup and goal-start shifting.
- Calorie calculator using sex, weight, height, age, activity level, goal mode,
  and goal speed. Once the body data is known, setting a new goal lists sex,
  height, and age as a plain list with "Edit in profile" instead of asking
  them again; the link closes the goal sheet and opens the profile page.
  Editing the running goal from the learned TDEE shows the same list.
- Setting a new goal from the learned TDEE is one short sheet: the new daily
  target on top, then one row each for the target weight, the pace, and the
  start day. Tapping the target or pace row opens its slider or wheel below
  it; the pace wheel offers the onboarding's 0.05 to 1.5 kg per week and
  shows when the target is reached at that pace. Body data is edited in the
  profile. The sheet has a drag handle, closes with a swipe down, and has
  "Abbrechen" next to "Ziel speichern".
- Learned TDEE recalculation from tracked data: a daily estimate from the
  first goal on; the weekly check-in takes its value at the end of the week,
  and the TDEE of past runs shows the daily estimate too. It starts from the
  plan of the first goal and moves at most 150 kcal per week. It stays where
  it is before the second weigh-in and after two weeks without a weigh-in.
- The daily calorie goal follows the daily TDEE: each day's goal moves by
  how far the estimate changed since the goal was set, using the estimate
  of the day before so a day's own food never raises its own goal. Days keep
  their goal after the week ends; the carryover still starts fresh each
  week. The check-in moves the goal at most 200 kcal from the corrected goal
  of the week's last day.
- Weekly check-in with weight trend, learned TDEE, target refresh, and blocking
  reasons for missing intake or weight data. It is a tall sheet in four
  steps: a look back since the goal start (trend, eaten, training days, weight
  chart, and the TDEE of each run) with the measured TDEE and the goal it
  gives, and a link to change the goal; the training days of
  the next run, which start empty ("Wie letzter Run" plans the last ones
  again, and the date chips and the bars of the week chart switch a day);
  the progress photos of a pose
  ("Dein Weg bisher": the first since the goal start, the one nearest
  halfway, and today's, each with day and weight), where the slot of today
  adds or replaces today's photo and "Weiter" skips it; and the new targets
  with the
  training and rest day split and the macros before and after. "Woche
  starten" applies the measured TDEE and saves the training days; there is
  no option to keep the previous TDEE, since the goal follows the daily TDEE
  anyway. A reached goal shows a
  congratulations page instead of the look back. The goal sheet that the
  check-in opens has a tonal back arrow. Leaving it without a new goal, by the
  arrow, "Abbrechen", or a swipe, opens the check-in again on the same step
  with the training days chosen so far, still undecided. A check-in swiped away or
  put off with "Später" also keeps its step and choices for "Fortsetzen"
  while the diary stays open.
- Burn Week budget model with daily goal, activity credit, the optional
  carryover, skipped days, remaining calories, and details sheet.
- Macro tracking for protein, carbs, fat, and extended nutrient fields.
- Protein and fat targets in g/kg: 1.6 g protein, 2.0 g while losing weight
  with training; 0.8 g fat for men, 0.9 g for women. The training days decide
  until the user sets sport in the macro settings. Carbs get the rest of the
  kcal, but at most 40 percent. What lies above that on the weekly average
  goes to protein up to 2.0 g/kg, so protein stays the same every day unless
  a day's budget is very small (see below); the rest goes to fat. A custom protein value stays as set. A carryover counts
  like a change of the day's kcal: the macros follow the same rules for the
  goal plus the carryover. On a small budget carbs keep 100 g first: fat
  drops to its floor (0.6 g/kg or 20 percent of the kcal); below that, carbs
  get the rest, so they can fall under 100 g. Protein never drops. When even
  protein and the fat floor need more kcal than the day has, the targets add
  up to more than the goal. Above a BMI of 25 only 40 percent
  of the extra weight counts (adjusted body weight), so heavy users get
  realistic targets. Those users see the adjusted weight and a medical
  disclaimer on the onboarding summary and in the macro settings. There the
  long note shows a few lines and "Mehr" opens it; "Weniger" closes it again. No training
  days are preset.
- The body weight for the protein and fat targets follows the user week by
  week. Each 7-day check-in saves the trend weight of its last day, and a
  new calculated goal saves its
  start weight. A day uses the latest of these on or before it, so the macros
  stay fixed within a week and past days keep their targets.
- Inventory-backed delete/restore behavior for entries created from stock.

## Fortschritt

- The Fortschritt tab shows the chosen goal as tiles on one screen. "Dieses
  Ziel" is the running goal, "Frühere" opens a menu of the ended goals with
  their time ("Aug. bis Sept."), and "Alles" covers every goal from the first
  start. The choice counts for every tile and the page behind it. A tap on a
  tile opens its page:
  - "Gewicht": the trend weight, its pace, and the way from the start to the
    goal weight as a line, with a wedge around the forecast and the day it
    arrives. Without movement or against the goal there is no day; against the
    goal the pace is orange and the daily calories that lead back show. The
    page draws the trend and the weigh-ins, joined by a soft curve; from 8 days
    without a weigh-in the curve stops and the trend is dashed. Below it are
    the kg left, the last three weigh-ins, and "Alle Gewichte", which opens the
    weight list.
  - "Verbrauch": the TDEE of today with a line of the last months and how sure
    it is ("ziemlich sicher" to "noch unsicher"). The page draws the TDEE with
    the range in which the real one probably lies, narrower with every weigh-in
    and full day, and what was eaten per week as bars, then the average eaten
    per day with its macros and the next "Rückblick".
  - "Dieser Abschnitt" (only for the running goal): the average of the full days
    against their goal. The page shows the kcal left in the 7-day run, a bar
    per day against the goal of that day, and the average macros. Losing or
    keeping the weight, the part over the goal is orange; gaining, a finished
    day below the goal has a red number.
  - "Fotos": the first and the newest photo. The page has pose chips, "Vorher"
    next to "Nachher" with day and weight (a tile without a photo of the pose
    says "Kein Foto"), the weight change, and the weeks in between.
    "Vergleichen" works from two photos of the pose and lays both on top of
    each other with a slider; both days can be picked. "Foto hinzufügen" opens
    the capture sheet with the chosen pose (not for an earlier goal). "Alle
    Fotos" opens every photo grouped by goal, newest first; a long press
    deletes a photo after a question.
  - "Trainingstage": how much more kcal, fat, carbs, and protein are eaten on
    training days than on normal days, up to yesterday, with a bar for each.
- The charts of "Gewicht" and "Verbrauch" show 4 weeks, 3 months, or all days;
  arrows move the period. A tap or a finger sliding sideways picks a day, and
  its values replace the head of the page; the chart does not move.
- The button of the bar ("Erfassen") opens the Fortschritt actions:
  - "Wiegen" opens the weight entry for today, filled with the newest single
    weighing (not the chart's last weigh-in). It adds a weighing; saving
    updates the weight trend and the goal right away.
  - "Foto" opens a sheet for a progress photo: a pose (vorne, seitlich,
    hinten), a day (today or any earlier day, for photos from before the
    app), an optional weight, and "Kamera" or "Aus Galerie". The photo is
    saved at once; a day holds one photo per pose, and a new one replaces
    the old. A typed weight stays on the photo and never becomes a weigh-in;
    without it the weight of the day applies.
- The weight list "Gewichte" opens from the page "Gewicht" and from the
  profile's weight card. Chips "Ziel" (default), "4 Wochen", and "Alles"
  pick the range. At the top: the trend change since the start of the range
  ("Seit Zielstart 7. Sept."), the trend, the kg still to go to the goal
  weight (hidden once it is reached or while maintaining), and the average
  pace per week over the range;
  below, the weight chart with the goal weight as a dashed orange line.
  Then every weighing as its own row (day, time, kg, "Von Hand" or
  "Waage"), newest first, grouped by the 7-day runs of the goal ("Run 3 ·
  seit Mo., 21.9.") with the trend at the end of the run and its change.
  Days without a counting goal form 7-day blocks without a number. Dates of
  another year show the year. The plus button opens the weight entry for
  today. Without a Health connection, a card "Waage automatisch übernehmen"
  offers "Health verbinden"; once dismissed, a heart icon in the header does
  the same.
  A tap on a weighing opens its sheet. A weighing of your own (by hand, or
  saved from the app to Health on this device) opens the edit sheet: weight,
  day, time, and delete. Other weighings open an info sheet with "Ignorieren"
  or "Wieder zählen" and, for other apps, "In Health öffnen". A weight the app
  saved to Health on another device is view-only, with a hint. An ignored
  weighing is greyed out in the list, shown as a hollow point in the chart,
  and no longer counts for the trend, on all devices.
- Progress photos are end-to-end encrypted with a key of their own, stored
  under a random name, never shared with the household, and deleted with a
  fresh start of the data key. Their location, device, and time metadata is
  removed before the upload.

### Data Export

- "Exportieren" in the Fortschritt "Mehr" menu and "Daten exportieren" in
  Einstellungen › App open the same page. The user picks who the export is
  for and the period, then "Teilen" opens the system share sheet
  ("Speichern" for "Für mich").
- **Für wen:** "Meine KI" shares a text file (`.txt`, Markdown inside) or
  copies the text to the clipboard ("Kopieren"), with a ready question on
  top, the fields explained, the goals, an overview, and every day with its
  meals and foods. "Ernährungsberater" shares a PDF report and
  an Excel table (`.xlsx`). "Für mich" saves the PDF report on the device
  ("Speichern" opens the system save dialog).
- **Zeitraum:** the current goal (default), "Alle Daten" (every goal), one
  or more goals from a menu ("Ziele", ticking a goal adds the goals in
  between, tapping a goal inside ends the range there), the last 7 days,
  4 weeks, or 3 months, or days from a calendar. A line under the chips
  says what the export holds: days, entries, and weighings. Nothing
  before the start of the first goal is offered: longer ranges start there
  and the calendar starts on that day.
- **Content:** the goals that ran in the period (mode, dates, weights, pace,
  base kcal), the parts of the day, and per day the day type, the kcal and
  macro goals, what was eaten per meal and per food with its amount, the
  weighing, the trend weight, the TDEE, and the TDEE daily value. A food
  counted from a recipe's AI estimate is marked ("· Nährwerte geschätzt"). The
  TDEE is the one Fortschritt shows as its line, with training already in it;
  the daily value ("Tageswert") is the TDEE that the smoothed food and the
  weight trend of the day give, before the TDEE's daily cap, and
  only days with entries have one. The overview and the PDF tile show the
  average of both; the text for "Meine KI" explains the daily value and that
  training is part of the TDEE. Planned entries are
  not exported.
- **PDF report:** page 1 holds the key numbers, the goals, a chart of food,
  weight, and TDEE together, weight as bars, the TDEE as a line, kcal eaten
  against the goal by day type, and the average macros against their goals
  with the eaten parts of the day. The pages after it list every day with
  its foods.
- **Excel:** sheets for days, meals (with each meal's part of the kcal goal),
  foods, and goals with the parts of the day; numbers stay numbers.
- The data is end-to-end encrypted, so the files are written on the device.
  A line on the page says the file is not encrypted.

## Activity And Weight

- Activity and weight section used by the diary.
- Manual and imported weight data. The weight dialog only adds a weighing;
  changing or deleting one happens in the weight list.
- Weight prompt when today has no weight, on today's diary page. Dismissing it
  hides it for that day.
- Health connection actions from diary-owned surfaces.

## Health Integration

- Health Connect and Apple Health connection/disconnection flows.
- Health access status, permission, history, install, and unsupported states.
- Imported weight data. A device with Health access copies its weighings
  since the first goal into the cloud, so every device of the user computes
  the trend, the TDEE, and the check-in from the same weights, also one
  without Health access. A weighing deleted in Health within the last 30
  days is deleted in the cloud on the next sync, once no other device still
  has it in its Health.
- Manual weights. Every weighing is its own entry; several a day are fine.
  All weights of a day, manual and from Health, count as their median.
  Saving to Health does not remove the manual entries of the day.
- Weight, trend, and TDEE start at the first goal; earlier weighings do not
  settle the trend in advance.
- Platform stubs for unsupported targets.

## Inventory

- The Vorrat is one flat list of foods and prepared meals. The header shows
  "Vorrat" with no count above it. Next to the
  search field sit "Sortieren" and a Liste/Kacheln button; Kacheln shows a
  grid of small tiles for a quick overview. While the list scrolls, the
  header scrolls away and the search row with both buttons stays at the top;
  in selection mode the header stays, because it holds the selection actions.
- Quick filter chips with counts: Alle, Offen (partly used), Verplant (foods
  and cooked meals that open plans or running cook runs take from),
  Mahlzeiten, Fast leer (under a quarter left). The chip starts at Alle on every visit.
- An eat that takes from the Vorrat and leaves the food at or below the
  "Fast leer" mark asks "Auf die Einkaufsliste setzen?" with "Auf die Liste"
  and "Nicht jetzt". The question shows picture and name of the food, and
  "Vorrat ist bald leer" or, when nothing is left, "Vorrat ist leer"; after a
  meal it shows every food that runs low. It asks once until the food is
  restocked, and not when the food is on the shopping list already.
- Each row shows a framed picture (photo, ingredient photos of a
  meal, or its drawn icon, else the first letter), the name, the amount left and the full amount,
  brand, the kcal of 100 g or 100 ml (of a meal: of one portion or piece) in a grey
  bar under the picture, none when unknown (for a meal its portions or its missing
  ingredients; "Aus Rezept" or "Kombiniert" names where a meal comes from), and a stock bar with one segment per pack, or per portion for
  a meal. Under a quarter left the amount and the bar turn orange with "fast
  leer".
- A food that open plans or running cook runs (see Kochmodus) take stock
  from names that amount ("250 verplant")
  in place of the full amount, and its stock bar draws the planned part in the
  plan color; a tile draws the planned part too. When its plans need more
  than the pack has, the row names what is missing instead, in orange ("100
  fehlen"). A cooked meal does the same
  with its planned portions ("2 Port. verplant"). A meal plan that the
  meal's portions left cannot cover shows "fehlt" in the diary but stays out of
  the shopping block.
- The Sortieren sheet sorts by added, eaten, name or amount; tapping the
  chosen field again flips its direction. Until the user changes it, the
  list sorts by last eaten, newest first. It also holds "Verbrauchte
  ausblenden" and "Nach Beleg". Changes apply at once and survive a restart.
- Add items from receipts, barcode, search, or AI suggestion.
- Inventory item edit, consumption, sort-out, and delete flows.
- Tapping an item row opens the item hub: the food label eat page plus an
  "Item" card with add to shopping list, edit, and replace product. A trash
  icon beside the main button ("Aussortieren", as on the diary entry page)
  asks for the amount only, no reason. A part goes at once and the item
  keeps the rest; everything, or an item with nothing left, asks once with
  the confirm dialog and then removes the item, with undo. The app writes no
  waste record of it.
  The rarer eat actions sit at the top of that card instead of on the page:
  "Nicht essbaren Anteil abziehen" (foods in g or ml) opens the inedible
  field on the page, which stays there while it is open or holds a value,
  and "Mit anderem Lebensmittel kombinieren" (foods with nutrition values)
  starts a meal. A used-up item offers neither, and a started meal hides
  both. Action dialogs open over the hub, so cancelling one returns to it. A
  finished edit, replace or remove closes the hub; adding to the shopping
  list keeps it open. A used-up item shows only the card and the trash
  icon, and its main button adds it to the shopping list. Rows have no
  action buttons of their own.
- The item hub can log other foods together with its item: "Mit
  anderem Lebensmittel kombinieren" in the Item card and "+ Lebensmittel
  hinzufügen" under the meal's rows close the hub, and the Vorrat continues
  the meal in its selection mode with the hub's item and the foods picked so
  far already selected. Amounts entered on the eat page or in Kombinieren
  are kept on the way through the selection; a food deselected, or the end
  of the selection, drops its amount, and so does an amount above the
  stock, which gives the default. In the
  selection mode the Vorrat search field still filters the list, and a row
  below it ("„Reis“ im Katalog suchen") searches the catalog for the typed
  text; a food found there joins the selection with the amount entered on
  its eat page, as a row with an x to remove it. "Lebensmittel kombinieren"
  needs two foods, one of them from the stock, and opens the hub of the
  item the selection started from. Only stock items with nutrition values
  and stock, counted in grams or milliliters, join the meal; others stay
  out with "Dieses Lebensmittel hat keine Nährwerte zum Zusammenrechnen."
  The search text is cleared when the selection ends. Stock items
  join with 100 g or ml. There is no ruler: a tap on a food's row or its
  amount opens one number field with the number selected, so typing
  replaces it, such as 137 g. A picked food refuses a typed amount that is
  no number ("Bitte gültige Zahlen eingeben.") or more than its stock
  ("Nur noch 250 g da."; a food found by search above its limit shows the
  first text) and goes back to its amount from when the field opened; an
  empty field does the same. The typed text stays. The hub item's own row
  checks its amount like its eat page when the meal is confirmed, and also
  says how much is left when it is more than the stock.
  The hub then shows all foods' images side by side in its header (the rows
  carry no images), the meal name, and one
  nutrition label for the whole meal, per 100 g and in total ("–" when one
  food lacks energy or a macro; another value that a food lacks adds up the
  foods that list it and shows as a minimum, "mind. 2 g"; no per-100 column
  when grams and milliliters mix),
  and the main button "In Vorrat" keeps the picked foods in stock as one
  prepared meal "A + B" and opens its "Gekocht" step (kicker "Kombiniert"):
  Portionen or Stück and the count, "Gewicht · N g aus den Zutaten" (the sum
  of the ingredients when all are in grams; "Gewicht stimmt nicht? Mit
  Behälter wiegen" shows the container and the scale instead), and the "Ins
  Kochbuch" switch. Closing that step asks "Mahlzeit verwerfen?" ("Die Zutaten gehen
  zurück in den Vorrat."); discarding returns the stock and deletes foods
  found by search again, also when the step is opened again later from
  "Offen". Until the step is saved the meal is open like a
  pot from a Vorlage. The grey "Mahlzeit ins Tagebuch"
  saves one combined diary entry named "A + B" instead. The entry keeps
  saturated and polyunsaturated fat, sugar, fiber and salt; a value that some
  food does not list stays, marked as a minimum. The entry and every stock change are written together. A
  combined entry cannot change its amount or be eaten again; deleting it
  can return the stock of every food.
  While other foods are picked, the Item card hides "Bearbeiten". A food found by search skips the
  product editor when its label is complete and opens on its eat page
  (label, amount, button "Add"); "Bearbeiten" there opens the editor and
  comes back to the eat page.
- Amount parsing and unit handling for grams, milliliters, pieces, and custom
  serving data.
- Receipt grouping ("Nach Beleg" in the Sortieren sheet).
- Household inventory activity timeline for stock changes. A row shows the
  picture the food had at the time, framed like a Vorrat row, with the action
  (added, eaten, sorted out, ...) as a small round badge at its lower right;
  a food without a picture keeps the action icon alone. The row's sentence
  names the action for screen readers.
- Add-to-shopping-list and buy-again actions.
- A food or meal opens with a fade; its picture stays in its row.
- A long press selects foods; "Lebensmittel kombinieren" opens the item hub of the food
  the selection started from (else of the first selected food) with the
  others already combined, so the meal is logged or kept in the Vorrat
  there.
- Tapping a prepared meal opens its detail page: the meal eat page plus a
  "Zutaten" box (every ingredient with picture and its amount in the whole
  meal; missing recipe ingredients in orange with "Zutat ergänzen" and "Zutat
  ignorieren"; ignored ones greyed and struck through, "Ignoriert – zählt
  nicht mit", with "Zutat ergänzen" and "Nicht mehr ignorieren") and a
  "Mahlzeit" card with edit, save as recipe, "Gewicht ändern", unbundle and
  "Wegwerfen". "Wegwerfen" asks for the number of portions only, no reason; a
  part goes at once, all portions ask once with the confirm dialog and then
  remove the meal, without undo. A meal with missing ingredients can be
  logged once they are filled or ignored; ignored rows stay on the meal and count for nothing.
- Each ingredient has an x ("Zuordnung entfernen") while no portion is gone:
  it takes the food out of the meal again, the reverse of filling its row.
  Its row is open again (the recipe row it filled, its share of the row
  when several foods filled it, else its own amount and name), the totals
  are summed from the other ingredients, and its amount goes back to the
  Vorrat item, also for a food assigned while cooking or found by search.
- "Anders teilen" divides a cooked meal into another number of portions, for
  example 3 instead of 4. The sheet shows what one new portion holds (grams
  when the weight is known, kcal, fat, carbs, protein) and saves with "In 3
  Portionen teilen"; afterwards the meal reads as if it had been cooked that
  way, with the same food, and the eat page's amount is one portion again. It is
  a row of the meal's page only while every portion is there, the meal is out
  of the pot, in portions, and has no open row: after a portion is eaten or
  thrown away it is gone, and it comes back when the diary entry of that
  portion is deleted.
- "Gewicht ändern" weighs a cooked meal again at any time, for example cold
  the next morning before it is portioned. A meal weighed in its pot at
  "Gekocht" asks for the pot on the scale and takes the empty pot off
  ("− leerer Topf 1180 g = 1200 g im Topf"); any other meal asks for the
  weight of the food. The weight counts in whole grams up to 99999 g; a
  decimal comma is rounded and "1.250" is 1250 g. A pot no heavier than
  empty blocks saving. Before the first portion is gone the dialog asks for
  the whole dish, afterwards for what is left ("2 von 4 Portionen"), and the
  whole dish counts as that weight scaled to all portions. The weighing is
  stored for the household like one on the eat page: grams per portion, the
  grams of the portion list, the "Je 100 g" column and the grams in the Vorrat
  row follow it. A portion stays its share of the meal's nutrients, so its
  kcal and the diary entries made before do not change. Pieces, a meal in
  the pot and an eaten-up meal have no "Gewicht ändern".
- The nutrition label of a meal (eat page, detail page and meal editor)
  shows every value its ingredients' labels have, not only energy and the
  macros. Energy and the macros are the meal's own totals, which the diary
  entry logs. A value that only some ingredients list shows "–" (as on the
  combined label of the item hub), and one that no ingredient lists is left
  out. In the "Zutaten" box an ingredient whose label lacks one of the
  seven EU values says "Nährwerte unvollständig", so the user sees why the
  meal's label is short.
- "Zutat ergänzen" opens the "Zeile füllen" sheet: when the row has an
  amount, the best Vorrat match comes first with how much is left and
  "Übernehmen", which uses the row's amount. Below it: "Vorrat" (pick other
  Vorrat foods), "Suche", "Barcode", "KI", "Auf die Einkaufsliste", and
  "Zeile ignorieren". "Auf die Einkaufsliste" puts the row's text on the
  shopping list as it is written, unless that text is listed already, and
  leaves the row as it is; ignored rows offer it too. Search,
  barcode, and AI open the food pick at that tool; the found food's eat page
  asks the amount, the food is added to the Vorrat with exactly that amount
  and used up for the row. This also fills rows without an amount ("Salz").
  If the row cannot be filled, the added food is removed again.
- Editing a meal opens the meal editor, drawn like the eat page: picture
  (tap for camera, gallery or remove) and name, one row per ingredient with
  an amount and a remove button, the open and ignored rows,
  "+ Lebensmittel hinzufügen" (stock foods only, 100 g or ml each), the
  portions and the nutrition label of the edited meal (minimums as on the
  item hub). Two ingredients from the same Vorrat item stay two separate
  rows, each with its own amount and x. There is no ruler: a tap on a row
  or its amount opens one number field with the number selected, and the
  row and the totals follow what is typed. A wrong or empty entry returns
  the food to its amount from when the field opened. A wrong one says "Bitte
  gültige Zahlen eingeben.", more than there is "Nur noch 150 g da." (with
  the real amount), and the typed text stays; an empty field says nothing. Pieces show as pieces ("1 Stk"), and
  a tap on them opens no field. Removing an
  ingredient only takes its food out, like its x on the detail page: the
  ingredient comes back as an open row. Saving never fills an open row by
  itself, neither with a food added through "+ Lebensmittel hinzufügen" nor
  with a raised amount; open rows are filled only through "Zutat ergänzen"
  → "Zeile füllen". The x of an open or ignored row
  deletes the row from the meal; a meal keeps at least one ingredient or
  open row. "Rückgängig" after saving puts the meal back with its
  ingredients, rows and stock. Once portions are eaten, only name and
  picture change. A combined meal that was never weighed weighs the sum of
  its ingredients, also after editing, after the x and after "Zeile
  füllen"; a weighed one keeps its weight.
- Global food item matching and serving suggestions for future adds.

## Receipt Scanner And Review

- Receipt capture with the document scanner, up to 10 pages; the scanner also
  offers a gallery photo to crop (Android with Google Play services: button in
  the scanner; iOS: camera or gallery choice first, the photo shrunk to
  2048 px). The file entry keeps a photo at full size.
- Receipt upload from image or PDF.
- Shared receipt intake from platform share intents, also when the sender
  adds a text to the file.
- Batch receipt processing with queued, processing, done, failed, and reviewed
  states.
- AI receipt analysis: photos and PDFs go straight to a Firebase AI server
  prompt template (`receipt-parse-template`), so the prompt can change
  without an app release. Overlapping photos of one long receipt are merged.
  The analysis runs without a dialog: the cook stays where the scan started
  and can keep using the app; a shared receipt opens the Vorrat. While it
  runs, the Vorrat hint shows a loading circle and only "Verwerfen".
- When an analysis ends, a bar at the bottom says "Analyse ist fertig" (Beleg
  öffnen / Später) or "Analyse fehlgeschlagen" (Erneut analysieren / Später),
  wherever the cook is. It does not time out, several bars come one after the
  other, and the review never opens by itself. After an app restart no bar
  shows; the Vorrat hint offers "Erneut analysieren". An analysis that ends
  after a sign-out or an account change shows no bar.
- A draft that cannot be read after a partial save offers only "Verwerfen".
  When "Erneut analysieren" cannot load the draft, an error message shows.
- Lines that are clearly not food (bags, drugstore and cleaning products, pet
  food) start deselected in the review; the user can select them again.
- Unmatched lines show a readable product name; the printed receipt text
  stays visible and is used to learn product matches.
- Receipt review page with detected items, prices, receipt date, store, and
  original receipt preview.
- Item review editing for name, brand, category, quantity, unit price, weight,
  unit, deposit/discount state, and discount rows.
- Only a line the cook assigned to a product before (same printed line, same
  store) is pre-filled. Every other line shows its best candidate as a
  suggestion that the cook taps to accept; there is no "accept all" button.
  Candidates come in this order: the cook's own match, a match of other users,
  server hits in server order, then own and catalog hits.
- A suggestion the cook did not accept is not learned and sends no feedback;
  a pre-filled line the cook did not change is not learned again.
- Candidate selection and manual product search from receipt items.
- An open receipt line has a barcode button that opens the search with the
  camera. A tapped hit with kcal, fat, carbs, and protein goes to the line at
  once; without them the product form opens first.
- Receipt price summary for total, savable items, and excluded lines.
- Save reviewed receipt items into inventory.
- A product the cook creates on a receipt with a barcode goes into the shared
  catalog and its barcode is recorded, like a product created in the Vorrat.
  Without a barcode, as an AI estimate, or as a plain food, it stays private.
- Every receipt is saved as a draft on the phone before the analysis starts,
  whether it comes from the camera, a file, or a share. The draft keeps the
  photos or PDF, the analysis result, and every change in the review. Nothing
  disappears by itself: a failed or cancelled analysis, a closed app, or a
  restart leaves the draft.
- An unfinished receipt shows as a hint at the top of the Vorrat, not at app
  start. With one draft it names store and date and offers "Fortsetzen" and
  "Verwerfen". "Fortsetzen" brings back the exact review state without a new
  analysis. A receipt without an analysis result reads "Beleg vom 09.12.,
  14:30 noch nicht analysiert" and offers "Erneut analysieren" with the kept
  photos, and "Verwerfen". A draft that can no longer be read offers the same.
- Several unfinished receipts show as one line "N Belege noch nicht fertig"
  that opens a list; each can be resumed or discarded on its own.
- "Verwerfen" asks before it deletes the draft and its photos. After a partial
  save it also asks whether the items already saved stay in the Vorrat.
- A failed save keeps the draft and the review open with an error and a retry.
  Saving again writes no item twice and leaves changes to already saved items
  alone.
- When the unfinished receipts cannot be loaded, the Vorrat hint shows an
  error line.
- After a successful save the receipt is no longer unfinished, but its photos
  stay on the phone.
- Drafts and their photos stay on the phone, never in the account, and show
  only for the account that made them.

## Product Search And Manual Add

- One product search page with barcode, AI, and own-product actions, and the product editor.
  The page has no title; the hint in the search field names the way in
  (eat, add to the Vorrat, combine, replace a product, a receipt or recipe
  line). Empty, it lists "Zuletzt" with kcal and macros. Typed, it shows
  your own packs from the Vorrat first, then up to three plain foods
  ("Apfel", "Reis, gekocht"), then brands under "Bestimmte Marke". Brand hits
  show kcal, fat, carbs, and protein: the kcal stand in a bar directly below
  the picture, fat, carbs, and protein beside it in fixed columns. What the
  Vorrat holds ("231 ml da", "1 Stück da") stands at the end of the first
  line, beside the name. The right end of the second line says what the plus
  takes ("90 g", "1 Stück", "500 g"); a row without a plus shows the package
  size. With less in the Vorrat than typed it says what is left. A grey kcal
  bar holds for 100 g or 100 ml, a light one for the typed amount. A food that lacks a value says
  "Nährwerte fehlen" and has a pencil instead of the plus; the pencil opens
  its page to fill it in. A food that was made only for eating has no package
  size. Every row
  has a picture: the product photo, else the icon the household knows for
  the name, else the first letter. "Mit KI schätzen" and "Selbst eintragen"
  are always there, above the keyboard and above the bar; while something is
  collected, their result joins the collection. Without a
  connection or without the plain-food list the page still finds products.
  When the Vorrat cannot be read, one quiet line says so and the hits can
  still be added as new foods.
- In the diary search and the Vorrat's add search every row has a plus. It
  collects the food and the search stays open ("Noch etwas?"); a tap on the
  check mark takes it out again. In the diary the plus takes the smallest
  portion of the food; in the Vorrat it takes the whole pack or one piece.
  For a loose food without pack or piece, the plus asks "Wie viel …?"; a tap
  on a suggested amount such as "500 g" takes the food at once. A bar above
  the keyboard counts what is collected and names the last food with its
  amount (a long name wraps, the amount stays whole); a tap opens the list with amounts and macros, where
  each amount can be changed (the old number is selected, so the first digit
  replaces it) or removed; below it the nutrition table shows the sum of all
  collected foods. Amounts from 1000 g or ml show as "1 kg" or "1 l".
  "Ins Tagebuch" or "In den Vorrat" saves everything at once. The list stays
  on screen while it saves, then the diary or the Vorrat shows. In the diary
  the list has the day and meal on a pill at the top, which changes them, and
  "Planen" with an arrow for several days, which plans everything collected
  instead of eating it; on a later day the button says "Einplanen". If
  saving fails, what was saved leaves the list and the rest stays for
  another try. Leaving with something collected asks first. A tap on a row
  outside the plus opens the page of that one food; with something
  collected its button says "Hinzufügen" and it has no "Planen". Closing the
  page of a food that was completed in the form opens the form again with
  its values and photos. Receipt lines, recipe lines, and "Kombinieren" take
  exactly one food and have no plus.
- The scan button opens the camera under the search field. Typing, speaking,
  and its "x" close it; after a scanned food is collected it opens again.
- A barcode scan fills the search with the code and shows the hits; it never
  collects by itself. In the diary, the Vorrat, and for a receipt line the
  hits come from the catalog, the search server, and the codes other users assigned. Products
  with equal values show once; a product with other values shows as a
  product of its own. A pack in the Vorrat stands on top.
- An amount typed with the food, such as "200g apfel" or "milch 400ml",
  searches only the name. The plus and the page take the amount and the rows
  show their values for it, with a light kcal bar instead of the grey one.
  A number without a unit or a percentage stays in the search word. This works in the diary and the Vorrat only.
- "Erstellen" in the product form writes a product with a barcode to the
  shared catalog at once in the diary and the Vorrat, so the next search and
  scan find it with its values, also before it is entered. In "Kombinieren"
  and the recipe line search it is shared when the cook saves the food.
  Without a barcode it stays private until it is entered.
- Plain foods come in the order the way in needs: eaten form first for the
  diary and "Kombinieren", raw first for the Vorrat, receipts, and recipe
  lines. The recipe line search shows them below your own Vorrat foods; when
  the weight of one piece is unknown, it asks how much.
- Adding a plain food to the Vorrat that is counted in pieces asks for pieces,
  not packages. Several foods at once also come from the receipt scan.
- Barcode scan lookup with multiple-candidate picker and not-found handling.
- Offline an empty search result, also after a barcode scan into the search,
  says "Ohne Verbindung keine Suche" instead of "Keine passenden Produkte
  gefunden". Once the device is online again, the search runs once more by
  itself.
- Text search lists the shared catalog first, then Open Food Facts. Catalog
  foods without a barcode that another user made, such as an AI meal, come
  last, so a plain product that matches ranks above them; the user's own
  stay with the catalog results. A food from before the catalog recorded
  its author counts as another user's (#655).
- Voice search for manual product text where supported.
- AI food creation from photos and/or a description (one of both is
  enough), with quick phrases such as "large portion". The server prompt
  template `food-estimate-template` can change without an app release.
- The AI result opens on the eat page: photo, name, nutrition label, amount
  the dock with the estimated portion, the ingredients with grams and kcal, and
  lean / normal / rich chips that shift the energy. Confirm logs the food
  when opened from the diary and adds it to the Vorrat otherwise, with no
  Vorrat page after it. In the Vorrat the "Ins Tagebuch" icon beside the
  button eats the food instead, and "Planen" at the top adds it to the Vorrat
  and plans it from there, so the plan eats it on its day (#946); in the diary
  "Planen" plans it, also for today; its arrow plans several days, as on the
  eat page of a Vorrat item. "Analyze again" returns to the input.
- Confirm closes the page right away. The first photo becomes the food's
  private picture (`users/{uid}/food_photos/`): the food keeps its Storage
  address, which shows from the local image cache while the photo uploads
  in the background. A failed upload waits on the device and says so, also
  after the page closed (#845, #849).
- An AI food is the user's own meal: saving it adds it to the Vorrat or
  the diary only, not to the shared catalog, so other users do not find
  it (#655). The food keeps a mark "estimated by the AI", so it also
  stays private after it is edited, reopened, picked again from the recent
  items, or used in "Produkt ersetzen", and it never records a barcode for
  other users' scans or a shared serving suggestion; its last serving is
  remembered for its user only (#701). AI foods saved before the mark existed are
  not known as such.
- A product the user types without picking a search hit goes into the
  shared catalog only with a barcode, as packaged goods; without one, such
  as a home-made dish, it stays the user's own. A picked catalog product
  records its barcode and fills fields the catalog still misses, and an
  Open Food Facts hit joins the catalog. "Produkt ersetzen" shares the same
  way as adding a new Vorrat item, so an own food picked again from the
  recent items stays private there too.
- The Vorrat eat page of an AI food shows lean / normal / rich chips under
  its name and its ingredients, collapsed, below the amount. A chip saves
  the level on the item at once: its nutrition follows the level from then
  on, also for a partly eaten food, and entries already eaten keep theirs.
  Eating waits until the level is saved (#763).
- "Neu analysieren", the first line of its item card, opens the AI page
  with the food's photos and description. "Übernehmen" on the result
  replaces the name, nutrition, portion, estimate and photos; the stock and
  the dates stay, also for a partly eaten food. Photos removed there go.
  Only photos added there are uploaded. The snackbar can undo it (#763).
- The product editor looks like the eat page: image, brand and name as
  inputs, package size with a unit switch, and the nutrition label with an
  input per 100 g. All seven values of the EU label (energy, fat, saturates,
  carbohydrate, sugars, protein, salt) are required; a missing one is
  framed. Polyunsaturates and fibre come from the "+" row.
- Editing a food that exists already (a stock item's "Bearbeiten", or
  "Bearbeiten" on the eat or Vorrat page of a picked food) opens the editor
  with "Fertig" instead of "Erstellen" (#489): it closes without saving or
  uploading anything. Once a value, the unit, the barcode or its "has none"
  mark changes, or a photo is taken, the button says "Änderungen
  speichern". A value written another way ("1,50" for 1.5, spaces around a
  text) is no change, and changing a value back shows "Fertig" again. A
  missing value does not block "Fertig"; the line above the button still
  names it. Reopening the form of a product that is not created yet keeps
  "Erstellen".
- From the Vorrat's own add sheet (not when a flow such as cooking picks an
  ingredient), the Vorrat page after a pick also has "Planen" at the
  top and an "Ins Tagebuch" icon next to "In Vorrat": "Ins Tagebuch" opens the eat page
  and eats the product instead of storing it; "Planen" asks for the day first
  (from today on, like every plan button) and opens the eat page on it, where
  the button says "Einplanen": the picked packages go into the Vorrat and the
  plan eats from them on its day, also for today (#946).
- A package size in pieces ("10 Stück") shows a "Grams per piece" input.
  The grams become the product's serving, so the eat page offers one piece
  in grams; an OFF serving such as "1 Ei (60 g)" fills it.
- Missing values hint: after a pick, a quiet line names what the product
  lacks ("Missing: Package size, Salt – add") and opens the editor on tap.
  It never blocks. Missing are the seven EU label values, and on the Vorrat
  pages also the package size: none, or pieces without grams per piece (OFF
  often has only "1 Stück"). The line shows on the Vorrat page after a pick
  and on a stock item's page; the eat page of a picked product checks only
  the nutrition. The receipt review names a missing package size and the
  nutrition values on the item card; grams per piece it cannot know.
- The OFF search keeps a serving as a serving: a product without a package
  size stays without one instead of taking the serving as its size.
- Two photo tiles fill the editor: the package front (server template
  `product-front-template` reads name, brand, and package size) and the
  nutrition table (`nutrition-label-template`). The barcode scanner looks at
  both photos first; only without a result does the barcode the AI read on
  the front count, marked "please check". Otherwise the user scans the
  barcode or marks "has none". Saving needs a barcode or that mark. Editing
  a saved food without a barcode, such as one saved with "has none" or an AI
  meal, opens with the mark set, so it is not asked again; a barcode the
  scanner or the AI finds on a new photo still replaces that mark (#828).
- The front photo is first of all the product's picture, so the AI says
  nothing about it (#659). A front without a package or a readable name, or
  one the AI cannot read at all (offline, a failed or throttled request, a
  broken answer), leaves the fields it could not fill empty for the user.
  Only the camera's own problems (no camera, a failed photo) and a lost
  photo (see below) are reported.
  The nutrition table photo still asks
  for a new photo or reports a failed read.
- A photo never goes missing without a word, for the front and for the
  nutrition table photo (#764). Leaving the scanner or the camera without
  a photo stays silent. A scan with no page, or a scanner failure, opens
  the normal camera. When the scanner gives no answer a few seconds after
  the user is back, the app shows "the photo did not reach us, take it
  again" and does not open the camera. The scanner then stays blocked until
  the app restarts, so the next tap opens the normal camera. A photo that
  arrives late still shows on its tile. A photo that arrives after the user
  closed the editor shows the same message.
- On save both photos go to Firebase Storage under
  `product_images/{uid}/{photoId}/`, readable by every signed-in user. The
  front photo becomes the product image when the product has none. The
  save does not wait for the upload: the product keeps the Storage address
  (`gs://…`) of the front photo, which shows from the local image cache
  until it is uploaded. A failed upload keeps that address and says so.
  The shared catalog does not get this photo yet (#414).
- Product and food photos go up through a queue on the device: each photo
  is kept there until its upload succeeds. A failed or interrupted upload
  shows "Fotos werden später hochgeladen." and is tried again when the app
  starts or comes back to the foreground and when the device comes back
  online, so other household devices get the photo too. A photo that
  still fails after a week is dropped without a message. Signing out
  deletes the photos that still wait (#849).
- When the AI finds no package on the front photo, the photo stays the
  item's picture but is stored as the user's private food photo
  (`users/{uid}/food_photos/`, visible to the household), and no photo goes
  to `product_images` (#658). The nutrition table photo is shared as usual,
  and the product itself still goes into the shared catalog when it has a
  barcode. A new front photo with a package is shared again; closing the
  camera keeps the private one.
- The photos also give the serving (#527): the front one piece of a
  multipack ("6 x 25 g" becomes a 150 g package with 25 g per piece), the
  nutrition table its per-portion heading ("pro Riegel (25 g)"). It is saved
  as "1 Riegel (25 g)", so the eat page offers it as a chip. When the two
  read different amounts, chips under the photos let the user pick; the
  table is the default. A package counted in pieces always takes the
  front's piece, and a weight per piece the user typed stays.
- Nutrition quality handling for unverified AI/OCR/manual estimates.
- Barcode-less manual and AI-created food saving.
- "Create" opens an empty product form. Name, unit, and the seven EU label
  values are required; confirming a required field on the keyboard jumps to
  the next empty one.
- The barcode row has a scan button and a "has none" mark. Scanning an
  unknown barcode keeps the entered values.
- A barcode lookup that finds nothing while the learned candidates or Open
  Food Facts cannot be reached (no connection, timeout) does not say "not
  found": it says that the barcode cannot be looked up without a connection
  and keeps the scanned barcode in the product, so it can be finished by
  hand. When one source answers with products, they show as usual (#487).
- Going back from the eat dialog after "Create" reopens the product form,
  with any edit made from the eat page.
- In the diary, a scanned, searched, or recent food opens on the eat page.
  "Bearbeiten" there opens the product editor and comes back to the eat
  page with the edited food; only the user's own copy changes. The Vorrat
  icon next to the main button puts the food into the Vorrat instead of
  eating it: the Vorrat page opens (packages, package size), as from the
  Vorrat search, and no diary entry is made.
- Eating a newly picked product has no stock limit: the stock is set to the
  eaten amount. When the package size is known and less than the package is
  eaten, the app asks "300 g <food> übrig – in den Vorrat?"; "In den Vorrat"
  keeps the whole package in the Vorrat with the eaten amount taken off, "Nein"
  leaves it. Both buttons sit directly under the title. Below a divider, the
  switch row "Nicht mehr fragen" ("Gilt für alle Lebensmittel") is off at every
  open; it holds for the account on every phone, and closing the question in
  any way with the switch on counts. Einstellungen → Fragen und Erinnerungen →
  "Nach Resten fragen" ("Ob der Rest einer
  Packung in den Vorrat kommt") turns it on again. A product with g or ml but no package size is eaten in that
  unit. The eat page always shows the per-100 column.
- In the diary, a scanned, searched, or recent food whose barcode is in the
  Vorrat asks "Vom Vorrat abziehen?" after "Ins Tagebuch", with a list of
  its packs, each with the amount left, opened packs first, then the
  oldest. A tapped pack gives the amount picked on the eat page at once;
  only when that amount cannot be told in the pack's unit does the pack's
  eat page open. "Nicht abziehen" eats the food as a new product as before.
  A plan for a later day asks the same: it keeps the picked pack, so
  accepting it takes the stock there; without a pack it is planned as
  before (#326).
- "Zuletzt ausgewählt" (up to 20) shows while the search query is empty:
  foods added by hand and foods eaten from the Vorrat, last eaten or added
  first.
- One product per visit, in the diary as in the Vorrat: one confirmation
  logs or stores it and the page closes (#519, #532).

## Product Nutrition OCR

- Nutrition label OCR draft/result models.
- Firebase AI server prompt template `nutrition-label-template`, so the
  prompt can change without an app release.
- A scan succeeds only when every mandatory EU value per 100 g or 100 ml is
  read (energy in kJ and kcal, fat, saturates, carbohydrate, sugars, protein,
  salt) and the values are plausible. Otherwise the user is asked for a new
  photo, with a "New photo" action; partial or guessed values are never
  filled in.
- Hand-off into manual product form state for review before saving.

## Prepared Meals

- Create and edit prepared meals from inventory ingredients.
- Meal name, portions, cover image, and ingredient amount editing.
- Ready, incomplete, and fully consumed meal states.
- Pending ingredient handling for incomplete meals.
- Eat prepared meal flow with diary day and portions.
- Throw-away portions and return-to-inventory flows.
- Save prepared meal as template.

## Cookbook

- The Kochbuch tab shows, from top to bottom: "Läuft" lists the household's
  cook runs (picture, name, status, "du" or the member's name with the start
  time, "Weiter"), and below them, under no heading of their own,
  Vorrat meals that are still in the pot or have open rows, newest first;
  the button "Frei kochen" with a microphone; three switch buttons "Zuletzt
  gekocht", "Favoriten", and "Vorlagen", one always chosen; one row of wide
  cards for the chosen button, which scrolls sideways; and "Alle Rezepte", a
  list of recipes, one row each under a thin line.
- The row of cards: "Zuletzt gekocht" holds the ten recipes cooked last,
  newest first (a recipe never cooked has no card); "Favoriten" holds all
  favourites, A–Z; "Vorlagen" starts with the dashed tile "Neue Vorlage",
  which opens the Vorrat, followed by the saved Vorlagen. A card
  shows the picture across its full height with the kcal of one portion in a
  bar at the picture's bottom edge, and beside it the whole name and fat,
  carbohydrates and protein; without known kcal there is no bar and the line
  says "kcal offen"; a Vorlage name ends with "…" after three lines. Without a card the row says
  "Was du kochst, zeigen wir dir hier." or "Tipp bei einem Rezept auf das
  Herz, dann zeigen wir es dir hier." The phone remembers the chosen button;
  the first time it is "Zuletzt gekocht". A tap on a card opens the recipe or
  Vorlage, a long press offers "Planen" and "Entfernen".
- While cook runs are listed, the Kochbuch stands at its top again whenever
  it shows again (back to the tab, or back from a page opened from it), so
  "Läuft" is in view at once. It is not pinned: scrolling down moves it away.
  Without cook runs the page keeps where it was (#980).
- A template with recipe ingredients counts as a recipe; one without is a
  Vorlage.
- A Vorlage says nothing about the Vorrat: no square per food, no "Alles
  da", no missing count.
- A recipe row shows the recipe picture with the kcal of one portion in a bar
  directly under it, its whole name, fat, carbohydrates and protein in their
  colours beside it, and a heart at its right end. The
  values are those of the last time the recipe was cooked; before that they
  are the AI estimate, with "≈". A value the app does not know shows no number
  (never 0), and unknown kcal read "kcal offen" and the picture has no bar. No heading of the Kochbuch
  shows a count. It says nothing about the Vorrat: no "Alles da", no "N
  fehlen", no squares. A tap opens the recipe page; the row has no cook
  button.
- The recipe picture is the recipe's own photo, else its AI picture. Without
  either it shows the four
  heaviest ingredients, the heaviest top left: each one as its drawn icon, or
  the product photo of the Vorrat item the cook chose for it, and with fewer
  than four lines the last row stands centered. A line weighs its amount in g
  or ml, else the weight of the recipe's estimate; lines without a weight
  come last. Without any ingredient it shows the first letter of the name.
  The list and the recipe page show the same picture.
- A recipe without a picture gets one AI picture by itself, also an old one,
  one recipe after the other in the order of the list. The AI sees the
  ingredient lines and the steps, never the name. Every picture costs money,
  so a recipe gets at most three tries and one try a day, and two failed
  pictures in a row stop all tries until the next day. Two phones of the
  household make only one picture. Nothing is tried offline, while the
  app is hidden or needs an update, and a recipe with a photo of its own never
  gets one. The picture is for all versions of the recipe, and it goes onto
  the meals of its last cookings too. A meal that a cooking makes takes the
  recipe's picture at once. Removing a recipe takes its tries
  along, and "Rückgängig" brings them back.
- A recipe whose photo is not the cook's own (the four ingredients or an AI
  picture) asks for one: a card "Möchtest du für das Rezept ein Foto
  hinzufügen?" with "Ja" and "Später" under the meals on the end page of the
  cooking, on "Gekocht" after "Ins Kochbuch" for the new recipe, and on the
  page of the meal when it is eaten, except when "Jetzt essen" opened that
  page from the cooking. "Gekocht" closes itself once the question is
  answered. "Ja" offers the camera or the files; the photo becomes the picture of
  the recipe and of its last meals. If it cannot be saved, the card says so and
  offers "Erneut versuchen". "Später" hides the card for this time; the
  next meal asks again. A recipe with an own photo asks nothing.
- At the end of the heading "Alle Rezepte" a button names the order and offers
  "Zuletzt gekocht" (the start; recipes never cooked stand below, newest
  first), "Neueste zuerst", "A–Z" (ä, ö, ü and ß sort with a, o, u and ss), and
  "Wenigste kcal zuerst" (recipes without kcal last). The button shows only
  while there is a recipe, and the phone remembers the choice.
- A favourite shows a filled heart at the end of its row, any other recipe
  an outline heart; a favourite stands in its place of the chosen order. A
  tap on the heart marks or unmarks the recipe at once, for everyone in the
  household. The recipe page has the same heart at its top right. A Vorlage has
  no heart. If the mark cannot be saved, a message says
  so.
- The Kochbuch keeps what the last cooking of a recipe gave: when it ended, the
  meals it made, the kcal and nutrients of the whole cooking, each line with
  what became of it (taken, left out, or "zählt nicht mit"), and the steps it
  was cooked by. A nutrient that only some of the foods give is shown as a
  minimum ("mind."). The household keeps one for each recipe and version. A
  meal that "Ins Kochbuch" saves as a recipe counts as its first cooking.
  Free cooking without "Ins Kochbuch" leaves nothing. Removing a recipe
  deletes them, and "Rückgängig" brings them back.
- A food that names no amount, such as "Salz" or "Pfeffer", counts as there
  in plans when the Vorrat holds an item of its name. Cooking takes nothing
  from that item and leaves no open row. An amount the app cannot read ("1 cup
  Milch", "eine Dose Tomaten", "etwas Mehl", "Bund Petersilie") still stays an
  open row, and so does a row without an amount.
- The button "Frei kochen" opens the cooking page without a recipe (see
  Kochmodus). The Kochbuch header offers "Utensilien" (with a pot icon) and no "Neu".
- The lime button at the bottom right says "Rezept" with a plus. It opens the
  menu "Neues Rezept" with "Scannen" (up to 3 pages), "Liste einfügen" (from
  the clipboard), "Selbst tippen" ("Wir führen dich durch"), "Aus Link" (reads
  a recipe page), and "Rezeptidee", and a button "Menü schließen". "Frei
  kochen" is not in it.
- A Kochbuch without a recipe says "Noch keine Rezepte. Fotografier eins ab,
  füg es ein, tipp es oder nimm einen Link." under "Rezepte"; the lime button
  opens the menu.
- "Selbst tippen" leads through a new recipe on three pages, one question
  each, with the header "Neues Rezept · 1 von 3" and a bar of three segments under
  it that lights one more segment on each page. Page 1 asks "Wie heißt dein
  Gericht?" and "Für wie viele Portionen?" and offers "Foto dazu" ("geht auch
  später"); "Weiter zu den Zutaten" stays locked until there is a name. Page 2
  asks "Was kommt rein?": the cook types an ingredient with its amount and
  adds it with the plus or Enter, and the added lines stand in a list, each
  with "Entfernen". "Weiter zur Zubereitung" stays locked until one line is
  added; text that is typed but not added does not count. A comma or a
  semicolon splits a typed line into several ("200 g Nudeln, Dose Mais, 1
  Zwiebel" becomes three lines); a comma between digits ("0,5 l Milch"), a
  period, a comma inside brackets, and a comma that adds how a food is ("300 g
  Paprika, rote") do not split. After a split the note "Aus deiner Zeile haben wir 3
  Zutaten gemacht." offers "Als eine Zeile", which puts the typed line back as
  one. "Liste abfotografieren" and "Einfügen" fill the list. Page 3 asks "Wie
  machst du es?" and is voluntary: "Ohne Anleitung speichern" while there is no
  step, "Rezept speichern" once there is one. The step field says "Erster Schritt,
  z. B. Nudeln kochen" until a step exists, then "Nächster Schritt". "Zurück" goes one page back and
  "Schließen" leaves, asking first when something would be lost.
- "Rezeptidee" asks in three rows without a title: "Vorrat zuerst" (on by
  default) with "Unbedingt rein", "Wünsche" as pills, and the stored "Bloß
  nicht" list (see AI Chef), then "Rezept vorschlagen". While we put the
  recipe together, one status sentence shows; closing the sheet drops the idea. If
  it fails, the sheet says "Wir konnten gerade kein Rezept zusammenstellen."
  with "Erneut versuchen". The idea then opens in a tall window as a normal
  recipe: name, portions, ingredients with kcal and macros, steps. The values
  of each ingredient and of one portion come with it, so nothing is estimated
  later. "Im Kochbuch speichern" is the one button; it saves the recipe, and
  a message "Im Kochbuch gespeichert." offers "Rückgängig". The picture comes
  later and fades in without holding the recipe up; it goes onto the saved
  recipe when it is ready. Closing the window without saving keeps nothing,
  not even the picture.
- The recipe editor (the page that opens after a scan, a pasted list, an
  unreadable link, or shared text; it only writes new recipes) is one page
  with visible fields: "Wie heißt dein Gericht?" with a "Foto" button, "Für wie
  viele Portionen?", "Was kommt rein?" with the lines and a field "Nächste
  Zutat, z. B. 1 Zwiebel", and "Wie machst du es?" ("wenn du magst") with the
  steps and a field for the next one ("Erster Schritt, z. B. Nudeln kochen",
  then "Nächster Schritt" once a step exists); "Scannen", "Einfügen", and "Rezept
  speichern" stand at the bottom. A line is free text exactly as read; the app
  does not check it. Lines stand as fields that can be typed into at once, each
  with a button that removes it, and "Rückgängig" in the message brings a
  removed line back. A typed line splits at a comma or semicolon as in "Selbst
  tippen", with the same note and "Als eine Zeile".
  "Einfügen", and a scan, fill the editor: the name only while it is empty,
  the portions when the list names them, and the lines and steps are added to
  the typed ones. "Einfügen" with nothing on the clipboard says "In der
  Zwischenablage ist kein Text." as a plain note, and a text that is too long
  gives an error, never a success. Pasted or shared text is read by the AI (title, portions,
  ingredient lines as written, steps, without headings, bullets, step numbers,
  or nutrition notes); without an answer, rules read it by its headings
  ("Zutaten", "Zubereitung", "Schritte") or else by its empty lines, and leave
  out a sub-heading among the ingredients, such as "Für den Teig:". A text of
  more than 20,000 characters is refused with a message and goes to neither.
  Saving needs a name, portions, and one ingredient line, and opens the recipe
  page. While the name or an ingredient is missing, a line above the buttons
  says what is still needed ("Noch nötig: Name und eine Zutat", "Noch nötig:
  Name", or "Noch nötig: eine Zutat"). The field that adds a line stays in view
  as the list grows. Closing the editor with changes asks first ("Rezept verwerfen?").
- "Bearbeiten" on a saved recipe is a page of its own. It starts from the
  version the recipe page shows. It has the name with the note "Name und Foto
  gelten für alle Fassungen.", the photo, "Portionen", the ingredient lines and
  the steps. Each line has its amount as a button, "Austauschen" for another
  food, and a button that removes it; a typed line is added and splits at a
  comma or semicolon as elsewhere. Name and photo are saved at once for the
  recipe. Changed lines, steps, or portions never change the Original: "Weiter"
  opens "Als Fassung speichern" with what differs from the Original, a name
  ("Fassung 1", "Fassung 2", …; a name another Fassung has is refused), and
  "Als neue Fassung" or, from an own Fassung, changing that one; the message
  says "„Name“ gespeichert. Das Original bleibt." The AI is asked in the
  background for the values and the step assignment of the new Fassung.
  Closing with changes asks first. While a cooking runs, "Bearbeiten" opens
  "Für dieses Kochen ändern" instead (see Kochmodus).
- A Fassung is the cook's own version of a recipe: lines, steps, and portions,
  with its own values; the name and photo hold for every Fassung, and the
  Original never changes. The version button on the recipe page opens the menu
  "Fassung": "Original", "Wie letztes Mal" once the recipe was cooked, and the
  own Fassungen, the oldest first, each with what it
  changes ("Für 6 · Hack statt Rind · ohne Möhren · + Reis · Schritte
  geändert", or "Wie das Original") and the values of one portion. A tap shows it on the page at its own
  portions. "Fassung löschen" asks first, says "„Name“ gelöscht", and offers
  "Rückgängig". Removing a recipe removes its Fassungen, and its undo brings
  them back. When another member deletes the Fassung that is shown, a message says
  "„Name“ gibt es nicht mehr." and the page shows the Original.
- "Wie letztes Mal" is what the last cooking of the recipe put into the pot,
  for the portions shown. It is no Fassung until the cook taps "Als Fassung
  merken" beside the version button, which asks for a name. A recipe page that
  was cooked before opens with the version of its last cooking; one never
  cooked opens with the Original. An amount of the last cooking that is within
  10 % of the Original's reads as the Original's. A larger difference keeps
  the amount of the last cooking and, at other portions than cooked, asks under
  the line "Letztes Mal 850 g bei 6 Portionen. So lassen?" with "Bei 850 g
  bleiben" and "Original: 500 g". The answer holds for that cooking while the
  page is open and is not stored. A line the last cooking left out shows
  "letztes Mal weggelassen".
- Every saved recipe and Vorlage with steps gets, from the AI, the ingredients
  each step uses, in the background after saving (typed,
  scanned, pasted, from a link, a recipe idea, "Ins Kochbuch", or a Vorlage), and
  once for the recipes from before. It is asked once per recipe, and again after
  an edit only when a line or a step changed, not for the name, the portions, or
  the photo. When the AI does not answer for a recipe that was just saved, the
  recipe is saved all the same and a message says so; its cooking steps show no
  ingredient tiles until a later try gets an answer. A recipe without steps is
  not sent to the AI.
- An item without a product picture shows a drawn icon for its food, else the
  first letter of its name. The app asks a server for the icon of a food name
  in the background, keeps the answer on the item, and shows it on the shopping
  list, in the Vorrat, in the diary and in the recipe lines. New drawings reach
  the app without an update. A recipe line is asked without its numbers.
- "Icon ändern": a tap on the picture of an item without a photo opens a sheet
  with all drawn icons, opened at the item's current icon, on the Vorrat page
  of the item and in the details of a shopping list entry. The header shows
  the pick at once. Opening the sheet asks the server once per app start for
  new drawings, without sending a name. "Fertig" saves the pick; closing the sheet keeps the
  icon, and a failed save keeps the sheet open with a message. The choice
  holds for every item of that name in the household, also for ones added
  later, and wins over the server's icon. An item with a photo keeps its
  photo. A choice on an entry of the private list stays private.
- Einstellungen → Darstellung → "Icons für Artikel ohne Bild" is on by
  default and belongs to the account, on every phone. Off, no item name goes
  out for an icon, and names that wait are dropped. Items show the icon they
  already have, else their first letter. Turning it on asks the open names
  again. "Icon ändern" and the fetch of new drawings work as before. The
  product search is not affected.
- Link intake: "Aus Link" reads a recipe page, shows its review, and opens the
  saved recipe. A page the app cannot read, or one without ingredient lines,
  opens the editor with the link as the recipe's source and with the name and
  portions typed in "Aus Link". Until the recipe has a line or a photo, a card
  there ("Von dieser Seite konnten wir nichts lesen") says to paste, scan, or
  type it, and "Nochmal versuchen" reads the page again.
  While the page is read, a box says "Rezept wird gelesen …" with
  "Abbrechen". "Abbrechen" or back stops the wait: nothing opens and no
  message shows. "Nochmal versuchen" shows no spinner of its own.
- On Android, "Teilen" of text into the app works too: a link is read like
  "Aus Link", other text opens the editor with the text pasted. A text shared
  before the app reaches its home pages (start, data key, required update)
  waits until it gets there. A share the app cannot read shows a message ("Das
  konnten wir nicht lesen."). A household link never counts as a recipe share:
  it only opens the household page. iOS does not share text into the app yet.
- A saved recipe gets an AI estimate of its nutrition in the background: after
  saving, when a recipe without a fitting estimate opens, and, once the
  Kochbuch tab has been opened, for every recipe without one, at most 3 at once
  and each once per app run. The same lines and portions cost one AI call at a
  time, and an answer the AI cannot give is not asked again for them during
  the app run. A recipe row shows "kcal offen" until the estimate (or a last
  cooking) gives its values, then "≈ N kcal" in the picture's bar and "F · K · E" in the line. A failure is
  silent. The
  recipe page estimates each version of the lines and portions once while it
  is open.
- Only the food that matches the name best counts as the Vorrat food of an
  ingredient: when "Testreis" is kept in pieces, "100 g Testreis" is not
  supplied and no other rice stands in.
  A compound that only starts with the food, such as "Reiswaffeln" for
  "Reis", "Heringsfilet" for "Hering", or an item "Milch" for "Milchreis",
  is a weak match: it never fills the row or counts as stock, but "Aus dem
  Vorrat" offers it. The same holds for names of several words: "Fettarme
  H-Milch" for "Milchreis" and "Tomaten stückig" for "Tomatenmark" are weak,
  unless the two share a whole word ("Milch" and "Fettarme Milch" match; the
  part after a hyphen is a word of its own). "Basmatireis" for "Reis" ends in the food and fills
  the row, and so does a recipe amount word after the food, as in
  "Knoblauchzehen" or "Tomatenstücke"; so do "Buttermilch" for "Milch" and
  "Milchreis" for "Reis" (#891).
  A food that shares only a colour or kind word with the ingredient is a weak
  match too: "Schwarzer Tee" is no stock for "Schwarzer Pfeffer", on the recipe
  page and in the cooking. A food that shares its
  name is a match: "Zwiebeln rot" is stock for "2 Zwiebeln, fein gewürfelt",
  and "Eier Freiland" for "4 Eier (Größe M)". "Rote Beete" and "Rote Bete"
  count as the same food.
- The plan, the open ingredients of a prepared meal, and the shopping list
  read an amount like the recipe page: "½ Zitrone" is one piece, "1,250 kg
  Mehl" is 1250 g, number words ("zwei Zwiebeln") and "1 Pfund" are read.
  A product whose name starts with a number word is not that many pieces.
- The screen stays on while the "Gekocht" page is open.
- A Vorlage's "Kochen" goes straight on to the "Gekocht" page: the dish's name, which
  can still be changed and is saved with the step, the ingredients with
  their amounts and kcal, open rows with "Füllen" (opens the meal's detail
  page), and "Aufteilen": a "Portionen | Stück" switch, the count
  (stepper), the "Behälter" from the kitchen utensils, and "Auf der Waage".
  "Stück" (for wraps or burgers) hides the container and the scale and says
  that each piece is 1/N of the nutrients; the meal then counts "Stk" in
  place of "Port." in the Vorrat row, on the eat page, and in the diary's
  "Aus Vorrat essen" list. The page shows the food weight
  (pot minus empty container) and per portion grams and kcal, or only kcal
  per portion without weighing. Weighing is optional, but a weight needs a
  picked container ("Erst den Behälter wählen" blocks saving); without
  kitchen utensils, or when they fail to load, the scale row is hidden. A
  weight that is not above the empty container shows "Nicht schwerer als
  der leere Behälter" and blocks saving. "In den Vorrat" stores portions,
  the container's empty weight, and the food weight, and the meal leaves
  the pot; eating goes through the Vorrat afterwards. The "Ins Kochbuch"
  switch (off by default, also for a combined meal) also saves the cooked
  meal as a cookbook template with today's ingredients and amounts; when
  only the template fails, the meal stays in the Vorrat and a message says
  so. "Verwerfen" asks first, then gives the foods back to the Vorrat,
  deletes the items added only for this meal, and removes the meal; plans
  of a share of this pot stay and say their meal is gone. Closing the page
  keeps it in the pot. A meal that does not show up within a few seconds counts as
  gone, and the page says it could not be loaded. When another device puts
  the meal into the Vorrat while the page is open, the page closes and says
  "Diese Mahlzeit ist schon gekocht und im Vorrat."
- A meal in the pot shows "Im Topf" in the Vorrat list. Its detail page
  says "Im Topf" and keeps the meal actions, but blocks "Ins Tagebuch",
  because its portions are set at "Gekocht". The diary's "Aus Vorrat essen"
  list shows such a meal greyed out under the eatable foods, with "Im Topf"
  or "N Zeilen offen"; a tap opens the "Gekocht" page for a pot and the
  meal's detail page for open rows, as the Kochbuch's "Offen" cards do.
  Saving a diary entry for a meal in the pot fails as well. Once no row is
  open, the meal can be planned from its detail page as a share of the pot
  (the amount counts in "Topf"; the whole pot is 1). Accepting such a plan
  after "Gekocht" eats the same share of the cooked portions; before
  "Gekocht" the check button says to mark the meal as cooked first.
- The eat page of a meal weighed in its pot at "Gekocht" has a "Topf auf der
  Waage" field. The pot on the scale minus the empty pot is what is left in
  the pot now ("− leerer Topf 1180 g = 990 g im Topf"); the amount switches
  to grams, the cook tares the scale and enters the grams taken out, and the
  share eaten is those grams of what is left. The weighing is stored on the
  meal for the household, so later eaters start from it; earlier entries do
  not change. Without a new weighing the grams left come from the last one
  (or "Gekocht"), scaled to the portions left. When the last weighing is
  older than 3 hours or someone ate since, the page reminds that water may
  have evaporated. A weight not above the empty pot blocks saving.
  With a known weight the nutrition table header names the grams
  ("1 Portion · 350 g") and a "Je 100 g" column beside the portion shows
  the meal's energy, fat, carbs and protein per 100 g of what is left, also
  after a weighing on the page. A meal not weighed after cooking has no such
  column: cooking changes the weight, so the raw ingredients' weights would
  give wrong values. For a pot meal the last row of the portion list is
  "Rest": it takes everything in the pot, the header says "Rest", and
  a note says the sum is right without a scale.
- A card under "Offen" says "Im Topf seit …" (with "· N Zeilen offen" when
  rows are open) and "Weiter" opens the "Gekocht" page; the time becomes the
  day for a pot from an earlier day. A cooked meal with open rows says
  "Im Vorrat · N Zeilen offen" and "Füllen" opens its detail page, where the
  rows are filled. "Neue Vorlage" opens the Vorrat in selection mode (foods
  with a full label only); after "Übernehmen" a sheet asks for the name
  (the picked names to start with), and the foods with all of their stock
  become a Vorlage, with "Rückgängig". The Vorrat stays as it is; closing
  either step saves nothing.
  A Vorlage opens the recipe page too: one ingredient per food (packs of
  the same food together), sized for the chosen portions, then "Kochen" →
  "Gekocht". It has no steps.
  "Kochen" takes each food's own amount for the chosen portions from the
  Vorrat items it was combined from, else the best match, parts of a piece
  included where the item counts parts (a pack by weight counts as one piece,
  an item counted in whole pieces gives whole ones); what they lack stays an
  open row on the meal, in whole pieces so it can be filled from the Vorrat.
  A line shows at least one piece.
- A recipe opens its recipe page. It has the same parts in the same order in
  every state of the recipe: the recipe picture across the width with the
  recipe's name and source over its lower edge; on it the back button at the
  left, and at the right the heart (favourite), "Planen", and the menu "⋯" with
  "Bearbeiten" and "Entfernen"; under the picture the strip with the values of
  one portion, and a note where they come from; one row with the version button and the portions
  (stepper); the line of what that version changes ("Wie das Original", or
  what differs); the ingredients sized for those portions; "Zubereitung"; the
  table "Nährwerte" with the folded row "Nährwerte je Zutat" under it; and the
  main button. Nothing between the picture and the main button shows before the
  page knows the cooking and the version, so nothing moves when they arrive.
  Nothing scrolls under the status bar, and the picture starts below it.
  "Bearbeiten" opens the recipe editor and is hidden only for a Vorlage, which
  has neither Fassungen nor values; while a cooking runs it opens "Für dieses
  Kochen ändern". The heart marks or unmarks the recipe as a favourite at
  once, for the whole household; a Vorlage has no heart. "Planen" opens the
  planning described below; a recipe without values cannot be planned yet.
  While a cooking runs, "Entfernen" is off.
- The strip under the photo shows the kcal of one portion in bold, then fat,
  carbs, and protein, with a note under it: "pro Portion · geschätzt, noch nie
  gekocht", "pro Portion · zuletzt gekocht am …" (the values of the shown
  version's last cooking; a Fassung kept from a cooking shows them only when
  its portions and amounts fit what was cooked, else estimated "≈" values), or
  while a cooking runs "pro Portion · dieses Kochen" ("…, noch N offen" while a
  line is open). While the estimate is being made, the strip says "Wir schätzen
  die Nährwerte …" in its place and keeps its height. The table "Nährwerte" is
  open and is the same nutrition table as on the food pages: the same numbers
  with more rows ("–" for a value nobody knows). A recipe idea has the values per
  ingredient from the start; its window shows no check for the Vorrat.
- An ingredient looks the same on every page of the app: its picture with its
  kcal in a bar under it, its name, the amount in bold at the right, and fat,
  carbs, and protein under the name. An arrow at the end stands only where a
  tap opens something. The values are those of the amount shown; an ingredient
  whose values nobody knows shows none, never 0. "≈" marks estimated kcal.
  Leaving out or swapping an ingredient changes only its own part of the
  recipe's values.
- On the recipe page an ingredient is muted when the recipe ignores it. The picture is the drawn icon of its food. Only when
  the cook chose a Vorrat item for the line in "Vorbereiten" does the row show
  that item's product photo and "Aus deinem Vorrat gewählt"; the app never
  picks an item itself, and a row without such a choice says nothing about the
  Vorrat ("da", "fehlt"). Amounts from 1000 g or 1000 ml read as kg and l
  ("1 kg", "1,5 l", "1,25 kg"), below that g and ml. A scaled amount reads
  exactly ("2,5 TL", not "3 TL"). The page reads a line like the cooking does:
  "½ Zitrone", "eine halbe Zitrone", "zwei Zwiebeln", and "1,250 kg Mehl"
  (1250 g) get their amount. A line whose amount is too small to match ("0,1 g
  Safran", "1/4 Zitrone") keeps its text as written.
- The steps ("Zubereitung") show only when the recipe has some, and they stay
  word for word. When the portions shown differ from those the steps are
  written for, a box above them says "Mengen im Text gelten für N Portionen. Du
  kochst M." The amounts of a cooking stand in its ingredient list, not in the
  text.
- While a cooking runs, the page shows what that cooking started with, and the
  version button and the portions are fixed to it. Under the version button a
  line says "Für dieses Kochen geändert: …" when the cooking changed something.
  Each ingredient ends with where it stands in the cooking: "bereit" (with what
  its Vorrat food holds, "300 ml da · 200 ml im Einkauf" while the rest waits
  on the shopping list), "im Einkauf", "weggelassen" (muted), "nicht
  gewogen", or "offen". A ready line and a line in the shopping show the amount the
  cook chose for the run instead of the recipe's, "statt …" names a swapped
  food, and "Im Rezept …" the recipe's amount. Lines the cooking added follow
  the recipe's. A state shows only beside the line it was taken from, so a
  line changed on another device shows none. At a text size above normal the
  state stands under the food, not at the end of the row. A tap on such a row
  opens
  "Vorbereiten" at that ingredient and chooses nothing. Ingredients are settled
  in "Vorbereiten" (see Kochmodus), not on this page.
- The button at the foot of the recipe page of a recipe says "Vorbereiten"
  and opens "Vorbereiten" for the chosen portions and the shown version. While
  a run is paused or has a line that is open or waits for the shopping, it says
  "Weiter vorbereiten". Once every line is settled and cooking has not
  started, it says "Kochen" and opens the cooking page. Once the cooking is in
  its numbered steps it says "Weiter kochen · Schritt N" (the number the card
  in "Läuft" shows), before that, or without steps, "Weiter kochen". A line
  that was added or swapped for the cooking and is still open gives "Weiter
  vorbereiten" again, also then. It stays off for a recipe
  without a line. A Vorlage's "Kochen" puts it into the pot with the chosen
  portions and goes straight on to the "Gekocht" page: foods with a Vorrat item
  are taken from the Vorrat, the others stay open on the meal.
- A long press on a Vorlage or recipe (row or card) opens a small menu with
  "Planen" and "Entfernen"; screen readers offer both as actions of the card.
- "Planen" on a Vorlage from its recipe page opens the same sheet as a recipe
  (see below), with one portion for each picked day. From the long press it
  asks for today or one of the next 14 days and plans one portion for the meal
  of the current time, with "Rückgängig". A Vorlage keeps its own values for
  one portion.
- "Planen" on a recipe (the recipe page, or the long press on its row or
  card) opens the eat page's sheet "Für welche Tage?" with the recipe name,
  the next 14 days with none picked, and the meals Frühstück, Mittagessen,
  Abendessen and Snack (the one that fits the time of day is picked). The
  button says "Tage wählen" (off) until a day is picked, then "1 Tag planen"
  or "N Tage planen". Each picked day gets one plan of one portion, with one message
  ("<Name> für 2 Tage geplant") and one "Rückgängig". Planning takes no stock.
  The recipe page plans the Fassung it shows; the long press plans the one the
  row shows. The plan counts the values of that Fassung: the
  last cooking of that Fassung, else the recipe's AI estimate (the plan shows
  "≈ kcal"). No Vorrat food found by name counts before the recipe was
  cooked. A recipe with no estimate and no cooking cannot be planned until
  its estimate comes: "Planen" stays off. After the plans are saved, the
  app asks nothing about the shopping list. Open
  plans count the ingredients of their Fassung ("verplant", "fehlt"), the
  Original's without one. The head of a plan page and of an entry page shows
  the recipe picture: its own photo, else its four heaviest ingredients.
- A recipe plan follows what is cooked. After a cooking, the plans of that
  recipe from today on take a free portion of the meal in the Vorrat, the
  earliest plan first, and show the cooking's values ("Gekocht, im Vorrat")
  without a question; before that they show "Geschätzt, noch nicht gekocht".
  A cooking counts for as many plans as it was cooked for. Ticking off a
  linked plan takes its portion from the Vorrat; a plan that is not linked
  is logged without taking stock ("Eingetragen – Vorrat nicht abgezogen").
  When the cooking gave several meals, or a meal kept in pieces, ticking off
  asks "Wie viel hast du genommen?" with each meal that has something left,
  and "Eintragen". A discarded meal sets the plans back to the recipe's
  values; a removed recipe deletes no plan.
  "Entfernen" in the menu "⋯" of the recipe page closes the page. The Kochbuch then says "„Name“ entfernt", and "Rückgängig" saves it
  back as it was: the same id, photo, ingredients, steps, saved Vorrat
  choices, and Fassungen. Vorrat meals cooked from it stay as they are, and so does its
  photo, which such a meal may share.
- Editing a Vorlage from the Kochbuch is not available yet; a recipe is edited
  with "Bearbeiten".

### Kochmodus

- A recipe's "Vorbereiten" on its recipe page opens "Vorbereiten", with the
  version the page shows; "Frei kochen" opens the cooking page. A cooking is
  one run for the household: a recipe has one run at a time, and "Weiter" on
  the recipe page or in the Kochbuch's "Läuft" section picks it up again, also
  on another device. A run with a line that is still open or waits for the
  shopping opens on "Vorbereiten" from both. A cooking keeps the lines, steps,
  and portions it started with, also when its Fassung changes or is deleted
  meanwhile.
- "Vorbereiten" is a page of its own, before the cooking. It asks one
  ingredient at a time on a card: the amount very large, the food under it, and
  "Hab ich" with four quieter answers under it: "Austauschen", "Kaufen",
  "Nicht wiegen", and "Weglassen". "Austauschen" opens the same window
  as "Hab ich"; the food the cook picks gives the line its name for this
  cooking ("Chinakohl", "statt Spitzkohl"), and the recipe never changes.
  "Nicht wiegen" lets the ingredient go into the pot. With a food the cook
  chose for it, the ingredient keeps it and takes the needed amount from it (a
  100 g jar, 6 g needed: 94 g stay); without one, nothing comes from the Vorrat.
  It counts with "≈": the row says "nicht
  gewogen" and, once the estimate is there, "nicht gewogen · ≈ 5 g". The
  estimate comes a moment later (the plain food of the ingredient, else an AI
  estimate); without a connection it stays unknown, and the note names the
  food ("Salz: Nährwerte fehlen"); with two pots or more, "Fertig gekocht"
  names it only at the pot that holds that food. The estimate follows the
  portions. No ingredient starts
  answered. An answered ingredient
  has "Anderes nehmen", "Kaufen", and "Weglassen". After an answer the next
  ingredient takes the card. Under the card, "Alle Zutaten" lists every
  ingredient with its picture (the photo of the Vorrat item once the cook
  chose one for it, never one picked by the app, else its drawn icon; the
  pictures do not grow with the text size), a check once it is ready, and
  its state in a word ("bereit", "im Einkauf", "weggelassen", "nicht
  gewogen", "offen", "zu wenig da"); a tap on an open row puts that ingredient on
  the card, a tap on an answered row opens a sheet with "Menge ändern" (with a
  way back to the recipe's amount), "Austauschen", "Auswahl zurücknehmen" (the
  ingredient is open again), "Kaufen", "Nicht wiegen", and "Weglassen". The last
  row, "Zutat hinzufügen", adds one or more ingredients to this cooking; a typed
  line splits at a comma or semicolon (not inside brackets, not a decimal comma, and
  not a comma that adds how a food is: "300 g Paprika, rote" stays one line)
  with the note "Aus deiner Zeile haben wir
  N Zutaten gemacht." and "Als eine Zeile". All of it holds for this cooking
  only. The portions come from the recipe page. The top says "Noch N offen"
  with a thin bar of one segment per ingredient, and "Pause" at the right. Once
  every ingredient is settled the card says "Alles bereit", "Pro Portion · N
  kcal" and under it fat, carbohydrates, and protein of one portion in grams, in
  their colours; the rows then have a second line and an arrow. "Pause" closes
  the page at any time and says "Pausiert. Der Vorrat bleibt verplant." The
  Vorrat stays "verplant" for the run. "Frei kochen" has no such page.
- "Für dieses Kochen ändern" is what "Bearbeiten" opens while a cooking runs:
  the portions, the amounts, and the ingredients of this cooking, with the
  stepper, a typed field for more ingredients, and a button to remove each one.
  Nothing changes before "Für dieses Kochen übernehmen"; the recipe and its
  Fassungen stay as they are. A hint says that the cook can keep the changes as
  a Fassung after cooking. With other portions, an ingredient that was not
  weighed takes again from the same foods, and one that then needs more than is
  free is open again in "Vorbereiten".
- No ingredient starts answered: salt, pepper, water, pinches ("1 Prise Salz",
  "Msp.") and "etwas Öl" are asked like any ingredient. The cook can answer
  "Nicht wiegen" ("nicht gewogen", counts with an estimate) or "Weglassen"
  ("weggelassen", struck through).
- "Alles bereit" shows the food label of one portion under the card; its energy
  and macros are the numbers of the card above. While an ingredient's weight is
  only estimated, the card says "Pro Portion · ≈ N kcal" and the label is
  headed "Portion · geschätzt".
- When "Vorbereiten" opens, and on "Kochen", a take that was cut for too
  little food is filled up again once more is there. A take is never cut
  there; weighed ingredients and ingredients that take nothing stay.
- The cooking page has one bar of places under the top bar: "Bereitlegen",
  "Utensilien", the numbered steps of the recipe ("1", "2", …), and
  "Portionen". The bar scrolls sideways, fills the places the cook has been to,
  and brings the place the cook is on into view; a tap on a place opens it. A recipe without numbered
  steps, or with "Mit Anleitung" off, has one place "Kochen" instead of the
  steps; free cooking has no "Bereitlegen". The cooking goes "Bereitlegen",
  "Utensilien", the steps, "Portionen", and "Zurück" goes one place back. A
  recipe cooking opens on "Bereitlegen", free cooking on "Utensilien"; a
  cooking opened again opens where it was, and one left on "Utensilien" opens
  on "Bereitlegen". Before a pot or "Ohne Topf" is chosen, the steps and
  "Portionen" are faded and do nothing.
- Two members of the household can have the same cooking open: a page follows
  the other only to a later place, and not at all once its own cook moved it by
  hand. "Bereitlegen" says "Mise en place": one tile per ingredient of this cooking,
  each once, with its amount, weight and state as on a step, and under "So
  geht’s" all steps of the recipe. The tiles stand in equal columns (two at
  large text) with a round picture in a ring. A tap on the picture ticks the
  ingredient off as ready, a second tap takes the tick away; the ticks are a
  checklist for the cook, last while the cooking page is open, and are neither
  saved nor shown to the household. A tap on the text, which ends in an arrow,
  opens a menu with "Menge ändern", "Nicht wiegen" and "Weglassen" ("Doch
  dazugeben" for a left-out ingredient; "Austauschen" too; "Doch wiegen" in place of "Nicht
  wiegen" for one that is "nicht gewogen", which shows the same words as on a
  step). A left-out ingredient has no tick. "Alles
  liegt bereit" leads on to "Utensilien".
- "Utensilien" (the kitchen utensils the cook uses, new ones can be added under
  "Topf oder Pfanne hinzufügen", with a short "Hinzufügen" button; a
  new pot is chosen at once) asks "Worin kochst du?" with the utensils as
  tiles, two in a row; a chosen one has a ring and a check mark, and several
  can be chosen. With more than four utensils, four show first, the ones last
  cooked in coming first and then those never used; "Alle zeigen" shows the
  rest, and a chosen one always stays in sight. Under them stand "Topf oder Pfanne
  hinzufügen" and "Ohne Topf" for counted pieces. "Weiter · Kochen" stays off, with "Wähl einen
  Topf oder „Ohne Topf“.", until something is chosen, and "Ergibt:" names what
  comes out of the choice. It leads to step 1, or, when the cook went back to
  "Utensilien" while cooking, to the step the cook was at. To change the pot
  while cooking, the cook taps "Utensilien", chooses another, and taps another
  place. The meal always counts in portions; there is no choice of cans.
- The app never decides which Vorrat food an ingredient means and never says
  from a name whether the Vorrat has a food: the cook picks. The open card
  shows no hint about the Vorrat. "Hab ich" and "Austauschen" open the window
  "Welches nimmst du?". It is the food search for one ingredient: a tall sheet
  that a pull down closes, with "Für 400 g Hack" on top, a search field with a
  scan button, the foods, and at the foot "Mit KI schätzen" and "Selbst
  eintragen". Before typing it lists the Vorrat: the foods whose name matches
  the food of the ingredient under "Passt vielleicht" (only the name counts,
  not the amount or how the food is cut: "Saft einer Zitrone" suggests
  Zitronen), the plain food of the ingredient, then every other food under
  "Alles im Vorrat", sorted "Neu dazu" or "A–Z" (the choice is kept on the
  phone). Without a suggestion only "Alles im Vorrat" shows, without its title.
  While the cook types, it lists the Vorrat foods with the words, the plain
  foods, and the brands, as the food search does. Every Vorrat food that has
  nothing left says "verplant", or "für Pfannkuchen verplant" when another
  cooking with a name holds it; an ingredient without an amount ("Pfeffer") can
  take any food, also one that another cooking planned completely. A Vorrat
  food is offered by its name like any other. A tap on a
  food takes it, also a plain food, a brand, a scanned product, a food the cook
  typed in, or an AI estimate; a new food goes into the Vorrat first, as
  described below. An ingredient that is weighed while cooking ("1 Zwiebel" on
  a food kept in g) is covered by the one food the cook taps. On an ingredient
  that has a food already, "Anderes nehmen" opens the window with nothing
  tapped and the new pick replaces the old foods; "Zweite Packung" opens it
  with the old foods tapped and keeps them.
- "Austauschen" gives the ingredient the name of the food the cook picks, for
  this cooking only: "800 g Chinakohl" for "800 g Spitzkohl". It takes the
  ingredient's amount of the new food without a question, where the unit can
  say it, and the ingredient says "statt Spitzkohl" on the card, the tile, and
  the list. The text of the steps and the recipe stay as they are.
- When the one food the cook picked holds more than the ingredient needs, and
  at most as much would be left as the ingredient takes (400 g of 500 g; not
  200 g of 1 kg, not 3 of 10 eggs), the app asks "Wie viel nimmst du?" with
  "400 g · wie im Rezept", "500 g · alles", and "Andere Menge" (the amount
  sheet). Closing the question stores nothing: the ingredient stays as it was
  before the pick, and a new food leaves the Vorrat again. After the
  cook set an own amount, the question offers the recipe's amount again
  ("… · wie im Rezept" puts it back). The question scrolls on a small screen.
  Food and amount are stored in one step. It asks the same after "Aus dem
  Vorrat nehmen" and for a pack from the search or a scan. It never asks for a
  weighed ingredient or one with only a rough amount.
  When the one food is kept by weight and the ingredient has no amount or
  counts in pieces, spoons or cans and is not weighed yet, the question has no
  "wie im Rezept": "500 g · alles" weighs the ingredient at all the food has,
  "Andere Menge" opens "Wiegen", and "Beim Kochen wiegen", the main button,
  leaves it unweighed; closing the question stores nothing. Ingredients in g or ml and ones with only a rough weight are not
  asked. Food and weight are stored in one step.
  A scan of a food that is planned for something else goes in as a new pack.
  The search field says "Suchen". An estimated food made for this cooking goes
  into its ingredient without a question and is never offered again in the
  window.
  "Kaufen" puts the ingredient on the shopping list,
  "Weglassen" cooks without it.
- A food from the Vorrat (a Vorrat food tapped in the window, a search hit, or a scanned
  pack that is already there) is taken from there: nothing is added or
  removed. A new food goes into the Vorrat first. The app asks no amount
  when it knows it: a food with a package size goes in as one full pack, an
  estimated food holds exactly what the ingredient needs. Only a food without
  a package size, a food in pieces without a weight of one piece on an
  ingredient in g or ml, or "Ändern" opens the amount page, with one big
  number ("Wie viel hast du davon zu Hause?", "Wie schwer ist die Packung?",
  or "Wie viele hast du?"). That amount is only what the cook has: the
  ingredient takes what it needs from the food, at most what is there, and the
  ingredient's other foods fill only what is still missing. A food without a
  package size that gets a weight of one piece there is kept in pieces. A new
  food leaves the Vorrat again if the cook cancels, the ingredient cannot
  take it, or the cooking is discarded and nobody used it. Under the card, a
  line says what "Hab ich" entered; when the ingredient cannot take from a new
  food yet (pieces without a weight on an ingredient in grams), it says
  "Eingetragen. Die Menge fehlt uns noch." and "Ändern" opens the amount page.
- Under the card, a line says what went in: the food and "1 kg eingetragen.
  Wir nehmen 250 g davon, 750 g bleiben.", "Werte geschätzt. Wir nehmen 250
  g.", "Aus dem Vorrat. Wir nehmen 400 g von 500 g.", "Aus dem Vorrat. 500 g
  da. Gewogen wird beim Kochen." (for an ingredient still to weigh), "1 kg
  eingetragen. Gewogen wird beim Kochen." (a new food, same case), or "Aus
  dem Vorrat. 350 ml da.", until the next answer; an estimated weight always
  reads "≈", never as a fact; it shows only when
  the ingredient takes something of the food. The card keeps room for two hint
  lines, so the answers do not move from one ingredient to the next. "Ändern" opens
  the amount page for a new food; for a Vorrat food it puts the ingredient
  back on the card.
- A ready ingredient on its card shows its amount, its food with what is
  there ("Mehl · 500 g da"), and calm notes: "Nur 300 ml" when the cook takes
  less than the recipe, "Rest steht auf der Einkaufsliste", and "≈ 180 g" when
  the weight is only estimated. An ingredient whose text names no amount counts
  with the recipe's rough weight for it ("≈ 20 g") until the cook sets an
  amount; with neither, it shows "Menge eintragen". A recipe that needs less
  than one piece of a food kept in pieces takes part of a piece. An ingredient
  whose food takes nothing counts as open until the cook picks another food.
- The question asks for the food's whole name: no amount, no measure ("EL",
  "Zehen"), no addition in brackets, and no small word before a capitalized one
  ("Zwiebel" for "1 mittlere Zwiebel", "Schwarzer Pfeffer" for "1/2 TL
  Schwarzer Pfeffer").
- An ingredient in EL or TL takes a standard spoon: the weight the recipe gives
  for it, else 15 g per EL and 5 g per TL. Only EL and TL are spoons: a cup,
  ladle or handful ("1 Tasse") is a measure like "1 Zehe" and stands under
  "Noch zu wiegen" on a food kept in g or ml. So the window "Welches nimmst du?" serves "2 EL Olivenöl" from any food kept in grams or
  millilitres. The weight stays with the cooking and never goes into the
  recipe. A scoop without a weight ("2 Tassen Reis") still waits.
- A spoon is never a weight: an ingredient in spoons always reads "≈", also
  when the recipe gives the weight of a spoon, and counts in "Bei N Zutaten
  haben wir das Gewicht geschätzt". When the recipe gives no weight, the
  standard spoon is only a guess: it takes what is there and never says "Zu
  wenig da" while the food has some left; the same holds for a guessed weight
  of pieces or a measure on a food kept in g or ml. When another cooking took
  stock since and less is left than the spoon took, the ingredient comes up as a
  card by itself and offers "Nur … nehmen" with what is there, never
  "Kaufen". A spoon with a part ("1/2 TL Zimt") and nothing left reads "Zu
  wenig da", not "Gewicht fehlt". An assigned ingredient that takes nothing
  and waits for a weight (such as "1 Möhre" on a food in g without a piece
  weight) says "Gewicht fehlt" as a warning, on its card "Gewicht fehlt: beim
  Kochen wiegen", not "Bereit". An ingredient that an older version
  assigned and that takes nothing keeps waiting for a weight until the cook
  acts.
- An estimated amount is said in the unit the food is kept in ("≈ 20 ml" for
  oil from a bottle in ml); a count in pieces ("3 Eier")
  is exact and never reads "≈". Amounts in that unit use the language's number
  format ("2,5 Stk.", "1.250 g"). The line under the card ("Aus dem Vorrat.
  … da.") says what is left of the food on the card.
- Whatever the app says is there for an ingredient ("350 ml da", "nur 200 g
  da") is what is left for this ingredient, in the unit the food is kept in,
  never in spoons. On "Portion", a row keeps the measure word ("5 Zehen
  Knoblauch") and shows no second line that only repeats the food's name.
- "Zu wenig da": a ready ingredient whose foods hold less than it needs says
  "Es fehlen N" and has three answers: "N kaufen" (the cook takes what is there
  and the rest goes on the shopping list as an ingredient of its own, or the
  whole ingredient goes shopping when nothing is there), "Zweite Packung" (the
  window, to add another food), and "Nur N nehmen" (the cook takes what is
  there; it is not offered when nothing is there). Such an ingredient stays on
  the card until it is answered.
- Once nothing is left to answer, the card says: with ingredients waiting for
  the shopping, "Fast alles da" and "Erst einkaufen" alone: it puts them on
  the shopping list, pauses the cooking, and closes the page; a message with
  "Einkaufsliste" opens the list. Coming back from the shopping opens those
  ingredients again, with a note. Else "Alles bereit", "Mit Anleitung" (only
  when the recipe has steps), "Kochen", which opens the cooking page, and
  "Später".
- Assigned foods are reserved: the Vorrat marks them as "verplant", but
  nothing is taken before "Fertig".
- Tapping the amount of an assigned ingredient opens a sheet where the cook
  types the amount, or steps it with − and +. "Vorhandenes" fills what the
  assigned foods still have free for this line, "Rezept" the recipe's amount
  for the chosen portions; each shows only when it differs from the current
  amount. Applying the recipe's amount lets the line scale with the portions
  again.
- In the window "Welches nimmst du?" the foods whose name matches the
  ingredient stay on top under "Passt vielleicht", also for spoons ("1 EL Öl"),
  amounts it cannot read ("etwas Öl"), and pieces on a food kept in g or ml
  ("2 Zwiebeln"). Below them, "Alles im Vorrat" holds every other food, "Neu
  dazu" or "A–Z". The search field above filters both groups.
- An ingredient keeps the foods the cook chose for it. A food not needed now
  takes 0: it is not named, pictured, counted in the kcal, or booked, and the
  next change of portions or amount fills from it again.
- A found food comes first for its ingredient. So "Ändern" to another food for
  the same amount books that food only, and a found food also replaces one that
  left the Vorrat. A found food counted in another measure replaces the others
  when they cover the ingredient, and joins them when they fall short.
- Kochen shows the steps one by one, or the list. A timer starts from a time
  named in a step or from "Timer"; when it ends, the phone rings with a
  notification, and a tap opens the cooking. On Android the timer rings like
  an alarm clock, also on a muted phone, until it is tapped, swiped, or
  stopped, and for at most 10 minutes. The start of cooking asks for the
  notification permission once; the first timer asks only when the start did
  not. On Android the ask for exact alarms comes when cooking starts, not when
  an existing run is reopened, and it repeats at each start until the cook
  declines once. A timer that rang says "Zeit ist um" and has "+1 Min" and
  one button "Fertig", which stops the alarm.
- The guide shows a step's sentence exactly as the recipe writes it; the
  amounts of this cooking stand on the tiles under it. When other portions are
  cooked than the recipe is written for, a hint above the sentence says the
  amounts in the text are for the recipe's portions.
  Under the sentence stands one tile per assigned ingredient, in the same
  columns as on "Bereitlegen" but without tick and arrow, with its round
  picture and under it the amount of this cooking bold and the food's name
  ("4 EL" over "Öl"). A bracket at the end of the name ("Lauch (in Ringen)")
  stands small below it. A long word shrinks to fit its column. Under that
  stand its weight and state small:
  "≈ 80 g" and "wiegen" while the weight is a guess, "statt 2 EL" when the cook
  said another amount than the recipe's. A weight that repeats the amount is
  left out. An ingredient without any
  weight ("1 Dose Mais") shows the recipe's estimate for the portions you
  cook ("≈ 285 g", "wiegen"); "Gewicht fehlt" shows only when the recipe has
  no estimate. A tap on a tile opens
  "Wiegen" for that ingredient (grams; other amounts go through speaking or
  typing), also for one the cook left out or one that is "nicht gewogen". The sheet
  says the estimate in the unit of the tile ("Wiegen ist freiwillig. Sonst
  rechnen wir mit ≈ 80 g.") or asks what the cook took. Its button "Optionen"
  opens the menu with "Austauschen", "Nicht wiegen" ("nicht gewogen": the
  ingredient stays in the recipe, takes its amount from the food the cook
  chose, or nothing without one, and counts with "≈"; on such an ingredient
  "Doch wiegen" brings the ingredient back as it was, the deduction included;
  where the cooking no longer knows how it was but the ingredient still has a
  chosen food, it comes back with that food for the present amount, without
  asking; only without a chosen food "Welches nimmst du?" opens, and closing it
  leaves the ingredient "nicht gewogen") and
  "Weglassen", for a left-out ingredient "Doch dazugeben", which asks "Welches
  nimmst du?" where the cooking no longer knows
  the food. Both hold for this cooking only; the recipe stays as it is. The foot of a step is one row: a small microphone, "Zurück" and "Nächster
  Schritt"; on a narrow phone at large text the microphone stands above them.
  A step has no "Schreiben" and no tip line: the view "Zutaten" starts with
  "Zutat dazu", which opens the typing. The tiles of a step stand in four
  columns on a phone at least 360 wide (else three); a step sentence of more
  than 120 characters is one size smaller, and the bar of places and the
  switch "Schritt | Zutaten" are lower. A step without an assigned ingredient, or
  of a recipe without its assignment yet, shows no tile. "wiegen" on a tile
  reads like the other small text, not as a warning. A step has no "Noch zu
  wiegen". Above the buttons, "Danach: …" says what comes next: the next
  step, after the last one "Essen wiegen und in Portionen teilen" ("In
  Portionen teilen" with "Ohne Topf"). A swipe left or right changes the step: the step follows the finger, the bar marks the new step as soon as the finger is up, and
  "Nächster Schritt" and "Zurück" slide to the neighbour. A left-out ingredient
  is struck through on its tile.
  "Zurück" on the first step goes to "Utensilien". Next to "Schritt N von M" the
  switch "Schritt | Zutaten" shows every ingredient of the cooking with its
  state and the steps that use it, with "Wiegen" or "Doch dazugeben" where that
  helps, and a "Timer" under the last one. Besides the buttons for the times of a step, "Timer" starts a free timer on
  every step. It is named after the step ("Schritt 1", a second one "Schritt 1
  · 2"; on a step with its own time the free timer is "Schritt 4 · 2") and offers "5 Min", "10 Min", "15 Min" and "Andere Zeit" for any number
  of minutes on a number pad. All running timers share one flat card with one
  row each: the rest time, the name, "+1 Min" and "Stopp"; a timer that rang
  turns its row to the accent colour with "Zeit ist um" and "Fertig". A tap on a single time in a step starts the timer at
  once, none while a timer of that name still counts; a span of two times asks which end. When notifications are off
  or Android may let the timer ring late, a hint with "Erlauben" stands under
  the times. Lines added while cooking sit under "Gerade dazu".
- The cook can speak or type what else goes into the pot. The examples show
  only after a tap on the microphone ("Sag zum Beispiel „weiter“, „Timer 5
  Minuten“ oder „200 g Reis“.") or, on the cooking list, "Sprechen" or
  "Schreiben". On a step the cook types through "Zutat dazu". A said or typed
  weight ("30 g Öl", "Öl 30 Gramm", "1,5 kg Mehl") counts for the assigned
  ingredient with that name instead of adding a line; a second mention adds
  up, but an amount in the measure of the ingredient ("3 EL Mayo" for "2 EL
  Mayonnaise") replaces the recipe's amount ("2 EL" becomes 3 EL, not 5),
  and "nein" puts the recipe's amount back. "nein" undoes the last action, also after a switch between the guide
  and the list or between places; it does not undo a line the cook changed
  after speaking, but the one before. Parts without a weight in g, kg, ml,
  or l, or without a matching assigned ingredient, still become new lines.
- A said or typed weight ("5 g Salz") weighs first the one ingredient whose
  name is exactly that food ("Salz" for "1 Prise Salz", not "Meersalz"), also
  one that is "nicht gewogen" or that the cook left out; that one then asks
  "Welches nimmst du?" unless the cooking knows the food from before, and closed
  without a pick nothing changes and no new line comes. With no such ingredient,
  or two, the rule below holds.
- A said weight only lands on an ingredient that really is that food: its name
  or its food's name is the said word or ends with it ("Öl" on "Olivenöl"), not
  a word inside another one ("Wein" on "Schweinefilet", "Ei" on "Basmatireis").
  Accents and the umlaut of a plural do not matter ("Creme fraiche" is "Crème
  fraîche", "Apfel" is "Äpfel"). The everyday short name counts for the long
  one, also behind another word ("Hack" and "Rinderhackfleisch", "Hähnchen" and
  "Bio-Hähnchenbrust", "Knoblauch" and "Knoblauchzehen"). A bundled ingredient
  ("1 EL Öl, Salz, Pfeffer") is only its food up to the first comma, "oder", or
  "und".
- The cooking list ("Kochen" without numbered steps) lists the assigned
  ingredients that are still to weigh under "Noch zu wiegen", one chip each; a tap opens the weighing. An ingredient in
  pieces, a measure ("Zehe") or without an amount that takes from a food kept
  in g or ml has only a guessed weight ("1 Zwiebel" is not "150 g"): it reads
  "≈ … geschätzt" and stays listed until
  the cook weighs it or sets an amount in g or ml. An ingredient in spoons, one
  from a food kept in pieces with its own piece weight (eggs), and one that
  "nicht gewogen", and one whose food left the Vorrat ("Eintrag fehlt", without
  "Wiegen") are not listed. A weighed ingredient
  leaves the list. A line that takes nothing from the Vorrat and cannot follow
  a weight is not listed. For foods kept in g or ml, the Vorrat take and the
  kcal follow the weighed amount. A weight is a fact: the food is in the pot,
  so other cook runs' reservations do not limit it. If the foods hold less
  than the weight, "Fertig" waits with "nur N da" until the cook corrects the
  weight or picks another food. For foods counted in pieces or whole packs,
  the weight stays a record.
- On the cooking page g and ml count 1:1, so "100 g Milch" can take from milk
  kept in ml.
- The cooking page reads a line the way it is said: number words ("zwei
  Eier"), "halb", "eine halbe", "anderthalb", ½ ¼ ¾, "kilo", "liter",
  "milliliter", "pfund" (500 g), and a scale's "1,250 kg". The stored text
  stays as written. "Öl, 30 g" and "Öl, 30" are one line with that weight;
  a bare number there means grams.
- Only recipe lines scale with the portions. A line typed in or said counts
  as written, also after the portions change.
- Parts of a piece count exactly: "1/2 Zitrone" shows that and takes half of
  a lemon kept in pieces, "1 Zwiebel" at 1 of 4 portions shows "1/4 Zwiebel"
  and takes a quarter; a food kept in g or ml with a piece weight takes that
  part of the weight. A food only counted in whole packs takes at least 1, and
  the row says the whole number it takes.
- The amount sheet's number field holds whole numbers, so a part stays out of
  it: "1/4 Zwiebel" opens with an empty field and "1/4" as its hint. "Übernehmen"
  without typing changes nothing, and typing 1 means a whole onion.
- "2 Dosen Tomaten (à 400 g)" and "je 400 g" mean count times size: the row
  shows "800 g Tomaten", scaled with the portions. A bare "(800 g)" stays the
  total. So do a count and a size said in a row: "eine 400 g Dose Tomaten" is
  400 g, "zwei 200 g Becher Schmand" 400 g. In digits this needs a pack word
  behind the size, because "1 400 g Mehl" is 1400 g.
- The shopping list gets the same text as the row.
- A line without an amount on a food kept in pieces counts the cook's amount
  in pieces: 3 means 3 pieces. The sheet's unit and "Vorhandenes" follow the
  first assigned food. The unit stays with the amount: "3 Eier" still reads
  so on the shopping list, when the food is gone, and on another food; on a
  food kept in grams it then waits instead of taking 3 g.
- Every line reaches the meal or waits. "Fertig" waits while an assigned line
  takes nothing from the Vorrat: "{line}: erst wiegen oder entfernen" when
  weighing can help, "{line}: anderes Lebensmittel wählen oder entfernen" when
  the food is counted in pieces or packs that cannot supply the line. With
  several pots, an empty pot reads "{pot}: ohne Zutaten". An ingredient the cook weighed whose
  food takes nothing from the Vorrat, for example one counted in packs without
  a size, makes "In den Vorrat legen" wait too, and the page names it ("Salz:
  anderes Lebensmittel wählen oder entfernen"). An ingredient nobody weighed
  does not. A line that starts
  with a count nobody can read as a need ("2 cups Mehl") waits too, and so
  does a scoop out of a pack ("2 Tassen Reis", "ein Löffel Öl", "eine Handvoll
  Nüsse"): like "1 EL Senf" it takes no whole pack. A line in EL or TL does
  not wait on a food kept in grams or millilitres: it takes a standard spoon. A count of what stock is
  counted in ("1 Becher Sahne", "1 Dose Tomaten") takes that from a food kept
  in pieces. A pinch ("1 Prise Salz", "Messerspitze", "Spritzer", "Schuss",
  "Tropfen", also "ein guter Schuss Öl") and a line without a number ("Salz",
  "etwas Öl", "nach Geschmack") do not wait.
- On "Vorbereiten", a line that follows a weight shows the weighed amount
  on its amount link, and a tap opens the weighing keypad instead of the amount
  sheet.
- The window "Welches nimmst du?" counts a food kept in the other of g and ml as a match
  when its name fits.
- A step of the instructions shows under its text the ingredients it names
  with their amounts ("2 EL Zucker"), as the cooking list says them: one that
  the cook left out is skipped, one that is "nicht gewogen" stays.
  A word of the ingredient has to stand in the step as a whole word:
  "Milchreis" does not name "Milch".
- While a pot waits for its weight on "Fertig gekocht", the main button says
  "Topf wiegen" ("Töpfe wiegen") and opens the weighing instead of staying off.
  Any other reason why "In den Vorrat legen" waits stands as a line above it;
  the button keeps its label. Counting without a pot says "Noch keine Zutat aus
  dem Vorrat". A meal in pieces never waits for the pot's weight: the field
  says "· freiwillig". With two pots a meal's label carries the name the meal
  has now.
- Portion ("Fertig gekocht") splits the meal into portions or pieces per pot,
  with the empty weight of the container and an optional weighing. The count
  question says "Wie viele Portionen sind es?" or "Wie viele Stück sind es?".
  A cooking begun with "Danach in Dosen" on an older app version reads
  "Portion" too. The count of a
  run's only meal follows a change of the portions while it still equals them;
  a count the cook set differently stays. Each ingredient is a row with its
  picture, what the cooking used (the weighed grams, or its amount, with "≈"
  when only the recipe's rough weight, and the name), and under it the food it
  takes from the Vorrat, or what is wrong ("Nimmt nichts aus dem Vorrat" when
  nothing). With several pots, a chip under the row names its pot; a tap moves
  the row to the next pot. The edit button opens the weighing, or "Was hast du
  da?" for a row that is not assigned or that weighing cannot help, such as a
  food without nutrition values; that sheet never offers "Kaufen". The remove
  button shows "Rückgängig", which puts the row back as it was; an ignored row
  has a "Zuordnen" button. When weights are only estimated, a line says "Bei N
  Zutaten haben wir das Gewicht geschätzt" with "Ansehen", which lists first the lines
  without a weight under "Noch zu wiegen", then the estimated ones; the line
  stands under the nutrition, not beside the button. N counts only estimated
  weights, not a "nicht gewogen" line, and with none estimated the line
  says "Noch zu wiegen". The list says "Zeilen
  ohne Gewicht musst du wiegen" while a listed line takes nothing from the
  Vorrat.
- "In den Vorrat legen" puts the meals into the Vorrat in one step and takes
  the stock. A meal in pieces has left the pot, so eating it never asks
  to weigh the pot, and neither does one cooked into cans on an older app
  version; pieces store no weight either. Free cooking with "Ins
  Kochbuch" also saves a Kochbuch recipe whose lines carry the amounts this
  cooking used. "Verwerfen" in the menu gives everything back and offers an
  undo; a food that was added to the Vorrat for this cooking and that nobody
  uses is deleted again. In the Vorrat, a meal
  that the cooking put there reads "Gekocht · 3 von 4 Portionen" (or Stück).
- The end screen follows "In den Vorrat legen", without a title. Per meal, in
  the order of the pots, it says "In jede Portion kommen" (one portion: "In die
  Portion kommen") and the grams of one portion large, then "4 Portionen · je
  488 kcal" with fat, carbs, and protein of one portion in grams in their
  colours, and "… liegt jetzt im Vorrat.". The grams are the weighed pot's, or
  "≈" roughly from the ingredients while the pot is not weighed; without a
  weight they stay out. A meal in pieces says "6 Stück · je 325 kcal" and no
  grams. Free cooking saved as a recipe adds "Das Rezept steht jetzt auch im
  Kochbuch.". Under the meals stands at most one card, never two: "Als
  Fassung merken?" (next) goes first; without it the photo question of the
  recipe stands, once, when the recipe has no photo of the cook's own. "Jetzt essen" opens the page
  of the first meal in the Vorrat, which does not ask again, and "Zum
  Kochbuch" goes back to the Kochbuch.
- When a cooked recipe differed from what the cooking started with (other
  portions, swapped, removed, or added ingredients, or amounts more than 10 %
  off), the end screen has the card "Als Fassung merken?" under the meals. It
  says what changed and offers "Merken" and "Nur dieses Mal". "Merken" asks for
  a name; the new Fassung has this cooking's values and counts as the last
  cooking of that Fassung, and the card then says it is saved. "Nur dieses
  Mal", or leaving, saves nothing. There is no card when nothing changed or
  when the result equals the Original.

## Meal Templates

- Import recipe templates from recipe links, currently centered on Chefkoch.
- Review imported recipe before saving.
- Portion scaling from base recipe portions.
- Ingredient assignment to inventory items.
- Ignored ingredient support for items like spices.
- Add one or many missing ingredients to shopping list.
- Create prepared meals from templates, including incomplete meals when
  ingredients are missing.

## AI Chef

- "Rezeptidee" in the "Neues Rezept" sheet (see Cookbook), set up in three
  rows without a title: "Vorrat zuerst" (switch), "Wünsche" (pills such as
  "Lachs" or "schnell", only for this idea), and "Bloß nicht"; the main
  action says "Rezept vorschlagen". A comma or semicolon ends a pill at
  once, so "Lachs, schnell" gives two pills.
- The Vorrat sent with an idea, and the "Unbedingt rein" list, leave out what
  open plans and running cook runs keep: a pack kept in full is missing, a
  pack kept in part goes with the rest. When the plans cannot be read, the
  Vorrat is handled like one that cannot be read.
- "Unbedingt rein": while "Vorrat zuerst" is on, the cook picks Vorrat items
  that must go into the recipe from a sheet with search, sorted by "Am
  längsten da" with each item's age in days (red from 7 days). The picks
  show as filled chips and go only with the Vorrat on; a pick eaten since
  then is left out of the request. The search field has a microphone, and
  its x clears the text but keeps the ticks.
- A stored "Bloß nicht" list: ingredients the cook types once never appear
  in a suggested recipe. The list belongs to the user and follows them to
  every device; each entry can be removed with its chip. "Rezept
  vorschlagen" waits until the list is loaded.
- The recipe, with kcal, fat, carbohydrates and protein of each ingredient,
  comes from the server prompt template `recipe-idea-template`, which can
  change without an app release. The values of one portion are the sum of the
  ingredients divided by the portions. An answer that is not complete is a
  failed idea, with "Erneut versuchen".
- The cover picture is generated apart from the recipe and arrives later.
- The idea opens as a recipe in the Cookbook and is saved from there.

## Kitchen Utensils

- The page "Utensilien" (from the Kochbuch header and the side menu) shows the
  utensils as tiles without a frame, three in a row, or two when a word of a
  name or a weight would not fit whole: the photo as a square (a drawn pot
  when there is none), the whole name, and the empty weight. Before any is
  saved it says "Noch keine Utensilien gespeichert." A short "Hinzufügen"
  button sits in the page header.
- A tap on a tile opens the sheet "Utensil bearbeiten"; "Hinzufügen" opens
  "Utensil hinzufügen".
- The sheet shows the square photo beside "Name" and "Gewicht, leer" (in g,
  more than 0), and below it "Foto machen" and "Galerie". A tap on the empty
  square opens the camera; the x removes the photo, and the removal is stored
  only with "Speichern". A new utensil needs a name or a photo. The button
  says "Hinzufügen" for a new utensil and "Speichern" for an edit.
- An edited utensil is deleted from its sheet with "Utensil löschen", after
  a question "<Name> löschen?" that says "Name, Gewicht und Foto sind dann
  weg.". Saving, changing, and deleting show a message with an undo.
- Utensil image capture/pick/upload handling.
- Saved utensils available for the pot weight on "Gekocht".

## Shopping List

- Shopping list page with a switch "Haushalt · 5", "Privat · 2", "Beide · 7"
  at the top and a line under it that says who sees the list shown. The
  household list is shared with the household; the private list is the
  user's own, encrypted with the user's key. "Beide" shows both for one trip
  through the shop, with a lock on the private tiles. The choice is
  remembered on the phone. An entry added in "Beide" goes to the household.
- The page has two states, "Zuhause" and "Im Laden", in a switch beside the
  title "Einkauf"; under the title stands "N offen" for the list shown. The
  page opens on "Zuhause". The entries stand in the order they were added,
  the oldest first, in both states.
- "Zuhause" is for adding and changing. The entries are tiles, four in a
  row (fewer at large text), each with the image of its Vorrat item or a
  drawn icon, else the first letter, the name, and under it the amount
  ("2×", "500 g", "2 × 400 g"). A long name breaks at a syllable over at
  most two lines and the rest is cut with "…". A tap on a tile opens its
  details: quantity, a note ("Notiz, z. B. 500 g", with the picks "250 g",
  "500 g" and "1 kg"), "Regelmäßig kaufen", "Als Favorit speichern" and "Von der
  Liste nehmen"; a change applies at once. The brand and a note made of
  words show only "Im Laden".
- "Regelmäßig kaufen" opens a window that asks "Wie oft?" ("Jede Woche",
  "Alle 2 Wochen", "Alle 4 Wochen", or "Andere" with a number of days),
  "Wie viel?" and the date "Zum ersten Mal". The entry then comes back on
  the list by itself. The details show it in words ("2 Stück · jede Woche"),
  and the window can end it.
- "Im Laden" is for ticking off. The entries are rows with the image, the
  name, the amount at the right, and an empty circle. Under the name stand
  the brand, a note made of words, and the day and meal the entry is for
  ("Für Mi · Frühstück"). A tap ticks the row off: it shows a check, flies to
  the foot, and the rows below close the gap. The foot shows the entry
  ticked last with "Zurückholen", which brings it back with everything it
  had, one after another, and scrolls to it. "Ergänzen" goes back to "Zuhause". When nothing
  is open the page says "Noch nichts auf der Liste.", and "Alles gekauft."
  right after the last tick.
- When open entries belong to a recipe, chips "Alles" and one per recipe
  show above the list in both states. A chip shows only that recipe's
  entries; an entry for two recipes shows under both. Adding anything
  picks "Alles" again. A chip goes when its recipe has no open entry left.
- On "Zuhause" the tray stands at the foot. It has a handle and three
  sizes: compact (the input only), normal, and large; pulling the handle or
  tapping it changes the size. It holds the input ("Was fehlt? z. B. Hack
  500 g") with a button to "Liste importieren", and three words:
  "Zuletzt verwendet", "Favoriten" and "Geht aus", with their tiles. Each
  word shows 40 tiles and "Alle N" unfolds the rest.
- "Zuletzt verwendet" holds what was ticked off, the last first, then
  Vorrat items that are used up ("Leer") and nearly empty ("Fast leer"). A
  tap puts the entry back on the list as the newest with an amount of 1 and
  no note, plan or recipe; its picture flies there. A long press opens a
  sheet with the quantity, "Als Favorit speichern", "Auf die Liste" and, for
  a ticked entry, "Löschen". A name that is on the list is not shown here.
- "Favoriten" shows every favorite, A to Z, also while it is on the list,
  where its picture shows a check. A tap puts it on the list or takes it
  off; with an amount over one, a note, a plan or a recipe, we ask first.
- "Geht aus" shows what the planned meals need and the Vorrat cannot cover
  first, with the day it is for ("Für Mi", within the next 7 days, else the
  date), then Vorrat items that run out. A tap puts one on the list at once,
  a planned one with its day and meal. While they load, it shows no tiles
  and no text; when they fail, it shows "Erneut versuchen".
- Typing in the tray shows the hits as tiles in place of the three words:
  products the Vorrat suggests, favorites, and products the app knows,
  forgiving typos, and a line "Mit OK auf die Liste: 2× Milch" says what
  OK adds, the first hit with a frame. OK or the send button adds it and
  keeps the keyboard open. "Milch 2", "2 Milch" and "3x Milch" make the
  quantity; "Hack 500 g", "500 g Hack" and "500g Hack" make the note. A comma ends an
  item. A name that is open raises its quantity; only the name counts,
  never the brand. A typed name that stands under "Zuletzt verwendet" comes
  back as the newest. Typing in the compact tray opens it for the hits.
- Names that come from recipes take the catalog name and merge into the
  entry on the list, so two recipes add up, and the entry shows under the
  chip of each recipe. The cooking mode, the open row of a prepared meal,
  and the day-before reminder's question give the recipe's name; the
  action of a Vorrat item, the question "bald leer", the import and a "Regelmäßig kaufen"
  entry give none. The same cook run or meal row does not add a line
  twice.
- An entry put on the list from a Vorrat item shows that item's image. That
  covers the item action, the question "bald leer", "Geht aus" and plan
  needs. The tile follows the item's current image and keeps the last one
  when the item is deleted. An entry without an image shows a drawn icon.
  With two equal items, the one stocked last counts.
- The app knows common products in German and English, also as part of a
  longer name ("Vollkornnudeln" counts as pasta). The list has no shelves
  and no sort by shelf. Shelf choices that a household stored before are
  deleted once, when the list is opened, without a message.
- "Liste importieren" reads a list pasted as text or a photographed note
  with AI. A review shows each product with its note and count; products on
  the list already are unticked and say so. Lines that are not products are
  shown as skipped. The ticked ones go on the list in one step.
- There is no "Fertig" step: ticked entries stay under "Zuletzt verwendet"
  until the user deletes one there or puts it back. Favorites and products
  bought regularly stay saved.
- Firestore-backed list repository.
- Public operations used by inventory and templates.
- Reminder the day before planned food that misses ingredients: a phone
  notification "Für morgen fehlen N Zutaten", at 17:00 by default. Foods
  already on the list do not count, and a day with nothing missing gets
  none. Tapping it checks again and asks "N Zutaten fehlen. Auf die
  Einkaufsliste setzen?" with each ingredient tickable; when nothing is
  missing any more it says "Für den Plan ist alles da." Once answered, the
  plan day stays quiet. "Nicht mehr fragen" turns the reminder off. The app
  asks for the notification permission once, with the first reminder. The
  text is counted when the app last ran, so a purchase by another household
  member while the app is closed shows only after the tap.

## Household

- Household page from settings.
- Household data (inventory, shopping list, prepared meals, recipes, kitchen
  utensils, activity events, older waste records, and their images) belongs
  to the household, not to one person. The app writes no new waste records.
  Every user always has an own household.
- Exactly one admin per household. The admin invites and removes members and
  hands the lead to another member ("Make admin"). The members list shows the
  admin badge and marks the current user.
- Invite with a QR code or a link (`yamt://household/join`), for one person
  and valid for 24 hours. Joining uses the invite up. The link carries a secret that the server never sees. Only a
  verified admin invites; a guest admin sees a hint to link the account.
- Join by scanning the QR code, pasting the link, or opening the link, while
  alone in the own household. Joining switches to the shared household; the
  own household pauses untouched and comes back when the user leaves.
- Invite expiry and validation handling.
- Leave: the shared items stay in the household. An admin who leaves while
  others remain hands the lead on first: the dialog proposes the member who
  joined first and lets the admin pick another. An admin who leaves the own
  household gets a new, empty one. After the last member leaves, a Cloud
  Function deletes the household with all its data and images. When the household changes while
  the user leaves (another member leaves, joins, or hands over the lead at
  the same time), leaving stops with a message to check the household again.
- The admin removes members to stop sharing and keeps everything. A removed
  member's app goes back to the own household once the server confirms the
  removal, and shows a one-time dialog ("Nicht mehr im Haushalt"). Leaving on
  this device shows no dialog. Without a connection nothing switches and no
  hint shows. A member
  removed from the household that was their own gets a new, empty one.
- "Make admin" and removing a member ask for confirmation in a sheet from
  below with one row (the action, red for removing) and no "Abbrechen"; a
  tap outside or back closes it without the action.
- End-to-end encryption of household data with a household key. Each member
  holds the key wrapped with their own data key.
- Unlock after a fresh start: a member who started fresh lost their key
  entry. The other members see a hint and create a one-time unlock code; the
  member enters it on the household page and gets the key back. When the
  others leave before anybody unlocked it, the household data is wiped and a
  new key follows.
- Without network the household lists show what the phone has loaded before,
  also after a restart of the app, and load by themselves once the server
  answers. Nothing is wiped and no key is created or replaced until then.
- Shared household scope for inventory, shopping lists, utensils, prepared
  meals, and related household-owned data.

## Settings

- Profile card and account entry point.
- Household management entry point.
- Health connection entry point. Where the device cannot use Health Connect,
  its row sits at the bottom of the section "Gesundheit und Ziele". The page
  has no subtitle under its title.
- Calorie goal-start and calorie calculator entry points.
- Design: System (default), Light, Dark, or Eigenes, as segments under
  Darstellung. A tap switches the app at once. The choice is saved on the
  device only. The home-screen widget keeps following the system.
- Accent color (System, Light and Dark only): Lime (default), Pink, Violet,
  Cyan, or Emerald, picked in a sheet under Darstellung. A tap recolors the
  app at once and the sheet stays open. The choice is saved on the device
  only. It recolors what is lime by default (main buttons, the tab marker,
  the kcal number and bar, links, selected chips such as training days) and
  the home-screen widget's kcal value and bar. In these designs macro,
  plan, weight, activity, and onboarding chapter colors are fixed; the plan
  color is teal. A plan color picked under the earlier "Plan-Farbe" row (never
  released) is dropped on purpose; own plan colors live in Eigenes.
- Eigenes: the first switch asks "Worauf aufbauen?" with a sample of
  Hell and Dunkel; the own colors start as a copy of that design with the
  picked accent (cancel keeps the design). The Darstellung section then
  shows "Farben bearbeiten" (with "Aufgebaut auf Hell/Dunkel") instead of
  the accent row. The editor shows a small diary day in the own colors
  (the app's snack bar, the budget card, a lunch with a plan, the scan
  button) and a row of swatches (Eiweiß, Kohlenh., Fett, Plan, Akzent, Signal,
  Hintergrund, Karten, Text, Nebentext, Linien). Nothing scrolls: the preview shrinks when room is
  short. A tap on a swatch or on a part of the preview opens a panel for
  that color in place of the swatches, so the preview stays in view: a
  color wheel (hue around, saturation out from the middle), beside it the
  last six taken colors ("Zuletzt", saved on the device), a brightness
  slider, "Abbrechen" and "Übernehmen". There is no readability check. The
  whole app, the editor and the panel too, follows every move;
  "Übernehmen", or a tap on another color, saves the color and puts it
  first in "Zuletzt"; "Abbrechen", back, or leaving the editor drops it.
  The undo arrow takes back the last saved color or reset, step by step,
  while the editor is open.
  Signal is the error color (errors, deleting); the over part of budget lines
  keeps its orange; snack bars stand on the picture tile color, text in the text color,
  their button and ring in the accent.
  The reset icon ("Farben
  zurücksetzen") asks "Worauf aufbauen?" again and starts the colors over
  as a copy of Hell or Dunkel; cancel keeps them. Picked
  macro colors show as picked, also as text on light paper. The choice is
  saved on the device only; the home-screen widget does not follow it yet.
- Language display.
- "An fehlende Zutaten erinnern" switch (on by default) in the section
  "Fragen und Erinnerungen", with its time ("Uhrzeit", 17:00 by default)
  directly below; the time is hidden while the switch is off. Saved on the device only. When the switch is
  on but the system blocks the app's notifications or mutes the reminder's
  channel, after the app has asked for the permission, the row says
  "Benachrichtigungen sind aus. Tippen zum Erlauben." and a tap opens the system settings; the row checks again when
  the user comes back to the app. Turning the switch on asks for the
  permission again.
- "Datenschutz" row: opens our privacy text for the app on yamt.de in the
  browser, in German or English like the app.
- "Quellen" row directly above "Über die App": a page that names where our
  product data, product photos and the values of plain foods come from, with
  their credits and licences and links that open in the browser.
- "Schütteln für Feedback": a switch per phone, on at first.
- About/app version tile.

## Feedback

- "Feedback senden" in the side menu, or shaking the phone, which asks first.
  Shaking does nothing in the cooking mode, before sign-in is done, and in the
  background.
- A sheet with a text and up to three pictures: the page behind it, or pictures
  from the gallery. Nothing is attached at first.
- Pictures can be marked and blacked out; the black is part of the sent
  picture, the original stays on the phone.
- The sheet names what goes along: version, platform, page and language.
- "Verlauf": the own ones with "Gesendet", "Gelesen" or "Behoben in X"
  and our answer. A point at the menu entry shows a new answer or a fix.

## Recipes Support

- Recipe ingredient requirement parsing. An explicit "à" or "je" size multiplies
  by the count ("2 Dosen à 400 g" is 800 g); a bare size stays the total.
- Recipe ingredient unit modeling and display codes.
- Pending ingredient label formatting.
- Public parser used by inventory and meal templates.

## Shared UI Support

- Shared auth form widgets for email/password flows.
- Shared credential form constants and reusable auth components.
- Shared app/core widgets for responsive viewports, state views, cached images,
  haptics, nutrition strips, voice search bar, selection list tiles, and home
  shell chrome. All input and search fields share one look from the app theme;
  a unit stands directly behind the number.
