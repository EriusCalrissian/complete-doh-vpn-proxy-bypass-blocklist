# Complete DoH/VPN/Proxy Bypass Blocklist

[![Sync](https://img.shields.io/github/actions/workflow/status/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/sync-hagezi.yml?branch=main&label=sync)](https://github.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/actions/workflows/sync-hagezi.yml)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-blue.svg)](LICENSE)
[![Last commit](https://img.shields.io/github/last-commit/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist)](https://github.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/commits/main)

[HaGeZi's](https://github.com/hagezi/dns-blocklists) DoH/VPN/Tor/Proxy Bypass lists, mirrored every 8 hours, plus the one domain upstream leaves out: [`dnsbunker.org`](https://dnsbunker.org/) (see [this Issue](https://github.com/hagezi/dns-blocklists/issues/12316).
That domain runs its own DoH resolver (`https://dnsbunker.org/dns-query`), so without it anyone can still bypass your DNS. Upstream [declined to add it](https://github.com/hagezi/dns-blocklists/issues/12316) because HaGeZi hosts mirrors and tools on its subdomains.

## Quick start

1. Pick a list from the [tables below](#lists): the **Complete** edition or **Encrypted DNS only** (they are alternatives, pick one). Optionally add the **Encrypted DNS server IPs** as an IP-level companion to the DoH-only list.
2. Add the link for your DNS server's format as a blocklist. AdGuard Home uses *Adblock*.
3. Make sure clients can't bypass your DNS server: redirect or block outbound TCP/UDP 53, and block outbound TCP/UDP 853 (DoT/DoQ).

> [!WARNING]
> Don't use lists hosted on `dnsbunker.org` together with these lists. This list blocks that host, so those lists stop updating. Use the URLs from this repository instead.

<a name="lists"></a>
## :outbox_tray: DoH/VPN/Tor/Proxy Bypass [incl. dnsbunker.org], stop people from sneaking around your DNS!

Blocks common ways to bypass your DNS setup. Entry counts include `dnsbunker.org` and are refreshed on every sync.

> [!NOTE]
> To make sure your DNS server is the one being used, you'll need to redirect or block standard DNS traffic (TCP/UDP 53) and also block DNS over TLS/QUIC (TCP/UDP 853) outbound.

**This comes as four lists.** The first two are alternatives, so pick one. The IP lists are an IP-level companion to the DoH-only list, not to the complete edition:

#### :outbox_tray: Complete edition: encrypted DNS servers, VPN, Tor, proxies

| Entries | Adblock | DNSMasq | Wildcard<br>Asterisk | Wildcard<br>Domains | RPZ |
|:---:|:---:|:---:|:---:|:---:|:---:|
| 15802 | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/adblock/doh-vpn-proxy-bypass.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/adblock/doh-vpn-proxy-bypass.txt) | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/dnsmasq/doh-vpn-proxy-bypass.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/dnsmasq/doh-vpn-proxy-bypass.txt) | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/wildcard/doh-vpn-proxy-bypass.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/wildcard/doh-vpn-proxy-bypass.txt) | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/wildcard/doh-vpn-proxy-bypass-onlydomains.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/wildcard/doh-vpn-proxy-bypass-onlydomains.txt) | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/rpz/doh-vpn-proxy-bypass.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/rpz/doh-vpn-proxy-bypass.txt) |

#### :outbox_tray: Encrypted DNS servers only

| Entries | Adblock | DNSMasq | Wildcard<br>Asterisk | Wildcard<br>Domains | RPZ |
|:---:|:---:|:---:|:---:|:---:|:---:|
| 3595 | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/adblock/doh.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/adblock/doh.txt) | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/dnsmasq/doh.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/dnsmasq/doh.txt) | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/wildcard/doh.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/wildcard/doh.txt) | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/wildcard/doh-onlydomains.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/wildcard/doh-onlydomains.txt) | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/rpz/doh.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/rpz/doh.txt) |

A smaller **Top 1M** variant (only domains on various Top 1M lists) is available in Adblock format:

| Entries | Adblock |
|:---:|:---:|
| 303 | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/adblock/doh.top.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/adblock/doh.top.txt) |

#### :outbox_tray: Encrypted DNS server IPs

The IPv4 addresses of the encrypted DNS servers, with `dnsbunker.org`'s IP resolved and appended on every sync.

