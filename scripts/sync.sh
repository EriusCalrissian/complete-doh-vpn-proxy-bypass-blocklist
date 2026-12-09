#!/usr/bin/env bash
# Sync selected Hagezi DoH/VPN/proxy bypass lists and append dnsbunker.org.
#
# Writes through a staging directory so a failed fetch never leaves a half-updated
# working tree. Append is idempotent (exact line match, case-insensitive).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_BASE="${UPSTREAM_BASE:-https://raw.githubusercontent.com/hagezi/dns-blocklists/main}"
DOMAIN="dnsbunker.org"
# DoH resolver used to look up the domain's IPs at sync time. The runner's own
# plain DNS may itself be filtered by these lists, so resolve over HTTPS.
DOH_RESOLVER="${DOH_RESOLVER:-https://8.8.8.8/resolve}"
CURL_OPTS=( -fsSL --retry 3 --retry-delay 2 --connect-timeout 15 --max-time 120 )

REPO_URL="https://github.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist"
UPSTREAM_URL="https://github.com/hagezi/dns-blocklists"
# Client refetch hint, matched to the sync cadence (every 8 hours; see the
# cron in .github/workflows/sync-hagezi.yml). Overrides upstream's own value.
EXPIRES="8 hours"
NOW="$(LC_ALL=C date -u '+%d %b %Y %H:%M UTC')"

FILES=(
  "adblock/doh-vpn-proxy-bypass.txt"
  "adblock/doh.top.txt"
  "adblock/doh.txt"
  "dnsmasq/doh-vpn-proxy-bypass.txt"
  "dnsmasq/doh.txt"
  "wildcard/doh-onlydomains.txt"
  "wildcard/doh-vpn-proxy-bypass-onlydomains.txt"
  "wildcard/doh-vpn-proxy-bypass.txt"
  "wildcard/doh.txt"
  "rpz/doh-vpn-proxy-bypass.txt"
  "rpz/doh.txt"
  "ips/doh.txt"
  "adblock/doh-ips.txt"
)

STAGE=""
cleanup() {
  if [[ -n "${STAGE}" && -d "${STAGE}" ]]; then
    rm -rf "${STAGE}"
  fi
}
trap cleanup EXIT

