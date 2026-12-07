---
sidebar_position: 80
---

# Identities

OpenZiti defines a top-level entity called an Identity. An Identity is a security principal that can bind (host) or
dial (connect) to services over a network. An Identity may be a human who uses one or more devices, a device
itself, a single account on a multi-user device, an application, or a set of applications. An Identity's exact
nature is limited only by the intent of its use, its security configuration, and where/how it stores its credentials.

If an Identity represents a human that is using an SSO provider that ties into OpenZiti's
[External JWT Signers](70-external-jwt-signers.mdx), the human operator can move from device to device using
whichever OpenZiti-enabled applications allow them to authenticate. If the Identity can only authenticate via an
X.509 client certificate where the private key is stored in a hardware-backed keystore on a device, such that the
key cannot be moved, the identity is tied to that hardware. Further, if the Identity's credentials are stored in an
OS-backed user-specific storage mechanism (e.g. Windows Credential Manager), it is that account's Identity.

## Identity ER diagram

Below is a diagram that shows the high-level relationships between an Identity and various important entities
within a network. This diagram does not show all entities, simply the ones tied closest to an Identity. For
example, the Role Attributes on an Identity are used by selectors defined on policies to act on the identity.
However, the policies and selectors are not modeled here.

```mermaid
erDiagram
    Identity ||..o{ API-Session : has
    API-Session ||..o{ Session : has
    API-Session ||..o{ Session-Certificates : has
    API-Session ||..|| Posture-Data : has
    Identity ||..|| Authentication-Policy : has
    Identity ||..o{ Identity-Role-Attributes : has
    Identity ||..o{ Authenticator: has
    Identity ||..o{ Enrollment: has
    Identity ||..o| MFA-TOTP-Config: has
```

## Creating

Creating an Identity alone may not be enough to make it usable. An Identity will also need a valid primary
authentication mechanism. Depending on that mechanism, it may also need to complete
[enrollment](../enrollment.mdx#clients).

All authentication mechanisms also require a properly configured
[Authentication Policy](50-authentication-policies.md).

The following [primary authentication](00-auth.md#primary-authentication) mechanisms require post-creation enrollment:

- OpenZiti PKI X.509 client certificate
- 3rd-party X.509 client certificate
- Username/password (UPDB)

The following do not require enrollment, but must have a properly configured
[External JWT Signer](70-external-jwt-signers.mdx):

- JWT

### Creating with no authenticators/enrollments

:::note
This Identity will not be able to authenticate.
:::

#### OpenZiti CLI (no enrollment)

It is currently not possible to create an identity without an enrollment option through the CLI. It can be completed
by creating an Identity then deleting the default certificate enrollment.

```bash
ziti edge create identity [device|service|user] <name>
ziti edge delete enrollment where "identity=<id>"
```

#### Edge Management API (no enrollment)

`POST /edge/management/v1/identities`

```json
{
  "name": "Roger Wilco",
  "isAdmin": false
}
```

### Creating with OpenZiti PKI client cert enrollment

:::note
This identity will be using the default [Authentication Policy](50-authentication-policies.md) which allows
certificate authentication.
:::

#### OpenZiti CLI (OpenZiti PKI cert)

`ziti edge create identity [device|service|user] <name>`

#### Edge Management API (OpenZiti PKI cert)

`POST /edge/management/v1/identities`

```json
{
  "name": "Roger Wilco",
  "isAdmin": false,
  "enrollment": {
    "ott": true
  }
}
```

### 3rd-party CA client-certificate enrollment

:::note
This identity will be using the default [Authentication Policy](50-authentication-policies.md) which allows
certificate authentication.
:::

#### OpenZiti CLI (3rd-party CA cert)

It is currently not possible to create identities with a 3rd-party certificate enrollment through the CLI.

#### Edge Management API (3rd-party CA cert)

`POST /edge/management/v1/identities`

```json
{
  "name": "Roger Wilco",
  "isAdmin": false,
  "enrollment": {
    "ottca": "<id-to-3rd-party-ca>"
  }
}
```

### Creating with username/password enrollment

:::note
This identity will be using the default [Authentication Policy](50-authentication-policies.md) which allows UPDB
authentication.
:::

#### OpenZiti CLI (username/password)

`ziti edge create identity [device|service|user] <name> --updb <username>`

#### Edge Management API (username/password)

`POST /edge/management/v1/identities`

```json
{
  "name": "Roger Wilco",
  "isAdmin": false,
  "enrollment": {
    "updb": "<username>"
  }
}
```

### Creating with JWT authenticator

:::note
A valid [External JWT Signer](70-external-jwt-signers.mdx) must be created and an
[Authentication Policy](50-authentication-policies.md) must be defined that allows the identity to authenticate with
that signer.
:::

#### OpenZiti CLI (JWT)

`ziti edge create identity [device|service|user] <name> --external-id "externalJWTId"`

#### Edge Management API (JWT)

`POST /edge/management/v1/identities`

```json
{
  "name": "Roger Wilco",
  "isAdmin": false,
  "externalId": "externalJWTId"
}
```

## Deleting

Deleting an Identity removes all directly associated data. This includes:

- [API Sessions](../sessions.md#api-session)
  - [Sessions](../sessions.md#session)
  - [Posture Data](../authorization/posture-checks/00-overview.md#posture-data)
  - [Session Certificates](40-api-session-certificates.md)
- Identity Role Attributes
- [Authenticators](00-auth.md#authenticators)
- [Enrollments](../enrollment.mdx)
- [MFA TOTP Configuration](90-totp.md)

It does not remove entities that are re-usable between Identities:

- [Authentication Policies](50-authentication-policies.md)
- [Service Policies](../authorization/policies/overview.mdx)
- [Edge Router Policies](../authorization/policies/overview.mdx)

Deleting an Identity immediately removes it and all current and future access it would have to a network and its
services.
