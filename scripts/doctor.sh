#!/usr/bin/env bash
#
# Galaxia OS — configuration & connectivity doctor.
#
#   1. Audits .env: which keys are set, which are empty.
#   2. Checks the local LiteLLM gateway if it is running.
#   3. Fires a real 5-token chat completion at every configured provider
#      endpoint and reports status + latency.
#
# Exit code = number of failed checks (capped at 125).
# Skipped items (no key configured, gateway not running) do not fail.
#
# Usage:
#   scripts/doctor.sh [path/to/.env]
#
# Environment overrides:
#   ENV_FILE, GATEWAY_URL, CURL_TIMEOUT,
#   OPENROUTER_MODEL, GROQ_MODEL, CEREBRAS_MODEL, NVIDIA_MODEL,
#   GEMINI_MODEL, MISTRAL_MODEL, MOONSHOT_BASE, MOONSHOT_MODEL,
#   DEEPSEEK_MODEL, OPENAI_MODEL
#
set -uo pipefail

ENV_FILE="${1:-${ENV_FILE:-.env}}"
GATEWAY_URL="${GATEWAY_URL:-http://127.0.0.1:4000}"
CURL_TIMEOUT="${CURL_TIMEOUT:-25}"

PASS=0
FAIL=0
SKIP=0

hr() { printf '%s\n' "----------------------------------------------------------------"; }

# --- load .env (KEY=value lines only, surrounding quotes stripped) --------------

