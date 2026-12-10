# client-api / Central Auth contract

`API_BASE_URL` is the client-api base URL and includes `/api` (for example, `https://api.example.test/api`). All paths below are relative to it. `client-api` supplies Central Auth client credentials; the Flutter app sends only a Bearer access token for protected requests.

## Authentication

| Method | Relative path |
| --- | --- |
| POST | `/v1/auth/signup` |
| POST | `/v1/auth/login` |
| POST | `/v1/auth/token/refresh` |
| POST | `/v1/auth/two-factor/verify` |
| GET | `/v1/auth/me` |
| POST | `/v1/auth/logout` |
| POST / DELETE | `/v1/auth/two-factor` |
| POST | `/v1/auth/two-factor/confirm` |

Signup:

```json
{
  "first_name": "Ada",
  "middle_name": "Byron",
  "last_name": "Lovelace",
  "email": "ada@example.test",
  "password": "Production12A",
  "password_confirmation": "Production12A"
}
```

`middle_name` is optional. Passwords require at least 12 characters, mixed case, and a number.

Successful login, signup, refresh, and 2FA verification return a top-level token pair. Login/signup also include `user`:

```json
{
  "access_token": "short-lived-token",
  "refresh_token": "rotating-token",
  "user": {
    "id": 7,
    "first_name": "Ada",
    "last_name": "Lovelace",
    "email": "ada@example.test",
    "two_factor_method": "authenticator"
  }
}
```

An HTTP 202 2FA login challenge is:

```json
{
  "message": "A two-factor challenge is required.",
  "two_factor": {
    "challenge_token": "short-lived-single-use-token"
  }
}
```

Verify it with `{"challenge_token":"...","code":"123456"}`.

`GET /v1/auth/me` returns:

```json
{
  "user": {
    "id": 7,
    "first_name": "Ada",
    "last_name": "Lovelace",
    "email": "ada@example.test",
    "two_factor_method": "authenticator"
  },
  "authorization": {
    "roles": ["access-manager"],
    "permissions": ["users.view", "roles.assign"]
  },
  "project_client_id": "client-id"
}
```

Authorization is merged into the domain user. The app uses the effective permissions, not direct-permission fields.

Enable email codes or begin authenticator setup with `POST /v1/auth/two-factor`
and `{"password":"...","method":"email|authenticator"}`. Authenticator setup
returns `secret` and `otpauth_uri` and is completed with `{"code":"123456"}` at
`/confirm`. Disable either method with `DELETE /v1/auth/two-factor` and
`{"password":"..."}`.

## Users

| Method | Path | Permission |
| --- | --- | --- |
| GET | `/v1/users` | `users.view` |
| GET | `/v1/users/{centralAuthId}` | `users.view` |
| PATCH | `/v1/users/{centralAuthId}` | `users.update` |
| DELETE | `/v1/users/{centralAuthId}` | `users.delete` |

There is no create endpoint and no direct-user-permission field/endpoint.

List response:

```json
{
  "users": {
    "data": [
      {
        "id": 7,
        "first_name": "Ada",
        "middle_name": null,
        "last_name": "Lovelace",
        "email": "ada@example.test",
        "status": "active",
        "roles": ["member"]
      }
    ],
    "current_page": 1,
    "last_page": 1,
    "per_page": 25,
    "total": 1
  }
}
```

Updates accept `first_name`, optional `middle_name`, `last_name`, `status`, and `email_verified_at`; the app uses PATCH. Deletion disables the Central Auth identity.

## Roles and permissions

All access-control records use the API guard:

| Method | Relative path | Permission |
| --- | --- | --- |
| GET | `/v1/access-control/roles` | `roles.view` |
| POST/PATCH/DELETE | `/v1/access-control/roles[/{id}]` | `roles.manage` |
| GET | `/v1/access-control/permissions` | `permissions.view` |
| POST/PATCH/DELETE | `/v1/access-control/permissions[/{id}]` | `permissions.manage` |

List responses are unpaginated:

```json
{
  "roles": [
    {
      "id": 2,
      "name": "access-manager",
      "permissions": [{"id": 3, "name": "roles.manage", "guard_name": "api"}]
    }
  ]
}
```

Permissions use `{"permissions":[...]}`. Role create/update sends name and the complete `permissions` list in the same request. There are no separate role-permission POST/DELETE endpoints.

Assign a user's complete role list with:

```text
PUT /v1/access-control/users/{centralAuthId}/roles
{"roles":["member","access-manager"]}
```

It requires `roles.assign`. The list cannot be empty. A user must not be able to remove their own required administrative role.

## Errors and permissions

Return JSON and meaningful status codes:

- 401: invalid/expired authentication.
- 403: authenticated but unauthorized.
- 404: resource not visible or absent.
- 422: validation failure with `message` and optional Laravel `errors`.
- 503/5xx: upstream unavailable or server failure.

The allowed permission names are:

```text
users.view
users.update
users.delete
roles.view
roles.manage
roles.assign
permissions.view
permissions.manage
```

UI permission checks are not security. client-api must enforce middleware and Central Auth identity scoping for every request. Never log tokens, client secrets, passwords, OTPs, or authenticator secrets.
