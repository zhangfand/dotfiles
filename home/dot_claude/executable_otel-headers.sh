#!/usr/bin/env bash
# otelHeadersHelper in settings.json. Prints the header that lets Claude Code's
# OpenTelemetry logs into the agent-telemetry Worker
# (zhangfand/agent-telemetry#1, D4). The ingest key comes from the login
# Keychain on macOS (service agent-telemetry, account ingest) and from the
# sops secret agent_telemetry_ingest_key on the devbox. Without a key it
# prints {} and exits 0, so Claude Code keeps working and the Worker turns
# the batches away.
key=
case $OSTYPE in
  darwin*)
    key=$(/usr/bin/security find-generic-password -s agent-telemetry -a ingest -w 2>/dev/null) ;;
  *)
    file=${AGENT_TELEMETRY_KEY_FILE:-/run/secrets/agent_telemetry_ingest_key}
    [[ -r $file ]] && key=$(<"$file") ;;
esac

# A key with a quote, backslash or space would break the JSON.
if [[ $key =~ ^[A-Za-z0-9._~+/=-]+$ ]]; then
  printf '{"Authorization":"Bearer %s"}\n' "$key"
else
  echo '{}'
fi
