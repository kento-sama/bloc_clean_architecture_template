# How-to for developers

<!-- starter only -->
## Give the starter your own name

Do this first, once, in your **copy** of this folder:

```powershell
dart run tool/rename_app.dart "Booking Desk" --org=com.mycompany
```

| Option | Meaning |
| --- | --- |
| `--org=com.mycompany` | Your domain backwards. The app stores know the app by it, so it cannot change after the release. The default is `com.example`, a placeholder that Google Play refuses |
| `--skip-install` | Does not run `flutter pub get` and `dart format` afterwards |
| `--help` | Shows the options |

It changes:

| What | From | To |
| --- | --- | --- |
| Name that people see, on every platform | `Starter App` | `Booking Desk` |
| Dart package and its imports | `starter_app` | `booking_desk` |
| Android application, with the folder of `MainActivity.kt` | `com.example.starter_app` | `com.mycompany.booking_desk` |
| iOS application | `com.example.starterApp` | `com.mycompany.bookingDesk` |

- It checks the name first. If it refuses, nothing has changed.
- Afterwards it removes itself, its test and this section, because it only works once.
- It does not rename the folder of the project. Do that yourself, with the editor closed.
- **It does not touch the API.** The API has its own command, `tool/rename_api.php`. Give both the same name. `new-project.ps1` of the template does both at once.

Next, replace the [logo, the colour and the icons](branding.md).

## Everything else

