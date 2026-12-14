# Daftar Screenshot Manual — KVM/QEMU (Progres 2)

Semua screenshot **harus kamu ambil sendiri** dari layar asli (tidak boleh hasil editan/rekayasa).
Simpan dengan nama file di bawah ini, di dalam folder `kvm-qemu/screenshots/`, lalu commit.

Host yang dipakai: **WSL2 Ubuntu 26.04 di Windows 11** (Acer Nitro ANV15-51).
Buka terminal WSL dari Windows: `wsl -d Ubuntu-26.04`.

| No | Nama file yang disarankan | Yang harus difoto | Perintah / layar |
|----|---------------------------|-------------------|------------------|
| 1 | `01-host-wsl.png` | Identitas host: WSL2 Ubuntu, kernel, RAM | `cat /etc/os-release; uname -r; free -h` |
| 2 | `02-vmx-dan-devkvm.png` | Flag vmx dan `/dev/kvm` | `grep -Ec '(vmx\|svm)' /proc/cpuinfo; ls -l /dev/kvm` |
| 3 | `03-install-selesai.png` | Akhir proses `install_kvm.sh` (bagian ringkasan/versi paket) | `tail -40 ~/.../kvm-qemu/logs/install.log` |
| 4 | `04-kvm-ok.png` | Output `kvm-ok` | `kvm-ok` |
| 5 | `05-virt-host-validate.png` | Hasil validasi host | `virt-host-validate qemu` |
| 6 | `06-network-default.png` | Network NAT `default` aktif + `virbr0` | `virsh net-list --all; ip -brief addr show virbr0` |
| 7 | `07-virsh-list-all.png` | Daftar domain | `virsh list --all` |
| 8 | `08-domain-type-kvm.png` | Bukti akselerasi: `domain type='kvm'` | `virsh dumpxml ubuntu-kvm \| grep "domain type"` |
| 9 | `09-instalasi-ubuntu.png` | Layar installer Ubuntu Server 24.04 di konsol VM | VNC ke `localhost:5901` saat instalasi |
| 10 | `10-guest-login.png` | Login ke dalam VM, tampak prompt guest | Konsol VNC setelah instalasi selesai |
| 11 | `11-guest-detect-virt.png` | Bukti guest berjalan di atas KVM | Di dalam VM: `systemd-detect-virt; nproc; free -h; lsblk` |
| 12 | `12-guest-ip.png` | Guest dapat IP dari NAT libvirt | Di dalam VM: `ip -brief addr` |
| 13 | `13-snapshot.png` | Snapshot `fresh-install` ada | `virsh snapshot-list ubuntu-kvm` |
| 14 | `14-vm-spesifikasi.png` | vCPU/RAM/disk sesuai target | `virsh dominfo ubuntu-kvm; virsh domblklist ubuntu-kvm` |

Catatan:

- `virt-manager` ikut terpasang, tetapi **tidak bisa dibuka** di WSL2 (tidak ada display GUI).
  Kalau ingin screenshot GUI virt-manager, jalankan dari Linux desktop/VM lain, atau lewati.
- Untuk VNC di Windows gunakan klien VNC apa pun (RealVNC Viewer / TigerVNC / UltraVNC) ke
  `localhost:5901`. Jangan simpan password VNC di repo.
- Screenshot yang belum diambil jangan dibuatkan file placeholder — biarkan tidak ada.
