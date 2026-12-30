# wang-mongo-scram-tls

Optional **verified TLS1.3** bounded standalone MongoDB client. Uses the same
strict BSON/OP_MSG/SCRAM engine as `scram`, with a private verified TLS raw
transport. TLS is established before any Mongo hello or SCRAM bytes; no
plaintext prelude, credentials before trust, fallback, replay or DNS lookup.
Normal root/local users do not import TLS; the optional official bundled provider needs no external archive.

```wang
import Mongo;
import MongoTls;
const s=MongoTls.OpenTlsScram("127.0.0.1:27017","db.example.com",caDer,
    "authdb","game",user,password,freshNonce,2000);
if(s.IsOpen()){
    const doc=Mongo.NewDoc();doc.SetString("_id","match-1");
    const receipt=s.InsertOne("matches",doc);
    if(!receipt.Ok&&receipt.UnknownOutcome){ /* reconcile, never replay */ }
}
s.Close();
```

Explicit numeric IPv4 endpoint, independently trusted DNS/IP name and one
DER CA ≤16KiB; mandatory TLS1.3 without ALPN; no system CA bundle, TLS1.2,
client certs or SCRAM-PLUS/channel binding. One absolute 1–60000ms admission
deadline includes dial/TLS verify/hello/SCRAM proof/completion. Caller fresh
CSPRNG nonce and printable ASCII credential profile (not full SASLprep).
Operation-only Session, private transport/engine, no raw access or cast;
shared local API bounds and fail-closed receipts, see [scram](../scram/README.md).
Use one synchronous owner, trusted SQL-like structured filter/schema only,
explicit Close, no arbitrary commands, transactions, pooling or HA claim.

## Install/build

Application v3 lock must pin all three Mongo root/member rows to one exact
reviewed public commit and the `wang-crypto/scram` member to
`19bcc762daa36fda8e96c394311f5e5e4b82dc1f`; see `scripts/RunNativeGate.sh`.
**Current official bundled-provider acceptance is explicit `CWANG=0` native Linux amd64 musl** with the reviewed compiler SHA256 `afc6a807544132929773d7fa833d85f7eeda60d5c6c9f2a47e264657f1d12e8b`. No supplied TLS/unwind archives, C compiler, linker, SDK or hosted fallback. External Git is allowed for immutable dependency acquisition and source custody; clean Git-only PATH is verified. Ordinary pure packages stay independent. Earlier separately supplied archive1 build below is transitional historical evidence only. No other native target/VM/WBC actual TLS support.

## Exact scoped actual evidence

Wang1.0.10 local policy-enabled candidate compiler SHA256
`00463a9a0f02204f36873916923f59156105b8ca357412517121f124ed9d32a3`,
explicit **CWANG=1**, archive
`9bda5bfc1e5182466f9e6c549024d1f9ea379581528a81cf1ae3f8aca7ab0292`,
actual static Linux x64 ELF
`09457743ee2111708b15db6b4beb98d4e2244596c083ce3657c4b882cbdf8d48`,
strict8 modules/234 functions/30 structs. Cached MongoDB7.0.50 ARM64 matching
AArch64 Kiri Docker daemon, server512MiB/1CPU plus **amd64 target guest**
client128MiB/1CPU, private internal network/no host port (not a physical
x64-host performance proof). Mandatory TLS1.3 only, independent plaintext
mongosh refused; independent Go peer saw two ClientHello-only wrong CA/name
refusals, no completed handshake/plaintext/downgrade. Actual TLS Mongo
wrong server name/password/nonexistent user fail, successful typed CRUD
signed widths/UTF8/raw BLOB/null/empty, duplicate mutation fail-close.
Independent TLS mongosh exact one committed row and no remove/duplicate
residue. Owned database/network/scratch removed. External checked engine
field/private concrete secure type/cast rejected. Adjacent local protocol
synthetic9/9 and admission2/2 each Mac VM/native after engine sharing.
No real remote/user DB, TLS client identity, or broad production claim.

