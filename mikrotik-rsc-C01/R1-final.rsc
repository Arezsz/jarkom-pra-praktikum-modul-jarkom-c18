
/ip dhcp-client remove [find]
/interface list add name=WAN
/interface list member add list=WAN interface=ether4

/ip address
add address=192.193.0.1/24 interface=ether1 comment="LAN RhodesIsland"
add address=192.193.2.201/30 interface=ether2 comment="Link R1-R2"
add address=192.193.2.193/30 interface=ether3 comment="Link R1-R3"

/ip pool add name=pool-rhodes ranges=192.193.0.10-192.193.0.254
/ip dhcp-server add name=dhcp-rhodes interface=ether1 address-pool=pool-rhodes lease-time=1h disabled=no
/ip dhcp-server network add address=192.193.0.0/24 gateway=192.193.0.1 dns-server=192.193.2.130 comment="LAN RhodesIsland"

/routing ospf instance add name=ospf1 version=2 router-id=1.1.1.1 originate-default=if-installed
/routing ospf area add name=backbone area-id=0.0.0.0 instance=ospf1
/routing ospf interface-template
add area=backbone interfaces=ether2 type=ptp comment="Link R1-R2"
add area=backbone interfaces=ether3 type=ptp comment="Link R1-R3"
add area=backbone interfaces=ether1 passive comment="LAN RhodesIsland"
add area=backbone interfaces=ether5 passive comment="Backbone"

/ip dhcp-client add interface=ether4 add-default-route=yes use-peer-dns=yes disabled=no
/ip firewall nat add chain=srcnat out-interface-list=WAN action=masquerade comment="NAT WAN ITS"

/ip firewall filter
add chain=forward connection-state=established,related action=accept comment="F: established,related"
add chain=forward connection-state=invalid action=drop comment="F: invalid"
