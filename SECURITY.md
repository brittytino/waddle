# Security

Please do not open a public issue for a security problem. Use **Security, Report a vulnerability** on this repository instead, and include the version and the steps to reproduce it.

Only the latest release gets fixes.

What to know about the design:

- Everything is in a local SQLite database. There is no server, no account and no analytics.
- The app goes online for two things only. Map tiles come from tiles.openfreemap.org while "Load streets online" is on (it is by default) or while you download a city. The requests reveal roughly which area is on screen, never the route itself.
- The optional Claude chat talks to api.anthropic.com with the user's own key. It sends the parts of the log the user ticked. The key is in the phone's encrypted storage (`flutter_secure_storage`), not in the database or in backups.
- Notification access, if granted, is used only to ask Android which song is playing. The app does not read notifications.
- Health Connect is read only. Waddle never writes to it.
- Routes and notes about urges are as private as it gets. They are part of the backup file, so think about where you send it.
- That database and the backup files are not encrypted by the app. Anyone with your unlocked phone or a copy of the file can read them.
- Releases are signed. Each one lists a SHA-256 checksum next to the APK.
