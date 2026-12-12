# R2-final.rsc - Praktikum Jarkom Kelompok C01 (RouterBOARD Fisik)
# Pastikan router sudah di-reset (no-defaults=yes) dan IP ether5 Backbone (192.193.2.162/27) sudah terpasang.

/ip dhcp-client remove [find]
/ip address
add address=192.193.2.202/30 interface=ether2 comment="Link R1-R2"
add address=192.193.2.197/30 interface=ether3 comment="Link R2-R3"
add address=192.193.1.1/24 interface=ether4 comment="LAN Ursus"

/ip pool add name=pool-ursus ranges=192.193.1.10-192.193.1.254
/ip dhcp-server add name=dhcp-ursus interface=ether4 address-pool=pool-ursus lease-time=1h disabled=no
/ip dhcp-server network add address=192.193.1.0/24 gateway=192.193.1.1 dns-server=192.193.2.130 comment="LAN Ursus"

/routing ospf instance add name=ospf1 version=2 router-id=2.2.2.2
/routing ospf area add name=backbone area-id=0.0.0.0 instance=ospf1
/routing ospf interface-template
add area=backbone interfaces=ether2 type=ptp comment="Link R1-R2"
add area=backbone interfaces=ether3 type=ptp comment="Link R2-R3"
add area=backbone interfaces=ether4 passive comment="LAN Ursus"
add area=backbone interfaces=ether5 passive comment="Backbone"

/ip firewall filter
add chain=forward connection-state=established,related action=accept comment="F: established,related"
add chain=forward connection-state=invalid action=drop comment="F: invalid"
add chain=forward src-address=192.193.0.0/24 dst-address=192.193.1.0/24 action=accept comment="F: Policy 5 RhodesIsland ke Ursus"
add chain=forward src-address=192.193.2.0/25 dst-address=192.193.1.0/24 action=accept comment="F: Policy 5 Laterano ke Ursus"
add chain=forward in-interface=ether4 dst-address=192.193.2.130 protocol=udp dst-port=53 action=accept comment="F: Ursus ke SRV-Yan DNS UDP"
add chain=forward in-interface=ether4 dst-address=192.193.2.130 protocol=tcp dst-port=53,80 action=accept comment="F: Ursus ke SRV-Yan DNS TCP & HTTP"
add chain=forward in-interface=ether4 dst-address=192.193.2.130 protocol=icmp action=accept comment="F: Ursus ke SRV-Yan ICMP"
add chain=forward in-interface=ether4 action=drop log=yes log-prefix="DROP-URSUS: " comment="F: Drop trafik lain dari Ursus"
