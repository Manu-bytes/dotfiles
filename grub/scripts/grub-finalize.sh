#!/usr/bin/env bash
# scripts/grub-finalize.sh — Activa tema darkmatter, desactiva efi-bootnext,
#                          regenera grub.cfg y sincroniza al repositorio.
#
# Esquema asumido: UKI (Unified Kernel Image).
#   El kernel + initramfs + cmdline viven en /boot/EFI/Linux/arch-linux.efi
#   y las entradas de menú serán chainloader hacia ese .efi.
#
# USO:
#   sudo ./scripts/grub-finalize.sh
#
# Cambios aplicados a /etc/default/grub:
#   GRUB_THEME=/boot/grub/themes/darkmatter/theme.txt
#   GRUB_GFXMODE=auto
#   GRUB_DISABLE_BOOTNEXT=true   ← elimina las 7 entradas efi-bootnext-XXXX
#
# Salida: /boot/grub/grub.cfg regenerado y copiado a dotfiles/grub/grub.cfg.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
THEME_NAME="${THEME_NAME:-darkmatter}"
THEME_PATH="/boot/grub/themes/${THEME_NAME}/theme.txt"
ESP="/boot"
DEFAULT_GRUB="/etc/default/grub"
TS="$(date +%Y%m%d-%H%M%S)"

# ── Pre-flight ────────────────────────────────────────────────────────────────
if [ "$(id -u)" -ne 0 ]; then
  echo "ERROR: ejecute con sudo." >&2
  echo "       $ sudo \"$0\"" >&2
  exit 1
fi

if [ ! -f "$THEME_PATH" ]; then
  echo "ERROR: tema no encontrado en $THEME_PATH" >&2
  echo "       Asegúrese de haber copiado themes/darkmatter/ al ESP." >&2
  exit 1
fi

# ── Backup ────────────────────────────────────────────────────────────────────
# Private temp dir: a predictable /tmp path would let a local user plant a
# symlink and get root to write through it.
BACKUP_DIR="$(mktemp -d "${TMPDIR:-/var/tmp}/grub-finalize.XXXXXX")"
chmod 700 "$BACKUP_DIR"
BACKUP="${BACKUP_DIR}/default.grub.backup-${TS}"
install -m 0600 "$DEFAULT_GRUB" "$BACKUP"
echo "[ok] Backup: $BACKUP"

# ── Modificar /etc/default/grub ───────────────────────────────────────────────
# Eliminar líneas previas (comentadas o no) para evitar duplicados.
sed -i '/^#\?GRUB_THEME=/d; /^#\?GRUB_GFXMODE=/d; /^#\?GRUB_DISABLE_BOOTNEXT=/d' "$DEFAULT_GRUB"

# Añadir configuración al final con marcadores para futuras regeneraciones.
cat >> "$DEFAULT_GRUB" <<GRUBEOF

# ── Configuración añadida por scripts/grub-finalize.sh ──
GRUB_THEME=${THEME_PATH}
GRUB_GFXMODE=auto
GRUB_DISABLE_BOOTNEXT=true
GRUBEOF

echo "[ok] /etc/default/grub actualizado:"
grep -E "^GRUB_THEME|^GRUB_GFXMODE|^GRUB_DISABLE_BOOTNEXT" "$DEFAULT_GRUB"

# ── Regenerar initramfs/UKI ───────────────────────────────────────────────────
echo ""
echo "[step] mkinitcpio -P..."
if mkinitcpio -P 2>&1; then
  echo "[ok] mkinitcpio -P completado"
else
  echo "[error] mkinitcpio -P reportó problemas; abortando antes de regenerar grub.cfg." >&2
  echo "        El backup de /etc/default/grub está en: $BACKUP" >&2
  exit 1
fi

# ── Regenerar grub.cfg ────────────────────────────────────────────────────────
echo ""
echo "[step] grub-mkconfig -o /boot/grub/grub.cfg..."
grub-mkconfig -o /boot/grub/grub.cfg 2>&1 | tail -5

# ── Sincronizar al repositorio ────────────────────────────────────────────────
# Never write through a symlink planted in the (user-writable) checkout, and
# leave the synced file owned by the invoking user, not root.
if [ -L "${ROOT_DIR}/grub.cfg" ]; then
  echo "[error] ${ROOT_DIR}/grub.cfg es un enlace simbólico; abortando la copia." >&2
  exit 1
fi
cp --remove-destination /boot/grub/grub.cfg "${ROOT_DIR}/grub.cfg"
if [ -n "${SUDO_USER:-}" ]; then
  chown "${SUDO_USER}:" "${ROOT_DIR}/grub.cfg"
fi
echo "[ok] Sincronizado a ${ROOT_DIR}/grub.cfg"

# ── Verificación ──────────────────────────────────────────────────────────────
echo ""
echo "── Verificación ──"
echo ""
echo "Entradas de menú generadas:"
grep -cE "^menuentry" /boot/grub/grub.cfg
echo ""
echo "Tema aplicado:"
grep -nE "set theme=|loadfont.*darkmatter" /boot/grub/grub.cfg | head -3
echo ""
echo "Entradas efi-bootnext presentes (debe ser 0):"
grep -c "efi-bootnext" /boot/grub/grub.cfg
echo ""
echo "UKI chainloader presente:"
grep -nE "chainloader.*EFI/Linux|initrd.*img|linux.*vmlinuz" /boot/grub/grub.cfg | head -5
echo ""
echo "[done] Sistema listo. Reinicie para ver el menú con tema darkmatter."
echo "       Si quiere también deshabilitar entradas BootNext de la NVRAM,"
echo "       ejecute: sudo efibootmgr -b 000X -B   (X = cada Boot#### huérfano)"
