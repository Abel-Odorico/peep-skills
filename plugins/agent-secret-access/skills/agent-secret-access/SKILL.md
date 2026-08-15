---
name: agent-secret-access
description: >
  Give an AI agent (Telegram bot, MCP tool, chat assistant) real access to a password vault
  or secret store WITHOUT ever handing it a secret value. Scoped API tokens instead of forged
  sessions, metadata reads, create-with-pending-value so the human fills the secret, one-time
  links for delivery, per-origin audit (human vs agent vs cli), and the failure modes that
  make an "it only reads" integration leak anyway.
  Use when connecting an LLM/agent to a vault, credential store, or any sensitive dataset,
  when an agent needs to create or classify records it must not read, or when reviewing an
  existing agent integration for leakage.
---

# Agent access to secrets

An agent that can *use* a secret is an agent that has *leaked* a secret. The moment a value
reaches the model, it exists in three places you do not control: the provider's request logs,
the agent's session history on disk, and whatever chat surface rendered the answer. None of
that is undone by deleting the conversation.

Encryption does not help here. It protects the secret from third parties, not from the
recipient — whoever needs to use it needs to see it.

So the design question is never "how do we send the secret safely to the agent". It is
**"how do we make the agent useful without the secret ever reaching it"**.

---

## The split that makes it work

| Agent does | Human does |
|---|---|
| Search, filter, report on **metadata** | Type/paste the secret value |
| Create the record with all its fields | Fill the pending value |
| Reclassify, mark compromised, set expiry | Read the value |
| Show a **masked** value (`sk-a1b2••••3f4d`) | |
| Hand over a **one-time link** when the value is needed | |

This covers most of what people actually ask an assistant: *"what's the username for the SMTP
account"*, *"what expires this month"*, *"register the new API key under project X"*,
*"mark the FTP credential as compromised"*. None of those need the secret.

### Create with a pending value

Let the agent create the record complete — name, project, environment, provider, username,
URL, expiry, notes — with the value set to a visible placeholder like
`[PENDING — fill in via the panel]`. Return the direct edit URL in the response.

The agent does the tedious part (classification, consistency, naming). The human does the
one part that must not pass through a model.

### One-time link for delivery

When the value genuinely has to reach the human, the agent requests a link, not a secret:

```
POST /api/v1/credentials/{id}/access-link  →  { link, expires_at, single_use: true }
```

- valid for minutes, not hours
- **single use**, enforced by a conditional UPDATE so two tabs cannot both win:
  ```sql
  UPDATE secret_links SET used_at = now(), used_by = :uid
   WHERE id = :id AND used_at IS NULL AND expires_at > now()
  -- rowCount() === 1 means this request won the race
  ```
- opens only inside an authenticated session, and **re-checks authorization for whoever
  opens it** — the link carries no authority of its own
- consume before decrypting, never after
- cap live links per record so a looping agent cannot mint thousands

The agent never sees the value, and says so in its answer.

---

## Authentication: tokens, not sessions

Never let an agent log in as a user. A stored cookie or a scripted login is a forged session:
it is indistinguishable from the human in every log, and it inherits every privilege.

Issue an API token instead:

```sql
CREATE TABLE api_tokens (
    id INTEGER PRIMARY KEY,
    name          VARCHAR(120) NOT NULL,     -- "Assistant", so revocation is meaningful
    token_prefix  VARCHAR(20)  NOT NULL,     -- shown in UI/CLI, identifies without revealing
    token_hash    VARCHAR(64)  NOT NULL UNIQUE,  -- SHA-256. The clear value exists once.
    user_id       INTEGER NOT NULL,          -- whose visibility the agent inherits
    scopes        TEXT NOT NULL,             -- comma-separated, checked per endpoint
    is_active     INTEGER NOT NULL DEFAULT 1,
    expires_at    DATETIME,
    last_used_at  DATETIME,
    last_used_ip  VARCHAR(64),
    uses          INTEGER NOT NULL DEFAULT 0,
    revoked_at    DATETIME
);
```

Then, per request: authenticate the token → load its owner → **assume that user for
authorization only**, without creating a session row or a cookie:

```php
AuthService::assumeApiUser($user);   // RBAC and row-level scoping now work as usual
```

Two independent gates on every endpoint — the token's **scope** and the user's **permission**.
A broad token must not widen RBAC, and broad RBAC must not excuse a missing scope.

### Scopes worth having

```
credentials.read     metadata only, value always masked
credentials.write    create and edit records
secrets.link         mint one-time links (the agent still sees nothing)
secrets.read         PLAINTEXT — exists in code, granted to nobody by default
catalogs.write       create project/category/environment/provider/tag on demand
```

