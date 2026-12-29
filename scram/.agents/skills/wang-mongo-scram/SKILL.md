---
name: wang-mongo-scram
description: Use bounded standalone local MongoDB SCRAM-SHA256 with recoverable operation-only CRUD and exact immutable shared crypto pin.
---
# Wang local MongoDB SCRAM

- Import `client` (mongo member scram), `mongo` root and shared `scram` member from wang-crypto exact `19bcc762daa36fda8e96c394311f5e5e4b82dc1f`. `OpenLocalScram(address,authDatabase,database,user,password,nonce,timeoutMs)` operation-only Session. Caller fresh CSPRNG nonce (checked OS Result then hex), explicit printable ASCII, trusted loopback only. Mandatory standalone hello, exact SHA256 server proof and done; no fallback, TLS, external production or Unicode SASLprep.
- `Ping`, `InsertOne`, `FindOne`, `Count`, `DeleteOne`, `Close`; use trusted structured `mongo.NewDoc` trees, explicit allowlisted filters and namespace, validate document before copy/encode. `ValidateBson` strict raw bounds, duplicate/invalid types/UTF8 refuse. Frame1MiB, input tree512KiB estimated, depth8/512 fields, field64KiB, no arbitrary command or cursor, no hidden retry. After attempted dispatch failure close with UnknownOutcome; reconcile externally instead of resending.
- Exact source fixture: `scripts/RunMockGate.py` independent peer9/9 each VM/native; `scripts/RunLiveGate.sh` actual cached disposable Mongo7.0.50 ARM64 matching Kiri daemon 512MiB/1CPU, synthetic limited user, both Mac VM/native typed CRUD/wrong auth; independently verified records. No user database. `scripts/RunColdGate.sh <reviewed exact Mongo source>` three-row root/member/crypto member v3 exact lock and offline nested tests. See README for verified compiler and scope.

- Exact current cold root/member/shared crypto lock `291ff9d96f7154e60ed599c73138cde55a73cec505f33c756dc60e165e626320`, Mongo pin `5b973108a05333c4e3a5d9d9cbcd09b75af23e1f`, strict6/190/23 and offline nested VM/native2/2 each unchanged. Separate from real source test.
- Shared trusted engine/transport adapter seam is single fixed owned transport, no raw Session/alias/cast. Optional `scram-tls` separate verified TLS1.3 requires explicit CWANG=1; root/local pure paths unchanged. Exact current explicit Linux stock CWANG=0 ELF b09141b7 actual independent Python fragment/wrong-proof2/2 on amd64 guest AArch64 Kiri, no compiler/archive; current unset Mac remains transitional hosted, not stock0. `scripts/RunStockGate.sh` only reproducible tiny owned guest.
