# Clean BLoC Laravel Template

A production-oriented Flutter client built with Clean Architecture, BLoC/Cubit, Dio, and GoRouter. It is wired for the `client-api` proxy in front of Central Auth and includes users, roles, and permissions examples.

## What “Clean Architecture” means here

- **Domain**: framework-free business objects, repository contracts, and use cases.
- **Data**: JSON models, Dio data sources, and repository implementations.
- **Presentation**: Cubits hold state; screens only render it and collect input.
- **Core**: configuration, HTTP/token infrastructure, routing, and shared widgets.
- **Composition**: `app_modules.dart` registers feature navigation. Feature providers create Cubits only when a protected feature route is opened.

Dependencies point inward: presentation → domain ← data.

## Start the app

Requirements: a compatible Flutter/Dart SDK and the `client-api`/Central Auth services.

```sh
cp .env.example .env
flutter pub get
dart run build_runner build
flutter run
```

Set `API_BASE_URL` to the **client-api base**, including `/api`:

```text
API_BASE_URL=http://127.0.0.1:8001/api
```

The app bundles this value at code generation time. Re-run `dart run build_runner build` after changing it. Environment values are configuration, not secrets.

## Backend setup

Configure and run Central Auth and `client-api` first:

1. Register `client-api` as a trusted Central Auth application client.
2. Set `CENTRAL_AUTH_BASE_URL`, client ID, and client secret in `client-api`.
3. Enable CORS for Flutter web origins.
4. Seed the API-guard permissions:
   `users.view`, `users.update`, `users.delete`, `roles.view`, `roles.manage`,
   `roles.assign`, `permissions.view`, and `permissions.manage`.
5. Grant at least one role to every local client-api user. The backend rejects an
   empty complete role list.

See [the exact Laravel API contract](docs/laravel-api-contract.md). The server remains the authoritative security boundary.

## Included features

- Sign in, sign up, access-token refresh, and 2FA login.
- Email or authenticator 2FA setup, confirmation, and deactivation.
- User list, profile update, disable, and complete role replacement.
- Role CRUD with permissions submitted in the same request.
- Permission CRUD.
- Responsive, permission-aware dashboard and navigation.

There are intentionally no user-create or direct-user-permission operations because `client-api` does not expose them.

## Add a feature module

```sh
dart run bin/clean_module.dart watchlist_items --endpoint /v1/watchlist-items
```

Omit `--endpoint` to use `/v1/<module_name>`. The generator:

- creates domain, data, Cubit, page, form, and action files;
- uses a shared singularization helper;
- adds a lazy feature provider;
- registers dashboard/router entries and create/edit routes;
- keeps the API endpoint in the generated config so it is easy to replace.

Remove it with:

```sh
dart run bin/remove_clean_module.dart watchlist_items
```

Customize generated fields and JSON validation before connecting a real API. Every mutation must remain represented by a use case.

## Routes and permissions

GoRouter waits on the initial auth restore before rendering protected routes, redirects unauthenticated users, and checks module/action permissions. Direct URLs for edit pages redirect to the list when the required `extra` object is missing.

Client checks improve usability only. Apply equivalent Laravel middleware and validate tenant/ownership rules for every request. A `superadmin` role can provide a UI override, but the backend must implement the corresponding policy.

## Token policy

Only Bearer access tokens are attached to API requests. Refresh requests use the refresh-token body and a separate Dio instance. Concurrent 401 responses share one refresh request; retried requests can never recursively refresh.

Logout attempts remote revocation, but always clears local tokens. This deliberate offline-safe behavior prevents a user from being trapped in an authenticated UI when the API is unreachable. An access token that could not be revoked remains limited to its server expiry.

Do not log request bodies, authorization headers, tokens, passwords, OTPs, or authenticator secrets.

## Testing

```sh
flutter analyze
flutter test
```

Useful focused tests live under `test/core`, `test/features`, and `test/tool`. Add tests for response parsing, mutation use cases, permission guards, and generated-module helpers when changing those boundaries.

## Production checklist

- Use HTTPS and a correctly configured CORS allowlist.
- Require mixed-case, numbered passwords of at least 12 characters server-side.
- Store tokens only in secure storage; never in logs or ordinary preferences.
- Verify API validation errors do not expose internal details.
- Enforce users’ permissions, role assignment, and ownership on the server.
- Add monitoring without sensitive request/token data.
- Test token expiry, concurrent refresh, offline logout, 403, 422, 5xx, and network timeout paths.
- Keep `client-api` and Central Auth HTTPS certificates and credentials rotated.
- Run `flutter analyze` and `flutter test` in CI before release.
