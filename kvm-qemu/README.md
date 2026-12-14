# KVM/QEMU + libvirt — Progres 2

Bagian **Muhammad Raihansyah (2501020117)** pada Final Project Sistem Operasi Kelompok 4
*Implementasi Multi-Hypervisor (Proxmox VE + KVM/QEMU + VirtualBox)*.

## 1. Tujuan

1. Memasang **KVM/QEMU + libvirt** pada host Linux.
2. Membuat **1 VM Ubuntu Server 24.04** dengan spesifikasi 2 vCPU, RAM 2 GB, disk 20 GB
   (qcow2, virtio), dan jaringan **NAT** (network `default` libvirt).
3. Membuktikan VM berjalan dengan **akselerasi KVM** (`domain type='kvm'`).
4. Menyimpan seluruh bukti (log, XML, screenshot) di repository.

## 2. Lingkungan Host (hasil pemeriksaan nyata)

| Komponen | Nilai |
|----------|-------|
| Perangkat | Acer Nitro ANV15-51, Intel Core i5-13420H |
| OS fisik | Windows 11 Home Single Language (build 26200), RAM 7,9 GB |
| Lingkungan Linux | **WSL2** — Ubuntu 26.04.1 LTS (Resolute Raccoon) |
| Kernel | `6.18.33.2-microsoft-standard-WSL2` |
| vCPU terlihat | 12 (`nproc`) |
| RAM WSL2 | 3,7 GiB total (konfigurasi default WSL) |
| Disk bebas di `/` | ± 954 GB |
| Flag virtualisasi | `grep -Ec '(vmx\|svm)' /proc/cpuinfo` = **24** |
| `/dev/kvm` | ada (`crw-rw---- root kvm`) |
| Modul kernel | `kvm` + `kvm_intel` termuat |

> Karena host fisik adalah Windows, KVM dijalankan **di dalam WSL2** (nested virtualization).
> Ini bukan KVM di Linux bare-metal, tetapi akselerasi perangkat keras tetap aktif
> (dibuktikan dengan `kvm-ok` dan `info kvm` pada QEMU monitor).

## 3. Langkah Instalasi yang Benar-benar Dijalankan

Semua perintah dijalankan di WSL2 Ubuntu 26.04, dengan `root` (via `wsl -u root`).
Skrip: [`install_kvm.sh`](./install_kvm.sh) — log: [`logs/install.log`](./logs/install.log).

1. Cek flag `vmx`/`svm` dan keberadaan `/dev/kvm`.
2. `apt-get update`
3. Pasang paket (satu per satu, dicatat statusnya):
   `cpu-checker`, `qemu-system-x86`, `qemu-utils`, `libvirt-daemon-system`,
   `libvirt-clients`, `virtinst`, `virt-manager`, `bridge-utils`, `ovmf`.
4. `kvm-ok` → `KVM acceleration can be used`.
5. `systemctl enable --now libvirtd` → `enabled`, `active (running)`.
   (Percobaan pertama di skrip salah mendeteksi unit lalu mencoba daemon modular;
   perintah ulang dijalankan manual dan berhasil — lihat bagian Kendala.)
6. `usermod -aG libvirt,kvm nitro` → user `nitro` masuk group `kvm` (991) dan `libvirt` (986).
7. `virt-host-validate qemu` → 12 PASS, 2 WARN (IOMMU & secure guest).
8. `virsh net-start default` + `virsh net-autostart default` → network NAT aktif,
   `virbr0` = `192.168.122.1/24`, `ip_forward = 1`.
9. Membuat VM: [`create_vm.sh`](./create_vm.sh) dengan ISO
   `ubuntu-24.04.5-live-server-amd64.iso` (SHA256 cocok dengan `SHA256SUMS` resmi:
   `97f3d7ffb032c3eb3b23d2c8be9cc76e60c2c1f2c0146ba5ba9fe01cafae0fd8`).

Versi perangkat yang benar-benar terpasang:

