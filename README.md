# Final Project Sistem Operasi — Kelompok 4

## Implementasi Multi-Hypervisor (Proxmox VE + KVM/QEMU + VirtualBox)

Mata Kuliah **Sistem Operasi** — Dosen Pengampu: **Ferdi Chahyadi, S.Kom., M.Cs.**
Program Studi Teknik Informatika · Fakultas Teknik dan Teknologi Kemaritiman
Universitas Maritim Raja Ali Haji · 2026

## Anggota Kelompok

| No | Nama | NIM | Bagian |
|----|------|-----|--------|
| 1 | Alfania Alika Safitri | 2501020136 | — |
| 2 | Dwiansyah Ananta Tulus | 2501020127 | Proposal |
| 3 | Muhammad Raihansyah | 2501020117 | KVM/QEMU + libvirt |
| 4 | Muhammad Farhan | 2501020143 | — |
| 5 | Fariska Melsa Zalfa | 2501020145 | — |

## Status Hypervisor (Progres 2 — Instalasi)

Diperbarui: 14 Desember 2026

| Hypervisor | Progres 2: Instalasi | Bukti di repository |
|-----------|----------------------|---------------------|
| Proxmox VE | Belum ada artefak di repository (folder `proxmox/` belum ada) | — |
| KVM/QEMU + libvirt | **Selesai** — terpasang, VM Ubuntu Server 24.04.5 berjalan dengan akselerasi KVM | [`kvm-qemu/README.md`](./kvm-qemu/README.md), `kvm-qemu/logs/`, `kvm-qemu/config/` |
| VirtualBox | Belum ada artefak di repository (folder `virtualbox/` belum ada) | — |

## Struktur Repository

```text
.
├── README.md                 # dokumen ini
├── PROPOSAL_KELOMPOK-4_SO.pdf
└── kvm-qemu/                 # bagian Muhammad Raihansyah (KVM/QEMU + libvirt)
    ├── README.md
    ├── install_kvm.sh
    ├── create_vm.sh
    ├── verify.sh
    ├── config/
    ├── logs/
    └── screenshots/DAFTAR.md
```

## Progres 1

**Proposal Proyek**

📄 [Proposal Projek Kelompok 4 (PDF)](./PROPOSAL_KELOMPOK-4_SO.pdf)
