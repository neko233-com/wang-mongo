# wang-mongo-scram

Opt-in recoverable bounded MongoDB standalone OP_MSG client for **trusted
loopback only**, explicit SCRAM-SHA-256, no plaintext password on wire but
**not encrypted/TLS**. Uses the pure `wang-crypto/scram` protocol helper from
exact public `19bcc762daa36fda8e96c394311f5e5e4b82dc1f`; no PostgreSQL
or external C library dependency. Root legacy plaintext Connect remains
independent and is not a production default. Explicit checked newer API:

```wang
import Mongo;
import MongoScram;
const session=MongoScram.OpenLocalScram("127.0.0.1:27017","authdb","game",
    user,password,freshNonce,2000);
if(session.IsOpen()){
    const document=Mongo.NewDoc();document.SetString("_id","match-1");
    document.SetInt64("score",42);
    const outcome=session.InsertOne("matches",document);
    if(!outcome.Ok&&outcome.UnknownOutcome){ /* reconcile, never resend */ }
    session.Close();
}
```

- Numeric loopback only, separate explicit auth/database names and bounded
  ASCII namespace/credentials. Caller fresh CSPRNG SCRAM nonce (recommend
  checked `Crypto.SecureRandomBytes(24)` Result and hex; no fallback).
  Mandatory standalone `hello` with writable primary/OP_MSG version, then
  explicit SCRAM-SHA256 `saslStart` + `saslContinue`; optional third empty
  exchange only after valid server proof and exact conversation identity.
  One total 1–60000ms initial deadline, no application traffic until verified
  terminal proof. Wrong/malformed/timeout close, no negotiation downgrade,
  Unicode SASLprep, replica set/routing or server discovery. SHA1 not used.
- `Session` operation-only, private owner socket; one synchronous caller,
  `Ping`, `InsertOne`, `FindOne`, `Count`, `DeleteOne`, `Close`, no arbitrary
  commands, cursors or multi-write. Use caller-owned `Mongo.NewDoc` trees,
  trusted allowlisted collection/filter schema, not arbitrary user operators.
  `DeleteOne` refuses empty filter; `FindOne` requires cursor id0 and exact
  namespace, firstBatch≤1; mutation receipt checks n=0/1 (insert exactly1),
  no write errors/concern error. Failure after attempted dispatch is explicit
  UnknownOutcome and close, no automatic retry or rollback guarantee.
- OP_MSG ≤1MiB raw, exact header opcode/correlation/flags/one body, BSON
  prevalidator before legacy decode: depth≤8, ≤512 fields, unique nonempty
  ≤128-byte UTF8 keys, exact array indices, ≤64KiB string/raw binary fields,
  generic binary subtype0 only. Caller document admission ≤512KiB estimated
  wire budget, bounded tree depth/field count/typed signed widths. Reject
  unknown BSON types, duplicates, short/extra/malformed and invalid UTF8;
  no hostile dynamic objects or general BSON/DocumentDB compatibility.
  Raw bytes, null, empty and signed integer widths preserved. Server errors
  fixed diagnostic categories; no raw auth receipt/proof/password logging.
- No TLS, HA, pooling, transactions, change streams, compression, full driver
  compatibility, speed or production claim. Loopback is not a substitute for
  TLS against an untrusted peer or port forwarding. Explicit Close required.

## Exact focused proof

Wang1.0.10 Mac compiler SHA256
`2dcb5f22773f6d4a134db167619eaa9b3b5f58f4fabc22b122f50b03136f3882`.
Strict source5/189/23, consumer6/190/23; admission VM/native2/2 each. Separate
independent Python local peer9/9 each VM/native: independently computed
client proof and server signature, fragmented frames, optional empty third
round, wrong nonce/proof/conversation/duplicate fields, timeout, malformed
BSON and mismatched response correlation. Every failure closes without replay.
Actual cached MongoDB7.0.50 ARM64 (`mongo:7` exact image
`sha256:b5d18c6fcded811c1879d09fd6d0b037d344627d48a96afedc8bbff26cd8ede1`)
on matching aarch64 Kiri daemon, 512MiB/1CPU, disposable loopback random port,
synthetic SCRAM-SHA256-only limited user; Mac VM/native actual both pass:
wrong password/nonexistent user refusal, ping, insert, find/count/delete,
UTF8, raw NUL/non-UTF8 binary, exact signed int32/int64, null/empty, duplicate
mutation fails close. Independent mongosh exact two committed typed rows,
no remove/duplicate residue. Owned disposable service and scratch removed.
No external/user DB or TLS proof.

Reproduce `WANG_GATE_COMPILER=wang bash scripts/RunLiveGate.sh` (own cached
Kiri Mongo only) and `WANG_GATE_COMPILER=wang python3 -B scripts/RunMockGate.py`
from this child. `scripts/RunColdGate.sh <exact Mongo public source>` uses
explicit root/member and exact shared crypto SCRAM member v3 lock, then
network Git disabled and strict nested tests; no implicit floating runtime.

Exact public Mongo root/member source `5b973108a05333c4e3a5d9d9cbcd09b75af23e1f`
plus independent crypto SCRAM member `19bcc762daa36fda8e96c394311f5e5e4b82dc1f`:
fresh three-row v3 lock `291ff9d96f7154e60ed599c73138cde55a73cec505f33c756dc60e165e626320`,
strict6/190/23, Git transport disabled after acquisition; offline nested
list2, VM/native2/2 each, lock unchanged. Separate from actual live local
source and synthetic wire gates; no repeated database workload.

Shared trusted transport seam: `TrustedSessionEngine` / `TrustedWireTransport`
are explicit trusted adapter integration only, not an authorization sandbox.
The engine borrows one fixed, already connected transport on each synchronous
operation; adapter must retain sole ownership and never swap auth/connection
identity. Public local/optional [verified TLS](../scram-tls/README.md) wrappers
have private transport/engine and expose only `Session`; external casts fail.
Adjacency after extraction: local independent peer9/9 and admission2/2 each
Mac VM/native (transitional unset hosted compiler, **not** stock Mac0).
Exact explicit **CWANG=0** pure Linux x64 stock in-tree ELF
`b09141b73d48bd41649f5ef13149ab95976812e8a23b03b0806bbeae18289c6a`
from compiler `00463a9a0f02204f36873916923f59156105b8ca357412517121f124ed9d32a3`,
no external archives or linker; actual independent Python peer fragment and
wrong-signature modes2/2 in cached amd64 guest on AArch64 Kiri, network-none
loopback, 128MiB/1CPU, no compiler in guest. Image
`sha256:b4af746def5ed229bada1118e66b1699e631168e381d6fdb8efe572ab923f42c`,
owned guest removed. This is a nontrivial stock0 protocol fixture, not full
platform/driver/performance signoff. Run `scripts/RunStockGate.sh` explicitly.

Current canonical source migration with strict retirement compiler19f2689 CWANG=0: Root VM5/5, SCRAM admission2/2, strict root and two children ownership clean; independent exact fragmented SCRAM peer actual VM/native1/1 each, crypto pin f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f. No live Mongo, no new TLS peer claim. Historical earlier dependency pins are evidence only; review current exact source and lock.

## Exact canonical installed source receipt

Exact current source dfda7acfd1b15b4fe1b26fa066cc57b0fefcd13a with shared crypto f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f, four-row v3 lock c54c48f74078f0e6759833e635e5602e33f484df041eeb4c0122ce6e894d095f strict retirement19f2689 8/235/30 ownership clean and unchanged lock, Git-only PATH, network denied after acquisition. Independent fragmented SCRAM VM/native actual; no live DB/native TLS new claim.
