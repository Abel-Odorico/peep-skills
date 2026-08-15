---
name: passkey-auth
description: >
  Add passkey login (WebAuthn — Face ID, Touch ID, Windows Hello) to any server-rendered app
  with ZERO new dependencies: the browser hands you an SPKI public key via getPublicKey(),
  so you never parse CBOR. Covers the 7 server-side checks that actually matter, discoverable
  credentials (no email typed at login), the sign-count clone check, why UV must be verified
  server-side, and a synthetic test suite that proves the whole flow without touching a phone.
  Use when adding passkeys/WebAuthn to a PHP/Python/Node app, replacing or supplementing
  passwords, adding biometric re-auth to a sensitive action, or debugging "passkey works on
  my machine" failures.
---

# Passkey Auth (WebAuthn, no libraries)

Passkeys replace the password with a key pair. The private key never leaves the device's
secure element (or the user's iCloud/Google keychain). Your server stores only the **public
key** — leaking that table lets nobody in, because you cannot sign anything with a public key.

The usual objection is "WebAuthn needs a library because of CBOR". It does not, if you let
the browser do the decoding for you.

---

## The trick: skip CBOR entirely

The scary part of WebAuthn is `attestationObject` — a CBOR blob you'd have to parse to dig
out the public key. Every browser since Safari 16 / Chrome 85 gives you the parsed result
directly:

```js
const response = credential.response;         // AuthenticatorAttestationResponse
response.getPublicKey()            // → ArrayBuffer, SPKI/DER — feed straight to OpenSSL
response.getPublicKeyAlgorithm()   // → -7 (ES256) or -257 (RS256)
response.getAuthenticatorData()    // → ArrayBuffer, flat binary, trivial to slice
```

Store the SPKI bytes base64'd. At login, wrap them in a PEM header and verify:

```php
$pem = "-----BEGIN PUBLIC KEY-----\n"
     . chunk_split(base64_encode($spkiDer), 64, "\n")
     . "-----END PUBLIC KEY-----\n";

$signedContent = $authenticatorData . hash('sha256', $clientDataJSON, true);
$valid = openssl_verify($signedContent, $signature, openssl_pkey_get_public($pem), OPENSSL_ALGO_SHA256) === 1;
```

That is the whole cryptographic core. ES256 signatures arrive DER-encoded, which is exactly
what `openssl_verify` expects — no conversion needed.

**Caveat:** `getPublicKey()` returns `null` for exotic algorithms, and `getAuthenticatorData()`
is missing on very old WebViews. Reject registration when either is null and tell the user to
update — do not silently store garbage you can never verify against.

---

## Data model

```sql
CREATE TABLE webauthn_credentials (
    id              INTEGER PRIMARY KEY,
    user_id         INTEGER NOT NULL,
    credential_id   VARCHAR(500) NOT NULL UNIQUE,  -- base64url, as the browser reports it
    public_key      TEXT NOT NULL,                 -- SPKI/DER, base64
    algorithm       INTEGER NOT NULL DEFAULT -7,   -- COSE id: -7 ES256, -257 RS256
    transports      VARCHAR(120),                  -- internal, hybrid, usb…
    nickname        VARCHAR(120) NOT NULL,         -- "iPhone", so users can revoke the right one
    sign_count      INTEGER NOT NULL DEFAULT 0,
    backup_eligible INTEGER NOT NULL DEFAULT 0,    -- 1 = syncs through iCloud/Google
    last_used_at    DATETIME,
    last_used_ip    VARCHAR(64),
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

No secret in this table. That is the point — say so in a comment, or someone will later
"protect" it with encryption it does not need.

---

## The 7 server-side checks

Run every one on **every** authentication. Skipping any of them turns a strong protocol into
theater.

| # | Check | What it stops |
|---|---|---|
| 1 | Challenge matches the one you issued, is unexpired, and is **single-use** | Replay of a captured assertion |
| 2 | `clientData.type` is `webauthn.get` (or `.create` on registration) | Cross-ceremony reuse |
| 3 | `clientData.origin` **equals** your origin — string equality, never `endsWith`/`contains` | `https://vault.example.com.attacker.net` |
| 4 | First 32 bytes of authenticatorData equal `SHA-256(rpId)` | Credential minted for another domain |
| 5 | Flag `UP` (0x01) set | Assertion produced with no human present |
| 6 | Flag `UV` (0x04) set | **A tap instead of a biometric** — see below |
| 7 | Signature verifies over `authenticatorData ‖ SHA-256(clientDataJSON)` | Everything else |

Then: `sign_count` must not go backwards (clone detection), and the account must still be active.

### Check 6 is the one people skip

`userVerification: 'required'` in the JS options is a *request*. The authenticator decides,
and a hostile client can just… not do it. If you don't test the UV bit server-side, your
"Login with Face ID" button is really "Login with possession of an unlocked phone".

```php
if (!(ord($authData[32]) & 0x04)) {
    throw new RuntimeException('Biometric verification missing.');
}
```

### Challenges need a purpose, not just a value

Store `{value, purpose, expires}` and require the purpose to match. Otherwise a challenge
minted by the registration endpoint can be spent at the login endpoint — a real bypass in
apps that let anyone hit `/register/options`.

---

## Discoverable credentials: no email at login

```js
authenticatorSelection: {
    authenticatorAttachment: 'platform',   // this device's biometrics, not a USB key
    residentKey: 'required',               // key is discoverable → device knows the account
    userVerification: 'required',
}
```

At login send **no `allowCredentials`**. The device lists the passkeys it holds for your
origin and the server identifies the user from `credential_id`. Sending the list would let a
stranger enumerate which credentials exist — and forces you to ask for an email first.

---

## sign_count: useful, but not with synced passkeys

The counter is meant to expose cloned authenticators: a value that goes backwards means two
copies exist. **iCloud- and Google-synced passkeys always report 0**, by design — they *are*
copies, legitimately.

```php
// Only meaningful when both sides actually keep a counter.
if ($fromDevice > 0 && $stored > 0 && $fromDevice <= $stored) {
    // log as critical, refuse
}
```

Hardcoding `$fromDevice > $stored` locks every iPhone user out on the second login.

---

## Passkey as full login, or as second factor?

Decide explicitly and write down why. A platform passkey with UV enforced is already two
factors: **possession** (private key bound to the device) + **inherence** (the biometric that
unlocks its use). Demanding a TOTP afterwards adds friction without adding an independent
factor.

Requiring a second factor *does* make sense for cross-platform authenticators (USB keys with
no biometric), where UV can be a PIN typed by whoever holds the key.

Keep the password as a recovery path, and let users revoke a device from the UI — lost phone
must not mean lost account.

---

## Test it without a phone

The highest-value part of this skill. Generate a P-256 key in the test, assemble exactly what
the browser would send, sign it, and assert both the happy path and the refusals:

```php
$key = openssl_pkey_new(['private_key_type' => OPENSSL_KEYTYPE_EC, 'curve_name' => 'prime256v1']);
$spki = base64_decode(preg_replace('/-----[^-]+-----|\s/', '', openssl_pkey_get_details($key)['key']));

$authData = hash('sha256', RP_ID, true) . chr(0x01 | 0x04 | 0x08) . pack('N', $counter);
$clientData = json_encode(['type' => 'webauthn.get', 'challenge' => $challengeB64Url, 'origin' => ORIGIN]);

openssl_sign($authData . hash('sha256', $clientData, true), $sig, $key, OPENSSL_ALGO_SHA256);
```

Cases that must all pass before you ship:

1. registration stores the credential
2. valid login returns the right user
3. **signature from a different key** → refused
4. **same assertion replayed** → refused (challenge is single-use)
5. **origin `https://yoursite.com.attacker.net`** → refused
6. **UV bit cleared** → refused
7. **rpIdHash of another domain** → refused
8. **counter lower than stored** → refused
9. **challenge minted for registration, spent at login** → refused

Point the test at a **throwaway copy** of the database and abort if it isn't one:

```php
$_ENV['DB_PATH'] = '/tmp/test-copy.sqlite';
if ($config->get('DB_PATH') !== '/tmp/test-copy.sqlite') { exit(1); }   // never run on prod
```

---

## Gotchas that cost real hours

- **HTTPS or `localhost`, nothing else.** WebAuthn is unavailable on plain HTTP over a LAN IP,
  so testing from a phone against `http://192.168.x.x` fails with a vague DOM error.
- **`rpId` must be the registrable domain or a parent of it.** A passkey created under
  `app.example.com` with `rpId: 'app.example.com'` won't work on `example.com`.
- **iOS needs a user gesture.** Calling `credentials.create()`/`get()` on page load is
  silently ignored. Always behind a click.
- **Register on the device you want.** A platform passkey belongs to the device that created
  it — the iPhone's syncs to your other Apple devices, the Mac's does not travel to iOS.
  `transports: hybrid` means the desktop can borrow the phone's passkey via QR.
- **Behind a proxy (Cloudflare, ALB) `REMOTE_ADDR` is the proxy.** Log `CF-Connecting-IP` /
  `X-Forwarded-For` for the audit trail — but never trust those headers for security
  decisions, only `REMOTE_ADDR`.
- **Don't leak exception text to the login screen.** A SQL error rendered as a login message
  is a gift to whoever is probing. Log the real one, show a generic sentence.
- **Ship the code before the migration and the page 500s.** Guard the feature with a cheap
  "does the table exist" check so it degrades to a notice instead of an error page.
- **Rate-limit the login endpoint by IP.** Signature verification is cheap for you but the
  endpoint is unauthenticated — cap it like any other login route.
- **Audit registration, use and removal.** "A new device can now enter this account" is
  exactly the event an intruder wants invisible.

---

## Shape of the implementation

```
POST /passkeys/register/options   (authenticated)  → challenge{purpose:register} + rp + user
POST /passkeys/register           (authenticated)  → verify, store public key
POST /passkeys/{id}/remove        (authenticated)  → revoke a device
POST /passkeys/login/options      (public)         → challenge{purpose:login}, no allowCredentials
POST /passkeys/login              (public)         → verify, open session
GET  /passkeys                    (authenticated)  → list devices, last use, revoke button
```

Registration lives behind authentication on purpose: adding a device to an account is an
account-level privilege. Only login is public — that's the whole point of it.