| Perangkat | Versi |
|-----------|-------|
| QEMU | 10.2.1 (Debian 1:10.2.1+ds-1ubuntu3.4) |
| libvirt | 12.0.0 |
| virt-install / virt-manager | 5.1.0 |
| cpu-checker (`kvm-ok`) | 0.7-1.4build1 |
| OVMF | 2025.11-3ubuntu7.4 |
| bridge-utils | 1.7.1-4ubuntu3 |

## 4. Konfigurasi VM `ubuntu-kvm`

| Item | Nilai |
|------|-------|
| Nama domain | `ubuntu-kvm` |
| vCPU | 2 |
| Memori | 2097152 KiB (2 GiB) |
| Disk | 20 GB, format `qcow2`, bus `virtio` (`/var/lib/libvirt/images/ubuntu-kvm.qcow2`) |
| Jaringan | network `default` (NAT), model `virtio`, MAC `52:54:00:01:ac:12` |
| OS variant | `ubuntu24.04` |
| Firmware | SeaBIOS (BIOS) |
| Konsol | VNC `0.0.0.0:5901` (diakses lewat noVNC `localhost:6080`) |
| Autostart | enable |

XML lengkap: [`config/ubuntu-kvm.xml`](./config/ubuntu-kvm.xml).

## 5. Hasil Verifikasi

Sumber: [`logs/verifikasi.log`](./logs/verifikasi.log) (dibuat ulang setiap `verify.sh` dijalankan).

| Pemeriksaan | Perintah | Hasil |
|-------------|----------|-------|
| Akselerasi tersedia | `kvm-ok` | `INFO: /dev/kvm exists` / `KVM acceleration can be used` |
| Modul kernel | `lsmod \| grep kvm` | `kvm_intel` (dipakai 4), `kvm` (dipakai 3) |
| Domain terdaftar | `virsh list --all` | `ubuntu-kvm` — running |
| Tipe domain | `virsh dumpxml ubuntu-kvm \| grep "domain type"` | `<domain type='kvm'>` |
| Akselerasi di QEMU | `virsh qemu-monitor-command ubuntu-kvm --hmp 'info kvm'` | `kvm support: enabled` |
| Validasi host | `virt-host-validate qemu` | 12 PASS, 2 WARN (IOMMU, SEV) |
| Network NAT | `virsh net-list --all` | `default` active, autostart yes |
| Snapshot | `virsh snapshot-list ubuntu-kvm` | `fresh-install` (internal, 2026-12-14 23:44:17, state running) |
| IP guest dari host | `virsh domifaddr ubuntu-kvm` | `192.168.122.74/24` (MAC `52:54:00:01:ac:12`) |

Verifikasi **di dalam guest** — detail lengkap di
[`logs/guest-verifikasi.log`](./logs/guest-verifikasi.log) (keluaran dibaca langsung dari
konsol VM, tangkapan layar `logs/guest-console.png`):

| Perintah di guest | Hasil | Status |
|-------------------|-------|--------|
| `systemd-detect-virt` | `kvm` | sesuai |
| `nproc` | `2` | sesuai |
| `free -h` | total `1,9Gi` | sesuai (± 2 GB) |
| `lsblk` | `vda` 20G, LVM `/` 10G, `/boot` 1,8G | sesuai (disk 20 GB) |
| `ip -brief addr` | `enp1s0` = `192.168.122.74/24` | sesuai (NAT) |

Identitas guest: **Ubuntu 24.04.5 LTS**, hostname `ubuntuhannzd`, user `hannzd`.
Installer memakai LVM; logical volume `/` yang dibuat otomatis berukuran 10 GiB dan
masih menyisakan ruang di volume group (tidak diubah karena di luar kebutuhan Progres 2).

## 6. Kendala yang Benar-benar Terjadi dan Solusinya

1. **`sudo` minta password interaktif.**
   Solusi: perintah root dijalankan lewat `wsl -d Ubuntu-26.04 -u root` (tanpa menyimpan
   password di mana pun), satu perintah pada satu waktu.
2. **Skrip gagal mendeteksi `libvirtd`** sehingga masuk ke cabang "daemon modular" dan
   `virtqemud.socket` tidak ada di Ubuntu 26.04.
   Solusi: `systemctl enable --now libvirtd` dijalankan ulang dan berhasil
   (`enabled`, `active (running)`).
