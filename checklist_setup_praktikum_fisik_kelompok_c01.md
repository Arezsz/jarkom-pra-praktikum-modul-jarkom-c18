# Checklist Setup Praktikum Fisik — Kelompok C01 (`192.193.0.0/22`)

> **Ringkasan Eksekusi Cepat (Bagian B — Sesi 2 Jam)**  
> Gunakan dokumen ini sebagai *cheat sheet* lapangan. Semua langkah penting dari persiapan malam ini, urutan colok kabel, setup router, aktivasi `SRV-Yan`, hingga bersih-bersih pasca-praktikum dirangkum di sini.

---

## 1. Malam Ini / Sebelum Masuk Lab

### A. Laptop `SRV-Yan` (`fairuz-LOQ-15IAX9` — Ubuntu Native)
- [ ] **Perbaiki typo CSS kecil** di `/var/www/netics/index.html` (`- {` → `* {`):
  ```bash
  sudo sed -i 's/^- {/\* {/' /var/www/netics/index.html
  ```
- [ ] **Status layanan:** `named`, `nginx`, dan `ssh` sudah `enabled` & aktif. Tidak perlu di-`disable`.
- [ ] *(Opsional)* Jika sempat terhubung ke Wi-Fi publik kampus sebelum masuk lab, matikan sementara:
  ```bash
  sudo systemctl stop named nginx ssh
  ```
  *(Nanti di lab tinggal nyalakan lagi dengan `sudo systemctl start named nginx ssh`.)*

### B. Laptop #1 Manajemen (WinBox & `.rsc`)
- [ ] Pastikan **WinBox** terbaru sudah terinstal (Windows `.exe` / WinBox 4 Linux / Wine).
- [ ] Simpan 3 file **`R1-final.rsc`**, **`R2-final.rsc`**, **`R3-final.rsc`** dalam 1 folder dengan format **`UTF-8` tanpa BOM** dan ekstensi asli `.rsc` (bukan `.rsc.txt`).
- [ ] Siapkan dongle **USB-to-LAN** jika laptop tidak memiliki port RJ45.
- [ ] Set IP statis Ethernet ke **`192.193.2.164/27`** (Netmask `255.255.255.224`, **kosongkan Gateway & DNS**):
  - **Ubuntu (`nmcli`):**
    ```bash
    ip -br link
    nmcli connection add type ethernet ifname <nama-eth> con-name backbone-lab ipv4.method manual ipv4.addresses 192.193.2.164/27
    nmcli connection up backbone-lab
    ```
  - **Windows:** `Win + R` → `ncpa.cpl` → Ethernet → Properties → IPv4 → Manual (`192.193.2.164` / `255.255.255.224`, tanpa Gateway).

---

## 2. Urutan Colok Kabel Fisik (Total 11 Kabel UTP)

> **Ingat:** Port berlabel `1–5` di bodi MikroTik = `ether1`–`ether5`. Selalu baca angka di bodi dan cek flag **`R` (Running)** di WinBox (`/interface print`).

1. **Tahap 1 — Backbone & Manajemen (4 Kabel) [Pasang Duluan]:**
   - `R1 ether5`, `R2 ether5`, `R3 ether5` → `SW-Backbone`
   - **Laptop #1 (Manajemen)** → `SW-Backbone`
2. **Tahap 2 — Link Antar-Router & `SRV-Yan` (4 Kabel):**
   - `R1 ether2` ↔ `R2 ether2`
   - `R2 ether3` ↔ `R3 ether2`
   - `R1 ether3` ↔ `R3 ether3`
   - **Laptop `SRV-Yan`** → `R3 ether1`
3. **Tahap 3 — PC Lab Client (3 Kabel):**
   - **PC RhodesIsland** → `R1 ether1`
   - **PC Ursus** → `R2 ether4`
   - **PC Laterano** → `R3 ether4`
4. **Tahap 4 — Internet WAN ITS (1 Kabel) [Pasang Paling Terakhir]:**
   - **Port WAN Lab ITS** → `R1 ether4`

---

## 3. Setup RouterBOARD (`R1`, `R2`, `R3`) di Lab

1. **Matikan Wi-Fi** di Laptop #1 sementara agar MAC Discovery WinBox lancar (jika router tidak muncul di tab *Neighbors*, matikan sementara Firewall OS / `sudo ufw disable`).
2. Login ke tiap RouterBOARD via **WinBox (MAC Address)** → buka **New Terminal** → hapus `defconf` bawaan pabrik:
   ```mikrotik
   /system reset-configuration no-defaults=yes
   ```
   *(Jika muncul popup Default Configuration, klik **Remove Configuration**, jangan klik OK.)*
