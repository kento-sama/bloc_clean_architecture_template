# Architecture

The app follows clean architecture, and uses bloc for its state. Three questions tell you where something belongs:

| Question | Answer |
| --- | --- |
| Is it a rule or a fact of your subject? | `domain` |
| Is it about HTTP, JSON or storage? | `data` |
| Is it about what people see or tap? | `presentation` |

## Folders

| Folder | Contains |
| --- | --- |
| `lib/app` | The router, the rule for each screen, the frame with the menu, the refresh of the rights, and the place where all parts are connected |
| `lib/core` | What all features share: HTTP, access control, storage, widgets, the base classes of blocs, brand and settings |
| `lib/features` | One folder for each part of the app |
| `tool` | The command that [creates a feature](how-to.md#add-a-feature) |

| Feature | What it does |
| --- | --- |
| `auth` | Sign-in, sign-up, PIN, the current session |
| `account` | Password, two-factor, sessions, own PIN, deleting the account |
| `admin` | Members, roles, the organization |
| `home` | The first screen. Replace it with what your app is about |
| `notes` | The example feature. Read this one first |

## Layers of a feature

An arrow means "knows about".

```
presentation  -->  domain  <--  data
 screens, blocs    entities,     HTTP, JSON,
                   use cases     storage
```

`domain` is in the middle and knows nobody. So you can change a screen or the API without touching the rules.

| Folder | Contains | Example in `notes` |
| --- | --- | --- |
| `domain/entities` | What the feature is about. Plain Dart, compared by value | `Note` |
| `domain/repositories` | Interfaces: what the feature needs from outside | `NoteRepository` |
| `domain/usecases` | One class for each thing that a person can do | `GetNotes`, `SaveNote` |
| `data/models` | Entities that can be read from JSON | `NoteModel` |
| `data/datasources` | The requests: paths and bodies | `NoteRemoteDataSource` |
| `data/repositories` | The interfaces of `domain`, filled in | `NoteRepositoryImpl` |
| `presentation/bloc` | Events and state | `NotesBloc` |
| `presentation/screens`, `presentation/widgets` | What people see | `NotesScreen` |
| `<feature>_injection.dart` | Connects them | `registerNotes` |

A small feature such as `home` needs no layers.

### The way of a tap

```
screen --event--> bloc --> use case --> repository --> data source --> ApiClient
screen <--state-- bloc <-- entity   <--------------------- model <----- JSON
```

### The rules

`test/unit/architecture_test.dart` checks them, so a wrong import fails the tests:

- `domain` imports only other `domain` files, `core/access`, `core/error` and `equatable`. No Flutter, no HTTP.
- `data` never imports a screen, a bloc or `lib/app`.
- `presentation` never imports `data`, a repository or the `ApiClient`. It uses use cases.
- A bloc imports no widgets and never asks `di`. It gets its use cases through the constructor.
- `lib/core` never imports a feature.

One feature may use the `domain` and the `presentation` of another. For example, `account` signs the person out through the `AuthRepository`.

### Is a use case not just one more class?

Many only pass a call on. They are there so every bloc works the same way, and so a rule has a place when it comes. These already have one: `SetPin` checks the digits, `DeleteAccount` also ends the session, and `UpdateOrganization` refreshes the name everywhere.

## Blocs

Every screen has its own bloc, and creates it with `BlocProvider`. It disappears with the screen. Only `SessionBloc` lives as long as the app.

Almost every bloc does one of two things, so there are two base classes:

| Base class | For | State | Show it with |
| --- | --- | --- | --- |
| `LoadBloc` | something from the server | `LoadState`: `data`, `error`, `isLoading` | `LoadView` |
| `SubmitBloc` | the button of a form | `SubmitState`: idle, busy, failed or done | `ErrorText`, `SubmitButton` |

```dart
class NotesBloc extends LoadBloc<NotesEvent, List<Note>> {
  NotesBloc(GetNotes getNotes) {
    on<NotesRequested>(
      (event, emit) => load(emit, getNotes.call),
      transformer: restartable(),
    );
  }
}
```

- `load` and `submit` catch every error and turn it into a text for the person.
- The transformer says what happens when an event comes while another one is working:

  | Transformer | Meaning | Use it for |
  | --- | --- | --- |
  | `restartable()` | the newest wins | loading |
  | `droppable()` | the first wins, so a second tap does nothing | forms |
  | `sequential()` | one after the other | a list that also changes something |

- While a list loads again, the old one stays. If that fails, it still stays and a message says why.
- Does a screen need something else? Extend `Bloc` yourself, as `SessionBloc` does.
- A form opens with `Navigator.push` and returns `true` after saving. Then the list adds its event again. See `NoteFormScreen.open`.

Text fields, checkboxes and similar stay in the `State` of the widget. A bloc starts where the app has to do something with them.

## Connecting the parts

`get_it` hands out the objects. `lib/app/injection.dart` calls `registerNotes(di)` and the others. Each of them says how its repository and its blocs are made.

- Only screens ask for something, with `di<NotesBloc>()`. All other classes get what they need through the constructor.
- `registerFactory` makes a new object each time, for blocs. `registerLazySingleton` makes one for the whole app, for repositories.

## The session

`SessionBloc` holds a `SessionStatus`: `SessionUnknown` while the app starts, `SessionNone`, or `SessionActive` with the person, their rights and the organization. The session is kept in the secure storage of the device, so the app starts without asking for the password again.

| You need | Use |
| --- | --- |
| The session, in `build` behind the sign-in | `context.watchSession()` |
| The rights, in `build` | `context.watchAccess().can(Permissions.…)` |
| Either of them after a tap | `context.read<SessionBloc>().state` |
| To react when the rights change | `RightsListener` |

A sign-in never tells the `SessionBloc` itself. The `AuthRepository` announces every change in `statusChanges`, the bloc follows it, and the router follows the bloc.

The app asks for `GET /me` when it starts, when it returns to the front, and every minute. So changed rights arrive without a new sign-in.

If the server refuses the token, `ApiClient` reports it and the app returns to the sign-in screen. A lost connection never signs anybody out.

Does the server answer differently for other rights? Then put a `RightsListener` around the list, as `NotesScreen` does. The next person never sees the data of the last one, because all screens and their blocs disappear with the sign-out.

## Errors

`ApiClient` turns every failure into an `AppFailure` with a `code`, a `message` that can be shown, and the `fields` of a form. A use case may throw one as well. `LoadBloc` and `SubmitBloc` put the text into their state.

Every other error is a mistake in the code. The person reads "Something went wrong", and `lib/app/error_observer.dart` reports it. Connect your crash reporting there. In widget tests such an error fails the test.

## An app that is too old

Each request sends the version. When the server says that it is too old, `ApiClient.updateRequired` becomes true and every screen shows a banner. The API does that for versions below its setting `MIN_APP_VERSION`. Raise it only when the new version is in the store.

The version is in `pubspec.yaml` and in `AppConfig.version`. A test checks that both are the same.

## Layouts

Every screen starts from a phone held upright and uses more room when there is some. The width of the window decides, never the kind of device. From 600 wide the menu stands at the side.

- Use `FormPage` with a `footer` for a form, so its button stays in reach above the keyboard. Use `PageWidth` for a list, and `ActionBar` for a single main button.
- Touch targets are at least 48 pixels.
- `small_screen_test` opens every screen on several sizes with large text. Add new screens there.

## Working offline

The app has no local database. If yours must work offline, look at the project `point_of_sales`: it keeps its data in SQLite and syncs it. That is a large addition, so decide it early. Here it would be a second data source next to the remote one. The repository decides between them, and `domain` and `presentation` stay as they are.
