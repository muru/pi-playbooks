#! /bin/bash
# Niftiest Software – www.niftiestsoftware.com
# Modified version by HTPC Guides – www.htpcguides.com
# https://www.htpcguides.com/force-torrent-traffic-vpn-split-tunnel-debian-8-ubuntu-16-04/

export INTERFACE="tun0"
VPNUSERS=(
	deluge
	transmission
)
export NETIF="eth0"
export LOCALIP="$(ip -4 --json -o addr show "$NETIF" | jq -r '.[0].addr_info[0].local')"

# flushes all the iptables rules, if you have other rules to use then add them into the script
iptables -F -t nat
iptables -F -t mangle
iptables -F -t filter

# mark packets from $VPNUSER
iptables -t mangle -A OUTPUT -j CONNMARK --restore-mark
for VPNUSER in "${VPNUSERS[@]}"
do
	iptables -t mangle -A OUTPUT ! --dest "$LOCALIP" -m owner --uid-owner "$VPNUSER" -j MARK --set-mark 0x1
	iptables -t mangle -A OUTPUT --dest "$LOCALIP" -p udp --dport 53 -m owner --uid-owner "$VPNUSER" -j MARK --set-mark 0x1
	iptables -t mangle -A OUTPUT --dest "$LOCALIP" -p tcp --dport 53 -m owner --uid-owner "$VPNUSER" -j MARK --set-mark 0x1
	iptables -t mangle -A OUTPUT ! --src "$LOCALIP" -j MARK --set-mark 0x1
done
iptables -t mangle -A OUTPUT -j CONNMARK --save-mark

# allow responses
iptables -A INPUT -i "$INTERFACE" -m conntrack --ctstate ESTABLISHED -j ACCEPT

# block everything incoming on $INTERFACE to prevent accidental exposing of ports
iptables -A INPUT -i "$INTERFACE" -j REJECT

# let $VPNUSER access lo and $INTERFACE
for VPNUSER in "${VPNUSERS[@]}"
do
	iptables -A OUTPUT -o lo -m owner --uid-owner "$VPNUSER" -j ACCEPT
	iptables -A OUTPUT -o "$INTERFACE" -m owner --uid-owner "$VPNUSER" -j ACCEPT
done

# all packets on $INTERFACE needs to be masqueraded
iptables -t nat -A POSTROUTING -o "$INTERFACE" -j MASQUERADE

# reject connections from predator IP going over $NETIF
iptables -A OUTPUT ! --src "$LOCALIP" -o "$NETIF" -j REJECT

# Start routing script
/etc/openvpn/routing.sh

exit 0
