#!/bin/sh
set -eu

source="$SRCROOT/KeyReview"
resources="$TARGET_BUILD_DIR/$UNLOCALIZED_RESOURCES_FOLDER_PATH"
packs="$resources/KeyPacks"

mkdir -p "$packs"
# Copy only runtime SVGs from the review library. Keep the editable masters in KeyReview.
rsync -r --checksum --delete --delete-excluded --include='*/' --include='*.svg' --exclude='*' \
    "$source/assets/" "$packs/"
cp "$source/site/logo.svg" "$resources/Wordmark.svg"
