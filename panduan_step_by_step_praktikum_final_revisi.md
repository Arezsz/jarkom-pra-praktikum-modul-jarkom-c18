# Panduan Step-by-Step Praktikum Final — Jaringan Komputer (Prefix `192.193`)

> **Implementasi Simulasi GNS3 (Bagian A) & Perangkat Fisik RouterBOARD / VM Ubuntu (Bagian B)**  
> Seluruh alamat IP, perhitungan VLSM, pool DHCP, static lease, routing OSPF, DNS BIND9, web server NGINX, serta rule firewall pada panduan ini **sudah disesuaikan penuh dengan blok prefix kelompok `192.193.0.0/22`** dan disusun langsung berdasarkan `Praktikum Final.docx` serta materi **Modul GNS3** dan **Modul 1–5**.

> [!WARNING]
> **Nilai Dinamis yang Wajib Kamu Sesuaikan Saat Praktikum**  
> Semua alamat IP dan subnet `192.193.x.y` sudah terisi final. Hanya **4 nilai dinamis** berikut yang bergantung pada perangkat/kelompokmu saat eksekusi:
>
> | Placeholder | Arti & Cara Mendapatkan | Contoh Pengisian |
> |---|---|---|
> | `<MAC-SRV-GNS3>` | MAC address `eth0` node `SRV-Yan` (`netics-pc`) di GNS3 (cek `ip -br link`) | `02:42:ac:11:00:05` |
> | `<MAC-VM-UBUNTU>` | MAC address interface bridged VM Ubuntu `SRV-Yan` pada Bagian B (`ip -br link`) | `08:00:27:ab:cd:ef` |
> | `<KODE-KELOMPOK>` | Kode/nama kelompok untuk mengganti `[Kasih kode kelompok kalian disini]` pada `index.html` | `Kelompok C18` |
> | `<PASS-SSH>` | Password user `root` / user SSH di `SRV-Yan` untuk pengujian Policy SSH (`RhodesIsland`) | `jarkom2026` |

---

## Daftar Isi

