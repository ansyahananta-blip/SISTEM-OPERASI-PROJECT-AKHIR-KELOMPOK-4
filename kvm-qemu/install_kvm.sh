#!/usr/bin/env bash
# =============================================================================
# install_kvm.sh — Instalasi KVM/QEMU + libvirt
# Final Project Sistem Operasi — Kelompok 4
# Penanggung jawab: Muhammad Raihansyah (2501020117) — bagian KVM/QEMU
#
# Cara pakai (dari root repo):
#   sudo bash kvm-qemu/install_kvm.sh
#
# Seluruh keluaran perintah disalin ke kvm-qemu/logs/install.log
# =============================================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
LOG_FILE="$LOG_DIR/install.log"
mkdir -p "$LOG_DIR"
: > "$LOG_FILE"

# Semua output (stdout+stderr) tampil di layar dan tersimpan ke log
exec > >(tee -a "$LOG_FILE") 2>&1

TARGET_USER="${SUDO_USER:-${KVM_USER:-$USER}}"
PKGS=(cpu-checker qemu-system-x86 qemu-utils libvirt-daemon-system libvirt-clients \
      virtinst virt-manager bridge-utils ovmf)

section() { printf '\n\n========== %s ==========\n' "$*"; }
run() { printf '\n$ %s\n' "$*"; "$@"; printf '[exit=%s]\n' "$?"; }

echo "install_kvm.sh — mulai $(date -Is)"
echo "Hostname : $(hostname)"
echo "User     : $(id -un)  (target group untuk: $TARGET_USER)"

# ---------------------------------------------------------------------------
section "1. IDENTITAS HOST"
# ---------------------------------------------------------------------------
cat /etc/os-release 2>/dev/null | sed -n '1,6p'
echo "Kernel  : $(uname -r)"
echo "Arsitektur: $(uname -m)"
if grep -qi microsoft /proc/version 2>/dev/null; then
  echo "Lingkungan: WSL2 (Windows Subsystem for Linux) — KVM bersifat nested"
else
  echo "Lingkungan: Linux (bukan WSL)"
fi
echo "Memori:"; free -h
echo "Disk /:"; df -h / | tail -1

# ---------------------------------------------------------------------------
section "2. CEK VIRTUALISASI CPU (VT-x / AMD-V)"
# ---------------------------------------------------------------------------
FLAG_COUNT=$(grep -Ec '(vmx|svm)' /proc/cpuinfo 2>/dev/null || true)
echo "Jumlah baris CPU dengan flag vmx/svm: $FLAG_COUNT"
if [ "${FLAG_COUNT:-0}" -gt 0 ]; then
  echo "STATUS: virtualisasi CPU terdeteksi"
  grep -m1 -oE '(vmx|svm)' /proc/cpuinfo | head -1
else
  echo "STATUS: TIDAK ada flag vmx/svm — KVM tidak bisa dipakai tanpa akselerasi perangkat keras."
fi

if [ -e /dev/kvm ]; then
  ls -l /dev/kvm
  echo "STATUS: /dev/kvm tersedia"
else
  echo "STATUS: /dev/kvm TIDAK ada (modul kvm belum termuat / virtualisasi dinonaktifkan di BIOS)"
fi

# ---------------------------------------------------------------------------
section "3. INSTALASI PAKET (apt)"
# ---------------------------------------------------------------------------
run apt-get update

INSTALL_FAILED=()
for pkg in "${PKGS[@]}"; do
  echo
  echo "--- paket: $pkg ---"
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "$pkg" >/dev/null 2>&1 \
    || DEBIAN_FRONTEND=noninteractive apt-get install -y "$pkg" \
    || INSTALL_FAILED+=("$pkg")
  if dpkg -s "$pkg" >/dev/null 2>&1; then
    echo "OK   : $pkg $(dpkg-query -W -f='${Version}' "$pkg" 2>/dev/null)"
  else
    echo "GAGAL: $pkg tidak terpasang"
  fi
done
echo
if [ ${#INSTALL_FAILED[@]} -eq 0 ]; then
  echo "Semua paket terpasang."
else
  echo "Paket gagal terpasang: ${INSTALL_FAILED[*]}"
fi

# ---------------------------------------------------------------------------
section "4. VERSI PERANGKAT"
# ---------------------------------------------------------------------------
qemu-system-x86_64 --version 2>&1 | head -2
virsh --version 2>&1 | sed 's/^/libvirt: /'
virt-install --version 2>&1 | sed 's/^/virt-install: /'
echo -n "OS guest yang dikenal virt-install (ubuntu24.04): "
virt-install --osinfo list 2>/dev/null | grep -x 'ubuntu24.04' || echo "tidak ditemukan"

# ---------------------------------------------------------------------------
section "5. kvm-ok"
# ---------------------------------------------------------------------------
if command -v kvm-ok >/dev/null 2>&1; then
  run kvm-ok
else
  echo "kvm-ok tidak tersedia (paket cpu-checker gagal terpasang)"
fi

# ---------------------------------------------------------------------------
section "6. SERVICE libvirtd"
# ---------------------------------------------------------------------------
if systemctl list-unit-files 2>/dev/null | grep -q '^libvirtd'; then
  run systemctl enable --now libvirtd
  sleep 2
  systemctl --no-pager --lines=0 status libvirtd 2>&1 | head -12
else
  echo "Unit libvirtd tidak ada, memakai daemon modular (virtqemud)."
  run systemctl enable --now virtqemud.socket virtnetworkd.socket virtstoraged.socket
fi

# ---------------------------------------------------------------------------
section "7. TAMBAH USER KE GROUP libvirt & kvm"
# ---------------------------------------------------------------------------
if id "$TARGET_USER" >/dev/null 2>&1; then
  run usermod -aG libvirt,kvm "$TARGET_USER"
  echo "Group user $TARGET_USER sekarang:"
  id -nG "$TARGET_USER"
  echo "(perubahan group berlaku setelah login ulang)"
else
  echo "User $TARGET_USER tidak ditemukan, langkah dilewati."
fi

# ---------------------------------------------------------------------------
section "8. virt-host-validate"
# ---------------------------------------------------------------------------
if command -v virt-host-validate >/dev/null 2>&1; then
  virt-host-validate qemu 2>&1 || echo "[catatan] virt-host-validate mengembalikan status tidak nol (lihat baris WARN/FAIL di atas)"
else
  echo "virt-host-validate tidak tersedia"
fi

# ---------------------------------------------------------------------------
section "9. JARINGAN NAT DEFAULT libvirt"
# ---------------------------------------------------------------------------
run virsh net-list --all
run virsh net-start default
run virsh net-autostart default
run virsh net-list --all
if [ -e /proc/sys/net/ipv4/ip_forward ]; then
  echo -n "ip_forward: "; cat /proc/sys/net/ipv4/ip_forward
fi
ip -brief addr show virbr0 2>&1 || true

# ---------------------------------------------------------------------------
section "10. RINGKASAN"
# ---------------------------------------------------------------------------
echo "Log lengkap: $LOG_FILE"
echo "Selesai: $(date -Is)"
