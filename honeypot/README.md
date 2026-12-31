# honeypot

Two small programs around a central honeypot ban service ("hp-band"):

| Program | What it does |
|---|---|
| `hp-sensor` | listens on decoy TCP ports (IPv4 and IPv6), closes every connection at once and reports its source to the ban service. C, needs only libcurl |
| `hp-enforcer` | follows the ban list (long polling: a new ban is in force about a second later) and drops the listed sources in its own table `inet honeypot` (prerouting, priority raw), so a reload of the firewall leaves it alone. Shell, needs `nft` and `curl` |

They are independent of each other. Both run on OpenWrt, as packages of the same
names, and on Debian. Both do nothing until they are configured.

## OpenWrt

```sh
apk add hp-sensor hp-enforcer
uci set hp-sensor.main.site='site1'
uci set hp-sensor.main.url='http://ban.example.net:8080/hit'   # empty: syslog only
uci set hp-sensor.main.token='…'
uci set hp-sensor.main.enabled='1'
uci set hp-enforcer.main.url='http://ban.example.net:8080/banned.nft'
uci set hp-enforcer.main.token='…'
uci set hp-enforcer.main.action='count'   # trial run; 'drop' enforces
uci set hp-enforcer.main.enabled='1'
uci commit
/etc/init.d/hp-sensor restart; /etc/init.d/hp-enforcer restart
logread -e hp-; hp-enforcer status
```

## Debian, ban service, source

Everything else is in
[ddimension/honeypot-autoban](https://github.com/ddimension/honeypot-autoban):
the source, the ban service `hp-band`, a container image and the Debian packages
(`apt install hp-sensor hp-enforcer hp-band` from
[debian_repository](https://github.com/ddimension/debian_repository)).

## hp-sensor

- It **opens nothing in the firewall**. Allow the decoy ports from outside
  yourself, or redirect them to the sensor.
- Every connection counts as hostile. Do not use a port of a real service, and
  put your own networks on the ban service's allowlist first.
- A port that is already in use is logged as `bind_error` and skipped.
- On OpenWrt it runs jailed (`procd-ujail`) as user `hp-sensor`, on Debian as a
  dynamic user; both with `CAP_NET_BIND_SERVICE` only. Without ujail it is root.
- If the ban service is down, up to 256 reports wait and are repeated every 10
  seconds.
- A report is a POST of `{"src_ip","dport","site","ts"}` with the header
  `X-HP-Token`.

### A port that is taken on this device

Port 22 usually belongs to the device's own SSH server. Let the sensor listen
elsewhere (`PORT:LISTEN`) and redirect the port from outside; it still reports
port 22. On OpenWrt:

```sh
uci add_list hp-sensor.main.port='22:10022'
uci batch <<-EOT
	set firewall.hp_ssh=redirect
	set firewall.hp_ssh.name='honeypot-ssh'
	set firewall.hp_ssh.src='wan'
	set firewall.hp_ssh.family='any'
	set firewall.hp_ssh.proto='tcp'
	set firewall.hp_ssh.src_dport='22'
	set firewall.hp_ssh.dest_port='10022'
	set firewall.hp_ssh.target='DNAT'
EOT
uci commit
/etc/init.d/hp-sensor restart; /etc/init.d/firewall reload
```

On Debian `HP_PORTS=…,22:10022` and a rule like
`iifname "eth0" tcp dport 22 redirect to :10022` in a `nat` prerouting chain.

The redirect comes before the input rules, so **SSH from outside ends in the
honeypot, for administrators too**. Exclude their addresses in the rule.

### Own networks

With `report_local` (default on) the sensor tells the ban service which networks
are its own, at start, on every change and every 10 minutes:

- every IPv6 prefix delegated to this device, as a whole,
- the network of each interface; of an interface with a default route only the
  device's own address, because its neighbours are strangers,
- every `local_net`.

The new list replaces the old one. It is a POST to the same `url`:
`{"site":"…","local_nets":["…"]}`; a service that does not know it answers 400,
which is logged and does no harm. Without any port the sensor only reports its
networks, for a firewall whose decoy ports live on another host.

On OpenWrt netifd knows all this. On Debian `hp-local-nets.timer` looks every
minute; it finds delegated prefixes that systemd-networkd or dhcpcd hold with an
`unreachable` route of protocol `dhcp`, list others in `HP_LOCAL_NETS`.

## hp-enforcer

- `allow` holds sources that are never dropped here. Private ranges are preset;
  **add your own management networks** before you enforce.
- The answer is never run as an nft script. Only addresses with a timeout are
  taken from it, IPv4 /16 or longer and IPv6 /32 or longer. They must not
  overlap, or nftables refuses the list and the previous one stays.
- If the service is down, the last list stays and its entries time out.
- HA pair: run it on both nodes, each one follows the list for itself.
- It replaces any hand-made setup that uses the table `inet honeypot`. Remove
  that one first, or the two overwrite each other.

The answer must contain these lines (others are ignored):

```
flush set inet honeypot honeypot_banned
add element inet honeypot honeypot_banned { 192.0.2.1 timeout 3600s, … }
add element inet honeypot honeypot_banned6 { 2001:db8:1::/48 timeout 3600s, … }
```

## https

Both take an `https://` url and check certificate and host name, against the
system's CAs or, for a private CA, against `ca_file`. `no_validate` accepts any
certificate: the connection is then encrypted, but whoever sits in between can
read the token and forge the ban list. Prefer `ca_file`.

## UCI options and configuration keys

| UCI | Key | |
|---|---|---|
| `url` | `HP_BAND_URL` | |
| `token` | `HP_BAND_TOKEN` | |
| `ca_file` | `HP_CA_FILE` | |
| `no_validate` | `HP_NO_VALIDATE` | |
| `site`, `list port` | `HP_SITE`, `HP_PORTS` | sensor |
| `report_local`, `list local_net` | `HP_REPORT_LOCAL`, `HP_LOCAL_NETS` | sensor |
| `interval`, `action`, `list allow` | `HP_INTERVAL`, `HP_ACTION`, `HP_ALLOW` | enforcer |

The files hold the token and have mode 0600. On OpenWrt they are conffiles, so
sysupgrade keeps them.