list_format() {
  local path="$1"
  case "$path" in
    adblock/doh-ips.txt) echo "adblock-ips" ;;
    ips/*) echo "ips" ;;
    adblock/*) echo "adblock" ;;
    dnsmasq/*) echo "dnsmasq" ;;
    wildcard/*-onlydomains.txt) echo "onlydomains" ;;
    wildcard/*) echo "wildcard" ;;
    rpz/*) echo "rpz" ;;
    *)
      echo "error: unknown format for path: $path" >&2
      return 1
      ;;
  esac
}

# True for IP-based lists, which upstream ships with no header and which carry
# dnsbunker.org's resolved IP(s) rather than the domain itself.
is_ip_format() {
  case "$1" in
    ips|adblock-ips) return 0 ;;
    *) return 1 ;;
  esac
}

# Resolve the domain's IPv4 addresses over DoH (JSON API). Prints one IP per
# line, sorted and de-duplicated. Upstream's IP lists are IPv4-only, so AAAA is
# intentionally skipped to match them.
RESOLVED_IPS_CACHE=""
resolve_ipv4() {
  local domain="$1"
  local raw
  local ips

  if [[ -n "$RESOLVED_IPS_CACHE" ]]; then
    printf '%s\n' "$RESOLVED_IPS_CACHE"
    return 0
  fi

  raw="$(curl "${CURL_OPTS[@]}" -H 'accept: application/dns-json' \
    "${DOH_RESOLVER}?name=${domain}&type=A" 2>/dev/null)" || {
    echo "error: DoH lookup for ${domain} failed" >&2
    return 1
  }

  # Pull the "data" field of every A answer (type 1). No jq dependency.
  ips="$(printf '%s' "$raw" \
    | tr ',' '\n' \
    | grep -Eo '"data":[[:space:]]*"[0-9]{1,3}(\.[0-9]{1,3}){3}"' \
    | grep -Eo '[0-9]{1,3}(\.[0-9]{1,3}){3}' \
    | sort -u)"

  if [[ -z "$ips" ]]; then
    echo "error: no IPv4 address resolved for ${domain}" >&2
    return 1
  fi

  RESOLVED_IPS_CACHE="$ips"
  printf '%s\n' "$ips"
}

# Required marker line(s) for a format (one per line).
markers_for() {
  local format="$1"
  local ip
  case "$format" in
    adblock) printf '%s\n' "||${DOMAIN}^" ;;
    dnsmasq) printf '%s\n' "local=/${DOMAIN}/" ;;
    wildcard) printf '%s\n' "*.${DOMAIN}" ;;
    onlydomains) printf '%s\n' "${DOMAIN}" ;;
    rpz)
      printf '%s\n' "${DOMAIN} CNAME ."
      printf '%s\n' "*.${DOMAIN} CNAME ."
      ;;
    ips)
      while IFS= read -r ip; do
        [[ -z "$ip" ]] && continue
        printf '%s\n' "$ip"
      done < <(resolve_ipv4 "$DOMAIN")
      ;;
    adblock-ips)
      while IFS= read -r ip; do
        [[ -z "$ip" ]] && continue
        printf '%s\n' "||${ip}^"
      done < <(resolve_ipv4 "$DOMAIN")
      ;;
  esac
}

local_comment_for() {
  local format="$1"
  case "$format" in
    adblock|adblock-ips) printf '%s\n' "! Local append: dnsbunker.org (complete-doh-vpn-proxy-bypass-blocklist)" ;;
    rpz) printf '%s\n' "; Local append: dnsbunker.org (complete-doh-vpn-proxy-bypass-blocklist)" ;;
    *) printf '%s\n' "# Local append: dnsbunker.org (complete-doh-vpn-proxy-bypass-blocklist)" ;;
  esac
}

comment_prefix_for() {
  local format="$1"
  case "$format" in
    adblock|adblock-ips) printf '%s' "!" ;;
    rpz) printf '%s' ";" ;;
    *) printf '%s' "#" ;;
  esac
}

# Prints title and description (one per line) for a list path.
header_text_for() {
  local name
  name="$(basename "$1" .txt)"
  case "$name" in
    doh-vpn-proxy-bypass|doh-vpn-proxy-bypass-onlydomains)
      printf '%s\n' "Complete DoH/VPN/Tor/Proxy Bypass Blocklist - incl. dnsbunker.org"
      printf '%s\n' "Blocks encrypted DNS, VPN, Tor and proxy domains used to bypass your DNS. HaGeZi's DoH/VPN/Tor/Proxy Bypass list plus dnsbunker.org."
      ;;
    doh|doh-onlydomains)
      printf '%s\n' "Complete Encrypted DNS Bypass Blocklist - incl. dnsbunker.org"
      printf '%s\n' "Blocks encrypted DNS servers used to bypass your DNS. HaGeZi's Encrypted DNS Bypass list plus dnsbunker.org."
      ;;
    doh.top)
      printf '%s\n' "Complete Encrypted DNS Bypass Blocklist (Top 1M) - incl. dnsbunker.org"
      printf '%s\n' "Blocks encrypted DNS servers used to bypass your DNS, only domains on various Top 1M lists. HaGeZi's Encrypted DNS Bypass Top 1M list plus dnsbunker.org."
      ;;
    *)
      echo "error: no header text for path: $1" >&2
      return 1
      ;;
  esac
}

# Replace upstream identity fields with this repo's; set "Last modified" to this sync's UTC time.
rewrite_header() {
  local file="$1"
  local rel="$2"
  local format="$3"
  local prefix
  local title
  local desc
  local tmp

  prefix="$(comment_prefix_for "$format")"
  { read -r title; read -r desc; } < <(header_text_for "$rel")
  tmp="$(mktemp "${STAGE}/header.XXXXXX")"

  awk \
    -v p="$prefix" \
    -v title="$title" \
    -v desc="$desc" \
    -v note="Use only with your own DNS enforced: redirect standard DNS outbound (TCP/UDP 53) to an internal server and block DoT/DoQ (TCP/UDP 853) outbound. Do not load lists hosted on dnsbunker.org together with this list." \
    -v home="${REPO_URL}" \
    -v src="${UPSTREAM_URL} (HaGeZi), modified" \
    -v lic="${REPO_URL}/blob/main/LICENSE" \
    -v issues="${REPO_URL}/issues" \
    -v disc="${REPO_URL}/blob/main/README.md#disclaimer" \
    -v expires="${EXPIRES}" \
    -v now="${NOW}" '
    NR <= 30 && index($0, p " ") == 1 {
      rest = substr($0, length(p) + 2)
      if (rest ~ /^Title:/)       { print p " Title: " title; next }
      if (rest ~ /^Description:/) { print p " Description: " desc; next }
      if (rest ~ /^Note:/)        { print p " Note: " note; next }
      if (rest ~ /^Homepage:/)    { print p " Homepage: " home; print p " Source: " src; next }
      if (rest ~ /^License:/)     { print p " License: " lic; next }
      if (rest ~ /^Issues:/)      { print p " Issues: " issues; next }
      if (rest ~ /^Disclaimer:/)  { print p " Disclaimer: " disc; next }
      if (rest ~ /^Expires:/)     { print p " Expires: " expires; next }
      if (rest ~ /^Last modified:/) {
        print p " Last modified: " now
        next
      }
    }
    { print }
  ' "$file" >"$tmp"
  mv "$tmp" "$file"
}

# Files equal apart from the "Last modified" header line.
same_except_modified() {
  local a="$1"
  local b="$2"
  local re='^[!#;] Last modified:'
  cmp -s <(grep -Ev "$re" "$a") <(grep -Ev "$re" "$b")
}

# Exact whole-line match, case-insensitive (fixed string).
line_present() {
  local file="$1"
  local needle="$2"
  grep -Fixq -- "$needle" "$file"
}

# Strip trailing blank lines; ensure exactly one final newline.
normalize_to() {
  local dest="$1"
  awk '
    { lines[NR] = $0 }
    END {
      end = NR
      while (end > 0 && lines[end] ~ /^[[:space:]]*$/) end--
      for (i = 1; i <= end; i++) print lines[i]
    }
  ' >"$dest"
}

# Bump every "Number of entries: N" header field by $delta (keeps upstream style).
bump_entry_count() {
  local file="$1"
  local delta="$2"
  local tmp

  if [[ "$delta" -le 0 ]]; then
    return 0
  fi
  if ! grep -Eq 'Number of entries:[[:space:]]*[0-9]+' "$file"; then
    return 0
  fi

  tmp="$(mktemp "${STAGE}/bump.XXXXXX")"
  awk -v d="$delta" '
    match($0, /Number of entries:[[:space:]]*[0-9]+/) {
      head = substr($0, 1, RSTART - 1)
      field = substr($0, RSTART, RLENGTH)
      tail = substr($0, RSTART + RLENGTH)
      match(field, /[0-9]+$/)
      $0 = head substr(field, 1, RSTART - 1) (substr(field, RSTART) + d) tail
    }
    { print }
  ' "$file" >"$tmp"
  mv "$tmp" "$file"
}

entry_count() {
  grep -m1 -Eo 'Number of entries:[[:space:]]*[0-9]+' "$1" | grep -Eo '[0-9]+$'
}

# Set the "Entries" column of each README table row from the Adblock list it links to.
update_readme_counts() {
  local readme="${ROOT}/README.md"
  local tmp
  local rel
  local n

  [[ -f "$readme" ]] || return 0
  tmp="$(mktemp "${STAGE}/readme.XXXXXX")"
  cp "$readme" "$tmp"

  for rel in "${FILES[@]}"; do
    [[ "$rel" == adblock/* ]] || continue
    [[ "$rel" == adblock/doh-ips.txt ]] && continue
    n="$(entry_count "${ROOT}/${rel}")" || continue
    awk -v link="/${rel})" -v n="$n" '
      index($0, "| ") == 1 && index($0, link) { sub(/^\| [0-9]+ \|/, "| " n " |") }
      { print }
    ' "$tmp" >"${tmp}.new"
    mv "${tmp}.new" "$tmp"
  done

  if ! cmp -s "$tmp" "$readme"; then
    cat "$tmp" >"$readme"
  fi
}

append_missing() {
  local file="$1"
  local format="$2"
  local marker
  local missing=()
  local comment
  local added=0

  while IFS= read -r marker; do
    [[ -z "$marker" ]] && continue
    if ! line_present "$file" "$marker"; then
      missing+=("$marker")
    fi
  done < <(markers_for "$format")

  if [[ ${#missing[@]} -eq 0 ]]; then
    echo 0
    return 0
  fi

  comment="$(local_comment_for "$format" | tr -d '\n')"
  if ! grep -Fiq "Local append: dnsbunker.org" "$file" 2>/dev/null; then
    printf '%s\n' "$comment" >>"$file"
  fi

  for marker in "${missing[@]}"; do
    printf '%s\n' "$marker" >>"$file"
    added=$((added + 1))
  done

  bump_entry_count "$file" "$added"
  echo "$added"
}

fetch_and_transform() {
  local rel="$1"
  local stage_root="$2"
  local format
  local url="${UPSTREAM_BASE}/${rel}"
  local dest="${stage_root}/${rel}"
  local raw
  local tmp
  local added

  format="$(list_format "$rel")"
  mkdir -p "$(dirname "$dest")"
  raw="$(mktemp "${STAGE}/raw.XXXXXX")"
  tmp="$(mktemp "${STAGE}/norm.XXXXXX")"

  echo "Fetching ${rel} ..."
  if ! curl "${CURL_OPTS[@]}" -o "$raw" "$url"; then
    echo "error: failed to fetch ${url}" >&2
    return 1
  fi

  if [[ ! -s "$raw" ]]; then
    echo "error: empty response for ${url}" >&2
    return 1
  fi

  # Reject accidental HTML error pages from a bad CDN/proxy response.
  if head -c 200 "$raw" | grep -qiE '<(!DOCTYPE|html)[[:space:]>]'; then
    echo "error: response for ${url} looks like HTML, not a list" >&2
    return 1
  fi

  normalize_to "$tmp" <"$raw"
  added="$(append_missing "$tmp" "$format")"
  # IP lists ship from upstream with no header, so there is nothing to rewrite.
  if ! is_ip_format "$format"; then
    rewrite_header "$tmp" "$rel" "$format"
  fi
  mv "$tmp" "$dest"
  echo "Wrote ${rel} (appended ${added} marker(s) onto upstream)"
}

promote_stage() {
  local stage_root="$1"
  local rel
  local dest
  local src

  for rel in "${FILES[@]}"; do
    src="${stage_root}/${rel}"
    dest="${ROOT}/${rel}"
    if [[ ! -f "$src" ]]; then
      echo "error: staged file missing: ${rel}" >&2
      return 1
    fi
    # Keep the previous "Last modified" when nothing else changed (no timestamp-only commits).
    if [[ -f "$dest" ]] && same_except_modified "$src" "$dest"; then
      rm -f "$src"
      continue
    fi
    mkdir -p "$(dirname "$dest")"
    mv "$src" "$dest"
  done
}

main() {
  local rel

  STAGE="$(mktemp -d "${TMPDIR:-/tmp}/hagezi-sync.XXXXXX")"
  mkdir -p "${STAGE}/out"

  # Resolve the domain's IP(s) once up front so a lookup failure aborts the sync
  # before any file is written, instead of silently skipping the IP append.
  # Assigning to the cache var in this (parent) shell makes later lookups free.
  echo "Resolving ${DOMAIN} over DoH ..."
  RESOLVED_IPS_CACHE="$(resolve_ipv4 "$DOMAIN")"
  printf '%s\n' "$RESOLVED_IPS_CACHE" | sed 's/^/  /'

  for rel in "${FILES[@]}"; do
    fetch_and_transform "$rel" "${STAGE}/out"
  done

  promote_stage "${STAGE}/out"
  update_readme_counts
  echo "Sync complete (${#FILES[@]} files)."
}

main "$@"