Current reproducer: `CWANG=0 WANG_GATE_COMPILER=wang bash scripts/RunNativeGate.sh <reviewed-public-pin>` from child. Only cached synthetic service and peer, no existing user DB; exact public graph only, no local import rewrite or supplied archive. Set
`WANG_GATE_COMPILE_ONLY=1` to stop after isolated exact cold/link proof.

Exact public Mongo source `a96a184984584ff4c66c4bf2104f325b2c02ffa5`
(root/scram/scram-tls) plus crypto member `19bcc762daa36fda8e96c394311f5e5e4b82dc1f`,
fresh four-row v3 lock `cf4ce2ced28d88db100cb4846f3446946f6bc291bb4ea5c889a7ed7f449901c4`.
Git transport disabled after acquisition; strict8/234/30 and explicit
CWANG=1 native static link pass, lock unchanged. Cold ELF SHA256
`445dfb94a49dde0d79b86c788862859483c26196a6153514207d75448ce120d2`.
Actual local-source TLS database proof is separate above; no repeated DB.

## Current actual official bundled stock0 acceptance

Exact reviewed Mongo root/scram/scram-tls snapshot
`f3c118293dca00d7353b7d5dc23171f884836dc9`, shared crypto SCRAM
`19bcc762daa36fda8e96c394311f5e5e4b82dc1f`. Fresh four-row application v3
lock `ccef685ea2c0e9b2b502ae0b7b83a3d5641db41de308da939ec4dbbcbd1eb32d`
unchanged; isolated HOME, Git-only PATH and Git network disabled after lock,
explicit CWANG=0 strict ownership8/234/30. Statically linked native Linux
amd64 target ELF `bc4908e3932d46b0409c0e7e37561f7b9f1b35380dc3e61d03299fab195d05ca`,
compiler `afc6a807544132929773d7fa833d85f7eeda60d5c6c9f2a47e264657f1d12e8b`.
No user archive or C compiler/linker/SDK input.

Actual cached TLS-only Mongo7.0.50 ARM64 exact image
`sha256:b5d18c6fcded811c1879d09fd6d0b037d344627d48a96afedc8bbff26cd8ede1`
(512MiB/1CPU) matching AArch64 Kiri host and Linux amd64 target guest
(128MiB/1CPU), server network-none, shared private loopback namespace, no
host port. Independent Go peer two ClientHello-only wrong CA/name trust
refusals, no completed handshake or plaintext; actual server TLS1.3
SCRAM wrong trust/auth/absent-user failures, exact signed widths/UTF8/raw
binary/null/empty typed CRUD and duplicate/unknown fail-close; independent
TLS mongosh exact one row and no remove/duplicate residue, owned cleanup.
This is current installed native actual, not a physical x64 speed result,
remote/user DB, mTLS, HA, transaction, production or other-platform claim.
The prior archive1 evidence remains historical only. The script rejects
unset/1/external archive before work; `WANG_GATE_COMPILE_ONLY=1` for no
service. Go/OpenSSL/Python/Docker are verifier tools, not user runtime
dependencies.

Current canonical source migration with strict retirement compiler19f2689 CWANG=0: Root VM5/5, SCRAM admission2/2, strict root and two children ownership clean; independent exact fragmented SCRAM peer actual VM/native1/1 each, crypto pin f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f. No live Mongo, no new TLS peer claim. Historical earlier dependency pins are evidence only; review current exact source and lock.

## Exact canonical installed source receipt

Exact current source dfda7acfd1b15b4fe1b26fa066cc57b0fefcd13a with shared crypto f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f, four-row v3 lock c54c48f74078f0e6759833e635e5602e33f484df041eeb4c0122ce6e894d095f strict retirement19f2689 8/235/30 ownership clean and unchanged lock, Git-only PATH, network denied after acquisition. Independent fragmented SCRAM VM/native actual; no live DB/native TLS new claim.
