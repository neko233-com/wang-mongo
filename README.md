# wang-mongo

English | [简体中文](README-CN.md)

BSON encoder/decoder and MongoDB OP_MSG (opcode 2013) plaintext TCP client in pure Wang.

- `Node` document tree: `NewDoc`, `SetString/Int32/Int64/Double/Bool/Null/BinaryHex/Oid/Date/Doc`, `NewArray`, `PushDoc/String/...`, `Find/Get*`.
- BSON codec: document/array, double, string (UTF-8), binary, ObjectId, bool, UTC datetime, null, int32, int64; recursive decode.
- `Client`: `Connect`, `Ping`, `Hello`, `Insert`, `Find`, `Count`, `DeleteOne`, `Close`; adds `$db`, sends OP_MSG body section and validates `ok`.
- Excludes TLS, SCRAM/SASL auth, OP_QUERY legacy protocol, document sequence responses, update/aggregation/cursors beyond firstBatch.
- Includes loopback OP_MSG mock test and optional Kiri MongoDB integration (`WANG_MONGO_PORT`, default 17017).

## Correctness boundary

- Signed BSON int32/int64, negative UTC dates and IEEE 754 double bit patterns preserve their little-endian wire representation, including minimum signed integers.
- OP_MSG replies must match the outstanding request ID, use opcode 2013, zero flag bits and exactly one body section with matching top-level BSON length. Invalid frames and detected short writes close the connection; subsequent commands fail without sending a new request. The `ok` field must be numeric exactly 1.
- This is a trusted-peer plaintext subset. Unsupported types, nested hostile BSON, network exceptions, maximum-size encoding and unsupported flag/section forms are not a complete production defense. TLS, authentication and live server interoperability remain unverified.

Verification on Wang 1.0.9 (macOS arm64): `wang test tests -j 1 --strict` and `wang test tests --native -j 1 --strict`, each 4/4. Both groups include the actual ephemeral localhost OP_MSG ping/insert/find and mismatched-response/connection-close fixtures plus signed BSON wire vectors. No real MongoDB server or credentials were used.


2026-12-29: canonical Wang `const` declaration migration. Current Mac arm64
compiler passed strict VM/native targeted suites 4/4 each. Not a new
external-service, TLS or Linux acceptance result.

## Ownership and source API migration

`Node.Set*` / `Node.Push*` mutate the owning document/array and return
`void`. The same top-level statement forms (e.g. `Mongo.SetString(doc,
"name", value)`) are retained as wrappers. This intentionally removes old
borrowed return aliases and chaining: replace assignment/chaining of these
setters with sequential owner calls. Example:

```wang
const doc = Mongo.NewDoc();
doc.SetString("name", "hero");
doc.SetInt64("score", 9000000000);
```

Scalar edits do not snapshot the document. Nested insertion copies the
supplied caller-owned acyclic tree; `Find/GetDoc/GetArray` return detached
subtrees. Use scalar getters for access without subtree copies. Do not modify
Node fields directly to create cycles or share mutable instances across tasks.
This is not a bounded hostile-BSON parser; prior size/depth/network limitations
remain. The parser owns its cursor and command encoding appends `$db` directly
on wire without retaining references to the source tree. No other wire format
changes.

Strict package, unit consumer and existing integration consumer compile checks
pass. Five VM and five native tests passed (including nested ownership
isolation, exact signed BSON, actual ephemeral OP_MSG ping/insert/find,
verified `$db` and mismatch close). Integration consumer was compile-only;
no real MongoDB server, credentials, TLS or other-platform proof.

**Prefer the checked opt-in [SCRAM client](scram/README.md)** for new trusted-loopback development. Existing root Connect is a legacy plaintext/panic-capable API with permissive BSON limitations, not a production default. New member has bounded strict BSON/OP_MSG, server proof and explicit unknown outcome, actual isolated MongoDB7.0.50 typed CRUD; no TLS or external production.

Optional verified native [Mongo TLS1.3 SCRAM](scram-tls/README.md), current actual official bundled explicit CWANG=0 native Linux amd64 musl (no user TLS archive/toolchain), same strict engine as trusted-loopback SCRAM; real disposable TLS-only Mongo7.0.50 and independent trust negatives, no plaintext downgrade/remote production. Ordinary pure scram explicit Linux stock0 two independent peer modes also actual, no external archive.

Exact current TLS installed four-row root/member/crypto lock `ccef685ea2c0e9b2b502ae0b7b83a3d5641db41de308da939ec4dbbcbd1eb32d` unchanged after Git-only stock0 strict/native; actual cached Mongo7.0.50 TLS-only and independent wrong-trust peer passed. Earlier transitional archive1 receipts historical only.

## Canonical source / 规范源码

Current primary Mac retirement compiler19f2689062bb CWANG=0. Root VM5/5, SCRAM admission2/2, strict root and two children ownership clean; independent exact fragmented SCRAM peer actual VM/native1/1 each, crypto pin f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f. No live Mongo, no new TLS peer claim. Use Mongo, MongoScram, Scram, MongoTls and exact `src/Lib.wang`; historical live/native receipts retain their original source/pins.
