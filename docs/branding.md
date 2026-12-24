# Branding

The look is a placeholder. Everything about it is in a few places.

| What | Where |
| --- | --- |
| Name and tagline in the app | `lib/core/brand/brand.dart` |
| Colour | `Brand.color` in the same file. Both themes are made from it |
| Shapes, buttons, text styles | `lib/core/brand/brand_theme.dart` |
| Logo | `BrandMark` in `lib/core/brand/brand_logo.dart`. It shows the first letter of the name |
| Name under the icon on Android | `android:label` in `android/app/src/main/AndroidManifest.xml` |
| Name under the icon on iOS | `CFBundleDisplayName` in `ios/Runner/Info.plist` |
| Title of the window on Windows | `windows/runner/main.cpp`, and `Runner.rc` for the details of the file |
| Name in emails about the account | the client in central-auth |
| Page to delete an account | `APP_NAME` in the `.env` of the API |

## Icons

The icons are still those of Flutter. Replace these files with your own, in the same sizes:

| Platform | Files |
| --- | --- |
| Android | `android/app/src/main/res/mipmap-*/ic_launcher.png` |
| iOS | `ios/Runner/Assets.xcassets/AppIcon.appiconset/` |
| Windows | `windows/runner/resources/app_icon.ico` |

The package [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) can make them from one picture.

## Colours in screens

Take colours from `Theme.of(context).colorScheme`, never from a hex value. Then the light and the dark theme both work. `brand_theme_test` checks that text stays readable when you change the colour.
