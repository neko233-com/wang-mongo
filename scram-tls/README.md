# wang-mongo-scram-tls

Optional **verified TLS1.3** bounded standalone MongoDB client. Uses the same
strict BSON/OP_MSG/SCRAM engine as `scram`, with a private verified TLS raw
transport. TLS is established before any Mongo hello or SCRAM bytes; no
plaintext prelude, credentials before trust, fallback, replay or DNS lookup.
Normal root/local users do not import TLS or require the external archive.

```wang
import mongo;
import secure;
const s=secure.OpenTlsScram("127.0.0.1:27017","db.example.com",caDer,
    "authdb","game",user,password,freshNonce,2000);
if(s.IsOpen()){
    const doc=mongo.NewDoc();doc.SetString("_id","match-1");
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
**Final official target is `CWANG=0` with compiler-shipped verified native TLS providers, no user archive or toolchain.** Current external-archive gate is transitional only: explicit `CWANG=1` is required for that current gate;
`WANG_TLS_STATIC_ARCHIVE` and `WANG_TLS_UNWIND_ARCHIVE` are reviewed and
explicit. Target native Linux x64 musl only. No implicit fallback to hosted
or system-installed C libraries. Ordinary pure packages stay independent. This transitional gate does not meet final official TLS stock0 acceptance.
Current verified compiler explicit `CWANG=0` rejects this TLS external
adapter before output (`wang_tls_raw_config`, requires CWANG=1). Do not claim
that unset CWANG already means stock0 on the transitional compiler, or Mac/
Windows/VM/WBC TLS support.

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

Reproduce `CWANG=1 WANG_GATE_COMPILER=wang WANG_TLS_STATIC_ARCHIVE=<exact>
bash scripts/RunNativeGate.sh local|<reviewed-public-pin>` from child. Only
cached synthetic service and peer, no existing user DB. Set
`WANG_GATE_COMPILE_ONLY=1` to stop after isolated exact cold/link proof.

Exact public Mongo source `a96a184984584ff4c66c4bf2104f325b2c02ffa5`
(root/scram/scram-tls) plus crypto member `19bcc762daa36fda8e96c394311f5e5e4b82dc1f`,
fresh four-row v3 lock `cf4ce2ced28d88db100cb4846f3446946f6bc291bb4ea5c889a7ed7f449901c4`.
Git transport disabled after acquisition; strict8/234/30 and explicit
CWANG=1 native static link pass, lock unchanged. Cold ELF SHA256
`445dfb94a49dde0d79b86c788862859483c26196a6153514207d75448ce120d2`.
Actual local-source TLS database proof is separate above; no repeated DB.
