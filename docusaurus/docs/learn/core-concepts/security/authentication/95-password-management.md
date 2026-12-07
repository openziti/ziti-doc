---
sidebar_position: 95
---

# Password management

For identities using username/password (UPDB) authenticators, the following actions are supported:

- administrative password resets.
- client-initiated password rotation.

## Administrative password reset

Passwords may be reset via the
[Edge Management API](@openzitidocs/reference/developer/api/edge-management-api-reference) by an administrative
client.

### OpenZiti CLI (administrative reset)

`ziti edge update authenticator updb --identity <identityIdOrName> -p <newPassword>`

### Edge Management API

`PUT /edge/management/v1/authenticators/<id>`

```json
{
  "password": "<new-password>"
}
```

## Client password change

Passwords may be reset via the
[Edge Management API](../../../../reference/developer/api/index.mdx#edge-management-api) or
[Edge Client API](../../../../reference/developer/api/index.mdx#edge-client-api) by the currently authenticated
client.

### OpenZiti CLI (client change)

`ziti edge update authenticator updb -c <currentPassword> -n <newPassword>`

### Client or Management API

`PUT /edge/client/v1/current-identity/authenticators/<id>`

```json
{
  "currentPassword": "<current-password>",
  "password": "<new-password>"
}
```
