# Complete DoH/VPN/Proxy Bypass Blocklist

[![Daily sync](https://img.shields.io/github/actions/workflow/status/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/sync-hagezi.yml?branch=main&label=daily%20sync)](https://github.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/actions/workflows/sync-hagezi.yml)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-blue.svg)](LICENSE)
[![Last commit](https://img.shields.io/github/last-commit/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist)](https://github.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/commits/main)

[HaGeZi's](https://github.com/hagezi/dns-blocklists) DoH/VPN/Tor/Proxy Bypass lists, mirrored daily, plus the one domain upstream leaves out: [`dnsbunker.org`](https://dnsbunker.org/).
That domain runs its own DoH resolver (`https://dnsbunker.org/dns-query`), so without it anyone can still bypass your DNS. Upstream [declined to add it](https://github.com/hagezi/dns-blocklists/issues/12316) because HaGeZi hosts mirrors and tools on its subdomains.

## Quick start

1. Pick **one** list from the [table below](#lists): *Complete* or *Encrypted DNS only*.
2. Add the link for your DNS server's format as a blocklist. AdGuard Home uses *Adblock*.
3. Make sure clients can't bypass your DNS server: redirect or block outbound TCP/UDP 53, and block outbound TCP/UDP 853 (DoT/DoQ).

> [!WARNING]
> Don't use lists hosted on `dnsbunker.org` together with these lists. This list blocks that host, so those lists stop updating. Use the URLs from this repository instead.

## Lists

Entry counts include `dnsbunker.org` and are refreshed on every sync.

| Entries | List | Adblock | DNSMasq | Wildcard Asterisk | Wildcard Domains | RPZ |
|:---:|:---|:---:|:---:|:---:|:---:|:---:|
| 16422 | **Complete**: encrypted DNS, VPN, Tor, proxies | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/adblock/doh-vpn-proxy-bypass.txt) | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/dnsmasq/doh-vpn-proxy-bypass.txt) | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/wildcard/doh-vpn-proxy-bypass.txt) | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/wildcard/doh-vpn-proxy-bypass-onlydomains.txt) | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/rpz/doh-vpn-proxy-bypass.txt) |
| 3631 | **Encrypted DNS only** | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/adblock/doh.txt) | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/dnsmasq/doh.txt) | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/wildcard/doh.txt) | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/wildcard/doh-onlydomains.txt) | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/rpz/doh.txt) |
| 279 | **Encrypted DNS only, Top 1M**: smaller variant | [Link](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/adblock/doh.top.txt) | – | – | – | – |

Links use jsDelivr. To fetch from GitHub directly, replace the prefix with:

```text
https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/
```

IP lists (`adblock/doh-ips.txt`, `ips/doh.txt`) are not mirrored.

## How it works

A [GitHub Action](.github/workflows/sync-hagezi.yml) runs [`scripts/sync.sh`](scripts/sync.sh) daily at 06:17 UTC, or manually via **Actions → Sync Hagezi DoH lists → Run workflow**. It:

1. downloads the upstream lists (file paths match upstream),
2. appends `dnsbunker.org` in each list's format, only if it is missing,
3. replaces the header with this repository's details and a `Source:` line crediting HaGeZi,
4. commits only when list content changed and updates the entry counts above.

| Format | Appended as |
| --- | --- |
| Adblock | `\|\|dnsbunker.org^` |
| DNSMasq | `local=/dnsbunker.org/` |
| Wildcard Asterisk | `*.dnsbunker.org` |
| Wildcard Domains | `dnsbunker.org` |
| RPZ | `dnsbunker.org CNAME .` and `*.dnsbunker.org CNAME .` |

The `Last modified` header shows this repository's date, followed by the upstream date in parentheses.

## Customize

Run the sync locally:

```bash
bash scripts/sync.sh
```

To change the appended domain or the mirrored lists, edit `DOMAIN` and `FILES` at the top of [`scripts/sync.sh`](scripts/sync.sh).

<a name="disclaimer"></a>
## License and disclaimer

[GPL-3.0](LICENSE), same as the upstream [HaGeZi](https://github.com/hagezi) lists. As GPL-3.0 requires for modified copies, every list header credits HaGeZi as `Source:`, marks the list as modified and dates the change in `Last modified`.

Provided **as is**, without warranty. Blocking encrypted DNS, VPN and proxy domains can break legitimate services, so keep your own allowlist as needed.
