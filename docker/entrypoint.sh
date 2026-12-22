#!/usr/bin/env bash
# Container entrypoint: optionally points the realmlist at REALM_ADDRESS (the
# address game clients use to reach this server -- the default 127.0.0.1 only
# works on the same machine), then hands over to start-server.sh, which runs
# mysqld + authserver + worldserver.
set -u
cd /opt/acore

if [ -n "${REALM_ADDRESS:-}" ]; then
  (
    for _ in $(seq 1 600); do
      sleep 1
      [ -S /tmp/mysql_acore.sock ] || continue
      if ./libs/ld-linux-x86-64.so.2 --library-path ./libs ./mysql/bin/mysql --no-defaults \
           --socket=/tmp/mysql_acore.sock -u root \
           -e "UPDATE acore_auth.realmlist SET address='${REALM_ADDRESS//\'/}' WHERE id=1" 2>/dev/null; then
        echo "[entrypoint] realmlist address set to ${REALM_ADDRESS}"
        exit 0
      fi
    done
    echo "[entrypoint] WARNING: could not set realmlist address" >&2
  ) &
fi

exec ./start-server.sh
