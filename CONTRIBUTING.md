# Contributing to Waddle

Bug reports, ideas and pull requests are welcome.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer, and Node 22 for the website.

```sh
flutter pub get
flutter run                      # the app
cd site && npm ci && npm run dev # the website
```

After changing a table in `lib/data/database.dart`, run `dart run build_runner build` and add a migration with a test.

## Before you open a pull request

```sh
flutter analyze && flutter test
cd site && npm test && npm run build
```

To look at every screen without a phone, run `WADDLE_SHOTS=/some/folder flutter test test/app_test.dart`.

## Add a plugin

A plugin is a ready-made set of habits and trackers. Append one to the list in `lib/core/plugins.dart`:

```dart
Plugin('Hydration extras', 'Tea and soup count too', 'water', trackers: [
  Tracker('tea', 'Herbal tea', 'coffee', unit: 'cups', goal: 2),
]),
```

- `goal` makes it count towards the score. Add `atMost: true` when the goal is a limit.
- Without a goal it is only recorded.
- `kind: TrackerKind.choice` with `options`, or `TrackerKind.text`, for answers that are not amounts.
- Ids are saved with every logged day. Never rename or reuse one.

The log, score, charts and exports pick it up without further code.

## House rules

- Waddle works offline. It goes online for map tiles and, with the user's own key, for the Claude chat. Nothing else may use the network, and nothing may leave the phone that the user has not chosen to send.
- Words in the app are short and specific. No hype, no guilt.
- Goals below a healthy weight stay blocked, and the app never praises eating very little.
- Never commit keys, keystores or personal data.

## Publish a release (maintainers)

Create a signing key once, and keep it and its passwords somewhere safe. If you lose it, users cannot update.

```sh
keytool -genkeypair -v -keystore release.jks -alias waddle -keyalg RSA -keysize 4096 -validity 10000
base64 -w0 release.jks
```

Add four secrets under Settings, Secrets and variables, Actions: `RELEASE_KEYSTORE_BASE64`, `RELEASE_KEYSTORE_PASSWORD`, `RELEASE_KEY_ALIAS` and `RELEASE_KEY_PASSWORD`. Then push a tag:

```sh
git tag v2.0.0 && git push origin v2.0.0
```