| Format | Link |
|:---|:---:|
| Plain IP, for firewalls | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/ips/doh.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/ips/doh.txt) |
| AdGuard Home | [Link (jsDelivr)](https://cdn.jsdelivr.net/gh/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist@latest/adblock/doh-ips.txt)<br>[Link (GitHub Raw)](https://raw.githubusercontent.com/EriusCalrissian/complete-doh-vpn-proxy-bypass-blocklist/main/adblock/doh-ips.txt) |

> [!TIP]
> If you use the IP list in AdGuard Home, it'll block any domain that resolves to a blocked IP. To stop domains from slipping through via IPv6, turn off IPv6 resolution in AdGuard Home:
> `Settings > DNS settings > DNS server configuration > Disable resolving of IPv6 addresses`

> [!TIP]
> **Link (jsDelivr)** is recommended for normal use. Its globally distributed CDN provides fast, reliable downloads, and this repository purges changed list files from the jsDelivr cache after every sync. Use **Link (GitHub Raw)** as a fallback if jsDelivr is unavailable.

## How it works

A [GitHub Action](.github/workflows/sync-hagezi.yml) runs [`scripts/sync.sh`](scripts/sync.sh) three times a day at 00:07, 09:07 and 16:07 UTC, shortly after upstream's own GitHub builds (which land around 23:00, 08:00 and 15:00 UTC). It:

1. downloads the upstream lists (file paths match upstream),
2. resolves `dnsbunker.org`'s IPv4 address over DoH (so the result doesn't depend on the runner's own DNS, which these lists may filter),
3. appends `dnsbunker.org` to the domain lists and its resolved IP to the IP lists, each in that list's format, only if it is missing,
4. for the domain lists, replaces the header with this repository's details, a `Source:` line crediting HaGeZi, and an `Expires: 8 hours` hint matching this mirror's sync cadence (the IP lists ship without a header upstream, so they only get a one-line local-append comment),
5. commits only when list content changed and updates the entry counts above.

| Format | File(s) | Appended as |
| --- | --- | --- |
| Adblock | `adblock/doh*.txt` | `\|\|dnsbunker.org^` |
| DNSMasq | `dnsmasq/doh*.txt` | `local=/dnsbunker.org/` |
| Wildcard Asterisk | `wildcard/doh*.txt` | `*.dnsbunker.org` |
| Wildcard Domains | `wildcard/doh*-onlydomains.txt` | `dnsbunker.org` |
| RPZ | `rpz/doh*.txt` | `dnsbunker.org CNAME .` and `*.dnsbunker.org CNAME .` |
| Plain IP | `ips/doh.txt` | the resolved IP, e.g. `185.250.250.61` |
| Adblock IP | `adblock/doh-ips.txt` | the resolved IP, e.g. `\|\|185.250.250.61^` |

The `Last modified` header (domain lists only) shows this sync's UTC time. The `Expires` header is set to `8 hours`, matching the sync schedule, so tools that honor it refetch in step with when new content can appear. Only the IPv4 address is appended, matching upstream's IPv4-only IP lists.

## Customize

Run the sync locally:

```bash
bash scripts/sync.sh
```

To change the appended domain, the DoH resolver used for the IP lookup, the `Expires` hint, or the mirrored lists, edit `DOMAIN`, `DOH_RESOLVER`, `EXPIRES` and `FILES` at the top of [`scripts/sync.sh`](scripts/sync.sh). If you change `EXPIRES`, update the cron schedule in [`.github/workflows/sync-hagezi.yml`](.github/workflows/sync-hagezi.yml) to match.

<a name="disclaimer"></a>
## License and disclaimer

[GPL-3.0](LICENSE), same as the upstream [HaGeZi](https://github.com/hagezi) lists. As GPL-3.0 requires for modified copies, every domain list header credits HaGeZi as `Source:`, marks the list as modified and dates the change in `Last modified`. The IP lists ship without a header upstream; each carries a one-line comment marking the local `dnsbunker.org` append, and this README and the [upstream repository](https://github.com/hagezi/dns-blocklists) credit HaGeZi as the source.

Provided **as is**, without warranty. Blocking encrypted DNS, VPN and proxy domains can break legitimate services, so keep your own allowlist as needed.
