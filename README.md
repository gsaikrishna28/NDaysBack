# Sincey

Sincey is an iPhone, iPhone Duo, and iPad app for remembering the last time personal activities happened and tracking personal day-count challenges. It is useful for things that do not fit a strict habit streak: dental checkups, oil changes, favorite restaurants, movie nights, calls with family, chores, appointments, workouts, trips, and other recurring life moments.

The app answers two simple questions: "How many days has it been since I last did this?" and "How far along is my challenge?"

## Core Features

- Track personal activities with a title, date, icon, color, and optional note.
- Create 50-day, 100-day, or custom-day challenges.
- Choose which weekdays should count toward each challenge.
- Show clear "days since" counters for each activity.
- Show challenge progress and completion percent on challenge cards.
- Log repeat occurrences into a memory trail.
- Log challenge check-ins without requiring memory wording or notes.
- Search across activity titles, challenge titles, action wording, notes, and history entries.
- Set optional reminder nudges after a custom number of days.
- Sync data across Apple devices with the user's private iCloud account.
- Use on-device intelligence, when available, to suggest natural wording, icons, colors, and reminder timing.
- Provide adaptive layouts for iPhone, iPhone Duo, and iPad.

## App Structure

The app is a SwiftUI application backed by SwiftData.

- `NDaysBack/App/NDaysBackApp.swift` configures the app entry point and shared SwiftData model container.
- `NDaysBack/Models` contains the SwiftData models and presentation helpers.
- `NDaysBack/Views/Home` contains the main activity dashboard, cards, empty states, and iPad overview.
- `NDaysBack/Views/Activities` contains add/edit, log, and history screens.
- `NDaysBack/Services` contains CloudKit sync status, local reminder scheduling, and activity intelligence helpers.
- `NDaysBack/DesignSystem` contains shared styling and visual treatments.

## Data Model

Sincey stores two main model types:

- `Item`: a tracked activity or challenge, including title, action phrase, icon, tint, latest date, notes, reminder settings, challenge settings, and related logs.
- `ActivityLog`: one saved occurrence of an activity or challenge check-in, including date, note, and creation time.

Each activity or challenge owns its log history. Deleting an item also deletes its logs.

## Persistence and Sync

Data is stored locally with SwiftData. The model container is configured to use the user's private CloudKit database through:

`iCloud.com.sai.gunda.NDaysBack`

This lets activity data sync across Apple devices signed in to the same Apple Account. The app does not use a developer-operated backend.

## Notifications

Reminder nudges are scheduled with `UNUserNotificationCenter`.

When reminders are enabled for an activity, Sincey schedules a local notification for the next reminder date based on the latest logged date and the configured interval. Reminder permission is requested only when needed.

## On-Device Intelligence

On supported systems, Sincey can use Apple's Foundation Models framework to improve newly entered activity names. The app asks for a compact suggestion containing:

- A natural action phrase, such as "watched a movie" or "had a dental checkup"
- An SF Symbol name
- A tint name
- A practical reminder interval

If on-device intelligence is unavailable or fails, the app falls back to local deterministic suggestions.

## Privacy

Sincey is designed to be private by default.

- No analytics SDKs
- No advertising SDKs
- No third-party trackers
- No developer-operated server for user data
- User-created data stays local and, when enabled, syncs through the user's private iCloud account

Privacy policy:

https://github.com/gsaikrishna28/privacy-policy/blob/main/SINCEY_PRIVACY_POLICY.md

## App Store Materials

App Store metadata is drafted in:

`APP_STORE_METADATA.md`

Screenshots are stored under:

- `AppStoreScreenshots/iPhone`
- `AppStoreScreenshots/iPad`

## Build

Open `NDaysBack.xcodeproj` in Xcode and select the `NDaysBack` scheme.

For a local command-line build without signing:

```sh
xcodebuild -project NDaysBack.xcodeproj \
  -scheme NDaysBack \
  -configuration Release \
  -destination generic/platform=iOS \
  CODE_SIGNING_ALLOWED=NO \
  build
```

For App Store submission, archive from Xcode with signing enabled and the correct Apple Developer Team selected.

## Requirements

- Xcode with iOS 26 SDK support
- iOS 26 deployment target
- iCloud capability configured for the app target
- Push notification permission only if the user enables reminders

## Notes for Future Development

- Keep privacy disclosures aligned with the app's actual data behavior.
- If analytics, networking, accounts, or third-party SDKs are added later, update the privacy policy and App Store privacy answers before submission.
- Keep App Store copy in `APP_STORE_METADATA.md` in sync with shipping features.
