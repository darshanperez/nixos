#!/bin/bash

# Variables privadas (MAC, SERVER, PORT, SSH_KEY, SSH_USER) en server.env (ignorado por git)
ENV_FILE="$(dirname "$(readlink -f "$0")")/server.env"
if [ ! -f "$ENV_FILE" ]; then
  echo "Falta $ENV_FILE (ver variables requeridas en este script)" >&2
  exit 1
fi
source "$ENV_FILE"

wakeonlan "$MAC"

echo "Waiting to open the SSH port..."

while ! nc -z "$SERVER" "$PORT"; do
  sleep 2
done

echo "Server READY. Conecting by SSH..."

ssh -i "$SSH_KEY" "$SSH_USER@$SERVER"
