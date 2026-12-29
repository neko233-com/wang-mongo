---
name: wang-mongo
description: "Use BSON tree ownership and bounded local MongoDB OP_MSG client helpers."
---

<!-- wang-library-agent-skill:v1 -->
# wang-mongo

Use the exact package API, not a guessed standard-library equivalent.

- Package: `wang-mongo`, manifest version `0.1.0`, entry `src/lib.wang`.
- Source revision: `d67c97cea10bdad5b2ef202df384603c589d0377` (reviewed source, not a release tag).
- Catalog source evidence: `d67c97cea10bdad5b2ef202df384603c589d0377` (historical proof may differ from the source revision).
- Declared dependency aliases: none. Preserve a checked lock and the configured shared cache.
- Read `wang.toml`, `src/lib.wang`, and `README.md` before implementing a consumer; exact signatures and limitations live there. Relative imports are case-sensitive.
- For a new consumer, the named-ref descriptor is `mongo = { git = "https://github.com/neko233-com/wang-mongo", branch = "main" }` under `[dependencies]`. Verify the resolved commit against the source you reviewed and retain its exact lock. Import with `import mongo;`. Do not silently update an existing lock.

## Choose the API

`NewDoc`, `SetString`, `SetDoc`, `PushDoc`, `Find`, `Connect`

- Set*/Push* return void and mutate owner; no chaining. Nested insertion and owned Find/GetDoc/GetArray snapshot only at ownership boundary.
- Check command result and close connection on protocol failure; use synthetic local OP_MSG fixtures.

## Boundaries

- No complete hostile BSON parser, TLS/SCRAM, real server or cursor management beyond firstBatch. Do not form cyclic trees.

## Local validation

- Start with `wang check .`; run only the affected existing test group(s): `tests/Mongo.test.wang`.
- Example from repo root: `wang test tests/Mongo.test.wang --strict -j 1` and `wang test tests/Mongo.test.wang --strict --native -j 1`. These are commands, not new verification receipts. Use only the changed test group during development; use explicit synthetic/local service fixtures and remove only owned scratch processes/files.
- If the checked compiler or dependency rejects older syntax, migrate intentionally with tests; never disable ownership to hide a diagnostic. Do not claim TLS, live service, platform or production acceptance beyond actual evidence.
