# Feedback Feature

Feedback lets users write to us from the app, with pictures, and shows them
what became of it.

## Owns

- The feedback sheet, marking and blacking out pictures, and the question after
  a shake.
- Sending reports (`feedback/{id}`, pictures in Storage under
  `feedback/{uid}/{id}/`), and the list "Verlauf" with our state and
  answer.
- On this device: the shake switch, and which news each account has seen.

## Does Not Own

- Reading all reports, their state and our answers: the developer does that
  in the web app `tools/feedback_admin` (criteria W1 to W6).
- Deleting reports with the account: `functions/src/delete-user-data.ts`.

## Public UI

- `captureFeedbackPage` and `showFeedbackSheet`
  (`presentation/feedback_flow.dart`)
- `FeedbackNewsPoint`
- `FeedbackPageBoundary`: wraps the page that "Diese Seite" shows.
- `FeedbackShakeListener`: wraps every page of the app.
- `FeedbackShakeSettingsBuilder`
- `FeedbackReportsPage` (route)

## Rules

- Text and pictures are stored readable, because we answer them. The sheet
  says so, and names everything that goes along.
- The page goes along as the pattern of its address, never with an id.
- All tries to send one report share one id; pictures get a new name per try.
