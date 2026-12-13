English | [日本語](README.md)

# Habit App Sample: ayumion

A Flutter app that helps you turn the things you want to keep doing, such as studying or exercising, into habits.
This is the sample code from the development series on the YouTube channel **さいころん / Psy: Kolon**.

## Development videos

- Coming soon. Links will be added here once the videos are published.

## About the app

The app is for people who have grown used to the quick rewards of short videos and social media, and now find it hard to start slow, steady work.
Instead of relying on motivation, you decide your next step in advance, so starting takes fewer decisions.

- **Break goals into stages**: Set the goal you finally want to reach (main target), easier milestones on the way (sub-targets), and the concrete step you take for each (action).
- **No blame for missed days**: Missing a day carries no penalty. When misses pile up, the app lowers the goal a little so you can get started again (relief).
- **See your progress**: Your streak, completion rate and calendar history are calculated automatically.
- **Reminders**: A local notification reminds you shortly before an action starts.
- **Five languages**: English, Japanese, Arabic, Spanish and Portuguese. The layout is mirrored for Arabic.

All data stays on the device. The app does not talk to any server and needs no account.

## Built with AI

This app was developed with the following AI tools:

- Claude (Anthropic)
- Cursor
- Grok (xAI)

The main instructions given to the AI are kept in [prompts/](prompts/). How to read them, and how development progressed, is described in [prompts/README.md](prompts/README.md) (in Japanese).

## Tech stack

| Area | Tools |
| --- | --- |
| Framework | Flutter 3.41 / Dart 3.11 |
| State management | Riverpod (hooks_riverpod / riverpod_generator), flutter_hooks |
| Data classes | freezed / json_serializable |
| Local database | drift |
| Navigation | go_router |
| Notifications | flutter_local_notifications |
| Testing | flutter_test, Patrol (notification integration tests) |

The design follows Clean Architecture. Each feature (aggregate) is split into four layers: `domain / application / infrastructure / presentation`.

## Project structure

```
.
├── ayumion/        The Flutter app
│   ├── lib/
│   │   ├── app/        Startup, navigation, theme, database
│   │   ├── features/   Code per feature (main_target / scheduled_session / user)
│   │   ├── shared/     Domain and infrastructure shared across features
│   │   └── l10n/       Translations
│   ├── test/           Unit and widget tests
│   └── patrol_test/    Integration tests on a device or emulator
├── docs/           Requirements, domain design, ER diagram, UI, tech spec (in Japanese)
└── prompts/        Records of the instructions given to the AI (in Japanese)
```

## Getting started

Install [Flutter](https://docs.flutter.dev/get-started/install) 3.41 or later, then run:

```sh
cd ayumion
flutter pub get
flutter run
```

Generated code (`*.g.dart`, `*.freezed.dart`) is committed, so the app runs as is. After changing a model, regenerate it with:

```sh
dart run build_runner build --delete-conflicting-outputs
```

Run the tests with:

```sh
flutter test
```

## Documentation

The specifications are in [docs/](docs/) (in Japanese).

- [Requirements](docs/習慣化アプリ開発要求仕様設計.md)
- [Domain design](docs/習慣化アプリ開発ドメイン設計.md)
- [ER diagram](docs/習慣化アプリ開発ER.md)
- [UI](docs/習慣化アプリ開発UI.md)
- [Tech spec](docs/習慣化アプリ開発技術仕様.md)

## Issues and pull requests

This repository is published as reference material for the videos. Issues and pull requests are not accepted.
You are free to fork and modify the code under the terms of the license.

## License

[MIT License](LICENSE) © 2026 さいころん / Psy: Kolon