3. **`usermod` mengenai user `root`**, bukan `nitro`, karena skrip dijalankan sebagai root
   (`SUDO_USER` kosong).
   Solusi: `usermod -aG libvirt,kvm nitro` dijalankan terpisah.
4. **Distro WSL2 terminate otomatis** setiap perintah `wsl` selesai, sehingga proses QEMU
   ikut mati (`shut off (failed)`).
   Solusi: sesi WSL ditahan dengan proses latar belakang (`sleep`), domain diberi
   `virsh autostart`, dan noVNC dipasang sebagai service systemd (`novnc.service`).
5. **CD-ROM domain kosong dan boot order hanya `hd`** → VM berhenti di
   `Boot failed: not a bootable disk`.
   Solusi: ISO dipasang ulang ke `sda` dan boot order diubah menjadi `cdrom,hd`
   (dilakukan lewat edit XML karena `virt-xml` 5.1 menolak `--update`).
6. **`qemu-img info` gagal saat VM hidup** (`Failed to get shared "write" lock`).
   Solusi: `verify.sh` memakai `qemu-img info -U`.
7. **WARN pada `virt-host-validate`**: IOMMU tidak tersedia dan SEV/TDX tidak ada.
   Ini keterbatasan nested virtualization WSL2, tidak memengaruhi pembuatan VM.
8. **`virt-manager` tidak bisa dibuka** di WSL2 (tidak ada display GUI).
   Pengelolaan VM dilakukan lewat `virsh` dan konsol VNC/noVNC.
9. **Pesan `[FAILED] Failed unmounting cdrom.mount` saat reboot pertama** setelah
   instalasi selesai. Penyebab: media instalasi (ISO) masih terpasang di CD-ROM virtual,
   sehingga installer meminta media dilepas sebelum reboot.
   Solusi: domain dimatikan, source ISO dilepas dari `sda`, boot order diubah ke `hd`,
   lalu domain dinyalakan lagi — sistem hasil instalasi boot normal dari `vda`.
10. **Konsol VNC tidak menerima ketikan** sampai area layar diklik.
    Solusi: klik sekali di area konsol noVNC sebelum mengetik.

## 7. Status

**Selesai** — KVM/QEMU + libvirt terpasang, VM `ubuntu-kvm` (Ubuntu Server 24.04.5)
berjalan dengan akselerasi KVM (`domain type='kvm'`, `systemd-detect-virt` = `kvm`),
snapshot `fresh-install` dibuat, dan bukti tersimpan di `logs/` serta `config/`.

## 8. Yang Masih Harus Dikerjakan Manual

1. Tangkapan layar sudah tersedia di [`screenshots/`](./screenshots/DAFTAR.md) (14 file):
   layar host diambil dari terminal X berisi keluaran nyata, layar guest dari framebuffer
   QEMU. Yang belum ada hanya `09-instalasi-ubuntu.png` karena layar installer sudah lewat.
   Silakan ambil ulang manual bila dosen meminta screenshot dari layar sendiri.
2. (Opsional) memperluas logical volume `/` di guest bila ingin memakai seluruh 18,2 GiB
   volume group: `sudo lvextend -l +100%FREE /dev/ubuntu-vg/ubuntu-lv && sudo resize2fs /dev/ubuntu-vg/ubuntu-lv`.

## 9. Catatan Keterbatasan

- KVM berjalan **nested di WSL2**, bukan di Linux native. Kinerja lebih rendah daripada
  KVM bare-metal dan fitur seperti IOMMU/passthrough, SEV, serta nested VM di dalam guest
  tidak tersedia.
- RAM WSL2 hanya 3,7 GiB (default), sehingga VM 2 GiB menyisakan memori terbatas untuk host.
  RAM WSL2 dapat dinaikkan lewat `%UserProfile%\.wslconfig` bila diperlukan.
- Host fisik Windows, jadi Proxmox VE (bagian anggota lain) kemungkinan juga memerlukan
  nested virtualization; hal ini di luar cakupan dokumen ini.
