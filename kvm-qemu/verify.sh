#!/usr/bin/env bash
# =============================================================================
# verify.sh — Verifikasi instalasi KVM/QEMU dan VM uji
# Kelompok 4 / bagian KVM-QEMU — Muhammad Raihansyah (2501020117)
#
# Cara pakai:
#   sudo bash kvm-qemu/verify.sh
#
# Hasil disimpan ke kvm-qemu/logs/verifikasi.log
# =============================================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
LOG_FILE="$LOG_DIR/verifikasi.log"
VM_NAME="${VM_NAME:-ubuntu-kvm}"
mkdir -p "$LOG_DIR" "$SCRIPT_DIR/config"
: > "$LOG_FILE"
exec > >(tee -a "$LOG_FILE") 2>&1

section() { printf '\n========== %s ==========\n' "$*"; }

echo "verifikasi.log — dibuat $(date -Is)"
echo "host: $(uname -a)"

section "1. kvm-ok"
kvm-ok 2>&1; echo "[exit=$?]"

section "2. lsmod | grep kvm"
lsmod 2>/dev/null | grep -E '^kvm' || echo "modul kvm tidak terlihat"

section "3. /dev/kvm"
ls -l /dev/kvm 2>&1

section "4. Versi perangkat"
qemu-system-x86_64 --version 2>&1 | head -1
virsh --version 2>&1 | sed 's/^/libvirt: /'
virt-install --version 2>&1 | sed 's/^/virt-install: /'

section "5. virt-host-validate qemu"
virt-host-validate qemu 2>&1 || true

section "6. virsh list --all"
virsh list --all 2>&1

section "7. Tipe domain (harus kvm)"
virsh dumpxml "$VM_NAME" 2>&1 | grep -E "domain type" || echo "domain $VM_NAME belum ada"

section "7b. Akselerasi KVM di QEMU (QEMU monitor)"
virsh qemu-monitor-command "$VM_NAME" --hmp 'info kvm' 2>&1 || true

section "8. Info domain"
virsh dominfo "$VM_NAME" 2>&1

section "9. Disk domain"
virsh domblklist "$VM_NAME" 2>&1
echo
if [ -f "/var/lib/libvirt/images/${VM_NAME}.qcow2" ]; then
  qemu-img info -U "/var/lib/libvirt/images/${VM_NAME}.qcow2" 2>&1
fi

section "10. Jaringan"
virsh net-list --all 2>&1
virsh net-info default 2>&1
ip -brief addr show virbr0 2>&1 || true

section "11. Snapshot"
virsh snapshot-list "$VM_NAME" 2>&1 || true

section "12. Simpan XML konfigurasi VM"
if virsh dumpxml --inactive "$VM_NAME" > "$SCRIPT_DIR/config/${VM_NAME}.xml" 2>/dev/null; then
  echo "XML disimpan ke kvm-qemu/config/${VM_NAME}.xml"
  grep -E "domain type|vcpu|memory|mac address|source network|target dev" \
    "$SCRIPT_DIR/config/${VM_NAME}.xml"
else
  echo "Gagal menyimpan XML (domain belum ada)"
fi

section "13. Verifikasi DI DALAM GUEST (manual)"
cat <<'EOT'
Perintah berikut harus dijalankan manual di dalam VM (lewat konsol VNC),
karena membutuhkan login guest. Tempel hasilnya ke laporan:
  systemd-detect-virt        -> harus "kvm"
  nproc                      -> harus 2
  free -h                    -> total ~2.0 GiB
  lsblk                      -> disk 20G (vda)
  ip -brief addr             -> IP dari 192.168.122.0/24 (NAT libvirt)
  sudo dmidecode -s system-product-name  -> "KVM" (opsional)
EOT

echo
echo "Selesai: $(date -Is)"
echo "Log: $LOG_FILE"
