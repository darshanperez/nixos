#!/bin/bash

MAC="REDACTED_MAC"
SERVER="REDACTED_IP"
PORT=22

wakeonlan $MAC

echo "Waiting to open the SSH port..."

while ! nc -z $SERVER $PORT; do
  sleep 2
done

echo "Server READY. Conecting by SSH..."

ssh -i ~/.ssh/dash-server axolt@$SERVER
