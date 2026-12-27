#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
KIT=${1:-"$ROOT/../OpenGGF-creator-kit"}
JAVA=${JAVA_HOME:+$JAVA_HOME/bin/}java
JAVAC=${JAVA_HOME:+$JAVA_HOME/bin/}javac
[ -f "$KIT/engine.jar" ] && [ -f "$KIT/sdk.jar" ] || { echo "Creator Kit not found: $KIT" >&2; exit 1; }
export PATH="$(dirname "$(command -v "$JAVAC")"):$PATH"
mkdir -p "$ROOT/boost/target/classes" "$ROOT/bb/out"
rm -rf "$ROOT/boost/target/classes" "$ROOT/bb/out"
mkdir -p "$ROOT/boost/target/classes" "$ROOT/bb/out"
cp -R "$ROOT/boost/src/main/resources/." "$ROOT/boost/target/classes/"
"$JAVAC" --release 25 -cp "$KIT/engine.jar:$KIT/sdk.jar" -d "$ROOT/boost/target/classes" "$ROOT"/boost/src/main/java/example/boost/*.java
(cd "$KIT" && sh ./ggfmod package --input "$ROOT/boost/target/classes" --out "$ROOT/boost/target/boost-sonic-0.4.jar")
cp -R "$ROOT/bb/res/." "$ROOT/bb/out/"
"$JAVAC" --release 25 -cp "$KIT/engine.jar:$KIT/sdk.jar" -d "$ROOT/bb/out" "$ROOT"/bb/src/*.java
(cd "$KIT" && sh ./ggfmod package --input "$ROOT/bb/out" --out "$ROOT/bb/better-bosses-0.2.1.jar")
echo "Built both mods in boost/target and bb/."
