#!/bin/sh
# Upstream's CMD is `sh scripts/start-docker.sh`, i.e. check-db -> update-tracker ->
# server.js (Umami 3.5 dropped npm from the image, so the steps run as plain node
# scripts). The only change here is that the admin account is claimed from the
# environment between the migration step and the server binding the port.
set -e

if [ -z "$UMAMI_ADMIN_PASSWORD" ]; then
    echo "[railway] UMAMI_ADMIN_PASSWORD is empty - refusing to start."
    exit 1
fi

cd /app
# check-db.js shells out to `prisma migrate deploy`; resolve the CLI the way upstream does.
export PATH="$PWD/node_modules/.bin:$PATH"

echo "[railway] running database check and migrations"
node scripts/check-db.js

echo "[railway] seeding admin credentials"
node scripts/railway-seed-admin.cjs

echo "[railway] updating tracker script"
node scripts/update-tracker.js

echo "[railway] starting server"
export HOSTNAME=0.0.0.0
exec node server.js
