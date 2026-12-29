#!/usr/bin/env bash
# Explicit verified native TLS MongoDB7 standalone, isolated cached service.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../..";root="$PWD";compiler="${WANG_GATE_COMPILER:-wang}";crypto="${WANG_CRYPTO_ROOT:-$root/../wang/libraries/wang-crypto}";crypto_pin=19bcc762daa36fda8e96c394311f5e5e4b82dc1f
pin="${1:-local}";[[ "$pin" == local || "$pin" =~ ^[a-f0-9]{40}$ ]]||{ echo 'usage: RunNativeGate.sh local|<reviewed exact Mongo source>';exit 2; }
[[ "${CWANG:-0}" == 1 ]] || { echo "Explicit CWANG=1 is required for the external native TLS archive; stock mode does not silently fall back" >&2; exit 2; }
: "${WANG_TLS_STATIC_ARCHIVE:?supply exact verified native TLS archive}"
export WANG_TLS_UNWIND_ARCHIVE="${WANG_TLS_UNWIND_ARCHIVE:-$(rustc --print target-libdir --target x86_64-unknown-linux-musl)/self-contained/libunwind.a}"
scratch=$(mktemp -d /tmp/wang-mongo-tls.XXXXXX); net="";cid="";client_cid="$scratch/client.cid"
cleanup(){ if [[ -s "$client_cid" ]];then docker --context kiri rm -f "$(cat "$client_cid")" >/dev/null 2>&1 || true;fi;if [[ -n "$cid" ]]&&[[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid" 2>/dev/null||true) == mongo-tls-fixture ]];then docker --context kiri stop --time 5 "$cid" >/dev/null 2>&1||true;fi;if [[ -n "$net" ]];then docker --context kiri network rm "$net" >/dev/null 2>&1||true;fi;rm -rf -- "$scratch";}
trap cleanup EXIT HUP INT TERM
mkdir "$scratch/app" "$scratch/run" "$scratch/dbcert";cp "$root/scram-tls/tests/NativeGate.wang" "$scratch/app/Main.wang"
if [[ "$pin" == local ]];then
 cp "$root/src/lib.wang" "$scratch/app/Mongo.wang";git -C "$crypto" show "$crypto_pin:scram/src/Lib.wang" > "$scratch/app/Scram.wang"
 sed -e 's/^import mongo;/import "Mongo.wang" as mongo;/' -e 's/^import scram;/import "Scram.wang" as scram;/' "$root/scram/src/Lib.wang" > "$scratch/app/Client.wang"
 sed -e 's/^import mongo;/import "Mongo.wang" as mongo;/' -e 's/^import client;/import "Client.wang" as client;/' "$root/scram-tls/src/Lib.wang" > "$scratch/app/Tls.wang"
 sed -e 's/^import mongo;/import "Mongo.wang" as mongo;/' -e 's/^import client;/import "Client.wang" as client;/' -e 's/^import secure;/import "Tls.wang" as secure;/' "$root/scram-tls/tests/NativeGate.wang" > "$scratch/app/Main.wang"
 cd "$scratch/app";"$compiler" check Main.wang --ownership;"$compiler" build-bin Main.wang --backend native --no-plugins --target x86_64-unknown-linux-musl -o "$scratch/run"
else
 cd "$scratch/app";export WANG_HOME="$scratch/cache"
 git -C "$root" show "$pin:scram-tls/tests/NativeGate.wang" > Main.wang
 cat > wang.toml <<'MANIFEST'
[package]
name = "wang-mongo-tls-gate"
version = "0.1.0"
entry = "Main.wang"
[dependencies]
mongo = { git = "https://github.com/neko233-com/wang-mongo", branch = "main" }
client = { git_package = { origin = "https://github.com/neko233-com/wang-mongo", branch = "main", subdir = "scram" } }
secure = { git_package = { origin = "https://github.com/neko233-com/wang-mongo", branch = "main", subdir = "scram-tls" } }
scram = { git_package = { origin = "https://github.com/neko233-com/wang-crypto", branch = "main", subdir = "scram" } }
MANIFEST
 "$compiler" get . --install mongo --commit "$pin" --install client --commit "$pin" --install secure --commit "$pin" --install scram --commit "$crypto_pin" --reachable
 python3 -B -c 'import sys,tomllib;d=tomllib.load(open("wang.lock","rb"));r={x["name"]:x for x in d["packages"]};assert d["version"]==3 and set(r)=={"mongo","client","secure","scram"};assert all(r[k]["git"]=="https://github.com/neko233-com/wang-mongo" and r[k]["commit"]==sys.argv[1] for k in ("mongo","client","secure"));assert not r["mongo"].get("subdir") and r["client"]["subdir"]=="scram" and r["secure"]["subdir"]=="scram-tls";assert r["scram"]["git"]=="https://github.com/neko233-com/wang-crypto" and r["scram"]["subdir"]=="scram" and r["scram"]["commit"]==sys.argv[2];print("exact four-row Mongo root/two members/shared crypto SCRAM lock")' "$pin" "$crypto_pin"
 before=$(shasum -a256 wang.lock|cut -d' ' -f1);export GIT_ALLOW_PROTOCOL=none
 "$compiler" check . --ownership;"$compiler" build-bin . --backend native --no-plugins --target x86_64-unknown-linux-musl -o "$scratch/run";mv "$scratch/run/wang-mongo-tls-gate" "$scratch/run/Main"
 [[ "$before" == "$(shasum -a256 wang.lock|cut -d' ' -f1)" ]];echo "OFFLINE_MONGO_TLS_LOCK_SHA256 $before"
fi
file "$scratch/run/Main";shasum -a256 "$compiler" "$WANG_TLS_STATIC_ARCHIVE" "$scratch/run/Main"
if [[ "${WANG_GATE_COMPILE_ONLY:-0}" == 1 ]];then echo 'Cold strict/native link only; no database started';exit 0;fi
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -o "$scratch/run/TrustPeer" "$root/scram-tls/tests/TrustPeer.go"
cd "$scratch"
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 1 -sha256 -subj '/CN=Ephemeral Mongo TLS Gate CA' -addext 'basicConstraints=critical,CA:TRUE' -addext 'keyUsage=critical,keyCertSign,cRLSign' -keyout ca.key -out dbcert/ca.pem >/dev/null 2>&1
printf 'basicConstraints=critical,CA:FALSE\nkeyUsage=critical,digitalSignature\nextendedKeyUsage=serverAuth\nsubjectAltName=DNS:localhost,IP:127.0.0.1\n' > server.ext
for instance in db peer;do
 openssl req -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -subj '/CN=localhost' -keyout "$instance.key" -out "$instance.csr" >/dev/null 2>&1
 openssl x509 -req -in "$instance.csr" -CA dbcert/ca.pem -CAkey ca.key -set_serial "$([[ "$instance" == db ]]&&echo 1||echo 2)" -days 1 -sha256 -extfile server.ext -out "$instance.pem" >/dev/null 2>&1
done
cat db.pem db.key > dbcert/server.pem;mv peer.pem peer.key run/
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 1 -sha256 -subj '/CN=Untrusted Mongo TLS CA' -addext 'basicConstraints=critical,CA:TRUE' -addext 'keyUsage=critical,keyCertSign,cRLSign' -keyout bad.key -out bad.pem >/dev/null 2>&1
openssl x509 -in dbcert/ca.pem -outform DER -out run/ca.der;openssl x509 -in bad.pem -outform DER -out run/bad.der
rm ca.key db.key db.pem db.csr peer.csr bad.key bad.pem server.ext
chmod 755 dbcert;chmod 644 dbcert/ca.pem dbcert/server.pem
secret=$(openssl rand -hex 24);root_secret=$(openssl rand -hex 24)
net=$(docker --context kiri network create --internal --label wang.fixture=mongo-tls-fixture "wang-mongo-tls-$(openssl rand -hex 5)")
cid=$(docker --context kiri run --rm --pull never -d --platform linux/arm64 --memory 512m --cpus 1 --pids-limit 256 --network "$net" --label wang.fixture=mongo-tls-fixture --mount type=bind,src="$scratch/dbcert",dst=/cert,readonly --tmpfs /tls-work:rw,nosuid,nodev,noexec,size=1m --user 0:0 --entrypoint sh mongo:7 -c 'cp /cert/* /tls-work/; chown -R mongodb:mongodb /tls-work; chmod 700 /tls-work; chmod 600 /tls-work/server.pem; exec docker-entrypoint.sh mongod --bind_ip_all --auth --wiredTigerCacheSizeGB 0.25 --setParameter diagnosticDataCollectionEnabled=false --tlsMode requireTLS --tlsCertificateKeyFile /tls-work/server.pem --tlsCAFile /tls-work/ca.pem --tlsAllowConnectionsWithoutCertificates --tlsDisabledProtocols TLS1_0,TLS1_1,TLS1_2')
[[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid") == mongo-tls-fixture ]]
ready=false;for _ in $(seq 1 90);do if docker --context kiri exec "$cid" mongosh --quiet 'mongodb://127.0.0.1:27017/?tls=true&serverSelectionTimeoutMS=1000' --tlsCAFile /tls-work/ca.pem --eval 'print(db.adminCommand({ping:1}).ok)' 2>/dev/null|grep -qx 1;then ready=true;break;fi;sleep .5;done
[[ "$ready" == true ]];docker --context kiri exec "$cid" mongod --version | head -1
# Only first-user localhost exception of this fresh disposable server.
docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --tls --tlsCAFile /tls-work/ca.pem --eval "db.getSiblingDB('admin').createUser({user:'fixture_owner',pwd:'$root_secret',roles:[{role:'root',db:'admin'}],mechanisms:['SCRAM-SHA-256']})" >/dev/null
docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --tls --tlsCAFile /tls-work/ca.pem --username fixture_owner --password "$root_secret" --authenticationDatabase admin --eval "db.getSiblingDB('wang').createUser({user:'fixture',pwd:'$secret',roles:[{role:'readWrite',db:'wang'}],mechanisms:['SCRAM-SHA-256']})" >/dev/null
if docker --context kiri exec "$cid" mongosh --quiet 'mongodb://127.0.0.1:27017/?serverSelectionTimeoutMS=500' --eval 'print(db.adminCommand({ping:1}).ok)' >/dev/null 2>&1;then echo 'Unexpected plaintext acceptance' >&2;exit 1;fi
dbip=$(docker --context kiri inspect --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$cid");[[ "$dbip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]
nonces=();for _ in $(seq 1 7);do nonces+=("$(openssl rand -hex 24)");done
docker --context kiri run --rm --pull never --cidfile "$client_cid" --platform linux/amd64 --memory 128m --cpus 1 --pids-limit 128 --network "$net" --mount type=bind,src="$scratch/run",dst=/proof,readonly --workdir /proof --entrypoint sh blackengine-kiri-linux:local -c 'set -eu; /proof/TrustPeer /proof/peer.pem /proof/peer.key /tmp/peer.addr & peer=$!; trap "kill $peer 2>/dev/null || true" EXIT; for i in $(seq 1 100);do [ -s /tmp/peer.addr ] && break;sleep .02;done; [ -s /tmp/peer.addr ]; /proof/Main "$1" "$2" /proof/ca.der "$3" "$4" "$5" /proof/bad.der "$(cat /tmp/peer.addr)" "$6" "$7" "$8" "$9"; wait "$peer"; trap - EXIT' sh "$dbip:27017" "$secret" "${nonces[@]}"
docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --tls --tlsCAFile /tls-work/ca.pem --username fixture --password "$secret" --authenticationDatabase wang wang --eval 'print(EJSON.stringify(db.matches.find().sort({_id:1}).toArray(),{relaxed:false}))' > "$scratch/rows.json"
python3 -B - "$scratch/rows.json" <<'PY'
import json,sys
rows=json.load(open(sys.argv[1]));assert len(rows)==1 and rows[0]['_id']=='tls';r=rows[0]
assert r['hero']=="茶');--" and r['rank']=={'$numberInt':'-2147483648'} and r['score']=={'$numberLong':'9000000000000000'} and r['raw']=={'$binary':{'base64':'AP+A','subType':'00'}} and r['nullable'] is None and r['empty']==''
print('Independent TLS mongosh exact one committed typed row, no remove/duplicate residue')
PY
docker --context kiri stop --time 5 "$cid" >/dev/null;if docker --context kiri inspect "$cid" >/dev/null 2>&1;then exit 1;fi;cid="";docker --context kiri network rm "$net" >/dev/null;if docker --context kiri network inspect "$net" >/dev/null 2>&1;then exit 1;fi;net="";echo 'Owned TLS-only MongoDB and private network removed'
