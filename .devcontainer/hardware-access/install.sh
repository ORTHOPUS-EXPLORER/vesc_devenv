#!/bin/sh
set -e

# _REMOTE_USER is set by the dev container tooling (remoteUser, here "vscode")
USERNAME="${_REMOTE_USER:-vscode}"

for group in dialout plugdev; do
    getent group "$group" >/dev/null || groupadd -r "$group"
    usermod -aG "$group" "$USERNAME"
done
