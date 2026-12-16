# Strung

A demo mobile app for sending money to other Strung users, built with Flutter.

You can log in, see your balance, find someone by username or name, and send
them money with a transaction PIN.

## Getting started

You need [fvm](https://fvm.app) and Xcode. fvm installs the Flutter version the
project uses (the `stable` channel, last run with 3.47.8).

```bash
fvm install
fvm flutter pub get
fvm flutter run
```

You need a customer account on the demo server to log in, because the app can't
create one yet. To send money, that account also needs a transaction PIN, which
can't be set in the app either.

So far the app has only been run on the iOS simulator (iOS 15 or later). There
is an Android project, but it hasn't been tested.

## What's real and what isn't

| Uses the API | Sample data or not built yet |
|---|---|
| Logging in | Creating an account, forgotten password or PIN |
| Name, username, balance and account number | Your profile photo |
| Searching for people | Quick Send, Recent Activity and spending on Home |
| Sending money to a Strung user | Sending to a bank account, adding money |
| The receipt details on "Money sent" | View receipt, and the Activity and Apps tabs |

"Saved" and "Recent" recipients are real people, but they are just the newest
customers until there is an endpoint for them.

## The API

The server is `https://strung-demo.vercel.app`, set in `lib/main.dart`. The paths
are in `lib/core/network/endpoints.dart`.

| Request | Used for |
|---|---|
| `POST /auth/customer/login` | Logging in |
| `GET /auth/me` | Refreshing the user and their balance |
| `GET /users/customers` | Finding people to send to |
| `POST /transactions/transfer` | Sending money |

Things that are easy to get wrong:

- **Kobo and naira:** the API returns amounts in kobo, and `KoboHook` turns them
  into naira. The transfer request is the exception: it sends naira.
- **Sessions:** the token is only kept in memory and lasts an hour. After that,
  or after restarting the app, you have to log in again.
- **401 means the session is over**, and the app goes back to Login. The
  exception is a message that mentions the PIN, which is shown as an error.

## Working on it

```bash
fvm dart run build_runner build          # after changing a model, route or asset
fvm flutter analyze --no-fatal-infos
fvm flutter test
```

Don't edit the generated files: `*.mapper.dart`, `*.gr.dart` and `lib/gen/`.
They are committed, so the app runs without generating them first.

The code is split by feature. Features that use the API have `data`, `domain` and
`presentation` folders; onboarding only has `presentation`.

```
lib/
├── app/        # setup and dependency injection
├── core/       # networking, storage and shared data code
├── features/   # onboarding, authentication and dashboard (Home and sending)
└── global/     # routes, theme and shared widgets
```

It uses Cubits (`flutter_bloc`) for state, `auto_route` for navigation,
`dart_mappable` for JSON and `dio` for requests.

Read [CLAUDE.md](CLAUDE.md) before adding code. It covers the conventions for
sizing, fonts, models, state and tests.
