# Final Project Sistem Operasi — Kelompok 4

## Implementasi Multi-Hypervisor (Proxmox VE + KVM/QEMU + VirtualBox)

Mata Kuliah **Sistem Operasi** — Dosen Pengampu: **Ferdi Chahyadi, S.Kom., M.Cs.**
Program Studi Teknik Informatika · Fakultas Teknik dan Teknologi Kemaritiman
Universitas Maritim Raja Ali Haji · 2026

## Anggota Kelompok

| No | Nama | NIM | Bagian |
|----|------|-----|--------|
| 1 | Alfania Alika Safitri | 2501020136 | Ketua — Pengantar Virtualisasi & Hypervisor |
| 2 | Dwiansyah Ananta Tulus | 2501020127 | Proposal — Proxmox VE |
| 3 | Muhammad Raihansyah | 2501020117 | KVM/QEMU + libvirt |
| 4 | Muhammad Farhan | 2501020143 | VirtualBox + jaringan virtual |
| 5 | Fariska Melsa Zalfa | 2501020145 | Pengujian & perbandingan kinerja + demonstrasi |

## Pembagian Tugas

Sesuai bagian Pembagian Tugas pada [Proposal Proyek](./PROPOSAL_KELOMPOK-4_SO.pdf):

| No | Anggota | Tugas |
|----|---------|-------|
| 1 | Alfania Alika Safitri | Menyusun materi Pengantar Virtualisasi dan Hypervisor (pengertian, tipe hypervisor, serta perannya dalam sistem operasi), menyiapkan host dan virtualisasi perangkat keras, serta mengoordinasikan tim sebagai ketua. |
| 2 | Dwiansyah Ananta Tulus | Menginstal dan mengonfigurasi Proxmox VE, membuat dan mengelola mesin virtual di dalamnya, serta mendokumentasikan hasilnya. |
| 3 | Muhammad Raihansyah | Mengonfigurasi KVM/QEMU, membuat mesin virtual dengan akselerasi virtualisasi perangkat keras, serta mendokumentasikan hasilnya. |
| 4 | Muhammad Farhan | Menginstal dan mengonfigurasi VirtualBox, mengatur jaringan virtual, membuat mesin virtual, serta mendokumentasikan hasilnya. |
| 5 | Fariska Melsa Zalfa | Menyusun pengujian dan perbandingan kinerja antar hypervisor (waktu boot, CPU, RAM, disk, dan jaringan), serta menjadi penanggung jawab utama demonstrasi. |

## Status Hypervisor (Progres 2–4)

Diperbarui: 27 Desember 2026

| Hypervisor | Status | Bukti di repository |
|-----------|--------|---------------------|
| Proxmox VE | **Selesai (Progres 3–4)** — Proxmox VE 9.3.1 berjalan sebagai VM di VirtualBox; VM 100 `vm-teman` (Debian 12) diimpor dari disk `.qcow2` KVM ke `local-lvm`, lalu diuji snapshot/rollback, backup/restore, dan analisis performa | [`Project_Minggu_13.pdf`](./Project_Minggu_13.pdf), [`Project_Minggu_14.pdf`](./Project_Minggu_14.pdf) |
| KVM/QEMU + libvirt | **Selesai (Progres 2–4)** — terpasang di WSL2 Ubuntu; VM Ubuntu Server 24.04.5 (`ubuntu-kvm`) berjalan dengan akselerasi KVM; VM Debian 12 (`vm-teman`) dibuat dengan cloud-init, snapshot, dan backup `.qcow2` | [`kvm-qemu/README.md`](./kvm-qemu/README.md), `kvm-qemu/logs/`, `kvm-qemu/config/`, [`Project_Minggu_12.pdf`](./Project_Minggu_12.pdf), [`Project_Minggu_13.pdf`](./Project_Minggu_13.pdf), [`Project_Minggu_14.pdf`](./Project_Minggu_14.pdf) |
| VirtualBox | **Terdokumentasi (Progres 3–4)** — VirtualBox menjalankan Proxmox VE sebagai VM; karena tidak menyediakan KVM, VM di dalamnya memakai emulasi QEMU (`--kvm 0`); belum ada folder artefak khusus `virtualbox/` | [`Project_Minggu_13.pdf`](./Project_Minggu_13.pdf), [`Project_Minggu_14.pdf`](./Project_Minggu_14.pdf) |

## Struktur Repository

```text
.
├── README.md                 # dokumen ini
├── PROPOSAL_KELOMPOK-4_SO.pdf
├── Project_Minggu_12.pdf     # laporan Minggu 12 — Tahap Instalasi Hypervisor (KVM/QEMU + libvirt)
├── Project_Minggu_13.pdf     # laporan Minggu 13 — Tahap Integrasi Sistem dan Konfigurasi Jaringan
├── Project_Minggu_14.pdf     # laporan Minggu 14 — Tahap Pengujian Snapshot, Backup, dan Analisis Performa
└── kvm-qemu/                 # bagian Muhammad Raihansyah (KVM/QEMU + libvirt)
    ├── README.md
    ├── install_kvm.sh
    ├── create_vm.sh
    ├── verify.sh
    ├── config/
    ├── logs/
    └── screenshots/DAFTAR.md
```

## Progres 1 — Proposal Proyek

📄 [Proposal Projek Kelompok 4 (PDF)](./PROPOSAL_KELOMPOK-4_SO.pdf)

## Progres 2 — Instalasi Hypervisor (Minggu 12)

Instalasi KVM/QEMU + libvirt di WSL2 Ubuntu, pembuatan VM Ubuntu Server 24.04.5 dengan akselerasi KVM, dan snapshot `fresh-install`.

📄 [Laporan Minggu 12 — Implementasi Multi-Hypervisor (KVM/QEMU + libvirt): Tahap Instalasi Hypervisor (PDF)](./Project_Minggu_12.pdf)

## Progres 3 — Integrasi Sistem dan Konfigurasi Jaringan (Minggu 13)

Integrasi KVM/Libvirt dan Proxmox VE: provisioning VM Debian 12 (`vm-teman`) dengan cloud-init, jaringan virtual `virbr0` (KVM) dan `vmbr0` (Proxmox VE), serta impor disk `.qcow2` ke `local-lvm` Proxmox VE 9.3.1 yang berjalan di VirtualBox.

📄 [Laporan Minggu 13 — Implementasi Multi-Hypervisor (Proxmox VE + KVM): Tahap Integrasi Sistem dan Konfigurasi Jaringan (PDF)](./Project_Minggu_13.pdf)

## Progres 4 — Pengujian Snapshot, Backup, dan Analisis Performa (Minggu 14)

Pengujian siklus hidup VM dan backup portabel `.qcow2` di KVM, impor disk serta snapshot/rollback, backup `vzdump` dan restore `qmrestore` di Proxmox VE, serta analisis performa (CPU, RAM, SWAP, dan IO delay) antar-hypervisor.

📄 [Laporan Minggu 14 — Implementasi Multi-Hypervisor (Proxmox VE + KVM): Tahap Pengujian Snapshot, Backup, dan Analisis Performa (PDF)](./Project_Minggu_14.pdf)
