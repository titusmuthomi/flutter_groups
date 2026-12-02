# Groupie (tito_groups)

A Flutter group-chat app backed by Firebase. Users register, create or join
groups, and chat in real time.

## Features

- Email/password registration and login (Firebase Auth); the session is
  remembered with `shared_preferences`.
- Home screen listing your groups, most recently active first, with the latest
  message preview.
- Create a group (floating `+` button), search groups by name and join them.
- Real-time group chat (Cloud Firestore), with message bubbles and timestamps.
- Long-press your own message to edit or delete it (shown as "edited").
- Unread indicator on the home list until you open the chat.
- Group info: member list, admin, leave group; admins can remove members and
  delete the group. If the admin leaves, admin passes
  to another member; when the last member leaves, the group is deleted.
- Profile screen with log out.

## Project layout

```
lib/
  main.dart               app entry, chooses Home or Register at startup
  models/group.dart       Group and ChatMessage models, time formatting
  helper/                 shared_preferences wrapper
  service/                AuthService, DatabaseService (Firestore), firebase_options
  pages/                  auth/, home, search, chat, group_info, profile
  widgets/                shared widgets, GroupTile, MessageTile
  shared/                 theme colours, form validators
test/                     widget tests and logic tests
```

## Firestore data model

- `users/{uid}`: `fullName`, `email`, `uid`
- `groups/{groupId}`: `groupName`, `adminId`, `adminName`, `members` (uids),
  `memberNames` (uid to name), `recentMessage`, `recentMessageSender`,
  `recentSenderId`, `recentMessageTime`, `lastRead` (uid to millis), `createdAt`
- `groups/{groupId}/messages/{id}`: `message`, `senderId`, `senderName`, `time`, `edited`

Suggested security rules: signed-in users may read groups and users; only
members may read or write a group's messages; a user may only add or remove
themselves from `members`.

## Setup

1. Install Flutter (Dart SDK `>=2.19.2 <3.0.0`).
2. Create a Firebase project, enable Email/Password auth and Firestore, then run
   `flutterfire configure` to regenerate `lib/service/firebase_options.dart`
   for your own project.
3. `flutter pub get`
4. `flutter run`

## Known limitations

- Group search loads up to 200 groups and filters by name on the client; a
  hosted search index would be needed for large datasets.
- Chat shows the latest 200 messages; there is no pagination, media, or
  push notifications.
- Release builds are signed with the debug key (`android/app/build.gradle`)
  because a private keystore cannot be generated in this repository; add your
  own signing config before publishing.
- `lib/service/firebase_options.dart` and the platform Firebase config belong to
  the original project; regenerate them for your own Firebase project.
- The code has not been compiled in the authoring environment (Flutter was not
  available); run `flutter analyze` and `flutter test` after checkout.

## Tests

```
flutter test
```

Widget tests cover the signed-out flow and form validation; unit tests cover
validators, models and the preferences helper. Firebase-backed flows need a
configured project and are not covered by automated tests.
