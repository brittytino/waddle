# Project 70

An offline-first Flutter app for tracking your weight and daily habits. Everything is kept in a SQLite database on your phone.

## What it does

- **Daily check-in:** weight, habits, water and a night reflection
- **Dashboard:** weight ring, streak and today's insight
- **Progress:** weight chart with a trend line
- **Insights:** daily, weekly and monthly reports, worked out on the device
- **History:** a timeline of past days
- **Export:** PDF reports and backups

You set your own start and target weight. The app is not medical advice.

## Built with

Flutter, Riverpod, Drift (SQLite), GoRouter and fl_chart.

## Run it

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install).

```bash
git clone https://github.com/brittytino/flutter-weight-habit-tracker.git
cd flutter-weight-habit-tracker
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Build an APK with `flutter build apk --release`. It uses the debug key unless you set `P70_KEYSTORE`, `P70_STORE_PASSWORD`, `P70_KEY_ALIAS` and `P70_KEY_PASSWORD`.

## Layout

| Path | Contents |
| :--- | :--- |
| `lib/features/` | One folder per screen: check-in, dashboard, progress, insights, history, settings |
| `lib/core/` | Database, routing, theme, insights engine and PDF export |
| `lib/shared/` | Shared widgets |
| `google_apps_script.js` | Optional Google Sheets script |

## Contributing

Issues and pull requests are welcome. Run `dart analyze` and `flutter test` first.

## License

[MIT](LICENSE)
