# Run the app on your computer

The app is only the front. It needs a running API, and the API needs central-auth.

## Before you start

- Flutter 3.50. Check with `flutter --version`. `flutter doctor` shows what is missing for Windows and Android. Do your projects need different versions? Then [use FVM](#use-the-flutter-version-of-the-project).
- A folder with a short path, at most 90 characters. In a longer one Windows builds fail.
- The address of an API:

  | You have | Do this |
  | --- | --- |
  | The API project `starter-api` | Follow its `docs/local-setup.md`. It also sets up central-auth. The address is `http://127.0.0.1:8000` |
  | An API on a server | Ask for its address, and use that below |
  | Another API of your own | Check that it has [what the app needs](api-contract.md) |
  | No API yet | You can work on screens with [widget tests](testing.md#write-a-widget-test), which answer the requests themselves. To sign in, you need an API |

## Start it

1. If there is no `.env` file yet, create it:

   ```powershell
   Copy-Item .env.example .env
   ```

2. Open `.env` and check `API_BASE_URL`. It starts as `http://127.0.0.1:8000`.
3. Build the settings into the code, and start the app:

   ```powershell
   flutter pub get
   dart run build_runner build
   flutter run -d windows
   ```

The first build takes a few minutes. Later, `flutter run -d windows` is enough. Run `dart run build_runner build` again **after each change in `.env`**, because the app does not read that file itself.

To check that the API answers, open its address with `/up` at the end in a browser.

In the terminal, press `r` to load a change and `q` to stop.

## Use the Flutter version of the project

`.fvmrc` names the exact Flutter version that this project is tested with. The CI uses it too. [FVM](https://fvm.app) installs that version next to your other ones. This is optional.

```powershell
dart pub global activate fvm
fvm install
```

Run the second command in the folder of the app. If `fvm` is not found afterwards, add `%LOCALAPPDATA%\Pub\Cache\bin` to PATH.

Then write `fvm` before each `flutter` and `dart` command in these pages, for example `fvm flutter run -d windows`.

To change the version, run `fvm use <version>` and commit `.fvmrc`. The folder `.fvm` belongs to your computer only, and Git ignores it.

## Sign in for the first time

1. Select **Create an organization** and fill in the form.
2. Confirm the email. On a developer's computer central-auth sends no real emails: the link is near the end of the newest file in its folder `storage\logs`.
3. Sign in. You are the owner, so you see everything.

To see the app as somebody else, add a member with a PIN under **More**, **Members**. Then sign out and select **Use a PIN**.

## On an Android device

`127.0.0.1` is the device itself there, so it needs another address in `.env`.

| Device | `API_BASE_URL` | The API must be started with |
| --- | --- | --- |
| Emulator | `http://10.0.2.2:8000` | `php artisan serve --port=8000` |
| Phone in the same Wi-Fi | `http://<IP address of your computer>:8000` | `php artisan serve --host=0.0.0.0 --port=8000` |

```powershell
dart run build_runner build
flutter devices
flutter run -d <id>
```

Find your IP address with `ipconfig`. Plain HTTP only works in debug builds.

## Problems

| What you see | What to do |
| --- | --- |
| `No connection` | Check that `/up` opens in a browser, and that `API_BASE_URL` in `.env` is right. Then run `dart run build_runner build` and start the app again |
| `Target of URI hasn't been generated`, or `app_config.g.dart` is missing | Run `dart run build_runner build` |
| `Environment variable file doesn't exist` | Copy `.env.example` to `.env` |
| `Sign-in is temporarily unavailable` | The API cannot reach central-auth. Run `php artisan app:check-central-auth` in the API |
| The app says to confirm the email | Open the link from the log of central-auth |
| An account already exists | central-auth knows this email with another password. Use that password, or another email |
| `Too many attempts` | Wait. Creating an organization works 10 times an hour, and sending an email 5 times |

[More problems](how-to.md#fix-common-problems) are in the how-to.