- [0. Ketentuan Ujian, Persiapan Environment & Peta Materi Modul 1–5](#0-ketentuan-ujian-persiapan-environment--peta-materi-modul-15)
  - [0.1 Ringkasan Ketentuan Pengerjaan](#01-ringkasan-ketentuan-pengerjaan)
  - [0.2 Perbandingan Environment Bagian A (GNS3) vs Bagian B (Fisik)](#02-perbandingan-environment-bagian-a-gns3-vs-bagian-b-fisik)
  - [0.3 Aturan Emas Persistence di Alpine Linux (`netics-pc`) & MikroTik](#03-aturan-emas-persistence-di-alpine-linux-netics-pc--mikrotik)
  - [0.4 Peta Materi Modul GNS3 & Modul 1–5](#04-peta-materi-modul-gns3--modul-15)
- [1. Perancangan & Perhitungan VLSM (`192.193.0.0/22`)](#1-perancangan--perhitungan-vlsm-1921930022)
  - [1.1 Step-by-Step Perhitungan Subnet & Jebakan Backbone](#11-step-by-step-perhitungan-subnet--jebakan-backbone)
  - [1.2 Tabel Alokasi VLSM Lengkap (Urutan Perhitungan)](#12-tabel-alokasi-vlsm-lengkap-urutan-perhitungan)
  - [1.3 Tabel Salinan Langsung ke Lembar `Praktikum Final.docx`](#13-tabel-salinan-langsung-ke-lembar-praktikum-finaldocx)
  - [1.4 Topologi Resmi, Pemetaan Node & Pemetaan Port](#14-topologi-resmi-pemetaan-node--pemetaan-port)
- [2. Bagian A — Simulasi & Setup di GNS3](#2-bagian-a--simulasi--setup-di-gns3)
  - [Langkah A.1 — Bangun Topologi & Inisialisasi `R1`, `R2`, `R3`](#langkah-a1--bangun-topologi--inisialisasi-r1-r2-r3)
  - [Langkah A.2–A.3 — Konfigurasi IP Interface & Uji Ping Backbone](#langkah-a2a3--konfigurasi-ip-interface--uji-ping-backbone)
  - [Langkah A.4 — Konfigurasi DHCP Server & Static Lease `SRV-Yan`](#langkah-a4--konfigurasi-dhcp-server--static-lease-srv-yan)
  - [Langkah A.5 — Dynamic Routing OSPF (Point-to-Point & Passive)](#langkah-a5--dynamic-routing-ospf-point-to-point--passive)
  - [Langkah A.6 — Verifikasi Konektivitas Antar-Client](#langkah-a6--verifikasi-konektivitas-antar-client)
  - [Langkah A.7 — Uplink `NAT1`, Masquerade & Distribusi Default Route OSPF](#langkah-a7--uplink-nat1-masquerade--distribusi-default-route-ospf)
  - [Langkah A.8 — DNS Server (BIND9), HTTP Server (NGINX) & SSH di `SRV-Yan`](#langkah-a8--dns-server-bind9-http-server-nginx--ssh-di-srv-yan)
  - [Langkah A.9 — Distribusi Alamat DNS via DHCP & Uji Resolusi/Web](#langkah-a9--distribusi-alamat-dns-via-dhcp--uji-resolusiweb)
  - [Langkah A.10 — Implementasi Firewall `chain=forward` Sesuai Tabel Policy Access](#langkah-a10--implementasi-firewall-chainforward-sesuai-tabel-policy-access)
  - [Langkah A.11 — Simpan Konfigurasi Backup Biner, Export `.rsc` & Export GNS3](#langkah-a11--simpan-konfigurasi-backup-biner-export-rsc--export-gns3)
- [3. Bagian B — Implementasi Riil (Sesi Praktikum 2 Jam)](#3-bagian-b--implementasi-riil-sesi-praktikum-2-jam)
  - [3.1 Strategi Waktu 2 Jam & Pembagian Peran Tim](#31-strategi-waktu-2-jam--pembagian-peran-tim)
  - [Langkah B.1 — Pasang Kabel, Cek MAC & Reset RouterBOARD](#langkah-b1--pasang-kabel-cek-mac--reset-routerboard)
  - [Langkah B.2 — Setup Laptop Manajemen & Kelola Router via Backbone](#langkah-b2--setup-laptop-manajemen--kelola-router-via-backbone)
  - [Langkah B.3 — Terapkan Konfigurasi ke RouterBOARD (Import `.rsc` vs Script Master)](#langkah-b3--terapkan-konfigurasi-ke-routerboard-import-rsc-vs-script-master)
  - [Langkah B.4 — Setup `SRV-Yan` pada VM Ubuntu Bridged](#langkah-b4--setup-srv-yan-pada-vm-ubuntu-bridged)
  - [Langkah B.5 — Sambungkan Uplink WAN ITS (Ruang LP2) ke `R1 ether4`](#langkah-b5--sambungkan-uplink-wan-its-ruang-lp2-ke-r1-ether4)
  - [Langkah B.6 — Matriks Verifikasi & Demo Penilaian Asisten (30 Menit)](#langkah-b6--matriks-verifikasi--demo-penilaian-asisten-30-menit)
- [4. Lampiran — Checklist Akhir & Troubleshooting Cepat](#4-lampiran--checklist-akhir--troubleshooting-cepat)

---

## 0. Ketentuan Ujian, Persiapan Environment & Peta Materi Modul 1–5

### 0.1 Ringkasan Ketentuan Pengerjaan

1. Materi yang diujikan mencakup **Modul 1 hingga Modul 5** beserta **Modul GNS3** dan **Routerboard-Tambahan**.
2. Diperbolehkan membuka referensi online (dokumentasi resmi), namun **dilarang keras menggunakan AI Overview/LLM** saat sesi praktikum berlangsung.
3. **Bagian A** wajib dikerjakan di **GNS3 terlebih dahulu** sebelum sesi praktikum offline dimulai (termasuk menghasilkan file `.rsc` yang siap dipakai ulang pada Bagian B).
4. **Bagian B (Sesi Praktikum Final)** dilaksanakan **offline** selama **2 jam pengerjaan**, dilanjutkan **30 menit penilaian** oleh asisten penguji. **Tidak ada remedial** untuk Praktikum Final.

### 0.2 Perbandingan Environment Bagian A (GNS3) vs Bagian B (Fisik)

| Node | Peran | Bagian A (GNS3) | Bagian B (Praktikum Offline) |
|---|---|---|---|
| **R1, R2, R3** | Router MikroTik tiap ruang | 3 × `MikroTik-CHR` (wajib **5 adapter** per router) | 3 × **MikroTik RouterBOARD** fisik |
| **SW-Backbone** | Switch jaringan backbone (`ether5`) | `Ethernet switch` (unmanaged) | **Switch Mercusys** unmanaged |
| **RhodesIsland** | Client Uji (LAN `R1 ether1`) | `netics-pc` (Alpine Linux) | PC Lab (PC LP) |
| **Laterano** | Client Uji (LAN `R3 ether4`) | `netics-pc` (Alpine Linux) | PC Lab (PC LP) |
| **Ursus** | Client Uji (LAN `R2 ether4`) | `netics-pc` (Alpine Linux) | PC Lab (PC LP) |
| **SRV-Yan** | DHCP static lease, DNS (`named`), HTTP (`nginx`), SSH | `netics-pc` (Alpine Linux) | **VM Ubuntu (Bridged Ethernet)** di Laptop Kelompok #2 |
| **Laptop** | Manajemen MikroTik via Backbone | Console GNS3 / Host | **Laptop Kelompok #1** colok ke `SW-Backbone` |
| **Uplink WAN** | Akses Internet keluar (`R1 ether4`) | Node **`NAT1`** GNS3 | Kabel **WAN ITS** (Ethernet ruang LP2) |

### 0.3 Aturan Emas Persistence di Alpine Linux (`netics-pc`) & MikroTik

> [!WARNING]
> **Jebakan Utama `netics-pc` (Alpine Linux) di Bagian A**
> 1. Template `netics-pc` hanya menyimpan data secara persisten pada 3 folder: **`/root`**, **`/etc`**, dan **`/etc/network`**.
> 2. **Semua paket `apk add` (`bind`, `nginx`, `openssh-server`, `curl`, `bind-tools`) dan direktori `/var`, `/usr`, `/run` akan HILANG jika node di-Stop atau GNS3 ditutup!**
> 3. **Solusi di panduan ini**:
>    - Semua file konfigurasi kita simpan di `/etc/bind/`, `/etc/nginx/`, `/etc/ssh/`, dan salinan master `index.html` + `sshd_config` + script startup disimpan di **`/root/`**.
>    - Di akhir Langkah A.8 disediakan script **`/root/boot.sh`** (dipanggil dari `/root/init.sh`) sehingga jika `SRV-Yan` sempat restart, paket & daemon DNS/HTTP/SSH langsung terpasang dan menyala otomatis.
> 4. **`netics-pc` tidak memakai `systemctl` maupun `service`!** Semua daemon (`named`, `nginx`, `sshd`) dijalankan langsung melalui binary CLI dan dihentikan memakai `killall <nama>`.
> 5. **`MikroTik-CHR`**: konfigurasi otomatis persisten. Matikan router dengan aman lewat `/system shutdown` lalu tekan `y`.

### 0.4 Peta Materi Modul GNS3 & Modul 1–5

| Modul | Materi Kunci yang Dipakai di Praktikum Final | Bagian Terkait |
|---|---|---|
| **Modul-GNS3** | Persistent volumes (`/root`, `/etc`, `/etc/network`), `boot.sh`/`init.sh`, `hwaddress ether` di `/etc/network/interfaces`, export `.gns3project` (`bzip2` level 9) | A.1, A.4, A.8, A.11 |
| **Modul 1** | `ip -br addr`, `ip -br link`, `udhcpc -i eth0 -q`, DHCP static lease (`mac-address`), `ping`, `traceroute`, `ssh` | A.4, A.6, A.10, B.4 |
| **Modul 2** | Authoritative DNS BIND9 (`named.conf.options`, `named.conf.local`, `db.netics.org`, `forwarders`), `named-checkconf`, `named-checkzone`, NGINX server block & `index.html`, `bind-tools` (`nslookup`/`dig`) | A.8, A.9, B.4 |
| **Modul 3** | Verifikasi rute forward/return antar-subnet, `traceroute -n` | A.6, B.6 |
| **Modul 4** | Perhitungan VLSM (`2^n - 2 >= kebutuhan`), clean config MikroTik (`/ip dhcp-client remove`), OSPF RouterOS v7 (`instance` → `area` → `interface-template`, `originate-default=if-installed`, `passive=yes`), `/system backup save`, `/export file=...`, `/import` | 1.1, A.1–A.7, A.11, B.3 |
| **Modul 5 & Routerboard-Tambahan** | Firewall `chain=forward` (first match, `established,related`, `invalid`, `log=yes log-prefix="..."`), NAT `masquerade` + `interface list WAN`, setup IP statis Laptop Manajemen (`nmcli` / `ncpa.cpl`), reset RouterBOARD, identifikasi stiker MAC Ethernet, fix LED port | A.7, A.10, B.1–B.6 |

---

## 1. Perancangan & Perhitungan VLSM (`192.193.0.0/22`)

### 1.1 Step-by-Step Perhitungan Subnet & Jebakan Backbone

**Diketahui**:
- Blok induk yang diberikan: **`192.193.0.0/22`**
  - Subnet mask: `255.255.252.0`
  - Bit host: `32 - 22 = 10 bit` → total kapasitas **`2^10 = 1024` alamat IP** (`192.193.0.0` s.d. `192.193.3.255`).
- Jumlah MikroTik pada topologi: **`n = 3`** (`R1`, `R2`, `R3`).
- Kebutuhan segmen **Backbone**: minimal **`2^(n+1) = 2^(3+1) = 2^4 = 16` interface** (usable host).

> [!CAUTION]
> **JEBAKAN KRITIS PERHITUNGAN BACKBONE**  
> Jangan terkecoh oleh angka `2^4 = 16` lalu langsung memilih prefix `/28`!
> - Prefix `/28` memiliki `4 bit` host → total alamat = `2^4 = 16`, tetapi **2 alamat wajib untuk Network ID & Broadcast**, sehingga **usable host hanya `16 - 2 = 14` (`< 16`, TIDAK CUKUP!)**.
> - Oleh karena itu, Backbone **WAJIB menggunakan `/27`** (`5 bit` host → `2^5 - 2 = 30` usable host `>= 16`, ukuran blok `32`).

**Langkah Perhitungan VLSM**:

1. **Hitung kebutuhan IP per segmen** (`LAN = jumlah client + 1 gateway router`; `Link P2P = 2 IP`; `Backbone = >= 16 IP usable`):
   - **RhodesIsland**: `220 + 1 = 221` alamat usable
   - **Ursus**: `150 + 1 = 151` alamat usable
   - **Laterano**: `75 + 1 = 76` alamat usable
   - **Yan**: `20 + 1 = 21` alamat usable
   - **Backbone**: `>= 16` alamat usable
   - **Link R1–R3**, **Link R2–R3**, **Link R1–R2**: masing-masing `2` alamat usable

2. **Urutkan dari kebutuhan terbesar ke terkecil** agar setiap blok selalu tepat pada kelipatan ukurannya (power-of-2 aligned, tidak ada subnet bertumpuk):
   `RhodesIsland (221)` → `Ursus (151)` → `Laterano (76)` → `Yan (21)` → `Backbone (>=16)` → `Link R1–R3 (2)` → `Link R2–R3 (2)` → `Link R1–R2 (2)`.

3. **Alokasi blok secara berurutan dari `192.193.0.0`** menggunakan rumus `2^k - 2 >= kebutuhan`, `prefix = 32 - k`:
   - **RhodesIsland** (`221`): `2^7 - 2 = 126` (kurang), `2^8 - 2 = 254 >= 221` → `k = 8`, **`/24`** (`255.255.255.0`, blok `256`) → **`192.193.0.0/24`** (`.0.0` – `.0.255`).
   - **Ursus** (`151`): `2^8 - 2 = 254 >= 151` → `k = 8`, **`/24`** (`255.255.255.0`, blok `256`) → **`192.193.1.0/24`** (`.1.0` – `.1.255`).
   - **Laterano** (`76`): `2^6 - 2 = 62` (kurang), `2^7 - 2 = 126 >= 76` → `k = 7`, **`/25`** (`255.255.255.128`, blok `128`) → **`192.193.2.0/25`** (`.2.0` – `.2.127`).
   - **Yan** (`21`): `2^4 - 2 = 14` (kurang), `2^5 - 2 = 30 >= 21` → `k = 5`, **`/27`** (`255.255.255.224`, blok `32`) → **`192.193.2.128/27`** (`.2.128` – `.2.159`).
   - **Backbone** (`>= 16`): `2^4 - 2 = 14` (kurang), `2^5 - 2 = 30 >= 16` → `k = 5`, **`/27`** (`255.255.255.224`, blok `32`) → **`192.193.2.160/27`** (`.2.160` – `.2.191`).
   - **Link R1 - R3** (`2`): `2^2 - 2 = 2 >= 2` → `k = 2`, **`/30`** (`255.255.255.252`, blok `4`) → **`192.193.2.192/30`** (`.2.192` – `.2.195`).
   - **Link R2 - R3** (`2`): `k = 2`, **`/30`** (`255.255.255.252`, blok `4`) → **`192.193.2.196/30`** (`.2.196` – `.2.199`).
   - **Link R1 - R2** (`2`): `k = 2`, **`/30`** (`255.255.255.252`, blok `4`) → **`192.193.2.200/30`** (`.2.200` – `.2.203`).
   - **Total terpakai**: `256 + 256 + 128 + 32 + 32 + 4 + 4 + 4 = 716` alamat `<= 1024` (sisa ruang bebas `192.193.2.204` – `192.193.3.255` = `308` alamat).

4. **Aturan penomoran Gateway, Static Lease `SRV-Yan`, & Pool DHCP**:
   - **LAN**: Router memakai **host pertama** (`NID + 1`). Pool DHCP menyisakan alamat awal (`NID + 2` s.d. `NID + 9`) sehingga pool dimulai dari `NID + 10` (untuk **Yan**, disisakan `.130–.135`, pool mulai `.136`, cukup untuk `23` client `>= 20`, dan `SRV-Yan` dipasang pada **`192.193.2.130`** di luar pool!).
   - **Backbone**: `R1 ether5 = .161`, `R2 ether5 = .162`, `R3 ether5 = .163`, Laptop Manajemen (Bagian B) = `.164`.
   - **Link `/30`**: Router bernomor lebih kecil memakai **host pertama** (`NID + 1`), router bernomor lebih besar memakai **host kedua** (`NID + 2`).

### 1.2 Tabel Alokasi VLSM Lengkap (Urutan Perhitungan)

| # | Segmen | Kebutuhan Host | Prefix / Subnet Mask | Network Address | Range Host Usable | Broadcast Address | Gateway / IP Interface & Pool DHCP |
|---:|---|---:|---|---|---|---|---|
| 1 | **RhodesIsland** | `220` (+1 GW = `221`) | `/24` (`255.255.255.0`) | `192.193.0.0/24` | `192.193.0.1` – `192.193.0.254` | `192.193.0.255` | GW `R1 ether1`: `192.193.0.1`<br>Pool: `192.193.0.10-192.193.0.254` (245 IP) |
| 2 | **Ursus** | `150` (+1 GW = `151`) | `/24` (`255.255.255.0`) | `192.193.1.0/24` | `192.193.1.1` – `192.193.1.254` | `192.193.1.255` | GW `R2 ether4`: `192.193.1.1`<br>Pool: `192.193.1.10-192.193.1.254` (245 IP) |
| 3 | **Laterano** | `75` (+1 GW = `76`) | `/25` (`255.255.255.128`) | `192.193.2.0/25` | `192.193.2.1` – `192.193.2.126` | `192.193.2.127` | GW `R3 ether4`: `192.193.2.1`<br>Pool: `192.193.2.10-192.193.2.126` (117 IP) |
| 4 | **Yan** | `20` (+1 GW = `21`) | `/27` (`255.255.255.224`) | `192.193.2.128/27` | `192.193.2.129` – `192.193.2.158` | `192.193.2.159` | GW `R3 ether1`: `192.193.2.129`<br>Static `SRV-Yan`: **`192.193.2.130`**<br>Pool: `192.193.2.136-192.193.2.158` (23 IP) |
| 5 | **Backbone** | `>= 2^(3+1) = 16` | `/27` (`255.255.255.224`) | `192.193.2.160/27` | `192.193.2.161` – `192.193.2.190` | `192.193.2.191` | `R1 ether5`: `192.193.2.161`<br>`R2 ether5`: `192.193.2.162`<br>`R3 ether5`: `192.193.2.163`<br>Laptop Bag. B: `192.193.2.164`<br>Pool: `-` |
| 6 | **Link R1 - R3** | `2` | `/30` (`255.255.255.252`) | `192.193.2.192/30` | `192.193.2.193` – `192.193.2.194` | `192.193.2.195` | `R1 ether3`: `192.193.2.193`<br>`R3 ether3`: `192.193.2.194`<br>Pool: `-` |
| 7 | **Link R2 - R3** | `2` | `/30` (`255.255.255.252`) | `192.193.2.196/30` | `192.193.2.197` – `192.193.2.198` | `192.193.2.199` | `R2 ether3`: `192.193.2.197`<br>`R3 ether2`: `192.193.2.198`<br>Pool: `-` |
| 8 | **Link R1 - R2** | `2` | `/30` (`255.255.255.252`) | `192.193.2.200/30` | `192.193.2.201` – `192.193.2.202` | `192.193.2.203` | `R1 ether2`: `192.193.2.201`<br>`R2 ether2`: `192.193.2.202`<br>Pool: `-` |

### 1.3 Tabel Salinan Langsung ke Lembar `Praktikum Final.docx`

Salin persis baris demi baris tabel di bawah ke bagian **Pembagian Subnet** pada file laporan/docx kelompokmu:

| Segmen | Kebutuhan Host | Prefix | Network Address | Broadcast Address | Pool DHCP |
|---|---:|---|---|---|---|
| **Yan** | `20` | `/27` | `192.193.2.128` | `192.193.2.159` | `192.193.2.136 - 192.193.2.158` |
| **Laterano** | `75` | `/25` | `192.193.2.0` | `192.193.2.127` | `192.193.2.10 - 192.193.2.126` |
| **RhodesIsland** | `220` | `/24` | `192.193.0.0` | `192.193.0.255` | `192.193.0.10 - 192.193.0.254` |
| **Ursus** | `150` | `/24` | `192.193.1.0` | `192.193.1.255` | `192.193.1.10 - 192.193.1.254` |
| **Link R1 - R3** | `2` | `/30` | `192.193.2.192` | `192.193.2.195` | `-` |
| **Link R2 - R3** | `2` | `/30` | `192.193.2.196` | `192.193.2.199` | `-` |
| **Link R1 - R2** | `2` | `/30` | `192.193.2.200` | `192.193.2.203` | `-` |
| **Backbone** | `>= 2^(n+1) interface, n=3 (min. 16)` | `/27` | `192.193.2.160` | `192.193.2.191` | `-` |

### 1.4 Topologi Resmi, Pemetaan Node & Pemetaan Port

![Topologi Praktikum Final](./topologi.png)

```text
                       [RhodesIsland]                         [Laterano]
                       192.193.0.x/24                         192.193.2.x/25
                            eth0                                   eth0
                             |                                      |
                           ether1                                 ether4
[NAT1/WAN]--nat0--ether4---( R1 )---ether3 -------------- ether3---( R3 )---ether1---eth0 [SRV-Yan]
  DHCP                      |  \      192.193.2.192/30             /  |               192.193.2.130/27
                            |   \                                 /   |
                      ether5|    \ether2                   ether2/    |ether5
                            |     \                             /     |
                            |      \   192.193.2.200/30        /      |  192.193.2.196/30
                            |       \--- ether2-( R2 )-ether3-/       |
                            |                    /  \                 |
                            |            ether4 /    \ ether5         |
                            |                  /      \               |
                            |            eth0 /        \              |
                            |        [Ursus]            \             |
                            |     192.193.1.x/24         \            |
                            +------------- e0 ---[SW-Backbone]--- e2 -+
                                                   e1   |
                                                        |
                                        [Laptop Manajemen Bag. B]
                                           192.193.2.164/27
```

**Ringkasan Alamat IP per Interface Router**:

| Router | `ether1` | `ether2` | `ether3` | `ether4` | `ether5` (Backbone) |
|---|---|---|---|---|---|
| **R1** | `192.193.0.1/24`<br>*(LAN RhodesIsland)* | `192.193.2.201/30`<br>*(Link ke R2 `ether2`)* | `192.193.2.193/30`<br>*(Link ke R3 `ether3`)* | **DHCP Client**<br>*(NAT1 / WAN ITS — non-OSPF)* | `192.193.2.161/27`<br>*(ke `SW-Backbone e0`)* |
| **R2** | *(Tidak digunakan)* | `192.193.2.202/30`<br>*(Link ke R1 `ether2`)* | `192.193.2.197/30`<br>*(Link ke R3 `ether2`)* | `192.193.1.1/24`<br>*(LAN Ursus)* | `192.193.2.162/27`<br>*(ke `SW-Backbone e1`)* |
| **R3** | `192.193.2.129/27`<br>*(LAN SRV-Yan)* | `192.193.2.198/30`<br>*(Link ke R2 `ether3`)* | `192.193.2.194/30`<br>*(Link ke R1 `ether3`)* | `192.193.2.1/25`<br>*(LAN Laterano)* | `192.193.2.163/27`<br>*(ke `SW-Backbone e2`)* |

---

## 2. Bagian A — Simulasi & Setup di GNS3

### Langkah A.1 — Bangun Topologi & Inisialisasi `R1`, `R2`, `R3`

1. Buat project baru di GNS3. Tambahkan:
   - **3 node `MikroTik-CHR`**: klik kanan masing-masing → `Configure` → tab `Network` → pastikan `Adapters = 5` (`ether1` s.d. `ether5`).
   - **4 node `netics-pc`** (ubah hostname menjadi **`RhodesIsland`**, **`Laterano`**, **`Ursus`**, **`SRV-Yan`**). Pastikan pada template `netics-pc`, *Persistent Volumes* berisi `/root`, `/etc`, dan `/etc/network`.
   - **1 node `Ethernet switch`** (ubah nama menjadi **`SW-Backbone`**).
   - **1 node `NAT`** (**`NAT1`**). *(Boleh dipasang sekarang atau pada Langkah A.7; pemasangan dari awal memudahkan agar tidak lupa jalur `R1 ether4`.)*
2. Aktifkan **Show/Hide interface labels** pada toolbar GNS3, lalu hubungkan kabel persis sesuai tabel Pemetaan Port:
   - `R1 ether1` ↔ `RhodesIsland eth0`
   - `R1 ether2` ↔ `R2 ether2`
   - `R1 ether3` ↔ `R3 ether3`
   - `R2 ether3` ↔ `R3 ether2`
   - `R2 ether4` ↔ `Ursus eth0`
   - `R3 ether1` ↔ `SRV-Yan eth0`
   - `R3 ether4` ↔ `Laterano eth0`
   - `R1 ether5` ↔ `SW-Backbone e0`, `R2 ether5` ↔ `SW-Backbone e1`, `R3 ether5` ↔ `SW-Backbone e2`
   - `R1 ether4` ↔ `NAT1 nat0` *(DHCP client baru diaktifkan di Langkah A.7)*
3. Jalankan semua node, buka console `R1`, `R2`, `R3` (`admin`, password kosong di x86 atau `admin` di ARM64; jika diminta ganti password tekan `Ctrl+C` atau `Enter`). Bersihkan DHCP client bawaan `ether1` agar tidak bentrok dengan IP LAN, atur identity, lalu cek status interface (`flag R = Running`):

```mikrotik
# R1
/ip dhcp-client remove [find]
/system identity set name=R1
/interface print

# R2
/ip dhcp-client remove [find]
/system identity set name=R2
/interface print

# R3
/ip dhcp-client remove [find]
/system identity set name=R3
/interface print
```

---

### Langkah A.2–A.3 — Konfigurasi IP Interface & Uji Ping Backbone

Pasang alamat IP pada seluruh interface (kecuali `R1 ether4` yang disiapkan untuk DHCP Client NAT pada Langkah A.7):

```mikrotik
# ==================== R1 ====================
/ip address
add address=192.193.0.1/24 interface=ether1 comment="LAN RhodesIsland"
add address=192.193.2.201/30 interface=ether2 comment="Link R1-R2"
add address=192.193.2.193/30 interface=ether3 comment="Link R1-R3"
add address=192.193.2.161/27 interface=ether5 comment="Backbone"
/ip address print

# ==================== R2 ====================
/ip address
add address=192.193.2.202/30 interface=ether2 comment="Link R1-R2"
add address=192.193.2.197/30 interface=ether3 comment="Link R2-R3"
add address=192.193.1.1/24 interface=ether4 comment="LAN Ursus"
add address=192.193.2.162/27 interface=ether5 comment="Backbone"
/ip address print

# ==================== R3 ====================
/ip address
add address=192.193.2.129/27 interface=ether1 comment="LAN SRV-Yan"
add address=192.193.2.198/30 interface=ether2 comment="Link R2-R3"
add address=192.193.2.194/30 interface=ether3 comment="Link R1-R3"
add address=192.193.2.1/25 interface=ether4 comment="LAN Laterano"
add address=192.193.2.163/27 interface=ether5 comment="Backbone"
/ip address print
```

**Bukti R1, R2, dan R3 Saling Ping melalui Jaringan Backbone (`192.193.2.160/27`)**:

```mikrotik
# Dari R1
/ping 192.193.2.162 count=3
/ping 192.193.2.163 count=3

# Dari R2
/ping 192.193.2.161 count=3
/ping 192.193.2.163 count=3

# Dari R3
/ping 192.193.2.161 count=3
/ping 192.193.2.162 count=3
```

Semua ping wajib `received=3 packet-loss=0%` (karena ketiga router berada dalam satu domain Layer 2 melalui `SW-Backbone`).

---

### Langkah A.4 — Konfigurasi DHCP Server & Static Lease `SRV-Yan`

#### A.4.1 Cek & Kunci MAC Address `SRV-Yan` Terlebih Dahulu

Pada console `SRV-Yan`, periksa MAC address `eth0` sebelum membuat DHCP Server di `R3`:

```sh
# Jalankan di SRV-Yan
ip -br link show eth0
# Contoh output: eth0  UP  02:42:ac:11:00:05 <BROADCAST,MULTICAST,UP,LOWER_UP>
```

> [!TIP]
> **Kunci MAC Address di `/etc/network/interfaces` `SRV-Yan`**  
> Agar MAC address `SRV-Yan` tidak pernah berubah saat node di-restart atau project di-export (Modul GNS3), pastikan `/etc/network/interfaces` pada `SRV-Yan` berisi:
> ```text
> auto eth0
> iface eth0 inet dhcp
>     hostname SRV-Yan
>     hwaddress ether <MAC-SRV-GNS3>
> ```
> Jika mengedit file `/etc/network/interfaces`, lakukan **Stop lalu Start** node atau `ifdown eth0; ifup eth0` agar aktif.

#### A.4.2 Konfigurasi DHCP Pool, Server, Network & Static Lease di MikroTik

> [!IMPORTANT]
> **Urutan Aman untuk `dhcp-yan` di `R3`**: Buat `dhcp-yan` dalam status **`disabled=yes`** terlebih dahulu, daftarkan **static lease `192.193.2.130`** dengan MAC `SRV-Yan`, baru aktifkan (`enable`) server-nya. Ini mencegah `SRV-Yan` menyambar IP dinamis dari pool (misal `.158`) sebelum static lease terdaftar.

*(Parameter `dns-server=192.193.2.130` akan didistribusikan pada Langkah A.9 sesuai urutan soal.)*

```mikrotik
# ==================== R1 (LAN RhodesIsland) ====================
/ip pool add name=pool-rhodes ranges=192.193.0.10-192.193.0.254
/ip dhcp-server add name=dhcp-rhodes interface=ether1 address-pool=pool-rhodes lease-time=1h disabled=no
/ip dhcp-server network add address=192.193.0.0/24 gateway=192.193.0.1 comment="LAN RhodesIsland"

# ==================== R2 (LAN Ursus) ====================
/ip pool add name=pool-ursus ranges=192.193.1.10-192.193.1.254
/ip dhcp-server add name=dhcp-ursus interface=ether4 address-pool=pool-ursus lease-time=1h disabled=no
/ip dhcp-server network add address=192.193.1.0/24 gateway=192.193.1.1 comment="LAN Ursus"

# ==================== R3 (LAN Laterano + LAN Yan) ====================
# 1) LAN Laterano (ether4)
/ip pool add name=pool-laterano ranges=192.193.2.10-192.193.2.126
/ip dhcp-server add name=dhcp-laterano interface=ether4 address-pool=pool-laterano lease-time=1h disabled=no
/ip dhcp-server network add address=192.193.2.0/25 gateway=192.193.2.1 comment="LAN Laterano"

# 2) LAN SRV-Yan (ether1) - buat disabled=yes dulu agar tidak langsung memberi IP pool
/ip pool add name=pool-yan ranges=192.193.2.136-192.193.2.158
/ip dhcp-server add name=dhcp-yan interface=ether1 address-pool=pool-yan lease-time=1h disabled=yes
/ip dhcp-server network add address=192.193.2.128/27 gateway=192.193.2.129 comment="LAN Yan"

# 3) Pasang Static Lease SRV-Yan (ganti <MAC-SRV-GNS3> tanpa kurung sudut!)
/ip dhcp-server lease add server=dhcp-yan address=192.193.2.130 mac-address=<MAC-SRV-GNS3> comment="Static Lease SRV-Yan"

# 4) Aktifkan dhcp-yan setelah static lease terdaftar
/ip dhcp-server enable dhcp-yan
```

#### A.4.3 Minta Lease DHCP di Semua Client & Verifikasi

Jalankan pada masing-masing console **`RhodesIsland`**, **`Ursus`**, **`Laterano`**, dan **`SRV-Yan`**:

```sh
ip addr flush dev eth0
udhcpc -i eth0 -q
ip -br addr show eth0
ip route show
```

**Hasil IP yang harus diperoleh**:
- `RhodesIsland`: `192.193.0.10`–`192.193.0.254` (`/24`), gateway `192.193.0.1`
- `Ursus`: `192.193.1.10`–`192.193.1.254` (`/24`), gateway `192.193.1.1`
- `Laterano`: `192.193.2.10`–`192.193.2.126` (`/25`), gateway `192.193.2.1`
- `SRV-Yan`: tepat **`192.193.2.130/27`**, gateway `192.193.2.129` (verifikasi `/ip dhcp-server lease print` di `R3`: hanya ada 1 entri untuk MAC `SRV-Yan`, tidak ber-flag `D`, dan berstatus `bound`).

---

### Langkah A.5 — Dynamic Routing OSPF (Point-to-Point & Passive)

Ketentuan soal:
- **Tidak boleh ada static route antar-router** (`/ip route print where static` harus kosong).
- Link antar-router bertipe **`ptp` (point-to-point)** agar tidak ada pemilihan DR/BDR dan konvergensi cepat.
- Interface LAN dan Backbone di-advertise sebagai **`passive=yes`**.
- Interface uplink (`R1 ether4` ke `NAT1`) **TIDAK** diikutkan ke `interface-template`.

```mikrotik
# ==================== R1 ====================
/routing ospf instance add name=ospf1 version=2 router-id=1.1.1.1
/routing ospf area add name=backbone area-id=0.0.0.0 instance=ospf1
/routing ospf interface-template
add area=backbone interfaces=ether2 type=ptp comment="Link R1-R2"
add area=backbone interfaces=ether3 type=ptp comment="Link R1-R3"
add area=backbone interfaces=ether1 passive=yes comment="LAN RhodesIsland"
add area=backbone interfaces=ether5 passive=yes comment="Backbone"
# CATATAN: ether4 (NAT1/WAN) SENGAJA tidak dimasukkan!

# ==================== R2 ====================
/routing ospf instance add name=ospf1 version=2 router-id=2.2.2.2
/routing ospf area add name=backbone area-id=0.0.0.0 instance=ospf1
/routing ospf interface-template
add area=backbone interfaces=ether2 type=ptp comment="Link R1-R2"
add area=backbone interfaces=ether3 type=ptp comment="Link R2-R3"
add area=backbone interfaces=ether4 passive=yes comment="LAN Ursus"
add area=backbone interfaces=ether5 passive=yes comment="Backbone"

# ==================== R3 ====================
/routing ospf instance add name=ospf1 version=2 router-id=3.3.3.3
/routing ospf area add name=backbone area-id=0.0.0.0 instance=ospf1
/routing ospf interface-template
add area=backbone interfaces=ether2 type=ptp comment="Link R2-R3"
add area=backbone interfaces=ether3 type=ptp comment="Link R1-R3"
add area=backbone interfaces=ether1 passive=yes comment="LAN SRV-Yan"
add area=backbone interfaces=ether4 passive=yes comment="LAN Laterano"
add area=backbone interfaces=ether5 passive=yes comment="Backbone"
```

Tunggu sekitar **10–15 detik** lalu verifikasi di `R1`, `R2`, dan `R3`:

```mikrotik
/routing ospf neighbor print          # Setiap router wajib punya 2 neighbor ber-state="Full"
/routing ospf interface print         # Link antar-router ptp, LAN & ether5 bertanda passive
/ip route print where ospf            # Rute subnet jauh muncul ber-flag DAo (distance 110)
```

---

### Langkah A.6 — Verifikasi Konektivitas Antar-Client

Sebelum aturan firewall dipasang, pastikan semua node di keempat segmen LAN dapat saling menjangkau satu sama lain. Catat IP dinamis `RhodesIsland`, `Ursus`, dan `Laterano` dari Langkah A.4.3, lalu uji:

```sh
# Dari RhodesIsland
ping -c 2 <IP-Ursus>
ping -c 2 <IP-Laterano>
ping -c 2 192.193.2.130

# Dari Ursus
ping -c 2 <IP-RhodesIsland>
ping -c 2 <IP-Laterano>
ping -c 2 192.193.2.130

# Dari Laterano
ping -c 2 <IP-RhodesIsland>
ping -c 2 <IP-Ursus>
ping -c 2 192.193.2.130
```

Pastikan semua `0% packet loss`. Cek juga `traceroute -n 192.193.2.130` dari `RhodesIsland`: jalur harus melewati `192.193.0.1` → `192.193.2.194` (`R3`) → `192.193.2.130` (`SRV-Yan`) dalam 1 hop antar-router (tidak memutar lewat `R2` karena direct link `R1–R3`).

---

### Langkah A.7 — Uplink `NAT1`, Masquerade & Distribusi Default Route OSPF

Pastikan kabel `R1 ether4` sudah terhubung ke `NAT1 nat0`, lalu jalankan pada **`R1`**:

```mikrotik
# R1
/ip dhcp-client add interface=ether4 add-default-route=yes use-peer-dns=yes disabled=no
/ip dhcp-client print
/ip route print where dst-address=0.0.0.0/0

# Interface list WAN + NAT Masquerade (Modul 5 §2.5)
/interface list add name=WAN
/interface list member add list=WAN interface=ether4
/ip firewall nat add chain=srcnat out-interface-list=WAN action=masquerade comment="NAT internet via ether4"

# Uji dari R1 ke internet
/ping 8.8.8.8 count=3

# Sebarkan default route R1 ke R2 dan R3 melalui OSPF (RouterOS v7!)
/routing ospf instance set [find name=ospf1] originate-default=if-installed
```

> [!WARNING]
> **Sintaks RouterOS v7 (`originate-default`)**  
> Di RouterOS v7 (seperti `CHR 7.24.6`), parameter penyebaran default route OSPF adalah **`originate-default=if-installed`** (bukan `redistribute-default=as-type-1` milik RouterOS v6). Jangan juga memasukkan `ether4` ke `/routing ospf interface-template`.

**Verifikasi pada `R2`, `R3`, dan seluruh client**:

```mikrotik
# Pada R2 dan R3
/ip route print where dst-address=0.0.0.0/0
# Wajib muncul: 0.0.0.0/0 ber-flag DAo menuju IP R1 (192.193.2.201 di R2 / 192.193.2.193 di R3)
```

```sh
# Pada RhodesIsland, Ursus, Laterano, dan SRV-Yan
ping -c 3 8.8.8.8
```

---

### Langkah A.8 — DNS Server (BIND9), HTTP Server (NGINX) & SSH di `SRV-Yan`

> [!WARNING]
> **Perhatian Sebelum `apk add` di `SRV-Yan` (Alpine Linux)**  
> 1. Karena DHCP belum menyebarkan DNS server (baru dilakukan pada Langkah A.9), `/etc/resolv.conf` di `SRV-Yan` bisa jadi masih kosong. Set `nameserver 8.8.8.8` terlebih dahulu sebelum `apk update`.
> 2. Install **`bind`**, **`bind-tools`**, **`nginx`**, **`openssh-server`**, dan **`curl`** sekaligus sekarang sebelum DNS dipindah ke BIND lokal.

#### A.8.1 Instalasi Paket di `SRV-Yan`

```sh
# SRV-Yan
echo "nameserver 8.8.8.8" > /etc/resolv.conf
apk update
apk add bind bind-tools nginx openssh-server curl
```

*(Jika `apk add` melaporkan error dependensi di Alpine, jalankan `apk upgrade` terlebih dahulu lalu ulangi `apk add ...`.)*

#### A.8.2 Konfigurasi Authoritative DNS Server BIND9 (`named.conf.options`, `named.conf.local`, `db.netics.org`)

Sesuai ketentuan soal, kita menggunakan struktur 3 file BIND (`/etc/bind/named.conf.options`, `/etc/bind/named.conf.local`, dan `/etc/bind/db.netics.org`) beserta `forwarders { 1.1.1.1; 8.8.8.8; };` agar client nantinya tetap dapat me-resolve domain internet selain `netics.org`.

```sh
# SRV-Yan
mkdir -p /etc/bind /var/cache/bind /run/named

# 1. named.conf.options (include forwarders 1.1.1.1 dan 8.8.8.8)
cat > /etc/bind/named.conf.options << 'EOF'
options {
    directory "/var/cache/bind";
    pid-file "/run/named/named.pid";

    listen-on { any; };
    listen-on-v6 { none; };

    allow-query { any; };
    recursion yes;
    allow-recursion { any; };

    forwarders {
        1.1.1.1;
        8.8.8.8;
    };

    dnssec-validation no;
};
EOF

# 2. named.conf.local (zona netics.org)
cat > /etc/bind/named.conf.local << 'EOF'
zone "netics.org" {
    type master;
    file "/etc/bind/db.netics.org";
};
EOF

# 3. db.netics.org (ns1 dan www mengarah ke 192.193.2.130)
cat > /etc/bind/db.netics.org << 'EOF'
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

# 4. File induk /etc/bind/named.conf di Alpine agar memanggil options & local
cat > /etc/bind/named.conf << 'EOF'
include "/etc/bind/named.conf.options";
include "/etc/bind/named.conf.local";
EOF

# Validasi konfigurasi dan zona (harus bersih tanpa error / OK)
named-checkconf /etc/bind/named.conf
named-checkzone netics.org /etc/bind/db.netics.org

# Jalankan BIND di background (atau tambah -g untuk debug foreground)
killall named 2>/dev/null
named -c /etc/bind/named.conf -u root
```

#### A.8.3 Konfigurasi HTTP Server (NGINX) dengan `index.html` Resmi Soal

Berikut isi exact file `index.html` dari tautan resmi `Praktikum Final.docx` (**pastikan ganti `<KODE-KELOMPOK>`** pada bagian footer dengan kode kelompokmu sebelum menyalin):

```sh
# SRV-Yan
mkdir -p /var/www/netics /run/nginx

cat > /root/index.html << 'EOF'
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
                <span class="highlight"><KODE-KELOMPOK></span>
            </p>
        </div>
    </div>
</body>
</html>
EOF

# Salin ke web root dan timpa default.conf NGINX (Modul 2 §2.2)
cp /root/index.html /var/www/netics/index.html

cat > /etc/nginx/http.d/default.conf << 'EOF'
server {
    listen 80 default_server;
    server_name www.netics.org netics.org _;

    root /var/www/netics;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    error_log /var/log/nginx/netics_error.log;
    access_log /var/log/nginx/netics_access.log;
}
EOF

# Uji konfigurasi & jalankan NGINX
nginx -t
killall nginx 2>/dev/null
nginx
```

*(Opsional: jika ingin mengunduh langsung `index.html` asli via terminal selama koneksi NAT aktif: `curl -L "https://drive.google.com/uc?export=download&id=1zRuE893fImNfZQkZHzAofK4cMjssqglC" -o /root/index.html`, lalu edit bagian `[Kasih kode kelompok kalian disini]` dengan `vi` atau `sed`.)*

#### A.8.4 Siapkan OpenSSH Server di `SRV-Yan` (untuk Pengujian Policy SSH di A.10)

```sh
# SRV-Yan
ssh-keygen -A
cp /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub /root/

cat > /root/sshd_config << 'EOF'
Port 22
ListenAddress 0.0.0.0
HostKey /root/ssh_host_rsa_key
HostKey /root/ssh_host_ed25519_key
PidFile /run/sshd.pid
PermitRootLogin yes
PasswordAuthentication yes
EOF

passwd root
# Masukkan password uji (misal: jarkom2026)

/usr/sbin/sshd -f /root/sshd_config
```

#### A.8.5 Uji Lokal DNS & NGINX di `SRV-Yan` + Script Persistence `/root/boot.sh`

```sh
# Uji BIND lokal & forwarder
nslookup www.netics.org 127.0.0.1
nslookup ns1.netics.org 127.0.0.1
nslookup google.com 127.0.0.1

# Uji NGINX lokal
curl -s http://127.0.0.1 -H "Host: www.netics.org" | grep -E "Selamat|SRV-Yan"
```

*(Opsional sangat disarankan sesuai Modul GNS3)*: buat `/root/boot.sh` agar jika `SRV-Yan` di-Stop/Start lagi di GNS3, paket + daemon otomatis kembali:

```sh
cat > /root/boot.sh << 'EOF'
#!/bin/sh
sleep 3
if ! command -v named >/dev/null 2>&1 || ! command -v nginx >/dev/null 2>&1 || ! command -v sshd >/dev/null 2>&1; then
    echo "nameserver 8.8.8.8" > /etc/resolv.conf
    apk update && apk add bind bind-tools nginx openssh-server curl
fi
mkdir -p /var/cache/bind /run/named /var/www/netics /run/nginx /var/log/nginx
cp /root/index.html /var/www/netics/index.html
killall named nginx 2>/dev/null
named -c /etc/bind/named.conf -u root
nginx
/usr/sbin/sshd -f /root/sshd_config
udhcpc -i eth0 -q
EOF
chmod +x /root/boot.sh
grep -qxF 'sh /root/boot.sh &' /root/init.sh 2>/dev/null || echo 'sh /root/boot.sh &' >> /root/init.sh
chmod +x /root/init.sh
```

---

### Langkah A.9 — Distribusi Alamat DNS via DHCP & Uji Resolusi/Web

Tambahkan DNS server `192.193.2.130` ke semua DHCP Network pada `R1`, `R2`, dan `R3`:

```mikrotik
# Jalankan pada R1, R2, dan R3
/ip dhcp-server network set [find] dns-server=192.193.2.130
/ip dhcp-server network print
```

Perbarui lease DHCP di semua node (`RhodesIsland`, `Ursus`, `Laterano`, `SRV-Yan`):

```sh
ip addr flush dev eth0
udhcpc -i eth0 -q
cat /etc/resolv.conf          # Wajib menampilkan: nameserver 192.193.2.130
```

Uji dari seluruh client (`RhodesIsland`, `Ursus`, `Laterano`):

```sh
# Install bind-tools/curl jika belum ada di client (saat NAT & DNS forwarder sudah jalan!)
apk update && apk add bind-tools curl

# 1. Resolusi domain internal (Authoritative netics.org)
nslookup www.netics.org       # Server: 192.193.2.130, Address: 192.193.2.130
nslookup ns1.netics.org       # Server: 192.193.2.130, Address: 192.193.2.130

# 2. Resolusi domain internet (uji forwarders 1.1.1.1 / 8.8.8.8)
nslookup google.com

# 3. Akses HTTP NGINX memakai domain
curl -s http://www.netics.org | grep -E "Selamat|SRV-Yan"
```

---

### Langkah A.10 — Implementasi Firewall `chain=forward` Sesuai Tabel Policy Access

#### A.10.1 Analisis Tabel Policy Access & Penempatan Router

| No | Sumber → Tujuan | Layanan | Action | Penempatan & Mekanisme di Topologi |
|---:|---|---|---|---|
| **1** | Seluruh ruang → `SRV-Yan` (`192.193.2.130`) | DNS (`UDP/TCP 53`), HTTP (`TCP 80`), ICMP | **Accept** | **`R3`** (`ether1` ke `SRV-Yan`) + diizinkan keluar dari `Ursus` pada **`R2`** (`in-interface=ether4`) |
| **2** | `RhodesIsland` (`192.193.0.0/24`) → `SRV-Yan` | SSH (`TCP 22`) | **Accept** | **`R3`** (accept jika `src-address=192.193.0.0/24 dst-port=22`) |
| **3** | Ruang lain → `SRV-Yan` | Layanan selain di atas | **Drop** | **`R3`** rule terakhir untuk `dst-address=192.193.2.130` (`log=yes log-prefix="DROP-SRVYAN: "`) |
| **4** | `Ursus` (`R2 ether4`) → tujuan selain `SRV-Yan` | Seluruh layanan | **Drop** | **`R2`** rule terakhir untuk `in-interface=ether4` (`log=yes log-prefix="DROP-URSUS: "`) |
| **5** | `RhodesIsland` & `Laterano` → `Ursus` (`192.193.1.0/24`) | Seluruh layanan | **Accept** | **`R2`** menerima trafik masuk dari `RhodesIsland` & `Laterano` menuju `192.193.1.0/24` + **rule #1 `established,related`** mengizinkan paket balasan dari `Ursus`! |

> [!IMPORTANT]
> **Perhatikan Perbedaan Penting dengan Pra-Praktikum Modul 5!**  
> Di Pra-Praktikum Modul 5, `Lungmen` & `SRV-Yan` berada di satu subnet switch sehingga tidak melewati `R3`.  
> Di **Praktikum Final ini**, **`Laterano` (`R3 ether4`, `192.193.2.0/25`) dan `SRV-Yan` (`R3 ether1`, `192.193.2.128/27`) berada pada subnet dan port router yang BERBEDA!**  
> Artinya, seluruh trafik `Laterano → SRV-Yan` **MELEWATI `chain=forward` di `R3`**, sehingga:
> - `Laterano` → `SRV-Yan` (DNS, HTTP, ICMP) = **Accept** (Policy #1)
> - `Laterano` → `SRV-Yan` (SSH TCP 22 atau port lain) = **DROP oleh `R3`** (Policy #3 — tercatat di log `DROP-SRVYAN`!)
> - Dan untuk trafik `Ursus` ke luar: `Ursus` masuk ke `R2` lewat `ether4`. Jika hanya diberi rule `in-interface=ether4` untuk membatasi asal `Ursus`, paket balasan dari `Ursus` saat di-ping/diakses oleh `RhodesIsland` atau `Laterano` akan masuk `R2` lewat `ether4` juga — itulah mengapa **rule #1 `connection-state=established,related -> accept` wajib berada di paling atas**!

#### A.10.2 Pasang Rule Firewall di `R3`, `R2`, dan `R1`

*(Pastikan daftar `/ip firewall filter` masih kosong sebelum mengetikkan agar urutan `first match` dari nomor `0` ke bawah tepat.)*

```mikrotik
# ==================== R3 (Melindungi SRV-Yan 192.193.2.130) ====================
/ip firewall filter
add chain=forward connection-state=established,related action=accept comment="F: established,related"
add chain=forward connection-state=invalid action=drop comment="F: invalid"
add chain=forward dst-address=192.193.2.130 protocol=udp dst-port=53 action=accept comment="F: SRV-Yan DNS UDP"
add chain=forward dst-address=192.193.2.130 protocol=tcp dst-port=53,80 action=accept comment="F: SRV-Yan DNS TCP & HTTP"
add chain=forward dst-address=192.193.2.130 protocol=icmp action=accept comment="F: SRV-Yan ICMP"
add chain=forward src-address=192.193.0.0/24 dst-address=192.193.2.130 protocol=tcp dst-port=22 action=accept comment="F: SRV-Yan SSH dari RhodesIsland"
add chain=forward dst-address=192.193.2.130 action=drop log=yes log-prefix="DROP-SRVYAN: " comment="F: Drop layanan lain ke SRV-Yan"

# ==================== R2 (Membatasi Ursus di ether4 & Izinkan Akses ke Ursus) ====================
/ip firewall filter
add chain=forward connection-state=established,related action=accept comment="F: established,related"
add chain=forward connection-state=invalid action=drop comment="F: invalid"
add chain=forward src-address=192.193.0.0/24 dst-address=192.193.1.0/24 action=accept comment="F: Policy 5 RhodesIsland ke Ursus"
add chain=forward src-address=192.193.2.0/25 dst-address=192.193.1.0/24 action=accept comment="F: Policy 5 Laterano ke Ursus"
add chain=forward in-interface=ether4 dst-address=192.193.2.130 protocol=udp dst-port=53 action=accept comment="F: Ursus ke SRV-Yan DNS UDP"
add chain=forward in-interface=ether4 dst-address=192.193.2.130 protocol=tcp dst-port=53,80 action=accept comment="F: Ursus ke SRV-Yan DNS TCP & HTTP"
add chain=forward in-interface=ether4 dst-address=192.193.2.130 protocol=icmp action=accept comment="F: Ursus ke SRV-Yan ICMP"
add chain=forward in-interface=ether4 action=drop log=yes log-prefix="DROP-URSUS: " comment="F: Drop trafik lain dari Ursus"

# ==================== R1 (Stateful Hygiene Dasar) ====================
/ip firewall filter
add chain=forward connection-state=established,related action=accept comment="F: established,related"
add chain=forward connection-state=invalid action=drop comment="F: invalid"
```

#### A.10.3 Matriks Uji Firewall & Cek Log/Counter

| No | Dari Client | Perintah Uji | Hasil Wajib | Penjelasan Policy & Log |
|---:|---|---|---|---|
| 1 | `Ursus` | `nslookup www.netics.org` | **BERHASIL** | Policy #1 (`R2` & `R3` accept UDP 53 ke `192.193.2.130`) |
| 2 | `Ursus` | `curl -s http://www.netics.org` | **BERHASIL** | Policy #1 (`R2` & `R3` accept TCP 80 ke `192.193.2.130`) |
| 3 | `Ursus` | `ping -c 2 192.193.2.130` | **BERHASIL** | Policy #1 (`R2` & `R3` accept ICMP ke `192.193.2.130`) |
| 4 | `Ursus` | `ssh root@192.193.2.130` | **GAGAL (Timeout)** | Policy #3 & #4 (`R2` drop `DROP-URSUS: `) |
| 5 | `Ursus` | `ping -c 2 <IP-RhodesIsland>` | **GAGAL (Timeout)** | Policy #4 (`R2` drop `DROP-URSUS: `) |
| 6 | `Ursus` | `ping -c 2 <IP-Laterano>` | **GAGAL (Timeout)** | Policy #4 (`R2` drop `DROP-URSUS: `) |
| 7 | `Ursus` | `ping -c 2 8.8.8.8` | **GAGAL (Timeout)** | Policy #4 (`Ursus` ke tujuan selain `SRV-Yan` ditolak `R2`) |
| 8 | `Laterano` | `curl -s http://www.netics.org` & `ping -c 2 192.193.2.130` | **BERHASIL** | Policy #1 (diizinkan `R3`) |
| 9 | `Laterano` | `ssh root@192.193.2.130` | **GAGAL (Timeout)** | Policy #3 (`R3` drop `DROP-SRVYAN: `) |
| 10 | `Laterano` | `ping -c 2 <IP-Ursus>` | **BERHASIL** | Policy #5 (diizinkan `R2` + stateful reply) |
| 11 | `RhodesIsland` | `ping -c 2 <IP-Ursus>` | **BERHASIL** | Policy #5 (diizinkan `R2` + stateful reply) |
| 12 | `RhodesIsland` | `ssh root@192.193.2.130` | **BERHASIL** *(prompt host key/password)* | Policy #2 (`R3` accept `src=192.193.0.0/24 dst-port=22`) |
| 13 | `RhodesIsland` | `nc -vz -w 2 192.193.2.130 8080` | **GAGAL (Timeout)** | Policy #3 (`R3` drop port lain selain 53/80/22/ICMP → `DROP-SRVYAN: `) |

Cek counter & log di **`R2`** dan **`R3`**:

```mikrotik
/ip firewall filter print stats
/log print where message~"DROP-"
```

---

### Langkah A.11 — Simpan Konfigurasi Backup Biner, Export `.rsc` & Export GNS3

Jalankan di **`R1`**, **`R2`**, dan **`R3`**:

```mikrotik
# Pada R1
/system backup save name=R1-final
/export file=R1-final
/file print

# Pada R2
/system backup save name=R2-final
/export file=R2-final
/file print

# Pada R3
/system backup save name=R3-final
/export file=R3-final
/file print
```

- **Cara mengambil file `.backup` dan `.rsc` ke laptop** (Modul 4 §0.5):
  - Via **SFTP** ke IP `ether4` `R1` (atau lewat WinBox jika host terhubung ke cloud/bridge), atau jalankan `/export` di console dan salin teksnya ke laptop (`R1-final.rsc`, `R2-final.rsc`, `R3-final.rsc`) sebagai cadangan cepat saat Bagian B!
- **Export Project GNS3**: Matikan router secara bersih (`/system shutdown` → `y`), lalu di GNS3 GUI klik **`File -> Export portable project`** dengan kompresi `bzip2` level `9`.

---

## 3. Bagian B — Implementasi Riil (Sesi Praktikum 2 Jam)

### 3.1 Strategi Waktu 2 Jam & Pembagian Peran Tim

> [!TIP]
> **Persiapan Wajib SEBELUM Masuk Ruang Praktikum (Hemat 25+ Menit!)**
> 1. **Laptop #1 (Manajemen MikroTik)**: Sudah terinstal **WinBox** terbaru (`mikrotik.com/download/winbox`) dan driver USB-to-LAN (jika tidak ada port RJ45).
> 2. **Laptop #2 (`SRV-Yan` VM Ubuntu)**: Sudah memiliki VM Ubuntu terinstal paket **`bind9`**, **`bind9utils`**, **`nginx`**, **`openssh-server`**, **`curl`** sebelum praktikum dimulai! Siapkan juga file config BIND, NGINX, dan `index.html` di dalam VM agar saat ujian tinggal verifikasi MAC + service.
> 3. **Print / bawa script siap-paste `R1`, `R2`, `R3`** dari Langkah B.3.

**Pembagian Tugas Paralel Selama 120 Menit**:
- **00:00 – 00:15**: Pasang kabel UTP (RouterBOARD ↔ RouterBOARD ↔ `SW-Backbone` ↔ PC LP ↔ Laptop #1 ↔ Laptop #2), catat MAC stiker tiap RouterBOARD, reset `no-defaults=yes`.
- **00:15 – 00:35**: Set IP `ether5` Backbone (`R1/R2/R3`) + IP statis Laptop #1 (`192.193.2.164/27`), temukan MAC VM Ubuntu (`SRV-Yan`), pasang konfigurasi `R1`, `R2`, `R3` lewat WinBox/SSH via Backbone.
- **00:35 – 01:00**: Konfigurasi & verifikasi VM Ubuntu `SRV-Yan` (BIND9 + NGINX + SSH + static lease `192.193.2.130`), colok kabel WAN ITS ke `R1 ether4`.
- **01:00 – 01:30**: Renew DHCP semua PC LP (`RhodesIsland`, `Ursus`, `Laterano`), verifikasi seluruh 11 item pengujian (ping, OSPF, NAT WAN ITS, DNS, HTTP, Firewall + Log).
- **01:30 – 02:00**: Buffer perbaikan jika ada kabel kendor, rule firewall/OSPF terlewat, atau port LAN tidak menyala; siap dinilai 30 menit pasca pengerjaan.

---

### Langkah B.1 — Pasang Kabel, Cek MAC & Reset RouterBOARD

1. **Colok kabel fisik persis sesuai Pemetaan Port** (sama dengan Bagian A, kecuali `R1 ether4` disiapkan untuk kabel WAN ITS di ruang LP2 dan `SW-Backbone` menggunakan **Switch Mercusys** yang terhubung ke `R1 ether5`, `R2 ether5`, `R3 ether5`, serta **Laptop Manajemen #1**).
2. **Catat MAC address tiap RouterBOARD** dari stiker di bagian bawah perangkat:
   - Jika ada 2 MAC address pada stiker, **MAC bagian atas** adalah MAC port Ethernet; yang bawah adalah Wi-Fi (Modul 5 Tambahan §1.3).
3. **Reset konfigurasi setiap RouterBOARD menjadi bersih total**:
   - Sambungkan kabel UTP dari Laptop #1 ke `SW-Backbone` (atau sementara port `ether2`–`ether5` RouterBOARD), buka **WinBox** → tab **Neighbors** → klik **MAC Address** RouterBOARD yang cocok dengan stiker → username `admin`, password kosong (atau sesuai label routerboard lab) → `Connect`. *(Jika diminta ganti password saat login awal, klik `Cancel`, atau di terminal tekan `Ctrl+C`.)*
   - Buka menu **New Terminal** di WinBox, jalankan reset tanpa konfigurasi bawaan:
     ```mikrotik
     /system reset-configuration no-defaults=yes
     ```
     Tekan `y` dan tunggu ~30 detik sampai router selesai reboot.
   - *(Fallback jika tidak bisa `no-defaults=yes` atau WinBox belum connect setelah reset)*:
     - Gunakan **Hard Reset** fisik (Modul 5 §0.3.2): tekan lubang tombol `RES` dengan pin/clipper saat menyalakan power hingga lampu `ACT`/`USR` berkedip lalu lepas.
     - Atau jika konfigurasi default pabrik (`192.168.88.1` + `bridge`) masih ada, ikuti prosedur **Temporary IP** (`Modul-5/Routerboard-Tambahan/README.md` §1.4): beri IP sementara di `ether5` + firewall `chain=input` port `22,8291`, lalu hapus `bridge`, `dhcp-client`, `dhcp-server`, dan `firewall filter/nat` bawaan.
   - *(Tips bug LED mati)*: Jika lampu indikator ethernet di RouterBOARD tertentu mati setelah netinstall, hidupkan dengan:
     ```mikrotik
     /system leds add interface=ether1 leds=led1 type=interface-activity
     /system leds add interface=ether2 leds=led2 type=interface-activity
     /system leds add interface=ether3 leds=led3 type=interface-activity
     /system leds add interface=ether4 leds=led4 type=interface-activity
     /system leds add interface=ether5 leds=led5 type=interface-activity
     ```

---

### Langkah B.2 — Setup Laptop Manajemen & Kelola Router via Backbone

Atur IP statis **`192.193.2.164/27`** pada port Ethernet Laptop #1 yang terhubung ke `SW-Backbone`:

- **Jika Laptop #1 memakai Linux (`nmcli`)** *(ganti `enp2s0` sesuai nama interface Ethernet di `ip -br link`)*:
  ```sh
  sudo nmcli connection add \
    type ethernet \
    ifname enp2s0 \
    con-name mikrotik-backbone \
    ipv4.method manual \
    ipv4.addresses 192.193.2.164/27 \
    ipv4.never-default yes \
    ipv6.method disabled
  sudo nmcli connection up mikrotik-backbone
  ```
- **Jika Laptop #1 memakai Windows**:
  1. Tekan `Win + R`, ketik `ncpa.cpl`, tekan Enter.
  2. Klik kanan adapter **Ethernet** → **Properties** → pilih **Internet Protocol Version 4 (TCP/IPv4)** → **Properties**.
  3. Pilih **Use the following IP address**:
     - IP address: `192.193.2.164`
     - Subnet mask: `255.255.255.224`
     - Default gateway: *(kosongkan)*
  4. Klik **OK** → **Close**.

Selanjutnya, login via **WinBox (MAC Address)** ke masing-masing RouterBOARD yang baru di-reset, set **identity** dan IP **`ether5` Backbone**:

```mikrotik
# Pada R1
/system identity set name=R1
/ip address add address=192.193.2.161/27 interface=ether5 comment="Backbone"

# Pada R2
/system identity set name=R2
/ip address add address=192.193.2.162/27 interface=ether5 comment="Backbone"

# Pada R3
/system identity set name=R3
/ip address add address=192.193.2.163/27 interface=ether5 comment="Backbone"
```

**Uji akses manajemen via Backbone dari Laptop #1**:

```sh
ping -c 3 192.193.2.161
ping -c 3 192.193.2.162
ping -c 3 192.193.2.163
```

Sekarang seluruh `R1`, `R2`, dan `R3` dapat dikelola langsung via **IP Backbone** (`192.193.2.161`–`.163`) menggunakan WinBox (lebih stabil dari MAC WinBox) maupun SSH (catatan Modul 5 §0.1 jika OpenSSH menolak algoritma lawas: `ssh -o HostKeyAlgorithms=ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa admin@192.193.2.161`).

---

### Langkah B.3 — Terapkan Konfigurasi ke RouterBOARD (Import `.rsc` vs Script Master)

> [!CAUTION]
> **DILARANG keras me-load file `.backup` biner dari GNS3 (`MikroTik-CHR`) ke RouterBOARD fisik!**  
> File `.backup` bersifat hardware-specific dan berisiko merusak konfigurasi MAC/interface RouterBOARD. Untuk migrasi dari Bagian A ke Bagian B, selalu gunakan file teks **`.rsc`** atau **Script Master** di bawah!

#### Opsi 1 — Memakai File `.rsc` Hasil Export Bagian A

1. Buka file `R1-final.rsc`, `R2-final.rsc`, `R3-final.rsc` di editor laptop sebelum di-upload:
   - **Hapus baris** `/ip address add address=192.193.2.161/27 ... interface=ether5` (dan `.162`/`.163`) karena IP `ether5` sudah dipasang pada Langkah B.2 (menambah ulang IP yang sama membuat `/import` berhenti error!).
   - **Hapus bagian** `/interface ethernet` atau `/system hardware` bawaan CHR jika ada, serta hapus `/ip firewall filter` default jika sebelumnya belum bersih.
   - **Pada `R3-final.rsc`**, ubah `mac-address=<MAC-SRV-GNS3>` pada `/ip dhcp-server lease` menjadi **`<MAC-VM-UBUNTU>`** (ambil dari Langkah B.4.1).
2. Drag-and-drop file `.rsc` ke menu **Files** WinBox masing-masing router, lalu jalankan `/import file-name=R1-final.rsc` (ulangi di `R2` dan `R3`).

#### Opsi 2 — Script Master Bersih Siap-Paste ke Terminal `R1`, `R2`, `R3` (Paling Aman & Cepat)

Pastikan `ether5` dan `identity` sudah terpasang di B.2, lalu paste blok router masing-masing ke terminal WinBox:

```mikrotik
# ==================== SCRIPT MASTER R1 (Paste di R1) ====================
/ip dhcp-client remove [find]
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
add area=backbone interfaces=ether1 passive=yes comment="LAN RhodesIsland"
add area=backbone interfaces=ether5 passive=yes comment="Backbone"

/ip dhcp-client add interface=ether4 add-default-route=yes use-peer-dns=yes disabled=no
/interface list add name=WAN
/interface list member add list=WAN interface=ether4
/ip firewall nat add chain=srcnat out-interface-list=WAN action=masquerade comment="NAT WAN ITS"

/ip firewall filter
add chain=forward connection-state=established,related action=accept comment="F: established,related"
add chain=forward connection-state=invalid action=drop comment="F: invalid"
```

```mikrotik
# ==================== SCRIPT MASTER R2 (Paste di R2) ====================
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
add area=backbone interfaces=ether4 passive=yes comment="LAN Ursus"
add area=backbone interfaces=ether5 passive=yes comment="Backbone"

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

```mikrotik
# ==================== SCRIPT MASTER R3 (Paste di R3) ====================
# GANTI <MAC-VM-UBUNTU> dengan MAC address VM Ubuntu pada Langkah B.4.1!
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
add area=backbone interfaces=ether1 passive=yes comment="LAN SRV-Yan"
add area=backbone interfaces=ether4 passive=yes comment="LAN Laterano"
add area=backbone interfaces=ether5 passive=yes comment="Backbone"

/ip firewall filter
add chain=forward connection-state=established,related action=accept comment="F: established,related"
add chain=forward connection-state=invalid action=drop comment="F: invalid"
add chain=forward dst-address=192.193.2.130 protocol=udp dst-port=53 action=accept comment="F: SRV-Yan DNS UDP"
add chain=forward dst-address=192.193.2.130 protocol=tcp dst-port=53,80 action=accept comment="F: SRV-Yan DNS TCP & HTTP"
add chain=forward dst-address=192.193.2.130 protocol=icmp action=accept comment="F: SRV-Yan ICMP"
add chain=forward src-address=192.193.0.0/24 dst-address=192.193.2.130 protocol=tcp dst-port=22 action=accept comment="F: SRV-Yan SSH dari RhodesIsland"
add chain=forward dst-address=192.193.2.130 action=drop log=yes log-prefix="DROP-SRVYAN: " comment="F: Drop layanan lain ke SRV-Yan"
```

> [!TIP]
> **Jika MikroTik `R1`/`R2`/`R3` memblokir paket OSPF (jika masih ada sisa filter `chain=input` bawaan)**  
> Pada `no-defaults=yes` tidak ada filter `input`. Namun jika memakai router yang masih punya firewall default, jalankan (Modul 5 §0.4.d):
> `/ip firewall filter add chain=input action=accept protocol=ospf in-interface=ether2 place-before=0` (dan `ether3`).

---

### Langkah B.4 — Setup `SRV-Yan` pada VM Ubuntu Bridged

Gunakan **Laptop Kelompok #2** (berbeda dengan Laptop #1 Manajemen MikroTik):

#### B.4.1 Bridged Network Adapter & Dapatkan Static Lease `192.193.2.130`

1. Hubungkan port Ethernet Laptop #2 langsung ke **`R3 ether1`** menggunakan kabel UTP.
2. Pada pengaturan VM Ubuntu (VirtualBox / VMware):
   - Set Network Adapter 1 ke **Bridged Adapter** dan pilih interface Ethernet fisik/USB-LAN Laptop #2 (**bukan Wi-Fi**).
   - Set **Promiscuous Mode: Allow All** dan centang **Cable Connected** (Modul-GNS3).
   - Matikan adapter lain (seperti NAT adapter kedua) agar tidak ada dua default route yang membingungkan pengujian!
3. Nyalakan VM Ubuntu, cek nama interface (mis. `enp0s3` atau `eth0`) dan MAC address:
   ```bash
   ip -br link
   # Catat MAC address VM Ubuntu (<MAC-VM-UBUNTU>) dan masukkan ke static lease R3!
   ```
4. Setelah static lease di `R3` diisi `<MAC-VM-UBUNTU>`, perbarui DHCP di VM Ubuntu dan verifikasi IP `192.193.2.130/27`:
   ```bash
   # Untuk Ubuntu 22.04/24.04 (Netplan) atau Desktop (NetworkManager):
   sudo netplan apply
   # Alternatif jika memakai nmcli: sudo nmcli device reapply enp0s3
   # Alternatif jika dhclient terinstal: sudo dhclient -r && sudo dhclient -v
   ip -br addr
   ip route
   ```

#### B.4.2 Konfigurasi BIND9, NGINX & OpenSSH di Ubuntu VM

*(Jika paket belum terinstall, sambungkan sementara ke hotspot/WAN sebelum isolasi: `sudo apt update && sudo apt install -y bind9 bind9utils nginx openssh-server curl`.)*

1. **BIND9 (`/etc/bind/`)** — Ubuntu memakai `/etc/bind/named.conf` yang otomatis meng-include `named.conf.options` dan `named.conf.local`:
   ```bash
   sudo tee /etc/bind/named.conf.options > /dev/null << 'EOF'
   options {
       directory "/var/cache/bind";

       listen-on { any; };
       listen-on-v6 { none; };
       allow-query { any; };
       recursion yes;
       allow-recursion { any; };

       forwarders {
           1.1.1.1;
           8.8.8.8;
       };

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
   sudo systemctl restart named || sudo systemctl restart bind9
   sudo systemctl status named --no-pager || sudo systemctl status bind9 --no-pager
   ```

2. **NGINX (`/etc/nginx/sites-available/netics.org`)** — Ubuntu menggunakan `sites-available` & `sites-enabled` (berbeda dari `http.d/` di Alpine):
   ```bash
   sudo mkdir -p /var/www/netics
   # Salin isi index.html persis seperti di Langkah A.8.3 ke /var/www/netics/index.html
   sudo nano /var/www/netics/index.html

   sudo tee /etc/nginx/sites-available/netics.org > /dev/null << 'EOF'
   server {
       listen 80 default_server;
       server_name www.netics.org netics.org _;

       root /var/www/netics;
       index index.html;

       location / {
           try_files $uri $uri/ =404;
       }
   }
   EOF

   sudo rm -f /etc/nginx/sites-enabled/default
   sudo ln -sf /etc/nginx/sites-available/netics.org /etc/nginx/sites-enabled/netics.org
   sudo nginx -t
   sudo systemctl restart nginx
   ```

3. **OpenSSH & Firewall Lokal Ubuntu (`ufw`)**:
   ```bash
   sudo systemctl enable --now ssh
   # Jika ingin menguji SSH dengan user ubuntu atau root:
   sudo systemctl status ssh --no-pager

   # Pastikan UFW di Ubuntu tidak memblokir DNS/HTTP/SSH/ICMP dari luar!
   sudo ufw status
   # Jika status: active, izinkan port layanan atau matikan sementara:
   # sudo ufw allow 53 && sudo ufw allow 80/tcp && sudo ufw allow 22/tcp
   ```

---

### Langkah B.5 — Sambungkan Uplink WAN ITS (Ruang LP2) ke `R1 ether4`

1. Colokkan kabel Ethernet **WAN ITS** yang tersedia di ruang LP2 ke port **`ether4`** pada **`R1`**.
2. Di WinBox **`R1`**, pastikan DHCP client mendapatkan IP dari jaringan ITS dan route default aktif:
   ```mikrotik
   /ip dhcp-client print               # STATUS wajib "bound"
   /ip route print where dst-address=0.0.0.0/0
   /ping 8.8.8.8 count=3
   ```
3. Cek di **`R2`** dan **`R3`**: `/ip route print where ospf` wajib menampilkan `0.0.0.0/0` ber-flag `DAo`.

---

### Langkah B.6 — Matriks Verifikasi & Demo Penilaian Asisten (30 Menit)

Perbarui DHCP lease pada ketiga PC LP (**`RhodesIsland`**, **`Ursus`**, **`Laterano`**) dengan melepaskan lalu menyambungkan ulang Ethernet (`ipconfig /release && ipconfig /renew` di Windows atau `nmcli`/`netplan` di Linux), lalu siapkan untuk demo di hadapan asisten:

| No | Item Penilaian Asisten | Cara Verifikasi / Perintah | Target Hasil |
|---:|---|---|---|
| 1 | **Identity & IP Backbone** | `/system identity print` & `/ping 192.193.2.161..163` dari Laptop #1 | `R1`, `R2`, `R3` terkelola via `SW-Backbone` |
| 2 | **DHCP & Static Lease** | `ip -br addr` di `SRV-Yan` + `/ip dhcp-server lease print` di `R3` | `SRV-Yan` selalu `192.193.2.130`; PC LP sesuai pool |
| 3 | **OSPF (`ptp`, `passive`, no static)** | `/ip route print where static` (kosong), `/routing ospf neighbor print`, `/routing ospf interface print` | Semua neighbor `Full`; LAN & `ether5` `passive`; `ether4 R1` non-OSPF |
| 4 | **NAT & Internet WAN ITS** | `ping 8.8.8.8` & `nslookup google.com` di `RhodesIsland` & `Laterano` | Berhasil lewat `R1 ether4` masquerade & DNS forwarder |
| 5 | **DNS Authoritative (`netics.org`)** | `nslookup www.netics.org` & `nslookup ns1.netics.org` di semua PC LP | Resolve ke `192.193.2.130` via server `192.193.2.130` |
| 6 | **HTTP Server (`www.netics.org`)** | Buka browser di `RhodesIsland`, `Laterano`, `Ursus` ke `http://www.netics.org` | Tampil halaman HTML `"Selamat! ... Praktikum Jarkom! ... <KODE-KELOMPOK>"` |
| 7 | **Policy #1 (Semua → SRV-Yan)** | Dari `Ursus` & `Laterano`: DNS, HTTP (`www.netics.org`), `ping 192.193.2.130` | **BERHASIL** semua |
| 8 | **Policy #2 & #3 (SSH ke SRV-Yan)** | Dari `RhodesIsland`: `ssh <user>@192.193.2.130` vs dari `Ursus`/`Laterano` | `RhodesIsland` **BERHASIL**; `Ursus` & `Laterano` **DROP** |
| 9 | **Policy #4 (`Ursus` → non-SRV-Yan)** | Dari `Ursus`: `ping <IP-RhodesIsland>`, `ping <IP-Laterano>`, `ping 8.8.8.8` | Semua **DROP** |
| 10 | **Policy #5 (`RhodesIsland`/`Laterano` → `Ursus`)** | Dari `RhodesIsland` & `Laterano`: `ping <IP-Ursus>` | **BERHASIL** |
| 11 | **Firewall Counter & Log** | `/ip firewall filter print stats` & `/log print where message~"DROP-"` di `R2` & `R3` | Paket drop tercatat dengan prefix `DROP-URSUS:` & `DROP-SRVYAN:` |

---

## 4. Lampiran — Checklist Akhir & Troubleshooting Cepat

### Checklist Penyelesaian

- [ ] **Dokumen & VLSM**: Tabel Pembagian Subnet di `Praktikum Final.docx` sudah terisi untuk prefix `192.193.0.0/22` (termasuk Backbone `/27`, bukan `/28`).
- [ ] **Bagian A (GNS3)**: Semua router (`R1–R3`) saling ping via `ether5`; OSPF `Full` tanpa static route; `NAT1` menyuplai internet; BIND + NGINX + SSH berjalan di `SRV-Yan`; seluruh uji Firewall #1–#13 lulus; `.backup` & `.rsc` sudah tersimpan di masing-masing router + export portable `.gns3project`.
- [ ] **Bagian B (Fisik)**: Kabel sesuai port, MAC stiker cocok, RouterBOARD di-reset bersih, Laptop #1 mengelola via `SW-Backbone` (`192.193.2.164/27`), VM Ubuntu Bridged memperoleh `192.193.2.130/27`, kabel WAN ITS terpasang di `R1 ether4`, dan seluruh 11 item demo siap diuji asisten.

### Tabel Troubleshooting Cepat

| Gejala Masalah | Penyebab Umum | Solusi Cepat |
|---|---|---|
| **Backbone tidak cukup saat dihitung pakai `/28`** | `/28` hanya menyediakan `2^4 - 2 = 14` usable host, padahal `2^(3+1) = 16` | Wajib gunakan **`/27`** (`30` usable host): `192.193.2.160/27`. |
| **Duplikat static lease `SRV-Yan` (`.158` bound, `.130` waiting)** | `dhcp-yan` aktif sebelum static lease dibuat, lalu sempat di-`make-static` | Hapus lease lama (`/ip dhcp-server lease remove [find address=192.193.2.158]`), lalu `ip addr flush dev eth0 && udhcpc -i eth0 -q` di `SRV-Yan`. |
| **`originate-default` atau `redistribute-default` error** | Mengikuti sintaks lama RouterOS v6 | Pada RouterOS v7 gunakan `/routing ospf instance set [find name=ospf1] originate-default=if-installed`. |
| **OSPF neighbor tidak mau `Full` di RouterBOARD fisik** | Sisa rule `chain=input` bawaan RouterBOARD memblokir protokol `ospf` | Reset dengan `no-defaults=yes`, atau tambahkan rule accept `protocol=ospf` di `chain=input`. |
| **`SRV-Yan` dapat IP dari pool `.136–.158`, bukan `.130`** | MAC address pada lease `R3` tidak sama dengan `ip -br link`, atau VM memakai NAT bukan Bridged | Cek `ip -br link` di VM/GNS3, perbaiki MAC di `/ip dhcp-server lease`, pastikan adapter VM = Bridged Ethernet. |
| **Client bisa buka `www.netics.org`, tapi gagal `google.com`** | `forwarders` belum diisi di `named.conf.options`, atau `recursion no` | Pastikan di `/etc/bind/named.conf.options` tertulis `recursion yes;`, `allow-recursion { any; };`, dan `forwarders { 1.1.1.1; 8.8.8.8; };`. |
| **Ping dari `RhodesIsland` ke `Ursus` gagal padahal Policy #5 Accept** | Rule `established,related` di `R2` tidak berada di urutan teratas (terblokir rule `in-interface=ether4 drop` saat balas) | Pastikan rule `connection-state=established,related` berada di urutan **#0** pada `R2`. |
| **WinBox putus setelah `/import .rsc` di Bagian B** | File `.rsc` mencoba menambah ulang IP `ether5` atau menghapus interface yang sedang dipakai | Hapus baris konfigurasi `ether5` dari file `.rsc` sebelum di-import, atau gunakan Script Master pada B.3. |
| **Lampu indikator port Ethernet RouterBOARD mati** | Bug LED setelah upgrade/netinstall RouterOS | Jalankan `/system leds add interface=ether1 leds=led1 type=interface-activity` (s.d. `ether5`). |