load_env() {
  if [[ ! -f "$ENV_FILE" ]]; then
    echo "doctor: no .env file found at '$ENV_FILE' — run ./install.sh first."
    exit 125
  fi
  local line key value
  while IFS= read -r line; do
    [[ "$line" =~ ^([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]] || continue
    key="${BASH_REMATCH[1]}"
    value="${BASH_REMATCH[2]}"
    value="${value%\"}"; value="${value#\"}"
    value="${value%\'}"; value="${value#\'}"
    export "$key=$value"
  done < "$ENV_FILE"
}

# --- probe helper ----------------------------------------------------------------
# probe <label> <url> <model> <key_var>

probe() {
  local label="$1" url="$2" model="$3" var="$4"
  local key="${!var:-}"
  if [[ -z "$key" ]]; then
    printf '➖ %-22s skipped (%s not set)\n' "$label" "$var"
    SKIP=$((SKIP + 1))
    return 0
  fi

  local tmp meta rc code latency body_head
  tmp="$(mktemp)"
  meta="$(curl -sS --max-time "$CURL_TIMEOUT" -o "$tmp" \
        -w '%{http_code} %{time_total}' "$url" \
        -H "Authorization: Bearer $key" \
        -H 'Content-Type: application/json' \
        -d "{\"model\":\"$model\",\"messages\":[{\"role\":\"user\",\"content\":\"Say OK\"}],\"max_tokens\":5}" 2>/dev/null)"
  rc=$?
  code="${meta%% *}"
  latency="${meta##* }"

  if [[ $rc -eq 0 && "$code" == 2* ]]; then
    printf '✅ %-22s OK        %ss  (%s)\n' "$label" "$(printf '%.2f' "$latency")" "$model"
    PASS=$((PASS + 1))
  elif [[ $rc -ne 0 ]]; then
    printf '❌ %-22s unreachable or timeout\n' "$label"
    FAIL=$((FAIL + 1))
  else
    body_head="$(head -c 160 "$tmp" | tr '\n' ' ')"
    printf '❌ %-22s HTTP %s  %s\n' "$label" "$code" "$body_head"
    FAIL=$((FAIL + 1))
  fi
  rm -f "$tmp"
}

# --- 1) key audit ------------------------------------------------------------------

audit_keys() {
  hr
  echo "1) Key presence in $ENV_FILE"
  hr
  local var val configured=0 total=0
  for var in LITELLM_MASTER_KEY OPENROUTER_API_KEY NVIDIA_API_KEY GEMINI_API_KEY \
             MISTRAL_API_KEY MOONSHOT_API_KEY OPENAI_API_KEY GROQ_API_KEY \
             CEREBRAS_API_KEY DEEPSEEK_API_KEY; do
    val="${!var:-}"
    total=$((total + 1))
    if [[ -n "$val" ]]; then
      printf '✅ %s set\n' "$var"
      configured=$((configured + 1))
    else
      printf '➖ %s empty\n' "$var"
    fi
  done
  echo "   -> ${configured}/${total} keys configured"
}

# --- 2) local gateway ---------------------------------------------------------------

check_gateway() {
  hr
  echo "2) Local gateway (${GATEWAY_URL})"
  hr
  local master="${LITELLM_MASTER_KEY:-}" meta rc
  meta="$(curl -sS --max-time 8 -o /dev/null -w '%{http_code}' \
          "${GATEWAY_URL}/v1/models" \
          -H "Authorization: Bearer ${master:-invalid-key}" 2>/dev/null)"
  rc=$?
  if [[ $rc -ne 0 || "$meta" == "000" ]]; then
    printf '➖ not reachable (start it with: docker compose up -d)\n'
    SKIP=$((SKIP + 1))
    return 0
  fi
  if [[ "$meta" == "200" ]]; then
    printf '✅ %-22s authenticated, model list served\n' "gateway /v1/models"
    PASS=$((PASS + 1))
  else
    printf '❌ %-22s HTTP %s (master key mismatch?)\n' "gateway /v1/models" "$meta"
    FAIL=$((FAIL + 1))
  fi
}

# --- 3) provider probes (real 5-token completions) ------------------------------------

probe_providers() {
  hr
  echo "3) Provider endpoint probes (POST /chat/completions, max_tokens=5)"
  hr

  probe "openrouter :free" \
        "https://openrouter.ai/api/v1/chat/completions" \
        "${OPENROUTER_MODEL:-openai/gpt-oss-20b:free}" "OPENROUTER_API_KEY"

  probe "groq" \
        "https://api.groq.com/openai/v1/chat/completions" \
        "${GROQ_MODEL:-openai/gpt-oss-120b}" "GROQ_API_KEY"

  probe "cerebras" \
        "https://api.cerebras.ai/v1/chat/completions" \
        "${CEREBRAS_MODEL:-gpt-oss-120b}" "CEREBRAS_API_KEY"

  probe "nvidia nim" \
        "https://integrate.api.nvidia.com/v1/chat/completions" \
        "${NVIDIA_MODEL:-nvidia/nemotron-3-nano}" "NVIDIA_API_KEY"

  probe "google ai studio" \
        "https://generativelanguage.googleapis.com/v1beta/openai/chat/completions" \
        "${GEMINI_MODEL:-gemini-3.7-flash}" "GEMINI_API_KEY"

  probe "mistral" \
        "https://api.mistral.ai/v1/chat/completions" \
        "${MISTRAL_MODEL:-mistral-small-latest}" "MISTRAL_API_KEY"

  probe "moonshot" \
        "${MOONSHOT_BASE:-https://api.moonshot.ai/v1}/chat/completions" \
        "${MOONSHOT_MODEL:-kimi-k3}" "MOONSHOT_API_KEY"

  probe "deepseek" \
        "https://api.deepseek.com/v1/chat/completions" \
        "${DEEPSEEK_MODEL:-deepseek-chat}" "DEEPSEEK_API_KEY"

  probe "openai" \
        "https://api.openai.com/v1/chat/completions" \
        "${OPENAI_MODEL:-gpt-5.4-mini}" "OPENAI_API_KEY"
}

# --- main -------------------------------------------------------------------------------

load_env
audit_keys
check_gateway
probe_providers

hr
printf 'summary: %d passed, %d failed, %d skipped\n' "$PASS" "$FAIL" "$SKIP"
hr

(( FAIL > 125 )) && FAIL=125
exit "$FAIL"
