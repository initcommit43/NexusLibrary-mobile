<p align="center">
  <img src="assets/icon/app_mark.png" width="96" alt="NexusLibrary app icon">
</p>

<h1 align="center">NexusLibrary — Mobile</h1>

<p align="center">
  One library for everything you play, watch and read.<br>
  The Flutter client for <a href="https://github.com/initcommit43/NexusLibrary">NexusLibrary</a>.
</p>

<p align="center">
  <a href="https://github.com/initcommit43/NexusLibrary-mobile/actions/workflows/ci.yml"><img src="https://github.com/initcommit43/NexusLibrary-mobile/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.47.2-02569B?logo=flutter&logoColor=white" alt="Flutter 3.47.2"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/licence-Apache%202.0-blue" alt="Licence: Apache 2.0"></a>
</p>

## Contents

- [About](#about)
- [Screenshots](#screenshots)
- [Features](#features)
- [How it is built](#how-it-is-built)
- [Getting started](#getting-started)
- [Versioning](#versioning)
- [Scope](#scope)
- [Licence](#licence)

## About

NexusLibrary replaces a separate tracker per medium with one library, split into modules a
user can switch between. This repository is the mobile client. It talks to the NexusLibrary
API over HTTPS and owns no data model of its own; the backend is a Spring Boot modular
monolith in a [separate repository](https://github.com/initcommit43/NexusLibrary).

The app leads the product's design language rather than porting the web app's: every screen
was drawn first and built from the drawing, in light and dark.

iOS is the target platform. Development runs on Windows against the Android emulator, and the
iOS build comes from a macOS runner in CI.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-modules.png" width="150" alt="Module picker"><br><sub>Modules</sub></td>
    <td align="center"><img src="docs/screenshots/02-anime-home.png" width="150" alt="Anime home page"><br><sub>Home</sub></td>
    <td align="center"><img src="docs/screenshots/03-anime-library.png" width="150" alt="Anime library"><br><sub>Library</sub></td>
    <td align="center"><img src="docs/screenshots/04-anime-browse.png" width="150" alt="Anime browse page"><br><sub>Browse</sub></td>
    <td align="center"><img src="docs/screenshots/06-detail.png" width="150" alt="Title page"><br><sub>Title page</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/07-edit-sheet.png" width="150" alt="Edit sheet"><br><sub>Edit sheet</sub></td>
    <td align="center"><img src="docs/screenshots/05-profile.png" width="150" alt="Profile"><br><sub>Profile</sub></td>
    <td align="center"><img src="docs/screenshots/08-games-home.png" width="150" alt="Games home page"><br><sub>Games</sub></td>
    <td align="center"><img src="docs/screenshots/09-games-library.png" width="150" alt="Games library"><br><sub>Games library</sub></td>
    <td align="center"><img src="docs/screenshots/10-film-home.png" width="150" alt="Film and TV home page"><br><sub>Film &amp; TV</sub></td>
  </tr>
</table>

### Dark

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-modules-dark.png" width="150" alt="Module picker, dark"><br><sub>Modules</sub></td>
    <td align="center"><img src="docs/screenshots/02-anime-home-dark.png" width="150" alt="Anime home page, dark"><br><sub>Home</sub></td>
    <td align="center"><img src="docs/screenshots/06-detail-dark.png" width="150" alt="Title page, dark"><br><sub>Title page</sub></td>
    <td align="center"><img src="docs/screenshots/05-profile-dark.png" width="150" alt="Profile, dark"><br><sub>Profile</sub></td>
  </tr>
</table>

## Features

- **Home** opens on the module you used last, with shelves for what is in progress and
  stepping progress (`+ Ep`, `+ Ch`) straight from the card.
- **Library** in grid or list view, with status, rating and progress on every entry.
- **Browse and search** across all six media types, with filters, ranked shelves and a
  view-all page per shelf.
- **Title pages** with info, people, related titles and stats, plus an edit sheet for status,
  score, progress and dates.
- **Activity feed and notifications** for new episodes of what you are following.
- **Profile** with an activity map of the last 26 weeks and favourites.
- **Account control in the app:** export your data through the share sheet, clear your
  library, or delete your account.
- **Light and dark themes**, following the system or an explicit choice.

## How it is built

| Concern | Choice |
| --- | --- |
| State | Riverpod, with `riverpod_generator` |
| HTTP | Dio, chosen for interceptors |
| Token storage | iOS Keychain / Android Keystore via `flutter_secure_storage` |
| Routing | `go_router` |
| Serialisation | `json_serializable` |
| Typeface | Inter 4.1, bundled |

Code is organised feature-first under `lib/src/features`, with cross-cutting concerns in
`lib/src/core`.

A few decisions worth reading the code for:

- **Sessions survive concurrent requests.** The server rotates the refresh token every time
  it is used, so two screens renewing at once would sign the user out. `AuthInterceptor`
  serialises renewals behind a single in-flight future and replays the waiting requests.
- **Tokens never touch plain storage.** The refresh token lives in the Keychain; the access
  token lives in memory only, since it expires in fifteen minutes.
- **Old builds can be retired.** Installed copies update on their owners' schedule, so the app
  checks a minimum supported version on launch and asks to be updated when it is behind —
  failing open rather than locking anyone out of their library.
- **The server's cache headers are honoured**, so browse pages are not refetched inside the
  window the API says they stay fresh.
- **Nothing is fetched to draw the first frame.** Inter is bundled rather than loaded from a
  font CDN, and its licence is registered alongside the dependencies' own.
- **Dependencies are pinned exactly.** A Flutter app ships its dependencies inside the binary,
  so an unexpected transitive bump can only be corrected by releasing again.

### Testing and CI

Over 600 unit and widget tests cover the API layer, the token layer and every screen. On each
push GitHub Actions runs the analyser, the suite, and a check that the committed generated
code matches what the generators produce. An unsigned iOS build runs on a macOS runner on
demand.

## Getting started

Requires Flutter 3.47.2 (Dart 3.13.2) and an Android SDK with `compileSdk 37` available.

The API origin is not compiled in. It is supplied at build time, so a debug host can never
reach a production build by accident:

```bash
flutter run --dart-define=NEXUS_API_ORIGIN=https://api.example.com
```

Replace the origin with the host of a running NexusLibrary backend. The value must be
`https` — the client refuses cleartext — and the `/api/v1` segment is appended by the
client, so pass the origin only.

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

## Scope

Connecting provider accounts, importing a library, CSV export and statistics live on the
[web app](https://github.com/initcommit43/NexusLibrary).
Statistics will come to the app in a later version.

## Licence

Licensed under the [Apache License 2.0](LICENSE).
