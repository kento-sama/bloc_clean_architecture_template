# Start here

What this app can do, what it leaves to you, and what to do first. This folder is complete: you can use it without the rest of the template.

## How it fits together

```
this app  --own token-->  API  --client secret + access token-->  central-auth
```

| Part | Decides |
| --- | --- |
| central-auth | Who somebody is: email, password, second factor |
| The API | What they may do: organization, role, permissions |
| This app | What they see. The API checks everything again |

The app never talks to central-auth, because an app cannot keep a client secret. So it always needs an API. `starter-api` is made for it. Another API works too, if it [answers the same way](api-contract.md).

## The model

- A person belongs to **one organization**. Whoever signs up creates one and becomes its owner.
- An organization has members, and each member has one role. Every organization can change its roles.
- The API sends the permissions of the person, and the app shows only what they allow.

## What is included

| Part | Built in |
| --- | --- |
| Accounts | Creating an organization, joining one, confirming the email, sign-in, two-factor codes, forgotten password |
| Own account | Password, two-factor, sessions, PIN, deleting the account |
| Organization | Members, roles and permissions, its name |
| Frame | A menu and routes that follow the rights, light and dark theme, layouts from phone to desktop |
| Old versions | A banner when the API says that this version is too old |
| Example | Notes, and a command that [creates a new feature](how-to.md#add-a-feature) |
| Structure | Clean architecture with bloc, and a test that checks the [borders between the layers](architecture.md#the-rules) |
| Quality | Unit, bloc and widget tests, a live test, CI |

## Left out

| Part | If you need it |
| --- | --- |
| Working offline, sync | The app needs a connection on purpose. The project `point_of_sales` has a local database and sync |
| Plans and paid features | The API has to know them first. The project `point_of_sales` shows them on a screen |
| Money, currency, tax | `lib/core/money` in `point_of_sales` |
| A web version, social sign-in, a screen for the audit log | Not built yet |

## First steps

<!-- starter only -->
Before everything else, [give the starter your own name](how-to.md#give-the-starter-your-own-name).

<!-- /starter only -->
1. [Run it on your computer](local-setup.md).
2. Read the [architecture](architecture.md) with `lib/features/notes` open next to it. It is the whole pattern in one small feature.
3. Decide early:
   - Do people share a device? If not, [turn off PIN sign-in](how-to.md#turn-off-pin-sign-in).
   - Does the word `organization` fit your subject? In the texts on the screens you can call it a clinic, team or shop. Leave the name in the code.
4. [Create your first feature](how-to.md#add-a-feature), and then [delete Notes](how-to.md#replace-the-notes-example).
5. Replace the home screen, `lib/features/home/home_screen.dart`.
6. Replace the [colour, logo and icons](branding.md).
7. Save it. A copied folder has no Git repository yet:

   ```powershell
   git init
   git add .
   git commit -m "Start from the central-auth template"
   ```

   The CI in `.github/workflows` runs all checks after you push to GitHub.
