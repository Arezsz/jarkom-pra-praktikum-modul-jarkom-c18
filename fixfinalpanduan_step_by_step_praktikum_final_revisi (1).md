# Panduan Step-by-Step Praktikum Final — Jaringan Komputer (Prefix `192.193` — Kelompok C01)

> **Versi Final Terverifikasi (Simulasi GNS3 Bagian A & Perangkat Fisik Bagian B)**
>
> Seluruh alamat IP (`192.193.0.0/22`), urutan aman static lease DHCP, sintaks OSPF RouterOS v7 (`passive`, `originate-default=if-installed`), solusi bentrok `openssh` Alpine Linux, `index.html` untuk **Kelompok C01**, pilihan skenario laptop (Ubuntu Native vs VM), checklist persiapan per laptop & PC Lab (termasuk Ubuntu `NetworkManager`/`nmcli`), urutan colok kabel fisik & pemetaan port RouterBOARD, penanganan `defconf`, file `.rsc` bersih siap-import, serta catatan anti-panik saat praktikum sudah lengkap di dokumen ini.

> [!WARNING]
> **Nilai Dinamis untuk Praktikum Fisik (Bagian B) Besok**
>
> MAC address `SRV-Yan` pada perangkat fisik/VM Ubuntu **bisa berubah** bergantung pada adapter VM/laptop yang dipakai besok. Jangan langsung menempel MAC dari GNS3 ke RouterBOARD fisik!
>
> | Placeholder | Arti & Cara Cek Saat Praktikum | Nilai / Contoh | 
> | ----- | ----- | ----- | 
> | `<MAC-VM-UBUNTU>` | MAC address interface `SRV-Yan` (VM bridged atau Ethernet fisik Ubuntu, cek `ip -br link` besok) | *(isi saat Bagian B, mis. `08:00:27:ab:cd:ef`)* | 
> | `<MAC-SRV-GNS3>` | MAC address `eth0` `SRV-Yan` di GNS3 *(khusus Bagian A)* | `02:42:31:C8:C6:00` | 
> | `<KODE-KELOMPOK>` | Kode kelompok pada `index.html` | **`Kelompok C01`** *(sudah diisi)* | 
> | `<PASS-SSH>` | Password SSH di `SRV-Yan` untuk uji Policy #2 (`RhodesIsland`) | `jarkom2026` | 

## Daftar Isi

