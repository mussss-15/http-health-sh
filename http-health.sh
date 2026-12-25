#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: bash http-health.sh [-t TIMEOUT] <url> [url...]"
  echo "Probe one or more HTTP/HTTPS URLs and print status codes and latency."
}

timeout=5
while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    -t|--timeout)
      timeout="${2:-5}"
      shift 2
      ;;
    *)
      break
      ;;
  esac
done

if [[ $# -eq 0 ]]; then
  usage
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "Error: curl is required." >&2
  exit 1
fi

fail=0
for url in "$@"; do
  if out=$(curl -sS -o /dev/null -m "$timeout" -w "%{http_code} %{time_total}s" "$url" 2>/dev/null); then
    echo "$url -> $out"
  else
    echo "$url -> FAILED" >&2
    fail=$((fail + 1))
  fi
done

[[ $fail -eq 0 ]]
