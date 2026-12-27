<p align="center"><img src="logo.png" width="150" alt="Waddle, a penguin with a red headband"></p>
<h1 align="center">Waddle</h1>
<p align="center">For people who go to the gym for a week, sleep in one Monday, and come back a month later.<br>A free, open source Android app to lose or gain weight, move more and get back on track. No account, no ads.</p>
<p align="center"><a href="https://github.com/brittytino/waddle/releases/latest"><b>Download the APK</b></a> · <a href="CONTRIBUTING.md">Contribute</a> · <a href="https://github.com/brittytino/waddle/issues">Report a bug</a></p>

![The Today, route, week, music and badges screens, with sample data](docs/screens.png)

## What it does

**Gets you back**

- Set your usual week: a morning walk, the gym in the evening, several a day if you like. On the day, switch it to another time or tomorrow with a tap. Only days you planned count as missed.
- After a missed day it writes to you, then again after 2, 4, 7, 14 and 30 days. It stops as soon as you move.
- An easy week after a long break: half goals, nothing to catch up on.
- It learns on which weekday your breaks begin and warns you that morning.
- Streaks have shields, so one bad day does not take you back to zero.

**Moves with you**

- Walks, runs and rides by GPS, with the screen off and without a signal. Jumps and drift are filtered out. Distance, pace, climb, heart rate, splits read aloud, records, GPX export.
- Streets from OpenStreetMap. Download your city and they work offline.
- Workouts, steps, sleep and heart rate from your watch.
- Gym workouts with seven routines, a rest timer and what you lifted last time.

**Helps you stay away**

- Ten-minute urge timer for porn, scrolling, smoking or snacking.
- A direct question each evening, clean-day counts, and the trigger behind most slips.

**For desk workers**

- Reminders to stand up during working hours, a focus timer, and habits like lunch away from the desk.

**Tracks what matters**

- Lose or gain, any start and goal, in kilograms or pounds. Goals outside a sensible range for your height are not accepted.
- Your own habits, trackers and goals, one daily score, a four-week trend with an arrival date, and a calorie estimate.
- Ask Claude about your log, if you want to.
- Points, levels, weekly quests and 17 badges, all worked out from your log.
- Backups through WhatsApp, Google Drive or a file. CSV of everything and a PDF report.
- Dark, light and black themes, large text, screen reader labels and reduced motion.

## Plugins

| Plugin | Adds |
| --- | --- |
| Workouts | Workout type, active minutes, cardio, stretching |
| Distance | Kilometres, filled in by tracked routes |
| Food diary | Protein, fibre, fruit and vegetables, what you ate |
| Eating window | Hours of overnight fast |
| Body measurements | Hips, chest, thigh, upper arm, body fat |
| Health | Medicine, resting pulse, blood pressure |
| Study and work | Study hours, coding problem, productivity |
| Desk life | Desk stretch, lunch away from the desk, logged off on time, breaks standing up |
| Reading | Minutes read |
| Screen time | Hours on screen, no Instagram, no reels, no doom scrolling |
| Self-control | No smoking, no porn, coffee limit |
| Mind and evening | Meditation, time outdoors, a daily question |

Switch on a whole set or single items. They show up in your log, score, charts and exports. Adding a new plugin takes [a few lines](CONTRIBUTING.md#add-a-plugin).

## Install

> The first signed release is not published yet. Until then, try the [test build](https://github.com/brittytino/waddle/releases/tag/test-2.2.0) or [build it yourself](#build-it-yourself).

1. Download the APK from [Releases](https://github.com/brittytino/waddle/releases/latest) on your phone.
2. Open it. If Android asks, allow installs from your browser.
3. Set your start and goal weight.

## Maps

A route is always drawn, with or without streets under it. The streets are OpenStreetMap data, drawn on the phone.

- **Download a city** in Settings, Maps: search for one of 24,000 places, or take the area around you. After that no connection is needed.
- Places you only looked at are kept too, up to 150 MB.
- Turn off **Load streets online** and Waddle uses nothing but what is on the phone.

The map comes from [OpenFreeMap](https://openfreemap.org). OpenStreetMap's own server [does not allow](https://operations.osmfoundation.org/policies/tiles/) downloading whole areas.

## Watches

| Way | Works with | What you get |
| --- | --- | --- |
| Health Connect | Watch apps that write to it, such as Garmin Connect, Samsung Health, Fitbit, Mi Fitness, Zepp and Polar Flow | Workouts, heart rate, steps, sleep, weight. Some apps leave out the route. |
| Bluetooth | Chest straps, arm bands and watches that broadcast heart rate | Live heart rate while you track |
| FIT, GPX or TCX file | Almost any sports watch | The whole workout, with route, height and heart rate |

A workout that arrives twice is kept once. There is no app that runs on the watch itself.

## Music

- Choose a backup made by [SimpMusic](https://github.com/maxrave-dev/SimpMusic) and Waddle shows what you listen to, and which songs you train to. SimpMusic has no live sync, so choose a newer backup whenever you like.
- If you allow it, Waddle notes which song played on which part of a route, from any music app, and lets you skip songs from the tracking screen.

Waddle is not connected to the SimpMusic project.

## Claude

- **Send your log to the Claude app** with a question. You tick what goes along and can read it first. Your name and routes are never in it, and porn, slips and notes are left out unless you tick them.
- **Chat inside Waddle** is optional and needs your own [Anthropic API key](https://platform.claude.com), which is paid by use. The key is kept in the phone's encrypted storage and never in a backup.

## Backups

Settings, **Send a backup**, then pick WhatsApp, Google Drive or anything else. To restore from WhatsApp, save the file to your phone first, then choose it under **Restore a backup**. The file is readable JSON and not encrypted.

## Why it works this way

- In a study of 61,000 gym members, a small bonus for coming back after a missed workout was the best of 54 programmes ([Milkman et al., Nature 2021](https://doi.org/10.1038/s41586-021-04128-4)). That is where "miss one, not two" comes from.
- Five minutes of light walking every half hour lowered blood sugar and blood pressure in a small lab study ([Columbia University, 2023](https://www.cuimc.columbia.edu/node/25711)).
- The ten-minute urge timer is common practice in self-help. We found no good trial of it for porn or social media.

## Build it yourself

```sh
flutter pub get
flutter test
flutter run
```

| Folder | What is in it |
| --- | --- |
| `lib/core` | Scoring, trend, plans, plugins, the companion, points and routes |
| `lib/data` | The local database and the only code that writes to it |
| `lib/screens`, `lib/widgets` | The interface |
| `lib/services` | GPS, maps, watches, music, Claude, reminders, backup and reports |
| `branding` | Draws every icon from one drawing |
| `site` | The 3D website (three.js) |

## Good to know

Waddle was called Project 70. The Android app ID is unchanged, and history from older versions is carried over, including study, reading and screen habits.

Waddle is not medical advice. If you are pregnant, have a health condition or have had an eating disorder, talk to a doctor before changing your weight.

## Licence

[MIT](LICENSE). The bundled fonts, Outfit and Bagel Fat One, use the [SIL Open Font License](assets/fonts). Map data is from [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, under the ODbL. Tiles use the [OpenMapTiles](https://openmaptiles.org) schema. City names are from [GeoNames](https://www.geonames.org), CC BY 4.0.