* [1. Ringkasan VLSM & Pemetaan IP (`192.193.0.0/22`)](#1-ringkasan-vlsm--pemetaan-ip-1921930022)
* [2. Bagian A — Simulasi GNS3 (Status & Catatan Perbaikan)](#2-bagian-a--simulasi-gns3-status--catatan-perbaikan)
* [3. Bagian B — Implementasi Fisik RouterBOARD & Server Ubuntu (Sesi 2 Jam)](#3-bagian-b--implementasi-fisik-routerboard--server-ubuntu-sesi-2-jam)
* [4. File `.rsc` Bersih Siap-Import untuk RouterBOARD Fisik](#4-file-rsc-bersih-siap-import-untuk-routerboard-fisik)
* [5. Catatan Penting & Anti-Panik Saat Praktikum Fisik](#5-catatan-penting--anti-panik-saat-praktikum-fisik)
* [6. Lampiran — Reset Bersih GNS3, Matriks Demo & Troubleshooting](#6-lampiran--reset-bersih-gns3-matriks-demo--troubleshooting)

## 1. Ringkasan VLSM & Pemetaan IP (`192.193.0.0/22`)

### 1.1 Tabel Alokasi Subnet

| Segmen | Kebutuhan Host | Prefix / Mask | Network Address | Range Host Usable | Broadcast | Pool DHCP | 
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | 
| **RhodesIsland** | `220` (+1 GW) | `/24` (`255.255.255.0`) | `192.193.0.0/24` | `192.193.0.1` – `192.193.0.254` | `192.193.0.255` | `192.193.0.10-192.193.0.254` | 
| **Ursus** | `150` (+1 GW) | `/24` (`255.255.255.0`) | `192.193.1.0/24` | `192.193.1.1` – `192.193.1.254` | `192.193.1.255` | `192.193.1.10-192.193.1.254` | 
| **Laterano** | `75` (+1 GW) | `/25` (`255.255.255.128`) | `192.193.2.0/25` | `192.193.2.1` – `192.193.2.126` | `192.193.2.127` | `192.193.2.10-192.193.2.126` | 
| **Yan** | `20` (+1 GW) | `/27` (`255.255.255.224`) | `192.193.2.128/27` | `192.193.2.129` – `192.193.2.158` | `192.193.2.159` | `192.193.2.136-192.193.2.158` | 
| **Backbone** | `>= 16` (`2^(3+1)`) | `/27` (`255.255.255.224`) | `192.193.2.160/27` | `192.193.2.161` – `192.193.2.190` | `192.193.2.191` | `-` | 
| **Link R1 - R3** | `2` | `/30` (`255.255.255.252`) | `192.193.2.192/30` | `192.193.2.193` – `192.193.2.194` | `192.193.2.195` | `-` | 
| **Link R2 - R3** | `2` | `/30` (`255.255.255.252`) | `192.193.2.196/30` | `192.193.2.197` – `192.193.2.198` | `192.193.2.199` | `-` | 
| **Link R1 - R2** | `2` | `/30` (`255.255.255.252`) | `192.193.2.200/30` | `192.193.2.201` – `192.193.2.202` | `192.193.2.203` | `-` | 

### 1.2 Pemetaan Port & IP Router

> **Catatan Port Fisik RouterBOARD:** Lubang port berlabel **`1`–`5`** di bodi MikroTik langsung sesuai dengan **`ether1`–`ether5`** di WinBox/CLI (bukan `eth1`–`eth5`). Selalu baca angka tercetak di bodi (jangan menebak dari kiri/kanan), abaikan label `Internet`/`PoE` setelah reset `no-defaults=yes`, dan pastikan port aktif bertanda **`R` (Running)** di `/interface print`.

| Router | `ether1` (Port 1) | `ether2` (Port 2) | `ether3` (Port 3) | `ether4` (Port 4) | `ether5` (Port 5 / Backbone) | 
| ----- | ----- | ----- | ----- | ----- | ----- | 
| **R1** | `192.193.0.1/24` *(RhodesIsland)* | `192.193.2.201/30` *(ke R2 `ether2`)* | `192.193.2.193/30` *(ke R3 `ether3`)* | **DHCP Client** *(NAT1 / WAN ITS)* | `192.193.2.161/27` *(ke Switch)* | 
| **R2** | *(Kosong)* | `192.193.2.202/30` *(ke R1 `ether2`)* | `192.193.2.197/30` *(ke R3 `ether2`)* | `192.193.1.1/24` *(Ursus)* | `192.193.2.162/27` *(ke Switch)* | 
| **R3** | `192.193.2.129/27` *(SRV-Yan `.130`)* | `192.193.2.198/30` *(ke R2 `ether3`)* | `192.193.2.194/30` *(ke R1 `ether3`)* | `192.193.2.1/25` *(Laterano)* | `192.193.2.163/27` *(ke Switch)* | 

* **Static Lease `SRV-Yan`:** `192.193.2.130/27` (Gateway `192.193.2.129`, di luar pool `.136–.158`).
* **Laptop Manajemen #1 (Bagian B):** `192.193.2.164/27` (colok ke `SW-Backbone`, tanpa default gateway).

## 2. Bagian A — Simulasi GNS3 (Status & Catatan Perbaikan)

Seluruh konfigurasi router `R1`, `R2`, `R3` pada GNS3 sudah terverifikasi. Berikut catatan perbaikan penting dari hasil eksekusi aktual:

1. **Urutan Aman Static Lease `SRV-Yan`:**
   Buat `dhcp-yan` dalam status `disabled=yes` dulu, tambahkan static lease `192.193.2.130`, baru aktifkan (`/ip dhcp-server enable dhcp-yan`) agar `SRV-Yan` tidak menyambar IP pool `.158` dan menimbulkan duplikat lease.

2. **Sintaks OSPF RouterOS v7:**
   Gunakan flag **`passive`** saja (bukan `passive=yes`) pada `/routing ospf interface-template`, dan gunakan `originate-default=if-installed` di `R1`.

3. **Bentrok Paket `openssh` di Alpine `netics-pc` (`SRV-Yan`):**
   Jalankan penghapusan paket bawaan sebelum instalasi `openssh`:
   ```sh
   echo "nameserver 8.8.8.8" > /etc/resolv.conf
   apk update
   apk add bind bind-tools nginx curl
   apk del openssh-client openssh-client-default
   apk add openssh
   ```

4. **Script Persistence `/root/boot.sh` di `SRV-Yan` (GNS3):**
   ```sh
   cat > /root/boot.sh << 'EOF'
   #!/bin/sh
   sleep 3
   if ! command -v named >/dev/null 2>&1 || ! command -v nginx >/dev/null 2>&1 || ! command -v sshd >/dev/null 2>&1; then
       echo "nameserver 8.8.8.8" > /etc/resolv.conf
       apk update
       apk del openssh-client openssh-client-default 2>/dev/null
       apk add bind bind-tools nginx openssh curl
   fi
   mkdir -p /var/cache/bind /run/named /var/www/netics /run/nginx /var/log/nginx
   cp /root/index.html /var/www/netics/index.html
   killall named nginx sshd 2>/dev/null
   named -c /etc/bind/named.conf -u root
   nginx
   /usr/sbin/sshd -f /root/sshd_config
   udhcpc -i eth0 -q
   EOF
   chmod +x /root/boot.sh
   grep -qxF 'sh /root/boot.sh &' /root/init.sh 2>/dev/null || echo 'sh /root/boot.sh &' >> /root/init.sh
   chmod +x /root/init.sh
   ```

5. **Penutup Bagian A:** Matikan `R1`, `R2`, `R3` dengan `/system shutdown` (`y`), lalu export GNS3 melalui **File → Export portable project** (`bzip2` level `9`). *(Jika muncul `[Errno 13] Permission denied` di Linux saat export, jalankan `sudo chown -R $USER:$USER <folder-project-gns3>` dan `sudo chmod -R u+rX <folder-project-gns3>`, lalu ulangi export.)*

## 3. Bagian B — Implementasi Fisik RouterBOARD & Server Ubuntu (Sesi 2 Jam)

### 3.1 Pilihan Skenario Laptop (Ubuntu Native vs VM)

Sesuaikan setup kedua laptop dengan skenario yang dipakai saat praktikum:

| Opsi | Laptop #1 (Manajemen `SW-Backbone`) | Laptop #2 (`SRV-Yan` → `R3 ether1`) | Kelebihan Utama | Risiko Utama di Lab | 
| ----- | ----- | ----- | ----- | ----- | 
| **Opsi 1** | **Ubuntu Native** | **Ubuntu Native** | Paling stabil, nol drama *Bridged Adapter*, MAC fisik tidak berubah | Laptop #2 terpasang servis server (`bind9`, `nginx`, `ssh`) dan berpotensi bentrok port `53` dengan servis lokal | 
| **Opsi 2A** *(Rekomendasi)* | **Ubuntu Native** | **VM Ubuntu** | MAC Discovery WinBox lancar di NIC fisik; OS utama Laptop #2 tetap bersih & bisa *snapshot* | Wajib setting *Bridged Adapter* + *Promiscuous Mode* dengan benar di VM Laptop #2 | 
| **Opsi 2B** | **VM** (Ubuntu/Windows) | **Ubuntu Native** | `SRV-Yan` sangat stabil tanpa layer virtualisasi | MAC Discovery WinBox di dalam VM rawan gagal mendeteksi router pasca-reset | 
| **Opsi 3** | **VM** (Ubuntu/Windows) | **VM Ubuntu** | Kedua OS host bersih total & bisa di-*snapshot* sebelum lab | Paling rentan kendala *Bridged* / USB-LAN, terutama saat login MAC ke RouterBOARD | 

#### Detail Penyesuaian Tiap Opsi

* **Opsi 1 — Kedua Laptop Ubuntu Native (Tanpa VM):**
  * **Laptop #1:** Jalankan **WinBox 4 native Linux** (ekstrak & eksekusi binary) atau WinBox 3 via Wine (`wine winbox64.exe`). Pasang IP statis `192.193.2.164/27` via `nmcli`, matikan sementara Wi-Fi, dan nonaktifkan sementara `ufw` jika router tidak muncul di *Neighbors*.
  * **Laptop #2 (`SRV-Yan`):** Gunakan **MAC fisik** port Ethernet / dongle USB-LAN (`ip -br link`) untuk `<MAC-VM-UBUNTU>` di `R3-final.rsc`. Matikan Wi-Fi dan buka port `53`, `80`, `22` di `ufw`.
  * **Waspada bentrok port `53` (khusus Ubuntu Native):** Laptop yang pernah dipakai GNS3/libvirt sering menjalankan `dnsmasq` atau `systemd-resolved`. Cek dengan `sudo ss -tulnp | grep :53`. Jika `bind9` gagal bind, ubah `listen-on { any; };` di `/etc/bind/named.conf.options` menjadi `listen-on { 192.193.2.130; 127.0.0.1; };` lalu restart `named`.
  * **Setelah praktikum selesai:** Matikan servis agar tidak membebani laptop (`sudo systemctl disable --now bind9 nginx ssh`).

* **Opsi 2A — Laptop #1 Ubuntu Native + Laptop #2 VM Ubuntu *(Paling Direkomendasikan)*:**
  * **Laptop #1:** Sama dengan Opsi 1 (WinBox 4 Linux / Wine + profil `nmcli` `192.193.2.164/27`).
  * **Laptop #2 (Host Ubuntu + VM Ubuntu):** Gunakan **1 adapter saja** di VM dengan mode **Bridged Adapter** mengarah tepat ke interface Ethernet fisik/USB-LAN (bukan Wi-Fi), aktifkan **Promiscuous Mode: Allow All**, dan matikan adapter NAT kedua.
  * **Tips khusus Host Ubuntu Laptop #2:** Di **Settings → Network → Wired** milik OS host, ubah tab **IPv4** ke **Disable** (atau **Link-Local Only**) selama praktikum agar host tidak ikut meminta IP DHCP dari `R3` (VM *Bridged* tetap berjalan normal). Ambil MAC address dari **dalam VM** (`ip -br link`).

* **Opsi 2B — Laptop #1 VM + Laptop #2 Ubuntu Native:**
  * **Laptop #1 (VM):** Wajib **Bridged Adapter** ke Ethernet fisik + **Promiscuous Mode: Allow All**, lalu set IP `192.193.2.164/27` di dalam VM.
  * **Laptop #2 (Ubuntu Native):** Ikuti langkah Laptop #2 pada Opsi 1 (waspadai port `53`, matikan Wi-Fi, buka `ufw`).

* **Opsi 3 — Kedua Laptop Pakai VM:**
  * Keduanya wajib **Bridged Adapter** (arah ke Ethernet fisik/USB-LAN masing-masing), **Promiscuous Mode: Allow All**, dan matikan adapter NAT kedua. Pada kedua host Ubuntu, matikan Wi-Fi dan set IPv4 Wired host ke **Disable / Link-Local Only**.
  * **Cadangan wajib untuk Laptop #1:** Tetap simpan binary **WinBox 4 Linux** di OS host Ubuntu Laptop #1 sebagai *fallback*—jika setelah reset `no-defaults=yes` router tidak muncul di tab *Neighbors* dari dalam VM (karena filter broadcast hypervisor/USB-LAN), langsung buka WinBox dari host Ubuntu.

### 3.2 Checklist Persiapan Per Laptop (Sebelum Dicolok ke MikroTik)

#### A. Laptop #1 — Laptop Manajemen (WinBox & `.rsc`)

Lakukan langkah ini **sebelum masuk lab / sebelum mencolok kabel ke `SW-Backbone`**:

1. **Siapkan Aplikasi & File:**
   * Pastikan **WinBox** terbaru sudah terinstal (Windows `.exe`, WinBox 4 Linux, atau via Wine).
   * Pastikan 3 file **`R1-final.rsc`**, **`R2-final.rsc`**, dan **`R3-final.rsc`** (dari Bagian 4) sudah tersimpan di 1 folder rapi dengan format **`UTF-8` tanpa BOM** dan ekstensi asli `.rsc` (bukan `.rsc.txt`).
   * Siapkan dongle **USB-to-LAN** jika laptop tidak punya port RJ45 bawaan.

2. **Atur IP Statis Ethernet ke `192.193.2.164/27` (Tanpa Default Gateway):**
   * **Di Windows:** Tekan `Win + R` → ketik `ncpa.cpl` → klik kanan adapter **Ethernet** → **Properties** → **IPv4** → **Use the following IP address**:
     * IP address: `192.193.2.164`
     * Subnet mask: `255.255.255.224`
     * Default gateway: *(kosongkan)*
     * DNS: *(kosongkan)*
   * **Di Ubuntu Desktop (`NetworkManager` / `01-network-manager-all.yaml`):**
     *(Tidak perlu mengedit `/etc/netplan/`! Cukup buat profil `nmcli` terpisah agar pengaturan LAN bawaan laptop tetap bersih.)*
     ```bash
     # Cek nama interface Ethernet fisikmu dulu (mis. enp0s31f6 / eno1)
     ip -br link

     # Buat & aktifkan profil statis tanpa gateway
     nmcli connection add type ethernet ifname <nama-eth> con-name backbone-lab ipv4.method manual ipv4.addresses 192.193.2.164/27
     nmcli connection up backbone-lab

     # (Opsional) Hapus profil setelah praktikum selesai:
     # nmcli connection delete backbone-lab
     ```
     *Alternatif GUI Ubuntu:* **Settings → Network → Wired** (ikon gerigi) → tab **IPv4** → **Manual** → Address `192.193.2.164`, Netmask `255.255.255.224`, **kosongkan Gateway**, lalu matikan dan nyalakan ulang toggle Wired.

3. **Persiapan WinBox MAC Discovery (Agar RouterBOARD Langsung Muncul di Tab *Neighbors*):**
   * **Matikan Wi-Fi sementara** saat pertama kali scan RouterBOARD (biar broadcast MAC Discovery tidak lari ke Wi-Fi).
   * Jika RouterBOARD tidak muncul di *Neighbors*, matikan sementara **Windows Defender Firewall** (Private/Public) atau `sudo ufw disable` di Linux.

#### B. Laptop #2 — Server Ubuntu (`SRV-Yan`: Native atau VM)

Lakukan poin 1–4 **sebelum masuk lab selagi masih ada internet**:

1. **Install Semua Paket Server di Ubuntu `SRV-Yan` (Pre-Lab):**
   ```bash
   sudo apt update
   sudo apt install -y bind9 bind9utils nginx openssh-server curl
   ```

2. **Pastikan Interface Menggunakan DHCP (Bersih dari IP Statis Lama):**
   * Cek `/etc/netplan/` (`ls /etc/netplan/`):
     * Jika memakai **`systemd-networkd`** (Ubuntu Server), pastikan interface Ethernet diset `dhcp4: true`:
       ```yaml
       network:
         version: 2
         ethernets:
           enp0s3: # sesuaikan dengan `ip -br link`
             dhcp4: true
       ```
     * Jika memakai **`renderer: NetworkManager`** (Ubuntu Desktop), tidak perlu edit Netplan—cukup pastikan Wired berada di mode **Automatic (DHCP)**.

3. **Siapkan Akun & Akses SSH (`PermitRootLogin` / User Ubuntu):**
   * Secara default Ubuntu **menolak login `root` via password**. Pilih salah satu:
     * **Opsi aman (disarankan):** Pakai user biasa Ubuntu (mis. `ubuntu` atau `yan`), tes login lokal `ssh <user>@127.0.0.1` dan pastikan hafal password-nya.
     * **Opsi login `root`:** Jalankan:
       ```bash
       sudo sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
       echo "root:jarkom2026" | sudo chpasswd
       sudo systemctl restart ssh
       ```

4. **Terapkan Konfigurasi `index.html`, BIND9, NGINX, & Firewall UFW** sesuai **Bagian 3.7 & 3.8** sebelum masuk lab agar di lab tinggal colok dan cek.

5. **Pengaturan Sebelum Dicolok ke `R3 ether1`:**
   * Matikan Wi-Fi di OS Host Laptop #2 agar tidak ada rute ganda.
   * Jika memakai **VM**, pastikan setting **Bridged Adapter** (ke Ethernet fisik/USB-LAN), **Promiscuous Mode: Allow All**, dan matikan adapter NAT kedua (lihat Opsi 2A/3 di Bagian 3.1).

#### C. PC Lab / Laptop Client (`RhodesIsland`, `Ursus`, `Laterano`)

Lakukan ini pada **ketiga PC Lab** sebelum pengujian dimulai (karena sering ada sisa IP statis dari kelompok sesi sebelumnya):

1. **Kembalikan Ethernet ke DHCP Otomatis (IP & DNS):**
   * **Di Windows:** `Win + R` → `ncpa.cpl` → klik kanan **Ethernet** → **Properties** → **IPv4** → pilih **Obtain an IP address automatically** dan **Obtain DNS server address automatically** → OK.
   * **Di Ubuntu / Linux (`NetworkManager`):** Pastikan Wired di mode **Automatic (DHCP)** (`ipv4.method auto` dan `ipv4.ignore-auto-dns no`).

2. **Renew Lease & Bersihkan Cache DNS Setelah Router Siap:**
   * **Di Windows (CMD):**
     ```cmd
     ipconfig /release
     ipconfig /renew
     ipconfig /flushdns
     ipconfig /all
     ```
     *Verifikasi:* Cek IP sesuai pool masing-masing segmen, dan `DNS Servers` = **`192.193.2.130`**.
   * **Di Ubuntu / Linux (`NetworkManager`):**
     ```bash
     sudo nmcli device reapply <nama-eth>
     # Jika lease belum berubah setelah pindah port router, paksa putus-sambung:
     # nmcli device disconnect <nama-eth> && nmcli device connect <nama-eth>
     ip -br addr show <nama-eth>
     resolvectl status
     ```

### 3.3 Urutan Colok Kabel Fisik (Total 11 Kabel UTP)

Ikuti urutan 4 tahap ini agar tidak terjadi konflik DHCP/routing sebelum konfigurasi siap:

1. **Tahap 1 — Jalur Backbone & Manajemen (4 Kabel) [Pasang Duluan]:**
   * `R1 ether5` (Port 5) ↔ `SW-Backbone`
   * `R2 ether5` (Port 5) ↔ `SW-Backbone`
   * `R3 ether5` (Port 5) ↔ `SW-Backbone`
   * **Laptop #1 (Manajemen)** ↔ `SW-Backbone`
   * *(Lakukan reset `no-defaults=yes`, pasang Identity & IP `ether5` Backbone, lalu `/import` file `.rsc` ke `R1` dan `R2` terlebih dahulu.)*

2. **Tahap 2 — Link Antar-Router & `SRV-Yan` (4 Kabel):**
   * `R1 ether2` ↔ `R2 ether2`
   * `R2 ether3` ↔ `R3 ether2`
   * `R1 ether3` ↔ `R3 ether3`
   * **Laptop #2 (`SRV-Yan`)** ↔ `R3 ether1`
   * *(Cek MAC `ip -br link` di Ubuntu `SRV-Yan`, masukkan ke `R3-final.rsc`, lalu `/import` ke `R3` dan verifikasi `SRV-Yan` dapat `192.193.2.130/27`.)*

3. **Tahap 3 — PC Lab Client (3 Kabel):**
   * **PC RhodesIsland** ↔ `R1 ether1`
   * **PC Ursus** ↔ `R2 ether4`
   * **PC Laterano** ↔ `R3 ether4`

4. **Tahap 4 — Koneksi Internet WAN ITS (1 Kabel) [Pasang Paling Terakhir]:**
   * **Port WAN Lab ITS** ↔ `R1 ether4`
   * *(Verifikasi `dhcp-client` di `R1` berstatus `bound`, lalu uji `ping 8.8.8.8` dari `R1`, `RhodesIsland`, dan `Laterano`.)*

### 3.4 Alur Waktu Sesi 2 Jam

* `00:00–00:15`: Pasang kabel **Tahap 1**, cek stiker MAC RouterBOARD, bersihkan `defconf` / reset `no-defaults=yes` pada `R1`, `R2`, `R3`.
* `00:15–00:35`: Set IP `ether5` Backbone (`R1–R3`), pasang kabel **Tahap 2**, cek MAC Ubuntu `SRV-Yan` (`ip -br link`), import `.rsc` ke `R1`, `R2`, `R3`.
* `00:35–01:00`: Verifikasi `SRV-Yan` dapat `192.193.2.130`, cek BIND9/NGINX/SSH, pasang kabel **Tahap 3** & **Tahap 4** (WAN ITS).
* `01:00–01:30`: Renew DHCP semua PC Lab (`RhodesIsland`, `Ursus`, `Laterano`), uji semua 10 item demo.
* `01:30–02:00`: Buffer troubleshooting & siap penilaian 30 menit.

### 3.5 Reset RouterBOARD (Hapus `defconf`) & Setup Backbone

> [!IMPORTANT]
> **Wajib Hapus Konfigurasi Bawaan Pabrik (`defconf`)!**
>
> Saat pertama kali login ke RouterBOARD fisik, WinBox sering menampilkan popup **RouterOS Default Configuration** (yang membuat `bridge` `192.168.88.1/24`, mengunci `ether1` sebagai WAN, serta menyalakan firewall `fasttrack`/`drop` bawaan). **JANGAN klik OK!**
>
> * **Cara 1 (Tercepat):** Klik tombol **`Remove Configuration`** pada popup tersebut.
> * **Cara 2 (Paling Bersih — disarankan):** Buka **New Terminal** lalu jalankan `/system reset-configuration no-defaults=yes`.

1. Pastikan kabel **Tahap 1** sudah terpasang dan Laptop #1 memakai IP `192.193.2.164/27`.
2. Login ke tiap RouterBOARD lewat **WinBox (MAC Address)**, buka **New Terminal**, lalu reset bersih:
   ```mikrotik
   /system reset-configuration no-defaults=yes
   ```
3. Setelah reboot (±30–60 detik), login ulang via **MAC Address** (`admin`, password kosong — klik *Cancel* jika diminta ganti password). Pastikan `/interface bridge print` dan `/ip firewall filter print` kosong, lalu pasang Identity + IP `ether5` Backbone:
   ```mikrotik
   # R1
   /system identity set name=R1
   /ip address add address=192.193.2.161/27 interface=ether5 comment="Backbone"

   # R2
   /system identity set name=R2
   /ip address add address=192.193.2.162/27 interface=ether5 comment="Backbone"

   # R3
   /system identity set name=R3
   /ip address add address=192.193.2.163/27 interface=ether5 comment="Backbone"
   ```
4. Uji `ping 192.193.2.161`, `.162`, `.163` dari Laptop #1, lalu login WinBox via **IP Backbone**.

### 3.6 Cek MAC `SRV-Yan` & Perbarui Lease

1. Setelah Laptop #2 dicolok ke **`R3 ether1`**, cek MAC address aktual interface Ethernet `SRV-Yan` (di dalam VM jika pakai VM, atau di host jika Ubuntu native):
   ```bash
   ip -br link
   ```
   Catat MAC address tersebut (`<MAC-VM-UBUNTU>`), lalu masukkan ke **`R3-final.rsc`** sebelum di-import ke `R3` (lihat Bagian 4).

2. Setelah `R3` selesai di-import, perbarui DHCP di `SRV-Yan`:
   ```bash
   # Jika memakai systemd-networkd (Ubuntu Server):
   sudo netplan apply

   # Jika memakai NetworkManager (Ubuntu Desktop):
   sudo nmcli device reapply <nama-eth>
   # atau: nmcli device disconnect <nama-eth> && nmcli device connect <nama-eth>

   ip -br addr
   ```
   Pastikan mendapat **`192.193.2.130/27`**.

> [!TIP]
> **Cara Cepat Ganti MAC Static Lease di `R3` Kalau MAC `SRV-Yan` Berubah Mendadak**
>
> Tidak perlu reset atau import ulang `R3`! Cukup jalankan di Terminal `R3`:
> ```mikrotik
> /ip dhcp-server lease remove [find server=dhcp-yan dynamic=yes]
> /ip dhcp-server lease set [find address=192.193.2.130] mac-address=<MAC-BARU>
> ```
> Lalu perbarui DHCP di `SRV-Yan` (`sudo netplan apply` / `nmcli`).

### 3.7 Buat Halaman Web `index.html` (`Kelompok C01`) via CLI

Copy-paste langsung ke terminal Ubuntu **`SRV-Yan`**:

```bash
sudo mkdir -p /var/www/netics

sudo tee /var/www/netics/index.html > /dev/null << 'EOF'
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>www.netics.org</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: Arial, sans-serif;
            background: #f1f5f9;
            color: #1e293b;
        }
        .container {
            max-width: 600px;
            margin: 20px;
            padding: 45px 35px;
            text-align: center;
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
        }
        h1 { margin-bottom: 15px; color: #2563eb; font-size: 2rem; }
        p { color: #64748b; line-height: 1.7; }
        .message { margin: 25px 0; font-size: 1.1rem; color: #334155; }
        .footer {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #e2e8f0;
            font-size: 0.9rem;
        }
        .highlight { font-weight: bold; color: #2563eb; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Selamat! 🎉🎉</h1>
        <p class="message">
            Sudah berhasil menamatkan
            <span class="highlight">Praktikum Jarkom</span>!
        </p>
        <div class="footer">
            <p>
                Hosted on <span class="highlight">SRV-Yan</span><br>
                <span class="highlight">Kelompok C01</span>
            </p>
        </div>
    </div>
</body>
</html>
EOF
```

### 3.8 Konfigurasi BIND9, NGINX, SSH & UFW via CLI (Full Terminal)

Copy-paste langsung ke terminal Ubuntu **`SRV-Yan`**:

```bash
# ==================== 1. BIND9 (DNS Authoritative + Forwarder) ====================
sudo tee /etc/bind/named.conf.options > /dev/null << 'EOF'
options {
    directory "/var/cache/bind";
    listen-on { any; };
    listen-on-v6 { none; };
    allow-query { any; };
    recursion yes;
    allow-recursion { any; };
    forwarders { 1.1.1.1; 8.8.8.8; };
    dnssec-validation no;
};
EOF

sudo tee /etc/bind/named.conf.local > /dev/null << 'EOF'
zone "netics.org" {
    type master;
    file "/etc/bind/db.netics.org";
};
EOF

sudo tee /etc/bind/db.netics.org > /dev/null << 'EOF'
$TTL    86400
@       IN      SOA     ns1.netics.org. admin.netics.org. (
                              2026120801 ; Serial
                              3600       ; Refresh
                              1800       ; Retry
                              604800     ; Expire
                              86400 )    ; Negative Cache TTL
;
@       IN      NS      ns1.netics.org.
@       IN      A       192.193.2.130
ns1     IN      A       192.193.2.130
www     IN      A       192.193.2.130
EOF

sudo named-checkconf
sudo named-checkzone netics.org /etc/bind/db.netics.org
sudo systemctl enable --now named 2>/dev/null || sudo systemctl enable --now bind9
sudo systemctl restart named 2>/dev/null || sudo systemctl restart bind9

# ==================== 2. NGINX (Web Server www.netics.org) ====================
sudo tee /etc/nginx/sites-available/netics.org > /dev/null << 'EOF'
server {
    listen 80 default_server;
    server_name www.netics.org netics.org _;
    root /var/www/netics;
    index index.html;
    location / { try_files $uri $uri/ =404; }
}
EOF

sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf /etc/nginx/sites-available/netics.org /etc/nginx/sites-enabled/netics.org
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl restart nginx

# ==================== 3. OpenSSH & Firewall UFW ====================
sudo systemctl enable --now ssh
sudo ufw allow 53
sudo ufw allow 80/tcp
sudo ufw allow 22/tcp

# ==================== 4. Verifikasi Lokal ====================
sudo systemctl --no-pager status named nginx ssh | grep -E "●|Active:"
nslookup www.netics.org 127.0.0.1
curl -s http://127.0.0.1 | grep -E "Selamat|Kelompok C01"
```

## 4. File `.rsc` Bersih Siap-Import untuk RouterBOARD Fisik

> [!IMPORTANT]
> **Cara Simpan File `.rsc` di Text Editor:**
>
> 1. Salin masing-masing blok di bawah ke Notepad / VS Code.
> 2. Simpan sebagai `R1-final.rsc`, `R2-final.rsc`, dan `R3-final.rsc` dengan **Save as type: `All Files (*.*)`** dan encoding **`UTF-8` (tanpa BOM)**.
> 3. **Khusus `R3-final.rsc`:** Ganti `<MAC-VM-UBUNTU>` dengan MAC aktual `SRV-Yan` besok sebelum di-import!
> 4. Drag-and-drop ke menu **Files** di WinBox (setelah `ether5` Backbone dipasang di Langkah 3.5), lalu jalankan `/import file-name=R1-final.rsc` (ulangi untuk `R2` dan `R3`).
> 5. *(File `.rsc` ini sudah dibersihkan dari `/interface ethernet` khusus CHR dan tidak mengulang IP `ether5` agar tidak error saat `/import`.)*

### 4.1 `R1-final.rsc`

```mikrotik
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
```

### 4.2 `R2-final.rsc`

```mikrotik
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
```

### 4.3 `R3-final.rsc` *(Ganti `<MAC-VM-UBUNTU>` Sebelum Import!)*

```mikrotik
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
```

## 5. Catatan Penting & Anti-Panik Saat Praktikum Fisik

### 5.1 Tips Fisik RouterBOARD & WinBox

* **Jangan salah baca stiker MAC di bawah RouterBOARD:** Kalau ada 2 MAC address di stiker, **MAC bagian atas** adalah MAC Ethernet, sedangkan yang bawah untuk Wi-Fi.
* **Cek angka port di bodi & flag `R` di WinBox:** Port `1–5` di bodi = `ether1`–`ether5`. Jika ragu kabel masuk ke port mana, buka **Interfaces** (`/interface print`) — port yang terhubung ke perangkat aktif akan langsung menampilkan flag **`R` (Running)** (lebih akurat daripada lampu LED casing).
* **Tunggu ±30–60 detik setelah reset (`no-defaults=yes`):** WinBox memang akan otomatis putus. Buka tab **Neighbors** → klik **Refresh** → klik **MAC Address** (bukan IP) → login `admin` tanpa password. Jika muncul pop-up minta ganti password, klik **Cancel** (atau `Ctrl+C` di terminal).
* **Kalau SSH dari Linux ke RouterBOARD ditolak (`no matching host key type`):** Tambahkan opsi algoritma RSA:
  ```bash
  ssh -o HostKeyAlgorithms=ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa admin@192.193.2.161
  ```
* **Kalau `/import .rsc` berhenti di tengah jalan:** Jangan panik! Baca baris terakhir sebelum pesan merah—biasanya karena ada IP atau nama rule yang sudah terlanjur ada. Hapus bagian yang duplikat (misal `/ip firewall filter remove [find]`) atau reset lagi `no-defaults=yes`, lalu ulangi import.
* **Jangan pernah me-load file `.backup` dari GNS3 ke RouterBOARD fisik!** File `.backup` khusus hardware CHR dan bisa mengacaukan interface fisik RouterBOARD. Selalu pakai `.rsc`.

### 5.2 Tips PC Lab (`RhodesIsland`, `Ursus`, `Laterano`) & Server Ubuntu

* **Browser di PC Lab kadang nge-cache halaman lama / memaksa HTTPS:** Saat membuka `www.netics.org`, ketik lengkap **`http://www.netics.org`** (jangan `https://`), atau buka di **Incognito / Private Window** (atau uji cepat lewat `curl http://www.netics.org`).
* **Kalau Server Ubuntu (`SRV-Yan`) tidak merespons DNS/HTTP/SSH dari luar:**
  1. Cek `ip -br addr` → pastikan `192.193.2.130/27` aktif dan tidak ada adapter NAT kedua.
  2. Cek `sudo ufw status` → jika `active`, jalankan `sudo ufw disable` sementara atau allow port `53`, `80/tcp`, `22/tcp`.
  3. Cek status service: `sudo systemctl status named nginx ssh --no-pager`.

### 5.3 Cara Baca Hasil Uji Saat Demo ke Asisten

* **Trafik yang di-DROP memang akan terlihat *hang* / *timeout* (diam saja):** Saat asisten meminta uji `ssh` dari `Ursus` atau `Laterano` ke `192.193.2.130` (atau `ping` dari `Ursus` ke `RhodesIsland`/`8.8.8.8`), terminal akan diam beberapa detik tanpa balasan—**itu tanda firewall bekerja dengan benar!** Tekan `Ctrl+C`, lalu langsung tunjukkan bukti di WinBox `R2`/`R3`:
  ```mikrotik
  /ip firewall filter print stats
  /log print where message~"DROP-"
  ```
* **Saat uji SSH dari `RhodesIsland` ke `SRV-Yan`:** Begitu muncul pertanyaan `Are you sure you want to continue connecting (yes/no)?` atau prompt password, itu sudah membuktikan Policy #2 **BERHASIL** (ketik `yes` lalu masukkan password user Ubuntu).
* **Cek cepat tanpa static route:** Jika asisten mengecek `/ip route print where static`, hasilnya **wajib kosong**; semua rute jauh harus bertanda **`DAo`** (OSPF).

## 6. Lampiran — Reset Bersih GNS3, Matriks Demo & Troubleshooting

### 6.1 Cara Reset Bersih Node GNS3 (Jika Perlu Mengulang)

* **Router (`R1`, `R2`, `R3`):** `/system reset-configuration no-defaults=yes` → `y`.
* **`SRV-Yan` (`netics-pc`):**
  ```sh
  rm -rf /etc/bind/* /etc/nginx/http.d/default.conf /var/www/netics
  rm -f /root/index.html /root/sshd_config /root/ssh_host_* /root/boot.sh /root/init.sh
  echo "" > /etc/resolv.conf
  printf "auto eth0\niface eth0 inet dhcp\n" > /etc/network/interfaces
  ```
* **Client (`RhodesIsland`, `Ursus`, `Laterano`):** `echo "" > /etc/resolv.conf`, lalu **Stop → Start** semua node `netics-pc`.

### 6.2 Matriks Verifikasi & Demo Penilaian Asisten

| No | Item Uji | Target Hasil | 
| ----- | ----- | ----- | 
| 1 | Backbone (`192.193.2.161–.163`) | Laptop #1 (`192.193.2.164`) bisa ping & WinBox ke `R1`, `R2`, `R3` | 
| 2 | DHCP & Static Lease | `SRV-Yan` = `192.193.2.130/27` (static bound); PC Lab sesuai pool | 
| 3 | OSPF | `/ip route print where static` kosong; semua neighbor `Full`; LAN & `ether5` `passive` | 
| 4 | WAN ITS & NAT | `R1 ether4` bound; `RhodesIsland` & `Laterano` bisa `ping 8.8.8.8` & `nslookup google.com` | 
| 5 | DNS & Web (`netics.org`) | Semua PC Lab resolve `www.netics.org` → `192.193.2.130` dan tampil halaman **Kelompok C01** | 
| 6 | Policy #1 (Semua → `SRV-Yan`) | `Ursus` & `Laterano` bisa DNS, HTTP, ICMP ke `192.193.2.130` | 
| 7 | Policy #2 & #3 (SSH → `SRV-Yan`) | `RhodesIsland` **BERHASIL** SSH; `Ursus` & `Laterano` **DROP** | 
| 8 | Policy #4 (`Ursus` → non-`SRV-Yan`) | `Ursus` ping `RhodesIsland`, `Laterano`, `8.8.8.8` → semua **DROP** | 
| 9 | Policy #5 (`Rhodes`/`Laterano` → `Ursus`) | `RhodesIsland` & `Laterano` ping `Ursus` → **BERHASIL** | 
| 10 | Counter & Log Firewall | `/log print where message~"DROP-"` di `R2` (`DROP-URSUS:`) & `R3` (`DROP-SRVYAN:`) | 

### 6.3 Troubleshooting Cepat

| Gejala | Penyebab | Solusi | 
| ----- | ----- | ----- | 
| `SRV-Yan` dapat IP `.158` (bukan `.130`) | MAC berubah / duplikat lease | Hapus lease dinamis & update MAC di `R3`: `/ip dhcp-server lease set [find address=192.193.2.130] mac-address=<MAC-BARU>`, lalu `sudo netplan apply` / `nmcli` | 
| `dhcp-client` `ether4` status `stopped` | Kabel WAN/NAT belum tersambung (`ether4` belum `R`) | Cek colokan kabel di `R1 ether4` dan `/interface print` | 
| Error `expected end of command` di OSPF | Menulis `passive=yes` | Gunakan `passive` saja tanpa `=yes` | 
| `apk add openssh` bentrok di Alpine | Konflik `openssh-client-default` bawaan | Jalankan `apk del openssh-client openssh-client-default && apk add openssh` | 
| `bind9` gagal jalan di Ubuntu Native | Port `53` dipakai `dnsmasq` / `systemd-resolved` | Cek `sudo ss -tulnp | grep :53`, ubah `listen-on { 192.193.2.130; 127.0.0.1; };` di `named.conf.options` | 
| OSPF neighbor tidak `Full` di RouterBOARD | Sisa rule `chain=input` / `defconf` bawaan | Reset `no-defaults=yes` (atau klik *Remove Configuration*), pastikan firewall `defconf` hilang | 
| Lampu LED port RouterBOARD mati | Bug LED RouterOS | `/system leds add interface=ether1 leds=led1 type=interface-activity` (s.d. `ether5`) | 