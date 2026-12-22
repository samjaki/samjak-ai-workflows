#!/usr/bin/env bash
# n8n daily health check. Zero LLM usage. Alerts only when something is wrong.
# Set ALERT_WEBHOOK_URL (and optional ALERT_WEBHOOK_BEARER) in /etc/n8n-health.env (chmod 600).
# Payload: {"text": "..."} (Slack-compatible JSON POST).
# Every run is logged to /var/log/n8n-health.log
set -u
[ -f /etc/n8n-health.env ] && . /etc/n8n-health.env
ALERT_WEBHOOK_URL="${ALERT_WEBHOOK_URL:-}"
ALERT_WEBHOOK_BEARER="${ALERT_WEBHOOK_BEARER:-}"
N8N_URL="${N8N_URL:-https://n8n.example.com}"
N8N_HOST_NAME="${N8N_HOST_NAME:-n8n.example.com}"
CONTAINER="${CONTAINER:-n8n}"
API_KEY_FILE="${API_KEY_FILE:-/opt/n8n/api_key.txt}"
SSL_MIN_DAYS="${SSL_MIN_DAYS:-14}"
DISK_MAX_PCT="${DISK_MAX_PCT:-85}"
RAM_MIN_AVAIL_PCT="${RAM_MIN_AVAIL_PCT:-10}"
MIN_ACTIVE_WORKFLOWS="${MIN_ACTIVE_WORKFLOWS:-4}"
LOG=/var/log/n8n-health.log
PROBLEMS=()
INFO=()

# 1. container + docker
st=$(docker inspect -f '{{.State.Status}} restarts={{.RestartCount}}' "$CONTAINER" 2>&1)
case "$st" in running*) INFO+=("container $st");; *) PROBLEMS+=("container $CONTAINER not running: $st");; esac

# 2. UI, healthz, readiness
for p in "/" "/healthz" "/healthz/readiness"; do
  c=$(curl -s -o /dev/null -m 15 -w '%{http_code}' "$N8N_URL$p")
  [ "$c" = 200 ] && INFO+=("GET $p 200") || PROBLEMS+=("GET $N8N_URL$p returned $c")
done

# 3. API + failed executions (last 24h) + active workflows
KEY=$(grep -oE '[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{20,}' "$API_KEY_FILE" 2>/dev/null | head -1)
if [ -z "$KEY" ]; then
  PROBLEMS+=("no API key found in $API_KEY_FILE")
else
  ac=$(curl -s -m 20 -w '\n%{http_code}' -H "X-N8N-API-KEY: $KEY" "$N8N_URL/api/v1/workflows?active=true&limit=250")
  code=${ac##*$'\n'}; body=${ac%$'\n'*}
  if [ "$code" = 200 ]; then
    n=$(printf '%s' "$body" | python3 -c 'import sys,json;print(len(json.load(sys.stdin)["data"]))' 2>/dev/null || echo 0)
    INFO+=("API ok, active workflows=$n")
    [ "$n" -lt "$MIN_ACTIVE_WORKFLOWS" ] && PROBLEMS+=("only $n active workflows (expected >= $MIN_ACTIVE_WORKFLOWS)")
  else
    PROBLEMS+=("API /workflows returned $code")
  fi
  for s in error crashed; do
    eb=$(curl -s -m 30 -w '\n%{http_code}' -H "X-N8N-API-KEY: $KEY" "$N8N_URL/api/v1/executions?status=$s&limit=250")
    ecode=${eb##*$'\n'}; ebody=${eb%$'\n'*}
    if [ "$ecode" = 200 ]; then
      r=$(printf '%s' "$ebody" | python3 -c '
import sys,json,datetime
cut=datetime.datetime.now(datetime.timezone.utc)-datetime.timedelta(hours=24)
d=json.load(sys.stdin)["data"]; bad=[]
for e in d:
    t=datetime.datetime.fromisoformat(e["startedAt"].replace("Z","+00:00"))
    if t>=cut: bad.append(str(e["workflowId"])+"#"+str(e["id"]))
print(len(bad), ",".join(bad[:8]))' 2>/dev/null)
      cnt=${r%% *}; ids=${r#* }
      INFO+=("$s executions 24h=$cnt")
      [ "${cnt:-0}" -gt 0 ] && PROBLEMS+=("$cnt $s executions in last 24h (workflow#exec: $ids)")
    else
      PROBLEMS+=("API /executions?status=$s returned $ecode")
    fi
  done
fi

# 4. SSL days left
end=$(echo | openssl s_client -servername "$N8N_HOST_NAME" -connect "$N8N_HOST_NAME:443" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
if [ -n "$end" ]; then
  days=$(( ( $(date -d "$end" +%s) - $(date +%s) ) / 86400 ))
  INFO+=("ssl days left=$days")
  [ "$days" -lt "$SSL_MIN_DAYS" ] && PROBLEMS+=("SSL cert for $N8N_HOST_NAME expires in $days days")
else
  PROBLEMS+=("could not read SSL cert for $N8N_HOST_NAME")
fi

# 5. disk + RAM
du=$(df --output=pcent / | tail -1 | tr -dc 0-9)
INFO+=("disk /=${du}%")
[ "$du" -gt "$DISK_MAX_PCT" ] && PROBLEMS+=("disk / at ${du}% (limit ${DISK_MAX_PCT}%)")
ram=$(awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{printf "%d", a*100/t}' /proc/meminfo)
INFO+=("ram available=${ram}%")
[ "$ram" -lt "$RAM_MIN_AVAIL_PCT" ] && PROBLEMS+=("RAM available only ${ram}% (limit ${RAM_MIN_AVAIL_PCT}%)")

# 6. report
ts=$(date -u +%FT%TZ)
if [ ${#PROBLEMS[@]} -eq 0 ]; then
  echo "$ts OK | ${INFO[*]}" | tee -a "$LOG"
  exit 0
fi
msg="n8n health ALERT ($(hostname), $ts): $(printf '%s; ' "${PROBLEMS[@]}")"
echo "$ts ALERT | ${PROBLEMS[*]} | ${INFO[*]}" | tee -a "$LOG"
if [ -n "$ALERT_WEBHOOK_URL" ]; then
  hdrs=(-H 'Content-Type: application/json')
  if [ -n "$ALERT_WEBHOOK_BEARER" ]; then
    hdrs+=(-H "Authorization: Bearer ${ALERT_WEBHOOK_BEARER}")
  fi
  http=$(curl -s -m 20 -o /dev/null -w '%{http_code}' -X POST "${hdrs[@]}" \
    --data "$(python3 -c 'import json,sys;print(json.dumps({"text":sys.argv[1]}))' "$msg")" "$ALERT_WEBHOOK_URL")
  echo "$ts alert webhook http=$http" | tee -a "$LOG"
else
  echo "$ts ALERT_WEBHOOK_URL not set; alert not delivered" | tee -a "$LOG"
fi
exit 1
