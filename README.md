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
