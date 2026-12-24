# Testing

| Tests | What they cover | Need a server |
| --- | --- | --- |
| `test/unit` | Use cases, blocs, the borders between the layers, rights, sign-in, HTTP, version, theme, the command that creates features | no |
| `test/widget` | The whole app with an in-memory server: sign-in, access, notes, members and roles, the own account, small screens | no |
| `test/live` | The app's own code against a real API and central-auth | yes |

`flutter test` runs the first two and skips the last. Do not start it twice at the same time in one folder, because both runs write to the same build files and fail.

## Which test for what

| You changed | Test |
| --- | --- |
| A rule in a use case | The use case with a fake repository, as in `use_cases_test.dart` |
| A bloc that does more than load or submit | [The bloc alone](#test-a-bloc) |
| A screen, or a request | [The whole app](#write-a-widget-test). It covers all layers at once, so start here when in doubt |

`LoadBloc` and `SubmitBloc` have their own tests in `bloc_states_test.dart`. You do not have to test again that a spinner appears.

## Test a bloc

`bloc_test` compares the states, and `mocktail` stands in for the repository. From `test/unit/notes_bloc_test.dart`:

```dart
class _Notes extends Mock implements NoteRepository {}

blocTest<NoteFormBloc, SubmitState<void>>(
  'a refusal is shown',
  setUp: () => when(
    () => notes.delete('note-1'),
  ).thenThrow(const AppFailure('forbidden', 'You may not do this.')),
  build: () => NoteFormBloc(
    saveNote: SaveNote(notes),
    deleteNote: DeleteNote(notes),
  ),
  act: (bloc) => bloc.add(const NoteDeleted('note-1')),
  expect: () => const [
    SubmitState<void>(SubmitStatus.busy),
    SubmitState<void>.failed('You may not do this.'),
  ],
);
```

Write the type, as in `SubmitState<void>`. Without it Dart may choose another one, and then two states that look the same are not equal.

## Write a widget test

`test/support/app.dart` starts the whole app. You answer its requests:

```dart
testWidgets('a member has no list of members', (tester) async {
  final app = TestApp(tester, api: (method, path, body, uri) {
    if (path == '/me') return memberSession().context;
    throw const ApiError(404, 'not_found');
  });
  await app.start(session: memberSession());

  await app.open('/more/members');

  expect(app.path, '/home');
  await app.stop();
});
```

- `ownerSession()`, `memberSession()` and `superAdminSession()` are in `test/support/harness.dart`.
- Throw `ApiError` for a refused request, and `ConnectionLost` for no connection.
- `app.api.requests` lists what the app sent.
- Call `app.stop()` at the end. It ends timers and forgets all objects in `di`.
- `di<SessionBloc>()` and everything else that is registered can be used in the test, after `app.start()`.

## Against a real server

Never use a production server, because this test adds and removes a member and notes.

1. [Start the API](local-setup.md) and central-auth.
2. Create an organization in the app and confirm the email. Leave two-factor sign-in off.
3. Run the test:

   ```powershell
   $env:LIVE_URL = 'http://127.0.0.1:8000'
   $env:LIVE_EMAIL = 'owner@example.test'
   $env:LIVE_PASSWORD = '...'
   flutter test test/live
   ```

It signs in as the owner, adds a member with a PIN, checks their rights, changes their role and removes them.
