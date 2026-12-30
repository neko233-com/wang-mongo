---
name: wang-mongo
description: "Use BSON tree ownership and bounded local MongoDB OP_MSG client helpers."
---

<!-- wang-library-agent-skill:v1 -->
# wang-mongo

Use the exact package API, not a guessed standard-library equivalent.

- Package: `wang-mongo`, manifest version `0.1.0`, entry `src/Lib.wang`.
- Source revision: `dfda7acfd1b15b4fe1b26fa066cc57b0fefcd13a` (reviewed source, not a release tag).
- Catalog source evidence: `a96a184984584ff4c66c4bf2104f325b2c02ffa5` (historical proof may differ from the source revision).
- Declared dependency aliases: none. Preserve a checked lock and the configured shared cache.
- Read `wang.toml`, `src/Lib.wang`, and `README.md` before implementing a consumer; exact signatures and limitations live there. Relative imports are case-sensitive.
- For a new consumer, the named-ref descriptor is `Mongo = { git = "https://github.com/neko233-com/wang-mongo", branch = "main" }` under `[dependencies]`. Verify the resolved commit against the source you reviewed and retain its exact lock. Import with `import Mongo;`. Do not silently update an existing lock.

## Choose the API

`NewDoc`, `SetString`, `SetDoc`, `PushDoc`, `Find`, `Connect`

- Set*/Push* return void and mutate owner; no chaining. Nested insertion and owned Find/GetDoc/GetArray snapshot only at ownership boundary.
- Check command result and close connection on protocol failure; use synthetic local OP_MSG fixtures.
- Prefer optional scram child (scram/.agents/skills/wang-mongo-scram/SKILL.md) OpenLocalScram, recoverable operation-only Ping/InsertOne/FindOne/Count/DeleteOne/Close, strict BSON/OP_MSG, explicit unknown/no replay, exact shared crypto SCRAM member. Actual isolated Mongo7.0.50 ARM64 cached DB on matching aarch64 Kiri and Mac VM/native, independent mongosh exact two rows; synthetic peer9/9 each. Trusted loopback only; no TLS.
- Optional scram-tls member (scram-tls/.agents/skills/wang-mongo-scram-tls/SKILL.md) reuses one bounded private transport/engine; exact mandatory verified TLS1.3 before hello/SCRAM and no fallback; current official compiler-shipped stock CWANG=0 native Linux amd64 guest actual, no user archive/toolchain; prior archive1 receipt historical. Actual disposable TLS-only Mongo7.0.50 ARM64 Kiri + independent Go trust refusal2 and TLS mongosh exact one record; current exact published f3c1182 plus crypto19bcc762 four-row lock ccef685e unchanged Git-only offline, compiler afc6a807, actual installed native. Pure local explicit Linux stock CWANG=0 actual independent Python fragment/wrong proof2/2 no archive; unset Mac transitional hosted, not stock0.

## Boundaries

- Root legacy plaintext/panic-capable permissive BSON is not production default; optional strict SCRAM subset supports trusted loopback or separate mandatory verified TLS1.3 native adapter only. No live external, cursor/multithread/HA or general BSON driver production claim.

## Local validation

- Start with `wang check .`; run only the affected existing test group(s): `tests/Mongo.test.wang`.
- Example from repo root: `wang test tests/Mongo.test.wang --strict -j 1` and `wang test tests/Mongo.test.wang --strict --native -j 1`. These are commands, not new verification receipts. Use only the changed test group during development; use explicit synthetic/local service fixtures and remove only owned scratch processes/files.
- If the checked compiler or dependency rejects older syntax, migrate intentionally with tests; never disable ownership to hide a diagnostic. Do not claim TLS, live service, platform or production acceptance beyond actual evidence.

- Current canonical source dfda7acfd1b15b4fe1b26fa066cc57b0fefcd13a, strict retirement compiler19f2689 CWANG=0: Root VM5/5, SCRAM admission2/2, strict root and two children ownership clean; independent exact fragmented SCRAM peer actual VM/native1/1 each, crypto pin f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f. No live Mongo, no new TLS peer claim. Historical peer/platform proofs remain separately scoped.
