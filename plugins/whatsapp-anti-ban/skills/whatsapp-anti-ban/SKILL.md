---
name: whatsapp-anti-ban
description: >
  Anti-ban pacing engine for WhatsApp automation (Evolution API, WAHA, Baileys-based or
  any HTTP WhatsApp gateway): quiet hours, throttle+jitter spacing, warm-up caps by
  number age, daily send cap, STOP-keyword opt-out. Single choke-point pattern, Redis or
  DB-backed state, fail-closed by design. Use when building/hardening automated WhatsApp
  sending (campaigns, reminders, notifications, bot replies), or when the user invokes
  /whatsapp-anti-ban.
---

# WhatsApp Anti-Ban

WhatsApp bans numbers that look automated: constant intervals, bulk sends outside human
hours, no warm-up on new numbers, ignoring opt-out. This skill is a pacing engine that
sits between "I want to send this message" and the actual HTTP call to your gateway
(Evolution API, WAHA, official Cloud API) — a single choke point every automated send
passes through.

Reference implementation ported from [DeskcommCRM](https://github.com/melgarafael/DeskcommCRM)
(WAHA-based, TypeScript) into a Python/Evolution API stack; the logic is gateway-agnostic.

---

## Core rule: reactive vs proactive

Split every outbound message into two kinds, and only gate one of them:

- **Reactive** — replying to a message the user just sent (webhook handler, bot command
  reply, "your bet was confirmed"). This is legitimate 1:1 traffic WhatsApp expects fast
  replies for. **Never gate it** — quiet hours, throttle, and daily cap all bypass.
- **Proactive** — anything the system initiates on its own (campaigns, reminders,
  broadcast of results, "come back and place your bet"). **Always gate it.**

Every send function takes a `ignore_quiet: bool` (or equivalent) flag: `True` = reactive
(skip all gates), `False` = proactive (run the full pipeline below). This one flag is the
entire interface — don't build two separate send functions.

---

## Pipeline order (fail-closed at every step)

```
should_send(now, config, state)
  1. quiet hours       → outside allowed window? veto, no exception.
  2. daily cap         → min(warmup_cap_by_age, manual_daily_limit) reached? veto.
  3. throttle + jitter → sleep the remaining gap before allowing the call.
```

Each check fails **closed**: missing config, malformed date, negative age from clock
skew — all resolve to the *most conservative* outcome, never to "no limit". A config gap
must never silently turn into unlimited sending.

### 1. Quiet hours

Block proactive sends outside a configured window (e.g. 7h–22h local time), optionally
skip a weekday (Sunday is the classic one — lowest organic WhatsApp traffic, highest
spam-report likelihood). Reactive replies always bypass.

### 2. Warm-up cap by number age

New numbers get banned fast if they blast messages from day one. Cap daily sends by how
long the number has been active:

```python
WARMUP_DAILY_CAPS: list[tuple[int, int | None]] = [
    (0, 20),      # day 0-3:  20/day
    (4, 50),      # day 4-7:  50/day
    (8, 100),     # day 8-14: 100/day
    (15, 200),    # day 15-30: 200/day
    (31, None),   # day 31+:  formed, no warm-up cap
]

def warmup_cap_for(age_days: int) -> int | None:
    cap = WARMUP_DAILY_CAPS[0][1]
    for min_age, step_cap in WARMUP_DAILY_CAPS:
        if age_days >= min_age:
            cap = step_cap
    return cap
```

Number age comes from a config value you set once (`number_activated_at`). **No config
= age 0** — the most conservative step, never "unlimited". If you also have a manual
daily limit for other reasons (cost, product rule), take `min(warmup_cap, manual_limit)`.

### 3. Throttle + jitter

```python
import random

THROTTLE_MS = 1200   # minimum gap between two automated sends
JITTER_MAX_MS = 800  # random amount ADDED on top of the gap

def required_gap_ms() -> float:
    return THROTTLE_MS + random.uniform(0, JITTER_MAX_MS)
```

**Why jitter matters as much as the gap itself**: a perfectly fixed interval (exactly
1.2s every time) is itself a bot signature detectable from timing analysis alone. The
jitter ceiling — never a fixed interval — is the actual anti-ban property, not the
1.2s number. Campaign-style bulk sends should use a longer base gap (e.g. 3-8s) than
1:1 conversational sends (1.2s) — bulk broadcast looks more like a campaign to WhatsApp's
detection regardless of jitter, so start more conservative.

---

## Reference implementation (Python + Redis, single shared number)

State lives in Redis (or any shared store) because pacing must be global across every
call site (webhook replies, cron workers, admin manual sends) — a per-process in-memory
counter misses sends from other workers/processes hitting the same WhatsApp number.

```python
import random, time
from datetime import datetime, timezone, timedelta

PACING_LAST_KEY = "wa:pacing:last_sent_at_ms"
PACING_DAILY_PREFIX = "wa:pacing:daily:"

def pacing_gate(db, redis_client, tz_offset_hours=-3) -> bool:
    """True = ok to send now (already slept the throttle+jitter gap if needed).
    False = daily/warmup cap hit — SKIP the send, don't queue, don't retry.
    Call only on the proactive path (ignore_quiet=False)."""
    cfg = load_pacing_config(db)          # throttle_ms, jitter_max_ms, daily_limit, activated_at
    if not cfg["enabled"]:
        return True

    now = datetime.now(timezone.utc)
    local_day = (now + timedelta(hours=tz_offset_hours)).strftime("%Y-%m-%d")
    daily_key = PACING_DAILY_PREFIX + local_day

    sent_today = int(redis_client.get(daily_key) or 0)
    age_days = number_age_days(cfg["activated_at"], now)
    caps = [c for c in (warmup_cap_for(age_days), cfg["daily_limit"]) if c is not None]
    effective_cap = min(caps) if caps else None
    if effective_cap is not None and sent_today >= effective_cap:
        return False

    last_raw = redis_client.get(PACING_LAST_KEY)
    if last_raw:
        elapsed_ms = now.timestamp() * 1000 - float(last_raw)
        wait_ms = (cfg["throttle_ms"] + random.uniform(0, cfg["jitter_max_ms"])) - elapsed_ms
        if wait_ms > 0:
            time.sleep(wait_ms / 1000)
    return True

def pacing_mark_sent(redis_client, tz_offset_hours=-3) -> None:
    """Call ONLY after a real 2xx from the gateway, only on the proactive path —
    keeps counters honest against traffic that actually needs spacing."""
    now = datetime.now(timezone.utc)
    redis_client.set(PACING_LAST_KEY, str(now.timestamp() * 1000), ex=86400)
    local_day = (now + timedelta(hours=tz_offset_hours)).strftime("%Y-%m-%d")
    daily_key = PACING_DAILY_PREFIX + local_day
    redis_client.incr(daily_key)
    redis_client.expire(daily_key, 172800)  # 2 days slack for timezone edge
```

Wire it into every real send function, right where you already check quiet hours:

```python
def send_text(db, phone, message, ignore_quiet=False):
    if not ignore_quiet:
        if is_quiet_now(db):
            return None
        if not pacing_gate(db, redis_client):
            return None
    ok = call_gateway_send(phone, message)   # your Evolution/WAHA/Cloud API call
    if ok and not ignore_quiet:
        pacing_mark_sent(redis_client)
    return ok
```

---

## STOP detection (opt-out)

Every inbound message pipeline should check for an opt-out keyword and make it
**irrevocable** — no send path, automated or manual campaign, should ever bypass it.

```python
import re

STOP_RX = re.compile(r"\b(STOP|PARAR|SAIR|UNSUBSCRIBE|CANCELAR)\b", re.IGNORECASE)

def handle_inbound_stop(db, contact_id, body: str, now: str) -> None:
    if body and STOP_RX.search(body):
        mark_contact_blocked(db, contact_id, reason="stop_keyword", at=now)
        audit_log("contact.blocked", contact_id=contact_id, reason="stop_keyword")
```

Check `is_blocked`/opted-out status as a hard veto in every proactive send path (campaign
recipient query, reminder loop, broadcast) — filter it at the query level, don't rely on
the send function alone to catch it.

---

## Number pacing knobs — single source of truth

Don't scatter `1200`, `800`, `22`, `7` as literals across multiple files. Keep them in
one place (config table, single constants module) — a recalibration or a lint script
checking for stray literals both get easier. This is the #1 maintenance failure mode:
someone bumps the throttle in one call site during a hotfix and every other call site
silently keeps the old number, and nobody notices until a ban.

---

## Config keys (adapt names to your stack)

| Key | Default | Meaning |
|-----|---------|---------|
| `pacing_enabled` | `true` | Master switch — `false` disables all 3 gates (debug only) |
| `throttle_ms` | `1200` | Minimum gap between proactive sends |
| `jitter_max_ms` | `800` | Random ceiling added on top of throttle |
| `daily_limit` | empty | Manual hard cap/day; empty = only warm-up cap applies |
| `number_activated_at` | empty | `YYYY-MM-DD`; empty = age 0, most conservative step |
| `quiet_enabled` | `true` | Master switch for the quiet-hours gate |
| `quiet_start` / `quiet_end` | `22` / `8` | Local-hour window where proactive sends are blocked |

---

## Gotchas

1. **Daily cap breach ≠ retry-later queue.** Without a job queue, don't try to schedule
   a retry — just skip the send this cycle. Reminders/crons that run again later will
   naturally pick it back up; a queue is a separate, bigger feature (see DeskcommCRM's
   `nextAllowedAt` pattern if you actually have a worker to schedule against).
2. **Reactive bypass also skips `pacing_mark_sent`.** Reactive replies don't consume the
   proactive budget and don't update `last_sent_at` — a burst of real conversational
   replies shouldn't force the next campaign message to wait longer. This mirrors the
   quiet-hours `ignore_quiet` bypass exactly; keep both gates symmetric.
3. **Global state, not per-process.** If more than one process/worker sends through the
   same WhatsApp number, an in-memory counter or `threading.Lock` is invisible to the
   others. Use the shared store (Redis, DB row with `SELECT ... FOR UPDATE`, whatever you
   already run) — this is exactly the kind of shared-state gap that lets two workers
   race past a daily cap.
4. **`number_activated_at` in the future** (typo, clock skew) must clamp to age 0, not go
   negative — a negative age must never accidentally undercut a `if` check to "no cap".
5. **Fixed interval with no jitter is itself the signature.** Don't ship "just the
   throttle" without the jitter ceiling — it defeats the purpose.
6. **Campaign bulk-send needs a bigger base gap than 1:1 replies.** Don't reuse the
   1.2s conversational throttle for a campaign blasting hundreds of recipients — use a
   separate, larger constant (3-8s is a reasonable starting point) for that path.