Keeping `secrets.read` implemented but unassigned is deliberate: the day a real
machine-to-machine consumer needs it, you grant a scope instead of redesigning the API.

### Never print a token

The clear value should exist exactly once — in the file that consumes it:

```php
$token = ApiTokenService::create($name, $userId, $scopes);
file_put_contents('/etc/app/agent.env', "API_TOKEN={$token}\n", LOCK_EX);
chmod('/etc/app/agent.env', 0600);
echo "token written (value not shown)\n";
```

Printing it to a terminal puts it in scrollback, in shell history, in the transcript of
whatever assistant is helping you, and often in a chat message. If that already happened,
rotate: issue the replacement straight to the file, then revoke the old one.

---

## Network: don't expose what nobody outside needs

If the agent runs on the same host, bind the API to loopback and deny it publicly:

```nginx
# public vhost
location ^~ /api/v1 { allow 127.0.0.1; allow ::1; deny all; try_files $uri /index.php?$query_string; }
```

Then repeat the check in the application from `REMOTE_ADDR` — **not** from `X-Forwarded-For`,
which the client writes. Two locks, because someone will edit the vhost in a year without
remembering this one.

**Gotcha:** don't have the agent call `http://127.0.0.1` with a `Host:` header for the public
vhost — the HTTPS redirect (Certbot) answers 301 and the request either follows it out to the
internet or dies. Give the API its own server block on a loopback-only port that serves
*only* the API path and 404s everything else.

---

## Audit: separate the human from the machine

If the agent's token belongs to your user, then "Abel" in the log means two different things —
Abel clicking, and the assistant acting for him. That is exactly the distinction an
investigation needs.

```sql
ALTER TABLE audit_logs ADD COLUMN origin        VARCHAR(20) DEFAULT 'human';  -- human|agent|cli
ALTER TABLE audit_logs ADD COLUMN origin_detail VARCHAR(160);  -- token name, or browser+OS
ALTER TABLE audit_logs ADD COLUMN origin_ref    INTEGER;       -- token id: count and revoke by it
```

Derive it centrally — an active API token wins over everything else, then CLI, then browser.
Two traps found the hard way:

- **The logger read the user id from the session.** With token auth there is no session, so
  every agent action was logged as "System". Fall back to the resolved current user.
- **Timestamps.** `CURRENT_TIMESTAMP` in SQLite is UTC while the UI formats with local time —
  every event showed hours in the future. Write the timestamp explicitly, or store UTC and
  convert on display, but do not mix.

Also: rate-limit plaintext reads per token per hour, and count them **from the audit log
itself** rather than a parallel counter that can disagree with it. If the schema for that
count is missing, fail closed.

---

## API shape that an LLM actually gets right

- **Accept synonyms on input.** A model writes `usuario`, `username` or `login` for the same
  field. Map aliases to a closed set of internal fields — rejecting on vocabulary just causes
  blind retries.
- **Partial updates.** A form posts every field; an agent posts what it wants to change.
  Merging with the current row prevents an omitted field from being nulled.
- **Don't touch `updated_at` when nothing changed.** Re-sending identical values must be a
  no-op: a record that "changed today" without changing is exactly the false signal that makes
  a rotation audit read a stale secret as fresh.
- **Errors that teach.** Return the valid options with the rejection
  (`{"error": "invalid status", "accepted": [...]}`) so the model self-corrects in one turn
  instead of guessing.
- **No DELETE.** Destroying records is a human act in a panel. The blast radius of a
  hallucinated delete is not worth the convenience.
- **Never return the encrypted blob** — not in list, not in detail, not in exports.

### Tool descriptions are policy

The agent reads the tool description before every call, so put the behavior there:

> *"When the user needs the VALUE of a credential, use this tool. It returns a one-time link —
> you do not receive the secret and cannot receive it. Deliver the link and say it opens once.
> Never promise to send the key in chat."*

Descriptions like that shape the answer more reliably than any system-prompt paragraph, and
they travel with the tool.

---

## Rollout gotchas

- **Code ships before the migration runs.** Guard every new table with a cheap existence check
  so the feature degrades to a notice instead of a 500.
- **Naive migration runners split on `;`** — including semicolons inside `--` comments. Rehearse
  every migration on a throwaway copy first.
- **Catalog tables have required columns you forgot** (`slug NOT NULL` is the classic). Build
  the insert from the real schema, and look up by name *or* slug so "Production" and
  "production" don't become two rows.
- **Testing in production creates production data.** If you must, name it obviously, then
  remove it *and* the catalog entries it created, and log the cleanup.
