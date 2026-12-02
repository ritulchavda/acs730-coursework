#!/usr/bin/env bash
set -euo pipefail

cat > /run/assignment2-http-probe.sh <<'PROBE'
#!/usr/bin/env bash
set -euo pipefail

expected='<h1>ACS730 Assignment 2 Web Server</h1>'

for ((attempt = 0; attempt < 900; attempt++)); do
  if page=$(curl -fs --max-time 2 http://127.0.0.1/) &&
     [[ "$page" == *"$expected"* ]]; then
    date -u +%s > /run/assignment2-http-ready
    exit 0
  fi
  sleep 1
done

exit 1
PROBE

systemd-run --no-block --unit=assignment2-http-probe \
  /bin/bash /run/assignment2-http-probe.sh
