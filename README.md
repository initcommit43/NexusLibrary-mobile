# NexusLibrary — Mobile

Flutter client for [NexusLibrary](https://github.com/initcommit43/NexusLibrary), a media
tracker covering games, films, TV, anime, manga and books.

This repository is a client only. It talks to the NexusLibrary API over HTTPS and owns no
data model of its own; the backend is a Spring Boot modular monolith living in a separate
repository.

## Requirements

- Flutter 3.47.2 (Dart 3.13.2)
- Android SDK with `compileSdk 37` available

## Running

The API origin is not compiled in. It is supplied at build time, so a debug host can never
reach a production build by accident:

```bash
flutter run --dart-define=NEXUS_API_ORIGIN=https://api.example.com
```

That host is the live deployment and is what development runs against; there is no local
backend to stand up. It is Railway's generated domain and will be replaced by a proper one,
which is why the origin is passed in rather than compiled into source: moving it is a
rebuild, not an edit. The value must be `https` — the client refuses cleartext — and the
`/api/v1` segment is appended by the client, so pass the origin only.

```bash
flutter analyze
flutter test
```

## Versioning

`version` in `pubspec.yaml` is the one place a version is written; Flutter carries it into
both platform bundles, and the app reads it back from the installed bundle rather than from
anything compiled in by hand.

The part after `+` is the build number. It tells two builds of the same version apart in a
store and says nothing about what the app can do, so the support check ignores it.

The deployment publishes the oldest build it still answers to at `GET /api/v1/client-version`.
The app compares its own version against that on launch and covers itself with an update
screen if it is behind. The check fails open: no signal, a refused request, or a version
string either side cannot read all leave the app usable, because locking someone out of their
library is a worse failure than one more session from a stale build.

## Architecture

| Concern | Choice |
| --- | --- |
| State | Riverpod, with `riverpod_generator` |
| HTTP | Dio, chosen for interceptors |
| Token storage | iOS Keychain / Android Keystore via `flutter_secure_storage` |
| Routing | `go_router` |
| Serialisation | `json_serializable` |

Code is organised feature-first under `lib/src`, with cross-cutting concerns in
`lib/src/core`. Dependencies are pinned exactly rather than floated: a Flutter app ships its
dependencies inside the binary, so an unexpected transitive bump can only be corrected by
releasing again.

## Licence

Licensed under the [Apache License 2.0](LICENSE).
