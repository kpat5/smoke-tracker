# Drag

The Flutter app. Logs live in an on-device database (`lib/data`).

- Run: `flutter run`
- Check: `flutter analyze` and `flutter test`
- After changing `lib/data/tables.dart`: `dart run build_runner build`

The database isn't set up for the web, so use a phone, emulator or desktop.

## Google Play builds

Google Play needs a bundle signed with the upload key. The key and its
`key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`)
stay outside this public repository. Raise the `version` build number in
`pubspec.yaml` for every upload, then in PowerShell:

    $env:DRAG_KEY_PROPERTIES = "<path to key.properties>"
    flutter build appbundle

Without that variable, release builds are signed with the debug key. Those
work for test APKs, but Google Play rejects them.
