# NutriOrbit

NutriOrbit is a family nutrition and wellness app in development. The original HTML prototype is in `prototype/index.html`. The Flutter app is in `app/`.

Use Flutter 3.41.9 to reproduce the development checks:

```sh
cd app
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
flutter build web --release --no-pub --no-web-resources-cdn
```

Run `flutter run -d chrome` for web development. For native development, run `flutter devices` and select an Android or iOS target configured for Flutter.

Use synthetic data when testing. See [the roadmap](PLANS.md), [the prototype audit](docs/prototype-audit.md), and [verified progress](STATUS.md).
