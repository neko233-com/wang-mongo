#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."; root="$PWD";compiler="${WANG_GATE_COMPILER:-wang}";pin="${1:-}";crypto_pin=19bcc762daa36fda8e96c394311f5e5e4b82dc1f
[[ "$pin" =~ ^[a-f0-9]{40}$ ]]||{ echo 'usage: RunColdGate.sh <exact reviewed public Mongo source commit>';exit 2; }
scratch=$(mktemp -d /tmp/wang-mongo-scram-cold.XXXXXX);trap 'rm -rf -- "$scratch"' EXIT HUP INT TERM
mkdir -p "$scratch/app/tests/nested";cd "$scratch/app";export WANG_HOME="$scratch/home"
git -C "$root" show "$pin:scram/tests/Admission.test.wang" | sed 's@import "../src/Lib.wang" as client;@import client;@' > tests/nested/Admission.test.wang
cat > wang.toml <<'MANIFEST'
[package]
name = "wang-mongo-scram-cold"
version = "0.1.0"
entry = "Main.wang"
[dependencies]
mongo = { git = "https://github.com/neko233-com/wang-mongo", branch = "main" }
client = { git_package = { origin = "https://github.com/neko233-com/wang-mongo", branch = "main", subdir = "scram" } }
scram = { git_package = { origin = "https://github.com/neko233-com/wang-crypto", branch = "main", subdir = "scram" } }
MANIFEST
cat > Main.wang <<'WANG'
import client;
fn main(){const p=client.OpenLocalScram("localhost:1","auth","db","user","secret","abcdefghijklmnopqrstuvwx",10);Assert(!p.IsOpen());p.Close();}
WANG
"$compiler" get . --install mongo --commit "$pin" --install client --commit "$pin" --install scram --commit "$crypto_pin" --reachable
python3 -B -c 'import sys,tomllib;d=tomllib.load(open("wang.lock","rb"));r={v["name"]:v for v in d["packages"]};assert d["version"]==3 and set(r)=={"mongo","client","scram"};assert all(r[k]["git"]=="https://github.com/neko233-com/wang-mongo" and r[k]["commit"]==sys.argv[1] for k in ("mongo","client"));assert not r["mongo"].get("subdir") and r["client"]["subdir"]=="scram";assert r["scram"]["git"]=="https://github.com/neko233-com/wang-crypto" and r["scram"]["subdir"]=="scram" and r["scram"]["commit"]==sys.argv[2];print("exact root/member and crypto member three-row v3 lock")' "$pin" "$crypto_pin"
before=$(shasum -a256 wang.lock|cut -d' ' -f1);export GIT_ALLOW_PROTOCOL=none
"$compiler" check . --ownership
"$compiler" test tests/nested --list --json
"$compiler" test tests/nested --strict -j 1
"$compiler" test tests/nested/Admission.test.wang --strict --native -j 1
[[ "$before" == "$(shasum -a256 wang.lock|cut -d' ' -f1)" ]];echo "OFFLINE_MONGO_SCRAM_LOCK_SHA256 $before"
