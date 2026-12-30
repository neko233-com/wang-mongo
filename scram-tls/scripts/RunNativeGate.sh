#!/usr/bin/env bash
# Official bundled stock0 verified native TLS MongoDB7 standalone, isolated cached service.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../..";root="$PWD";crypto_pin=f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f
pin="${1:-}";[[ "$pin" =~ ^[a-f0-9]{40}$ && "${CWANG-}" == 0 && -z "${WANG_TLS_STATIC_ARCHIVE-}" && -z "${WANG_TLS_UNWIND_ARCHIVE-}" ]]||{ echo 'need explicit CWANG=0, no external TLS archive, reviewed exact Mongo source' >&2; exit 2; }
compiler="$(command -v "${WANG_GATE_COMPILER:-wang}")";[[ "$compiler" == /* && -x "$compiler" ]]
scratch=$(mktemp -d /tmp/wang-mongo-tls.XXXXXX); cid="";client_cid="$scratch/client.cid"
cleanup(){ if [[ -s "$client_cid" ]];then local c;c=$(cat "$client_cid");if [[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$c" 2>/dev/null||true) == mongo-tls-client ]];then docker --context kiri rm -f "$c" >/dev/null 2>&1||true;fi;fi;if [[ -n "$cid" ]]&&[[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid" 2>/dev/null||true) == mongo-tls-fixture ]];then docker --context kiri stop --time 5 "$cid" >/dev/null 2>&1||true;fi;rm -rf -- "$scratch";}
trap cleanup EXIT HUP INT TERM
mkdir "$scratch/app" "$scratch/run" "$scratch/dbcert" "$scratch/home" "$scratch/git-only";ln -s "$(command -v git)" "$scratch/git-only/git"
git -C "$root" show "$pin:scram-tls/tests/TrustPeer.go" > "$scratch/TrustPeer.go"
 cd "$scratch/app";export WANG_HOME="$scratch/cache" GIT_ALLOW_PROTOCOL=https GIT_TERMINAL_PROMPT=0
 git -C "$root" show "$pin:scram-tls/tests/NativeGate.wang" > Main.wang
 cat > wang.toml <<'MANIFEST'
[package]
name = "wang-mongo-tls-gate"
version = "0.1.0"
entry = "Main.wang"
[dependencies]
Mongo = { git = "https://github.com/neko233-com/wang-mongo", branch = "main" }
MongoScram = { git_package = { origin = "https://github.com/neko233-com/wang-mongo", branch = "main", subdir = "scram" } }
MongoTls = { git_package = { origin = "https://github.com/neko233-com/wang-mongo", branch = "main", subdir = "scram-tls" } }
Scram = { git_package = { origin = "https://github.com/neko233-com/wang-crypto", branch = "main", subdir = "scram" } }
MANIFEST
 CWANG=0 HOME="$scratch/home" GIT_CONFIG_NOSYSTEM=1 "$compiler" get . --install Mongo --commit "$pin" --install MongoScram --commit "$pin" --install MongoTls --commit "$pin" --install Scram --commit "$crypto_pin" --reachable
 python3 -B -c 'import sys,tomllib;d=tomllib.load(open("wang.lock","rb"));r={x["name"]:x for x in d["packages"]};assert d["version"]==3 and set(r)=={"Mongo","MongoScram","MongoTls","Scram"};assert all(r[k]["git"]=="https://github.com/neko233-com/wang-mongo" and r[k]["commit"]==sys.argv[1] for k in ("Mongo","MongoScram","MongoTls"));assert not r["Mongo"].get("subdir") and r["MongoScram"]["subdir"]=="scram" and r["MongoTls"]["subdir"]=="scram-tls";assert r["Scram"]["git"]=="https://github.com/neko233-com/wang-crypto" and r["Scram"]["subdir"]=="scram" and r["Scram"]["commit"]==sys.argv[2];print("exact four-row Mongo root/two members/shared crypto SCRAM lock")' "$pin" "$crypto_pin"
 before=$(shasum -a256 wang.lock|cut -d' ' -f1);export GIT_ALLOW_PROTOCOL=none
 env -i CWANG=0 PATH="$scratch/git-only" HOME="$scratch/home" WANG_HOME="$scratch/cache" GIT_ALLOW_PROTOCOL=none GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0 "$compiler" check . --ownership;env -i CWANG=0 PATH="$scratch/git-only" HOME="$scratch/home" WANG_HOME="$scratch/cache" GIT_ALLOW_PROTOCOL=none GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0 "$compiler" build-bin . --backend native --no-plugins --target x86_64-unknown-linux-musl -o "$scratch/run";mv "$scratch/run/wang-mongo-tls-gate" "$scratch/run/Main"
 [[ "$before" == "$(shasum -a256 wang.lock|cut -d' ' -f1)" ]];echo "OFFLINE_MONGO_TLS_LOCK_SHA256 $before"
file "$scratch/run/Main" | grep 'statically linked';shasum -a256 "$compiler" "$scratch/run/Main"
if [[ "${WANG_GATE_COMPILE_ONLY:-0}" == 1 ]];then echo 'Cold strict/native link only; no database started';exit 0;fi
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 GOTOOLCHAIN=local GOPROXY=off go build -trimpath -o "$scratch/run/TrustPeer" "$scratch/TrustPeer.go"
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
[[ -z "$(docker --context kiri ps -q)" ]];sleep 2;[[ -z "$(docker --context kiri ps -q)" ]]
[[ $(docker --context kiri image inspect mongo:7 --format '{{.Id}} {{.Architecture}}') == 'sha256:b5d18c6fcded811c1879d09fd6d0b037d344627d48a96afedc8bbff26cd8ede1 arm64' ]]
cid=$(docker --context kiri run --rm --pull never -d --platform linux/arm64 --memory 512m --cpus 1 --pids-limit 256 --network none --label wang.fixture=mongo-tls-fixture --mount type=bind,src="$scratch/dbcert",dst=/cert,readonly --tmpfs /tls-work:rw,nosuid,nodev,noexec,size=1m --user 0:0 --entrypoint sh mongo:7 -c 'cp /cert/* /tls-work/; chown -R mongodb:mongodb /tls-work; chmod 700 /tls-work; chmod 600 /tls-work/server.pem; exec docker-entrypoint.sh mongod --bind_ip_all --auth --wiredTigerCacheSizeGB 0.25 --setParameter diagnosticDataCollectionEnabled=false --tlsMode requireTLS --tlsCertificateKeyFile /tls-work/server.pem --tlsCAFile /tls-work/ca.pem --tlsAllowConnectionsWithoutCertificates --tlsDisabledProtocols TLS1_0,TLS1_1,TLS1_2')
[[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid") == mongo-tls-fixture ]]
ready=false;for _ in $(seq 1 90);do if docker --context kiri exec "$cid" mongosh --quiet 'mongodb://127.0.0.1:27017/?tls=true&serverSelectionTimeoutMS=1000' --tlsCAFile /tls-work/ca.pem --eval 'print(db.adminCommand({ping:1}).ok)' 2>/dev/null|grep -qx 1;then ready=true;break;fi;sleep .5;done
[[ "$ready" == true ]];docker --context kiri exec "$cid" mongod --version | head -1
# Only first-user localhost exception of this fresh disposable server.
docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --tls --tlsCAFile /tls-work/ca.pem --eval "db.getSiblingDB('admin').createUser({user:'fixture_owner',pwd:'$root_secret',roles:[{role:'root',db:'admin'}],mechanisms:['SCRAM-SHA-256']})" >/dev/null
docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --tls --tlsCAFile /tls-work/ca.pem --username fixture_owner --password "$root_secret" --authenticationDatabase admin --eval "db.getSiblingDB('wang').createUser({user:'fixture',pwd:'$secret',roles:[{role:'readWrite',db:'wang'}],mechanisms:['SCRAM-SHA-256']})" >/dev/null
if docker --context kiri exec "$cid" mongosh --quiet 'mongodb://127.0.0.1:27017/?serverSelectionTimeoutMS=500' --eval 'print(db.adminCommand({ping:1}).ok)' >/dev/null 2>&1;then echo 'Unexpected plaintext acceptance' >&2;exit 1;fi
nonces=();for _ in $(seq 1 7);do nonces+=("$(openssl rand -hex 24)");done
docker --context kiri run --rm --pull never --cidfile "$client_cid" --platform linux/amd64 --memory 128m --cpus 1 --pids-limit 128 --network "container:$cid" --label wang.fixture=mongo-tls-client --mount type=bind,src="$scratch/run",dst=/proof,readonly --workdir /proof --entrypoint sh blackengine-kiri-linux:local -c 'set -eu; /proof/TrustPeer /proof/peer.pem /proof/peer.key /tmp/peer.addr & peer=$!; trap "kill $peer 2>/dev/null || true" EXIT; for i in $(seq 1 100);do [ -s /tmp/peer.addr ] && break;sleep .02;done; [ -s /tmp/peer.addr ]; /proof/Main "$1" "$2" /proof/ca.der "$3" "$4" "$5" /proof/bad.der "$(cat /tmp/peer.addr)" "$6" "$7" "$8" "$9"; wait "$peer"; trap - EXIT' sh "127.0.0.1:27017" "$secret" "${nonces[@]}"
docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --tls --tlsCAFile /tls-work/ca.pem --username fixture --password "$secret" --authenticationDatabase wang wang --eval 'print(EJSON.stringify(db.matches.find().sort({_id:1}).toArray(),{relaxed:false}))' > "$scratch/rows.json"
python3 -B - "$scratch/rows.json" <<'PY'
import json,sys
rows=json.load(open(sys.argv[1]));assert len(rows)==1 and rows[0]['_id']=='tls';r=rows[0]
assert r['hero']=="茶');--" and r['rank']=={'$numberInt':'-2147483648'} and r['score']=={'$numberLong':'9000000000000000'} and r['raw']=={'$binary':{'base64':'AP+A','subType':'00'}} and r['nullable'] is None and r['empty']==''
print('Independent TLS mongosh exact one committed typed row, no remove/duplicate residue')
PY
docker --context kiri stop --time 5 "$cid" >/dev/null;if docker --context kiri inspect "$cid" >/dev/null 2>&1;then exit 1;fi;cid="";echo 'Owned TLS-only MongoDB and private loopback namespace removed'
