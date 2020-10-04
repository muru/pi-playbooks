#! /bin/bash
# Niftiest Software – www.niftiestsoftware.com
# Modified version by HTPC Guides – www.htpcguides.com
# https://www.htpcguides.com/force-torrent-traffic-vpn-split-tunnel-debian-8-ubuntu-16-04/

VPNIF="tun0"
VPNTABLE="vpn"
GATEWAYIP=$(ip -4 --json -o addr show "$VPNIF" | jq -r '.[0].addr_info[0].local')
if ! ip rule list | grep -q 0x1
then
	ip rule add from all fwmark 0x1 lookup "$VPNTABLE"
fi
ip route replace default via "$GATEWAYIP" table "$VPNTABLE"
ip route append default via 127.0.0.1 dev lo table "$VPNTABLE"
ip route flush cache

exit 0
