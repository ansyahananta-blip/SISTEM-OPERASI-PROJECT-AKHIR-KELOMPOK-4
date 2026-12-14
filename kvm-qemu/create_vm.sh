#!/usr/bin/env bash
# =============================================================================
# create_vm.sh — Membuat VM uji ubuntu-kvm (Ubuntu Server 24.04)
# Final Project Sistem Operasi — Kelompok 4 / bagian KVM-QEMU
# Muhammad Raihansyah (2501020117)
#
# Spesifikasi: 2 vCPU, 2048 MB RAM, disk 20 GB qcow2 (virtio), jaringan NAT
#              (network "default" libvirt), akselerasi KVM.
#
# Cara pakai:
#   sudo bash kvm-qemu/create_vm.sh /path/ubuntu-24.04.x-live-server-amd64.iso
#
# Setelah domain dibuat, installer Ubuntu berjalan di konsol VNC.
# Instalasi OS diselesaikan manual (lihat kvm-qemu/README.md bagian kendala).
# =============================================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
mkdir -p "$LOG_DIR"
exec > >(tee -a "$LOG_DIR/create-vm.log") 2>&1

ISO="${1:-}"
VM_NAME="${VM_NAME:-ubuntu-kvm}"
VCPUS="${VCPUS:-2}"
RAM_MB="${RAM_MB:-2048}"
DISK_GB="${DISK_GB:-20}"
DISK_PATH="${DISK_PATH:-/var/lib/libvirt/images/${VM_NAME}.qcow2}"
VNC_PORT="${VNC_PORT:-5901}"

if [ -z "$ISO" ] || [ ! -f "$ISO" ]; then
  echo "Penggunaan: sudo bash $0 /path/ke/ubuntu-24.04.x-live-server-amd64.iso"
  exit 1
fi
echo "ISO: $ISO ($(stat -c%s "$ISO") byte)"
echo "Mulai: $(date -Is)"

if ! virsh net-info default >/dev/null 2>&1; then
  echo "Network 'default' belum ada. Jalankan dulu kvm-qemu/install_kvm.sh"
  exit 1
fi
virsh net-list --all

if virsh dominfo "$VM_NAME" >/dev/null 2>&1; then
  echo "Domain '$VM_NAME' sudah ada — tidak dibuat ulang."
  virsh dominfo "$VM_NAME"
  exit 0
fi

echo
echo "Membuat domain $VM_NAME (${VCPUS} vCPU, ${RAM_MB} MB, ${DISK_GB} GB qcow2) ..."
virt-install \
  --connect qemu:///system \
  --name "$VM_NAME" \
  --vcpus "$VCPUS" \
  --memory "$RAM_MB" \
  --disk path="$DISK_PATH",size="$DISK_GB",format=qcow2,bus=virtio \
  --os-variant ubuntu24.04 \
  --network network=default,model=virtio \
  --cdrom "$ISO" \
  --graphics vnc,listen=0.0.0.0,port="$VNC_PORT" \
  --noautoconsole

echo "[exit=$?]"
echo
echo "Domain dibuat. Installer Ubuntu Server tampil di konsol VNC:"
echo "  host: 127.0.0.1  port: $VNC_PORT  (dari Windows: localhost:$VNC_PORT)"
echo
virsh list --all
echo "Selesai: $(date -Is)"