<!-- /starter only -->
- [Your first change](#your-first-change)
- [Change a setting](#change-a-setting)
- [Add a feature](#add-a-feature)
- [Add an action to a feature](#add-an-action-to-a-feature)
- [Replace the Notes example](#replace-the-notes-example)
- [Turn off PIN sign-in](#turn-off-pin-sign-in)
- [Raise the version](#raise-the-version)
- [Build a release](#build-a-release)
- [Fix common problems](#fix-common-problems)

## Your first change

1. Start the API and the app.
2. Open `lib/features/home/home_screen.dart` and change the text `Welcome`.
3. Press `r` in the terminal of `flutter run`. The new text appears at once.
4. Check your work:

   ```powershell
   dart format lib test tool
   flutter analyze
   flutter test
   ```

## Change a setting

The settings are in `.env`. Git ignores it, so every computer can have its own:

| Setting | Meaning |
| --- | --- |
| `API_BASE_URL` | Address of the API, without `/api/v1`. A release needs `https` |
| `PIN_SIGN_IN` | `true` or `false`. [Quick sign-in with digits](#turn-off-pin-sign-in) |

After a change, build it into the code and start the app again. Pressing `r` is not enough:

```powershell
dart run build_runner build
```

The package [envied](https://pub.dev/packages/envied) writes the values into `lib/core/config/app_config.g.dart`, and the app reads them from `AppConfig`.

**Never put a secret into `.env` of the app.** Anybody can read the values out of the finished app. Secrets belong in the API.

To add a setting:

1. Add it to `.env` and, with an example value, to `.env.example`.
2. Add a field to `lib/core/config/app_config.dart`. The type can be `String`, `bool`, `int` or `double`:

   ```dart
   @EnviedField(varName: 'SUPPORT_EMAIL')
   static const String supportEmail = _AppConfig.supportEmail;
   ```

3. Run `dart run build_runner build`, and use `AppConfig.supportEmail`.

## Add a feature

One command creates a feature and connects it, much like `php artisan module:make` for a Laravel module:

```powershell
dart run tool/make_feature.dart invoices
```

| Option | Meaning |
| --- | --- |
| `--more` | An entry on the More screen instead of a tab. Use it when there are five tabs, because a phone has no room for more |
| `--singular=person` | One of them, if removing the "s" does not give the right word, as in `people` |
| `--help` | Shows the options |

The name can be `purchase_orders`, `purchase-orders` or `PurchaseOrders`. The command creates:

| File in `lib/features/invoices` | Contains |
| --- | --- |
| `domain/entities/invoice.dart` | The entity with an `id` and a `name` |
| `domain/repositories/invoice_repository.dart` | The interface of the repository |
| `domain/usecases/invoice_use_cases.dart` | `GetInvoices` |
| `data/models/invoice_model.dart` | Reads an invoice from JSON |
| `data/datasources/invoice_remote_data_source.dart` | The call to `GET /invoices` |
| `data/repositories/invoice_repository_impl.dart` | The repository |
| `presentation/bloc/invoices_bloc.dart` | `InvoicesBloc` with its event |
| `presentation/screens/invoices_screen.dart` | A list |
| `invoices_injection.dart` | Connects them |

It also creates `test/widget/invoices_test.dart`, a test with and without the permission. And it adds the permission `invoices.view`, the rule, the route, the menu entry and the line in `lib/app/injection.dart`. It never overwrites a feature: if something is in the way, it changes nothing and says why.

Then:

1. Add the endpoint and the permission `invoices.view` in the API, and run `php artisan app:sync-permissions`. Until then only a superadmin sees the screen, with an error.
2. Give the entity its real fields. Add them to `props` as well, or a change of them is not noticed. Read them in the model.
3. [Add forms and buttons](#add-an-action-to-a-feature). [Access control](access-control.md#protect-a-button) shows how to protect a button.
4. Choose an icon in `lib/app/shell.dart` or `lib/app/more_screen.dart`.
5. Add the screen to `test/widget/small_screen_test.dart`.

The command finds the right places by the comments that start with `// make_feature adds`. Keep them. The templates of the files are at the end of `tool/make_feature.dart`, so change them there if your features look different.

## Add an action to a feature

For example, to delete an invoice. Go from the inside to the outside, and look at `lib/features/notes` for each step:

1. `domain/repositories`: add `Future<void> delete(String id)` to the interface.
2. `domain/usecases`: add a class `DeleteInvoice` that calls it. Checks belong here. Throw an `AppFailure` with the text for the person.
3. `data/datasources`: add the request. `data/repositories`: pass the call on.
4. `presentation/bloc`: add an `InvoiceFormBloc` that extends `SubmitBloc`, with an event `InvoiceDeleted`.
5. `invoices_injection.dart`: register the bloc with `registerFactory`.
6. `presentation/screens`: create the bloc with `BlocProvider` and `di<InvoiceFormBloc>()`. Add the event when the button is tapped, and react to `state.isDone` in a `BlocConsumer`.
7. Test it: the [bloc alone](testing.md#test-a-bloc) or the [whole screen](testing.md#write-a-widget-test).

`GetIt: Object/factory with type ... is not registered inside GetIt` means that step 5 is missing.

## Replace the Notes example

Build your own feature first, because the tests use Notes to check the rights.

1. Delete `lib/features/notes`, `test/widget/notes_test.dart` and `test/unit/notes_bloc_test.dart`.
2. Delete `registerNotes(di)` in `lib/app/injection.dart`, the branch in `lib/app/router.dart`, and the line in `_tabs` in `lib/app/shell.dart`. Correct the `branch` numbers after it.
3. Delete the rule in `lib/app/route_access.dart` and the names in `lib/core/access/permissions.dart`.
4. `flutter analyze` and `flutter test` now show each test that still uses Notes: `harness.dart`, `access_control_test`, `access_test`, `admin_test`, `small_screen_test` and `test/live`. Let them use your feature.

## Turn off PIN sign-in

1. Set `PIN_SIGN_IN=false` in the API.
2. Set `PIN_SIGN_IN=false` in `.env` and in `.env.example` of the app, and run `dart run build_runner build`. The PIN screen, its button and its settings disappear.

## Raise the version

Change it in `pubspec.yaml` and in `AppConfig.version`. The number after the `+` must grow with each upload to a store.

## Build a release

Set `API_BASE_URL` in `.env` to the address of the server, such as `https://api.example.com`. It must use `https`. Then:

```powershell
dart run build_runner build
flutter build appbundle
flutter build windows
```

Afterwards set the address back, and run `dart run build_runner build` again.

Before the first release:

- [ ] Check the application ID, `com.example.starter_app` on Android and `com.example.starterApp` on iOS. `com.example` is a placeholder that Google Play refuses, and the ID cannot change after the release.
- [ ] Set up signing in `android/app/build.gradle.kts`. It uses the debug key now, which Google Play refuses. [Flutter explains how](https://docs.flutter.dev/deployment/android#sign-the-app). Never commit the key.
- [ ] Choose a signing team in Xcode. An iOS build needs a Mac.
- [ ] Replace the [icons and the logo](branding.md).
- [ ] Publish a privacy policy, and give the stores the page `/delete-account` of your API for deleting an account.
- [ ] Try it on a real phone.

## Fix common problems

| What you see | What to do |
| --- | --- |
| `No connection` | Check that the API runs, and that `API_BASE_URL` in `.env` is right |
| A change in `.env` does nothing | Run `dart run build_runner build` and start the app again |
| `app_config.g.dart` is missing | Copy `.env.example` to `.env` if there is none, and run `dart run build_runner build` |
| `API_BASE_URL must use https in release builds` | Set an `https` address in `.env` and run `dart run build_runner build`, or use a debug build |
| A new screen sends you back to the first one | It has no rule in `route_access.dart`, or you lack the permission |
| A new permission does nothing | Run `php artisan app:sync-permissions` in the API. Existing roles do not get it, except owner |
| The Windows build says `Cannot open include file` for a plugin | The path of the project is too long. Move it to a shorter folder, such as `C:\dev`, and run `flutter clean` |
| Strange errors after moving the folder | `flutter clean`, then `flutter pub get` |
