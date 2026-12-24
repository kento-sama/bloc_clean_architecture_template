# What the app needs from the API

You need this page to connect the app to another API, or to find out what a request should answer. The API project `starter-api` does all of this already.

The base path is `/api/v1` on the address in `API_BASE_URL` in `.env`. `lib/core/network/api_client.dart` has these rules, and the `data` folder of each feature has the requests.

## Every request

| Header | Value |
| --- | --- |
| `Accept` | `application/json` |
| `Authorization` | `Bearer <token>`, after signing in |
| `X-App-Version` | the version of the app, such as `1.0.0` |

## Every answer

| Case | JSON |
| --- | --- |
| Success | `{"data": …}`, or an empty answer with `204` |
| A list in pages | `{"data": […], "next_cursor": "…", "has_more": true}`. The app sends `?cursor=` until `has_more` is false |
| Failure | `{"error": {"code": "…", "message": "…", "fields": {"email": ["…"]}}}` with a status from 400 |

- **The app shows `message` to people**, so write it for them. `fields` is always an object, and may be empty.
- Times are ISO 8601 in UTC. Ids are text.
- With the header `X-App-Update-Required`, on any answer, the app asks for an update.

## The session

A successful sign-in answers:

```json
{
  "data": {
    "token": "…",
    "device_token": "…",
    "context": {
      "user": {"id": "…", "name": "…", "email": "…", "roles": ["member"], "is_superadmin": false},
      "permissions": ["notes.write", "organization.view"],
      "organization": {"id": "…", "name": "…"},
      "session": {"kind": "central"}
    }
  }
}
```

- `device_token` is for PIN sign-in on this device. A sign-in with a PIN does not send one.
- `email` may be null. `kind` is `central` after a password, or `pin`.
- `permissions` uses the names in `lib/core/access/permissions.dart`.

The app asks `GET /me` when it starts, when it returns to the front, and every minute. It answers only the `context`, as `data`.

## Requests

### Signing in

| Request | Body | Answer in `data` |
| --- | --- | --- |
| `POST /auth/register` | `first_name`, `last_name`, `email`, `password`, `password_confirmation`, `organization_name` | not used |
| `POST /auth/join` | the same without `organization_name` | not used |
| `POST /auth/login` | `email`, `password`, `device: {installation_id, name, platform}` | a session, or one of the two cases below |
| `POST /auth/two-factor/verify` | `challenge_id`, `code` | a session, or `deletion` |
| `POST /auth/keep-account` | `ticket` | a session |
| `GET /auth/pin-members` | header `X-Device-Token` | a list of `id`, `name` |
| `POST /auth/pin-login` | `user_id`, `pin`, header `X-Device-Token` | a session |
| `POST /auth/email/resend`, `POST /auth/password/forgot` | `email` | not used |
| `POST /auth/logout` | | not used |

A sign-in can also answer:

| Case | `data` |
| --- | --- |
| A code is needed | `{"two_factor": {"challenge_id": "…", "method": "email"}}`, or `authenticator` |
| The person asked to delete the account | `{"deletion": {"ticket": "…", "due_at": "…", "deletes_organization": true}}` |

### Own account

| Request | Body | Answer in `data` |
| --- | --- | --- |
| `GET /me` | | the `context` |
| `PUT /me/pin` | `pin` | not used |
| `GET /auth/security` | | `email`, `two_factor_method`: `email`, `authenticator` or null |
| `POST /auth/password/change` | `current_password`, `password`, `password_confirmation` | not used |
| `POST /auth/two-factor` | `password`, `method` | `confirmation_required`. If true, also `secret` |
| `POST /auth/two-factor/confirm` | `code` | `recovery_codes` |
| `DELETE /auth/two-factor` | `password` | not used |
| `GET /auth/sessions` | | a list of `id`, `user_agent`, `ip_address`, `current`, `last_active_at` |
| `DELETE /auth/sessions`, `DELETE /auth/sessions/{id}` | | not used |
| `GET /auth/deletion` | | `deletes_organization`, `days` |
| `POST /auth/deletion` | `password`, `deletes_organization` | `due_at` |

### Members, roles and organization

| Request | Body | Answer in `data` |
| --- | --- | --- |
| `GET /members` | | pages of members |
| `POST /members` | `name`, `role_id`, and if filled in `email`, `pin`, `permissions` | not used |
| `PATCH /members/{id}` | only what changed, also `status`: `active` or `inactive` | not used |
| `DELETE /members/{id}` | | not used |
| `GET /roles` | | a list of `id`, `name`, `is_system`, `permissions` |
| `POST /roles`, `PATCH /roles/{id}` | `name`, `permissions` | not used |
| `DELETE /roles/{id}` | | not used |
| `GET /permissions` | | a list of `name`, `label`, `group` |
| `PATCH /organization` | `name` | not used |

A member has `id`, `name`, `email`, `status`, `has_pin`, `has_account`, `roles` (a list of `id`, `name`) and `permissions` (the extra ones on top of the role).

### Notes, the example

| Request | Body | Answer in `data` |
| --- | --- | --- |
| `GET /notes` | | pages of `id`, `title`, `body`, `user_id`, `author`, `created_at` |
| `POST /notes`, `PATCH /notes/{id}` | `title`, `body` | not used |
| `DELETE /notes/{id}` | | not used |

A feature from the command needs `GET /<feature>`, which answers pages of `id` and `name`.

## Error codes with a meaning

For most errors the app only shows the message. It acts on these:

| Code | What the app does |
| --- | --- |
| `unauthenticated` | Ends the session and shows the sign-in screen. Do not use it for a wrong password or PIN |
| `email_unverified` | Opens the screen where the person can ask for the email again |
| `device_not_registered` | Shows that nobody can use a PIN on this device yet |
| `deletion_changed` | Loads again what would be deleted, and shows it before the person confirms |

## Without some of it

- **No PIN:** set `PIN_SIGN_IN=false` in `.env` and run `dart run build_runner build`. Then the requests with `pin` are not used.
- **No roles or members:** leave their permissions out of the answer, and the screens disappear.
