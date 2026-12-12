# R3-final.rsc - Praktikum Jarkom Kelompok C01 (RouterBOARD Fisik)
# PENTING: Ganti <MAC-VM-UBUNTU> di bawah dengan MAC aktual SRV-Yan (cek `ip -br link`) sebelum /import!
# Pastikan router sudah di-reset (no-defaults=yes) dan IP ether5 Backbone (192.193.2.163/27) sudah terpasang.

/ip dhcp-client remove [find]
/ip address
add address=192.193.2.129/27 interface=ether1 comment="LAN SRV-Yan"
add address=192.193.2.198/30 interface=ether2 comment="Link R2-R3"
add address=192.193.2.194/30 interface=ether3 comment="Link R1-R3"
add address=192.193.2.1/25 interface=ether4 comment="LAN Laterano"

/ip pool add name=pool-laterano ranges=192.193.2.10-192.193.2.126
/ip dhcp-server add name=dhcp-laterano interface=ether4 address-pool=pool-laterano lease-time=1h disabled=no
/ip dhcp-server network add address=192.193.2.0/25 gateway=192.193.2.1 dns-server=192.193.2.130 comment="LAN Laterano"

/ip pool add name=pool-yan ranges=192.193.2.136-192.193.2.158
/ip dhcp-server add name=dhcp-yan interface=ether1 address-pool=pool-yan lease-time=1h disabled=yes
/ip dhcp-server network add address=192.193.2.128/27 gateway=192.193.2.129 dns-server=192.193.2.130 comment="LAN Yan"
/ip dhcp-server lease add server=dhcp-yan address=192.193.2.130 mac-address=<MAC-VM-UBUNTU> comment="Static Lease SRV-Yan"
/ip dhcp-server enable dhcp-yan

/routing ospf instance add name=ospf1 version=2 router-id=3.3.3.3
/routing ospf area add name=backbone area-id=0.0.0.0 instance=ospf1
/routing ospf interface-template
add area=backbone interfaces=ether2 type=ptp comment="Link R2-R3"
add area=backbone interfaces=ether3 type=ptp comment="Link R1-R3"
add area=backbone interfaces=ether1 passive comment="LAN SRV-Yan"
add area=backbone interfaces=ether4 passive comment="LAN Laterano"
add area=backbone interfaces=ether5 passive comment="Backbone"

/ip firewall filter
add chain=forward connection-state=established,related action=accept comment="F: established,related"
add chain=forward connection-state=invalid action=drop comment="F: invalid"
add chain=forward dst-address=192.193.2.130 protocol=udp dst-port=53 action=accept comment="F: SRV-Yan DNS UDP"
add chain=forward dst-address=192.193.2.130 protocol=tcp dst-port=53,80 action=accept comment="F: SRV-Yan DNS TCP & HTTP"
add chain=forward dst-address=192.193.2.130 protocol=icmp action=accept comment="F: SRV-Yan ICMP"
add chain=forward src-address=192.193.0.0/24 dst-address=192.193.2.130 protocol=tcp dst-port=22 action=accept comment="F: SRV-Yan SSH dari RhodesIsland"
add chain=forward dst-address=192.193.2.130 action=drop log=yes log-prefix="DROP-SRVYAN: " comment="F: Drop layanan lain ke SRV-Yan"
