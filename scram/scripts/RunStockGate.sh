#!/usr/bin/env bash
# Explicit compiler-owned Linux x64 guest stock mode, only two local modes.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../..";root="$PWD";compiler="${WANG_GATE_COMPILER:-wang}";crypto="${WANG_CRYPTO_ROOT:-$root/../wang/libraries/wang-crypto}";pin=f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f
scratch=$(mktemp -d /tmp/wang-mongo-stock.XXXXXX);trap 'rm -rf -- "$scratch"' EXIT HUP INT TERM
cp src/Lib.wang "$scratch/Mongo.wang";git -C "$crypto" show "$pin:scram/src/Lib.wang" > "$scratch/Scram.wang"
sed -e 's/^import Mongo;/import "Mongo.wang" as Mongo;/' -e 's/^import Scram;/import "Scram.wang" as Scram;/' scram/src/Lib.wang > "$scratch/Client.wang"
sed 's/^import MongoScram;/import "Client.wang" as MongoScram;/' scram/tests/MockGate.wang > "$scratch/MockMain.wang"
unset WANG_TLS_STATIC_ARCHIVE WANG_TLS_UNWIND_ARCHIVE
CWANG=0 "$compiler" build-bin "$scratch/MockMain.wang" --backend native --no-plugins --target linux -o "$scratch/stock";file "$scratch/stock/MockMain";shasum -a256 "$compiler" "$scratch/stock/MockMain"
mkdir "$scratch/proof";cp "$scratch/stock/MockMain" scram/scripts/RunMockGate.py "$scratch/proof/"
[[ -z "$(docker --context kiri ps -q)" ]];sleep 2;[[ -z "$(docker --context kiri ps -q)" ]]
image=ghcr.io/github-linguist/grammar-compiler:latest
[[ $(docker --context kiri image inspect "$image" --format '{{.Id}} {{.Architecture}}') == 'sha256:b4af746def5ed229bada1118e66b1699e631168e381d6fdb8efe572ab923f42c amd64' ]]
docker --context kiri run --rm --pull never --platform linux/amd64 --memory 128m --cpus 1 --pids-limit 64 --network none --label wang.fixture=mongo-stock-peer --mount type=bind,src="$scratch/proof",dst=/proof,readonly --workdir /proof --entrypoint /bin/sh "$image" -c 'set -eu; export WANG_MOCK_NATIVE=/proof/MockMain; WANG_MOCK_MODE=fragment python3 -B /proof/RunMockGate.py; WANG_MOCK_MODE=wrong_proof python3 -B /proof/RunMockGate.py'
[[ -z "$(docker --context kiri ps -aq --filter label=wang.fixture=mongo-stock-peer)" ]];echo 'Owned stock guest removed'
