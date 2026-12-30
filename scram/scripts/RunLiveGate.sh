#!/usr/bin/env bash
# Explicit isolated cached MongoDB7 standalone only. Never a user DB.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."; root="$PWD"; compiler="${WANG_GATE_COMPILER:-wang}"; crypto="${WANG_CRYPTO_ROOT:-$root/../wang/libraries/wang-crypto}"
scratch=$(mktemp -d /tmp/wang-mongo-scram-live.XXXXXX); cid=""
cleanup(){ if [[ -n "$cid" ]] && [[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid" 2>/dev/null || true) == mongo-scram-fixture ]];then docker --context kiri stop --time 5 "$cid" >/dev/null 2>&1 || true;fi;rm -rf -- "$scratch"; }
trap cleanup EXIT HUP INT TERM
cp src/Lib.wang "$scratch/Mongo.wang"; git -C "$crypto" show f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f:scram/src/Lib.wang > "$scratch/Scram.wang"
sed -e 's/^import Mongo;/import "Mongo.wang" as Mongo;/' -e 's/^import Scram;/import "Scram.wang" as Scram;/' scram/src/Lib.wang > "$scratch/Client.wang"
sed -e 's/^import Mongo;/import "Mongo.wang" as Mongo;/' -e 's/^import MongoScram;/import "Client.wang" as MongoScram;/' scram/tests/LiveGate.wang > "$scratch/Main.wang"
"$compiler" check "$scratch/Main.wang" --ownership; "$compiler" build-bin "$scratch/Main.wang" --no-plugins -o "$scratch/native"
secret=$(openssl rand -hex 24); root_secret=$(openssl rand -hex 24)
cid=$(docker --context kiri run --rm --pull never -d --platform linux/arm64 --memory 512m --cpus 1 --pids-limit 256 --label wang.fixture=mongo-scram-fixture --publish 127.0.0.1::27017 -e "MONGO_INITDB_ROOT_USERNAME=fixture_owner" -e "MONGO_INITDB_ROOT_PASSWORD=$root_secret" mongo:7 --wiredTigerCacheSizeGB 0.25 --setParameter diagnosticDataCollectionEnabled=false)
[[ $(docker --context kiri inspect --format '{{index .Config.Labels "wang.fixture"}}' "$cid") == mongo-scram-fixture ]]
ready=false;for _ in $(seq 1 120);do if docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --username fixture_owner --password "$root_secret" --authenticationDatabase admin --eval 'print(db.adminCommand({ping:1}).ok)' 2>/dev/null|grep -qx 1;then ready=true;break;fi;sleep .5;done
[[ "$ready" == true ]]; endpoint=$(docker --context kiri port "$cid" 27017/tcp);[[ "$endpoint" =~ ^127\.0\.0\.1:([0-9]+)$ ]];port="${BASH_REMATCH[1]}"
docker --context kiri exec "$cid" mongod --version | head -1
docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --username fixture_owner --password "$root_secret" --authenticationDatabase admin --eval "db.getSiblingDB('wang').createUser({user:'fixture',pwd:'$secret',roles:[{role:'readWrite',db:'wang'}],mechanisms:['SCRAM-SHA-256']})" >/dev/null
for lane in vm native;do
  nonces=();for _ in $(seq 1 3);do nonces+=("$(openssl rand -hex 24)");done
  if [[ "$lane" == vm ]];then "$compiler" run "$scratch/Main.wang" -- "$port" "$secret" "$lane" "${nonces[@]}";else "$scratch/native/Main" "$port" "$secret" "$lane" "${nonces[@]}";fi
done
docker --context kiri exec "$cid" mongosh --quiet --host 127.0.0.1 --username fixture --password "$secret" --authenticationDatabase wang wang --eval 'print(EJSON.stringify(db.matches.find().sort({_id:1}).toArray(),{relaxed:false}))' > "$scratch/rows.json"
python3 -B - "$scratch/rows.json" <<'PY'
import json,sys
rows=json.load(open(sys.argv[1]));assert [r['_id'] for r in rows]==['native','vm'];
for r in rows:
 assert r['hero']=="茶');--" and r['rank']=={'$numberInt':'-2147483648'} and r['score']=={'$numberLong':'9000000000000000'} and r['raw']=={'$binary':{'base64':'AP+A','subType':'00'}} and r['nullable'] is None and r['empty']==''
print('Independent mongosh exact two committed typed rows, no remove/duplicate residue')
PY
shasum -a256 "$compiler"; docker --context kiri stop --time 5 "$cid" >/dev/null; if docker --context kiri inspect "$cid" >/dev/null 2>&1;then exit 1;fi;cid="";echo 'Owned disposable MongoDB removed'
