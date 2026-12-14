# Daftar Screenshot — KVM/QEMU (Progres 2)

Folder ini berisi tangkapan layar **asli** (bukan mockup). Metodenya dibedakan:

- **[FB]** tangkapan framebuffer QEMU (`virsh screenshot ubuntu-kvm`) saat konsol VM menampilkan
  keluaran perintah yang benar-benar dijalankan di dalam guest.
- **[XT]** tangkapan piksel jendela `xterm` pada display virtual (`Xvfb`) di WSL2, tempat
  perintah host dijalankan langsung. Baris perintah ikut terlihat karena `set -v`.

| No | File | Isi | Metode | Status |
|----|------|-----|--------|--------|
| 1 | `01-host-wsl.png` | `/etc/os-release`, kernel WSL2, `nproc`, `free -h` | [XT] | ada |
| 2 | `02-vmx-dan-devkvm.png` | hitungan flag `vmx` (24), `/dev/kvm`, `lsmod \| grep kvm` | [XT] | ada |
| 3 | `03-install-selesai.png` | versi QEMU 10.2.1, libvirt 12.0.0, virt-install 5.1.0, paket terkait | [XT] | ada |
| 4 | `04-kvm-ok.png` | keluaran `kvm-ok` | [XT] | ada |
| 5 | `05-virt-host-validate.png` | `virt-host-validate qemu` (PASS + WARN) | [XT] | ada |
| 6 | `06-network-default.png` | `virsh net-list`, `net-info default`, `virbr0` | [XT] | ada |
| 7 | `07-virsh-list-all.png` | `virsh list --all` + `dominfo` | [XT] | ada |
| 8 | `08-domain-type-kvm.png` | `domain type='kvm'` + `info kvm` → `kvm support: enabled` | [XT] | ada |
| 9 | `09-instalasi-ubuntu.png` | layar installer Ubuntu Server 24.04 | — | **tidak tersedia** (layar instalasi sudah lewat; instalasi dikerjakan manual oleh Raihansyah) |
| 10 | `10-guest-login.png` | sesi login guest (banner MOTD + prompt `hannzd@ubuntuhannzd`) | [FB] | ada |
| 11 | `11-guest-detect-virt.png` | `systemd-detect-virt` = `kvm`, `nproc` = 2, `free -h` | [FB] | ada |
| 12 | `12-guest-ip.png` | `ip -brief addr` → `192.168.122.74/24` | [FB] | ada |
| 13 | `13-snapshot.png` | `virsh snapshot-list` + `snapshot-info fresh-install` | [XT] | ada |
| 14 | `14-vm-spesifikasi.png` | `dominfo` (2 vCPU, 2 GiB), `domblklist`, `qemu-img info` (20 GiB) | [XT] | ada |
| 15 | `15-guest-lsblk.png` | `lsblk` di guest: `vda` 20G, LVM `/` 10G, `/boot` 1,8G | [FB] | ada |

## Catatan

- Screenshot [XT] menampilkan baris perintah (efek `set -v`) beserta keluaran aslinya;
  tidak ada keluaran yang diketik ulang atau ditempel manual.
- Screenshot [FB] berasal dari framebuffer VM yang sedang berjalan; perintah dikirim ke
  konsol guest dan keluarannya tampil di layar sebelum ditangkap.
- Kalau dosen/asisten meminta screenshot “dari layar sendiri” (mis. Windows + jendela
  browser noVNC), silakan ambil ulang secara manual; isinya akan sama dengan file di atas.
- Untuk nomor 9, layar installer bisa difoto ulang hanya dengan mengulang instalasi
  (tidak dilakukan agar VM hasil instalasi tidak rusak).
