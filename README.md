# Quiz App

A quiz app built with Flutter and Dart. It works in English and Arabic.

**[Try it in your browser](https://ahmedgoda2.github.io/quiz_app/)**

| Home | Question | Result |
| --- | --- | --- |
| ![Home screen](docs/home.png) | ![Question screen](docs/question.png) | ![Result screen](docs/result.png) |

## Features

- Four topics: science, geography, technology and general knowledge
- Three difficulty levels
- A 20-second timer for each question
- A short explanation after every answer
- Your own questions, saved on the device
- Best score and recent results
- Share your result

The questions themselves are in English. The Arabic option translates the rest
of the app.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install).

```
flutter pub get
flutter run
```

Run the tests:

```
flutter test
```

## Built with

- Flutter and Dart
- [shared_preferences](https://pub.dev/packages/shared_preferences) to save scores, settings and questions
- [share_plus](https://pub.dev/packages/share_plus) to share results
