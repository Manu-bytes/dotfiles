#!/usr/bin/env bash
set -euo pipefail

if ((EUID != 0)); then
  echo "Ejecuta el script con sudo: sudo \"$0\""
  exit 1
fi

command -v ufw >/dev/null || {
  echo "No se encontró UFW."
  exit 1
}
command -v ip >/dev/null || {
  echo "No se encontró ip."
  exit 1
}

mapfile -t interfaces < <(
  ip -o link show | awk -F': ' '{print $2}' | cut -d@ -f1
)

echo "Interfaces disponibles:"
select iface in "${interfaces[@]}"; do
  [[ -n "${iface:-}" ]] && break
  echo "Elige un número válido."
done
uplink="$iface"

echo
echo "Nombre del puente libvirt, por ejemplo virbr11:"
read -r bridge

if [[ ! "$bridge" =~ ^virbr[0-9]+$ ]]; then
  echo "Nombre de puente inválido: debe ser virbrN (por ejemplo virbr11)." >&2
  exit 1
fi

if ! ip link show "$bridge" >/dev/null 2>&1; then
  echo "No se encontró la interfaz '$bridge'. Comprueba el nombre."
  exit 1
fi

echo "Subred de la VM en formato CIDR, por ejemplo 192.168.134.0/24:"
read -r subnet

# IPv4 CIDR: four octets 0-255 and a prefix 0-32.
cidr_ok=0
if [[ "$subnet" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}/([0-9]|[12][0-9]|3[0-2])$ ]]; then
  cidr_ok=1
  IFS=. read -r o1 o2 o3 o4 _ <<< "${subnet%/*}"
  for o in "$o1" "$o2" "$o3" "$o4"; do
    (( 10#$o <= 255 )) || cidr_ok=0
  done
fi
if (( cidr_ok == 0 )); then
  echo "Subred inválida: se espera IPv4/N (por ejemplo 192.168.134.0/24)." >&2
  exit 1
fi

echo
echo "Se aplicarán estas reglas:"
echo "  DHCP y DNS entrantes por $bridge"
echo "  Reenvío de $subnet desde $bridge hacia $uplink"
read -r -p "¿Continuar? [s/N] " confirm
[[ "$confirm" =~ ^[sS]$ ]] || exit 0

ufw allow in on "$bridge" to any port 67 proto udp
ufw allow in on "$bridge" to any port 53 proto udp
ufw allow in on "$bridge" to any port 53 proto tcp
ufw route allow in on "$bridge" out on "$uplink" from "$subnet" to any

echo
echo "Reglas aplicadas. Estado actual:"
ufw status numbered
