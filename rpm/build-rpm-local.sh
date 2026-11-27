#!/bin/sh
# Build the aarch64 RPM without the Sailfish SDK build engine (works on a
# plain Linux host that has rpmbuild >= 4.x available).
#
# Usage:  sh rpm/build-rpm-local.sh [outdir]
#
# With the Sailfish SDK installed, prefer:  mb2 -t SailfishOS-5.1.0.11-aarch64 build-rpm
set -eu

cd "$(dirname "$0")/.."
VERSION=$(sed -n 's/^Version:[[:space:]]*//p' rpm/harbour-elitehockeyligaen.spec)
NAME=harbour-elitehockeyligaen
OUT=${1:-.}
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK"/{BUILD,RPMS,SOURCES,SPECS,SRPMS,BUILDROOT}

tar czf "$WORK/SOURCES/$NAME-$VERSION.tar.gz" \
    --transform "s,^,$NAME-$VERSION/," \
    bin qml "$NAME.desktop" icons rpm LICENSE README.md
cp rpm/$NAME.spec "$WORK/SPECS/"

rpmbuild -bb --target aarch64 \
    --define "_topdir $WORK" \
    --define "_buildrootdir $WORK/BUILDROOT" \
    --define "debug_package %{nil}" \
    "$WORK/SPECS/$NAME.spec"

mkdir -p "$OUT"
cp "$WORK/RPMS/aarch64/$NAME-$VERSION-1.aarch64.rpm" "$OUT/"
echo "Built: $OUT/$NAME-$VERSION-1.aarch64.rpm"
