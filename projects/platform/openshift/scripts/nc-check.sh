#!/usr/bin/env bash
#
# check_port.sh - Check whether a TCP port on a remote host is reachable.
#
# Usage:   ./check_port.sh <host> <port> [timeout_seconds]
# Example: ./check_port.sh docbroker-prd.example.gov 1489 5
#
# Exit codes:
#   0  port reachable
#   1  bad usage / invalid input
#   2  DNS resolution failed
#   3  connection refused (host reachable, nothing listening)
#   4  timed out (likely firewall / routing / host down)
#   5  other connection error

set -uo pipefail

usage() {
  echo "Usage: $0 <host> <port> [timeout_seconds]" >&2
  exit 1
}

[[ $# -lt 2 || $# -gt 3 ]] && usage

HOST="$1"
PORT="$2"
TIMEOUT="${3:-5}"

if ! [[ "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
  echo "ERROR: port must be a number between 1 and 65535 (got '$PORT')" >&2
  exit 1
fi

if ! [[ "$TIMEOUT" =~ ^[0-9]+$ ]] || (( TIMEOUT < 1 )); then
  echo "ERROR: timeout must be a positive integer (got '$TIMEOUT')" >&2
  exit 1
fi

# --- DNS check -------------------------------------------------------------
if [[ "$HOST" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then
  IP="$HOST"
else
  IP="$(getent hosts "$HOST" 2>/dev/null | awk 'NR==1 {print $1}')"
  if [[ -z "$IP" ]]; then
    echo "FAIL: could not resolve host '$HOST'" >&2
    exit 2
  fi
fi

echo "Checking $HOST ($IP) on TCP port $PORT (timeout ${TIMEOUT}s)..."

# --- Connection test (bash /dev/tcp, no extra tools needed) -----------------
ERR="$(timeout "$TIMEOUT" bash -c "exec 3<>/dev/tcp/$IP/$PORT" 2>&1)"
RC=$?

if (( RC == 0 )); then
  echo "OK: $HOST:$PORT is reachable"
  exit 0
elif (( RC == 124 )); then
  echo "FAIL: timed out after ${TIMEOUT}s connecting to $HOST:$PORT (firewall, routing, or host down)" >&2
  exit 4
elif [[ "$ERR" == *"refused"* ]]; then
  echo "FAIL: connection refused on $HOST:$PORT (host is up, but nothing is listening)" >&2
  exit 3
else
  echo "FAIL: could not connect to $HOST:$PORT - ${ERR:-unknown error}" >&2
  exit 5
fi