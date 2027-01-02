#!/bin/sh
# Copyright (c) Nicholas Fedor 2027 <nick@nickfedor.com>
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Copies the widget to bin/plasmoid with the given version in its metadata.
# A leading "v" is dropped, so v1.2.3 and 1.2.3 give the same result.
#
# Usage: build/plasmoid/stage.sh <version>
set -eu

version=${1:?usage: stage.sh <version>}
version=${version#v}

case $version in
  '' | *[!0-9A-Za-z.+-]*)
    echo "stage.sh: invalid version '$version': use only letters, digits, '.', '+' and '-'" >&2
    exit 1
    ;;
esac

cd "$(dirname "$0")/../.."
rm -rf bin/plasmoid
mkdir -p bin
cp -R plasmoid bin/plasmoid

# The checked-in metadata holds 0.0.0 as a placeholder.
sed "s|\"Version\": \"0\.0\.0\"|\"Version\": \"$version\"|" plasmoid/metadata.json > bin/plasmoid/metadata.json

if ! grep -qF "\"Version\": \"$version\"" bin/plasmoid/metadata.json; then
  echo "stage.sh: plasmoid/metadata.json does not contain the 0.0.0 version placeholder" >&2
  exit 1
fi