3. Tunggu ±30–60 detik, login ulang via **MAC Address** (`admin`, password kosong), lalu pasang Identity + IP `ether5` Backbone:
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
4. Login ulang WinBox via **IP Backbone** (`192.193.2.161`, `.162`, `.163`).
5. **Cek MAC `SRV-Yan` dulu** (`ip -br link` di laptop `SRV-Yan`) → ganti `<MAC-VM-UBUNTU>` di dalam file **`R3-final.rsc`**.
6. Drag-and-drop file `.rsc` ke menu **Files** WinBox masing-masing router, lalu jalankan di New Terminal:
   ```mikrotik
   /import file-name=R1-final.rsc   # di R1
   /import file-name=R2-final.rsc   # di R2
   /import file-name=R3-final.rsc   # di R3
   ```
   *Verifikasi:* Muncul **`Script file loaded and executed successfully`**.

> **Ganti MAC `SRV-Yan` Mendadak di `R3` (Tanpa Reset):**
> ```mikrotik
> /ip dhcp-server lease remove [find server=dhcp-yan dynamic=yes]
> /ip dhcp-server lease set [find address=192.193.2.130] mac-address=<MAC-BARU>
> ```

---

## 4. Wajib Dilakukan di `SRV-Yan` Setelah Colok `R3 ether1`

1. **Matikan Wi-Fi** di laptop `SRV-Yan`.
2. Pastikan kabel LAN sudah mendapat IP **`192.193.2.130/27`** dari `R3`:
   ```bash
   sudo nmcli device reapply <nama-eth>
   ip -br addr show <nama-eth>
   ```
   *(Jika belum dapat `.130`, jalankan `nmcli device disconnect <nama-eth> && nmcli device connect <nama-eth>`.)*
3. **WAJIB Restart `named` setelah IP `.130` aktif** agar BIND9 mendengarkan interface Ethernet:
   ```bash
   sudo systemctl start named nginx ssh
   sudo systemctl restart named
   sudo systemctl --no-pager status named nginx ssh | grep -E "●|Active:"
   ```
4. **Verifikasi lokal cepat:**
   ```bash
   nslookup www.netics.org 192.193.2.130
   curl -s http://192.193.2.130 | grep -E "Selamat|Kelompok C01"
   ```
5. **Catatan SSH Demo:** Untuk uji SSH dari `RhodesIsland`, gunakan user Ubuntu:
   ```bash
   ssh fairuz@192.193.2.130
   ```

---

## 5. Setup & Pengujian PC Lab Client (`RhodesIsland`, `Ursus`, `Laterano`)

1. Pastikan IPv4 di ketiga PC Lab diset **Automatic (DHCP)** untuk IP dan DNS (bersihkan sisa IP statis kelompok sebelumnya).
2. Perbarui DHCP & bersihkan cache DNS:
   - **Windows (CMD):** `ipconfig /release && ipconfig /renew && ipconfig /flushdns && ipconfig /all`
   - **Linux:** `sudo nmcli device reapply <nama-eth> && ip -br addr && resolvectl status`
3. **Checklist Demo Cepat (10 Poin):**
   - [ ] Laptop #1 (`192.193.2.164`) bisa ping & WinBox ke `192.193.2.161–.163`.
   - [ ] `SRV-Yan` dapat `192.193.2.130/27` (static bound); semua client dapat DNS `192.193.2.130`.
   - [ ] `/ip route print where static` kosong di `R1`, `R2`, `R3`; semua rute jauh `DAo`.
   - [ ] `RhodesIsland` & `Laterano` bisa `ping 8.8.8.8` dan `nslookup google.com`.
   - [ ] Semua client buka **`http://www.netics.org`** (pakai Incognito jika perlu) → tampil **Kelompok C01**.
   - [ ] `Ursus` & `Laterano` bisa DNS, HTTP, dan `ping 192.193.2.130`.
   - [ ] `RhodesIsland` **BERHASIL** `ssh fairuz@192.193.2.130`; `Ursus` & `Laterano` **DROP** (timeout).
   - [ ] `Ursus` ping `RhodesIsland`, `Laterano`, `8.8.8.8` → semua **DROP** (timeout).
   - [ ] `RhodesIsland` & `Laterano` ping `Ursus` → **BERHASIL**.
   - [ ] Tunjukkan bukti log & counter di `R2`/`R3`:
     ```mikrotik
     /ip firewall filter print stats
     /log print where message~"DROP-"
     ```

---

## 6. Bersih-Bersih Setelah Praktikum Selesai

- **Di Laptop `SRV-Yan` (`fairuz-LOQ-15IAX9`):** Matikan permanen servis server agar tidak membebani laptop dan port tidak terbuka:
  ```bash
  sudo systemctl disable --now named nginx ssh
  ```
- **Di Laptop #1 Manajemen (jika Ubuntu):** Hapus profil IP statis lab:
  ```bash
  nmcli connection delete backbone-lab
  ```