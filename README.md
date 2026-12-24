# Starter App

The app for Android, iOS and Windows. People sign in through central-auth, and see only what their role allows.

- Flutter 3.50, with bloc for state, get_it to connect the parts, go_router for navigation and dio for HTTP
- [Clean architecture](docs/architecture.md): each feature has a domain, a data and a presentation layer, and a test checks the borders
- Talks only to its own API, the project `starter-api` or [one that answers the same way](docs/api-contract.md)
- Needs a connection. It keeps the session on the device, but no other data

## What is built in

- Creating an organization, joining one, confirming the email
- Sign-in with a password, a two-factor code or a PIN, and a forgotten password
- Own account: password, two-factor, sessions, PIN, deleting the account
- Members, roles and permissions, the name of the organization
- A menu and screens that follow the rights of the person
- Notes, an example feature, and a command that [creates a new feature](docs/how-to.md#add-a-feature)

<!-- starter only -->
## Rename it first

Is this your copy of the starter? Then [give it your own name](docs/how-to.md#give-the-starter-your-own-name):

```powershell
dart run tool/rename_app.dart "Booking Desk" --org=com.mycompany
```

<!-- /starter only -->
## Run it

The app needs a running API. [Run the app on your computer](docs/local-setup.md) explains where to get one.

```powershell
Copy-Item .env.example .env
flutter pub get
dart run build_runner build
flutter run -d windows
```

The address of the API and the other [settings](docs/how-to.md#change-a-setting) are in `.env`.

## Check your work

```powershell
dart format lib test tool
flutter analyze
flutter test
```

## Documentation

| Page | Read it when you want to |
| --- | --- |
| [Start here](docs/start-here.md) | know what is included, what is left out, and what to do first |
| [Local setup](docs/local-setup.md) | run the app on Windows or Android |
| [Architecture](docs/architecture.md) | find where something belongs, or write a bloc |
| [Access control](docs/access-control.md) | show or hide something depending on the rights |
| [How-to](docs/how-to.md) | change a setting, add a screen, replace the example, build a release |
| [What the app needs from the API](docs/api-contract.md) | connect another API, or look up a request |
| [Testing](docs/testing.md) | write a test, or test against a real server |
| [Branding](docs/branding.md) | change the name, colour, logo and icons |
