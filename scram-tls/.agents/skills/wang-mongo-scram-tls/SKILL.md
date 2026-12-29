---
name: wang-mongo-scram-tls
description: Use verified mandatory native TLS1.3 standalone Mongo SCRAM with shared strict bounded engine and explicit CWANG=1 external archive.
---
# Wang verified Mongo TLS

- `secure.OpenTlsScram(address,trustedName,caDer,authDatabase,database,user,password,freshNonce,timeoutMs)` returns `client.Session`. Mandatory verified TLS1.3 before hello/SCRAM, exact IPv4/name/DER, one total admission deadline, no plaintext prelude/downgrade or retry, no CSPRNG fallback.
- Use existing operation-only Ping/InsertOne/FindOne/Count/DeleteOne/Close and strict bounded BSON/OP_MSG shared engine. UnknownOutcome after attempted dispatch closes; reconcile never replay. No raw socket/engine/cast, no arbitrary command/multithread/HA.
- Same Mongo root/scram/scram-tls exact commit + separate crypto scram exact `19bcc762daa36fda8e96c394311f5e5e4b82dc1f` four-row application v3 lock. Final official stock0 must use compiler-owned verified TLS providers, no user archive/toolchain. Current native Linux x64 musl external archive gate is transitional only: explicit `CWANG=1` and trusted TLS/unwind archives, stock0 currently rejects before artifact. Root/plain local package unaffected; unset transitional Mac is not stock0.
- Actual cached ARM64 Mongo7.0.50 TLS-only, amd64 guest on AArch64 Kiri, independent Go trust negative2, real typed CRUD/wrong auth and independent TLS mongosh one exact row. No remote/production/physical x64 speed claim. `CWANG=1 WANG_GATE_COMPILER=wang WANG_TLS_STATIC_ARCHIVE=<verified> bash scripts/RunNativeGate.sh local|<reviewed-pin>`; compile-only option, see README. Never use an existing database.

- Exact source `a96a184984584ff4c66c4bf2104f325b2c02ffa5` four-row cold lock `cf4ce2ced28d88db100cb4846f3446946f6bc291bb4ea5c889a7ed7f449901c4`, strict8/234/30 and explicit CWANG=1 native static link with Git transport disabled, unchanged lock; actual local TLS proof separate.
