# Configuración GRUB para esta estación

## Resumen

Configuración de GRUB 2.16 con menú gráfico personalizado (tema `darkmatter`),
esquema **Unified Kernel Image (UKI)**, y entradas artesanales (Memtest86+,
Reboot, Shutdown).

**Disco de arranque:** `<disk>` (GPT).
**Partición EFI:** `<disk>1` (FAT32, UUID `<ESP-UUID>`, PARTUUID `<ESP-PARTUUID>`).
**Partición rootfs:** `<disk>2` (ext4, UUID `<ROOT-UUID>`).
**Hint GRUB:** `<hd>,gpt1` para ESP, `<hd>,gpt2` para rootfs.

> Sustituye los marcadores por los valores de tu máquina (`blkid`, `lsblk -f`).

---

## Estructura del repositorio

```
grub/
├── README.md                    este archivo
├── grub.cfg                     no versionado: generado por grub-mkconfig (.gitignore)
├── themes/
│   ├── darkmatter/              tema gráfico activo (49 iconos + 4 fuentes + assets)
│   └── starfield/               tema legacy (reserva)
└── scripts/
    └── grub-finalize.sh         activa tema darkmatter + desactiva bootnext + regenera
```

---

## Procedimiento de instalación manual

Esta configuración se construyó siguiendo el flujo canónico de Arch Linux.
A continuación, los pasos exactos en orden.

### 1. Instalación de GRUB en el ESP

```bash
sudo grub-install \
  --target=x86_64-efi \
  --efi-directory=/boot \
  --bootloader-id=GRUB \
  --recheck
```

Esto genera el binario EFI (`/boot/EFI/GRUB/grubx64.efi`), los 289 módulos
en `/boot/grub/x86_64-efi/`, las traducciones (`locale/`) y las fuentes
básicas (`fonts/unicode.pf2`).

**Detalle técnico:** `/boot` está montado con `fmask=0077,dmask=0077`
(propietario root, permisos `drwx------`). Esta máscara la aplica Arch Wiki
como esquema seguro para ESPs. `grub-install` puede ejecutarse como root
sin necesidad de remontar.

### 2. Copia del tema gráfico

```bash
sudo cp -a themes/darkmatter /boot/grub/themes/
```

El tema `darkmatter` no se incluye en el paquete `grub`; hay que copiarlo
manualmente. Si no, GRUB arranca con tema por defecto (texto blanco/negro).

### 3. Generación de initramfs/UKI

El sistema usa **Unified Kernel Image** (todo empaquetado en un `.efi`):

```bash
sudo mkinitcpio -P
```

Esto produce `/boot/EFI/Linux/arch-linux.efi`, que contiene kernel +
initramfs + cmdline + splash en un solo binario firmado.

**Configuración de UKI** (en `/etc/mkinitcpio.d/linux.preset`):

```
default_uki="/boot/EFI/Linux/arch-linux.efi"
default_options="--splash /usr/share/systemd/bootctl/splash-arch.bmp"
fallback_uki="/boot/EFI/Linux/arch-linux-fallback.efi"
```

### 4. Configuración de `/etc/default/grub`

```bash
GRUB_THEME=/boot/grub/themes/darkmatter/theme.txt
GRUB_GFXMODE=auto
GRUB_DISABLE_BOOTNEXT=true    # elimina las 7 entradas efi-bootnext-XXXX
GRUB_CMDLINE_LINUX_DEFAULT="loglevel=3 amdgpu.dpm=0"
GRUB_DISABLE_RECOVERY=true    # oculta entradas fallback en el submenú
```

**Nota:** NO se incluye `quiet` a propósito. Se omitió manualmente para que
los mensajes del kernel sean visibles durante el arranque (facilita
diagnóstico).

**Nota:** `amdgpu.dpm=0` se aplica a la línea del kernel en
`/etc/default/grub`. No es parte de la configuración por defecto de Arch;
se añadió manualmente porque el hardware de esta estación (GPU AMD) lo
requiere.

### 5. Regeneración de `grub.cfg`

```bash
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

GRUB detecta automáticamente:
- Kernels disponibles (linux, linux-lts) leyendo `/boot/vmlinuz-*`.
- Initramfs / UKI según `linux.preset`.
- Microcode (busca `amd-ucode.img` o `intel-ucode.img`).
- Partición EFI (auto-detectada por UUID).
- Firmware UEFI (entrada "UEFI Firmware Settings").
- Entradas NVRAM (desactivadas con `GRUB_DISABLE_BOOTNEXT=true`).

### 6. Entradas artesanales en `/etc/grub.d/40_custom`

El bloque `40_custom` se gestiona vía el script del sistema. La versión
vigente (en este repositorio) incluye:

```grub
menuentry 'Memtest86+' --class memtest --class gnu { ... }
menuentry 'Reboot' --class restart { ... }
menuentry 'Shutdown' --class shutdown { ... }
```

La entrada **UKI chainloader** se incluye dentro del submenú "Advanced
options" para mantener el menú raíz limpio. Esta entrada hace
`chainloader /EFI/Linux/arch-linux.efi` y arranque directo.

### 7. Copia al repositorio

Tras cualquier cambio en `/boot/grub/grub.cfg`, sincronizar al repositorio:

```bash
sudo cp /boot/grub/grub.cfg <dotfiles-checkout>/grub/grub.cfg
```

(O ejecutar `scripts/grub-finalize.sh` que automatiza los pasos 4-7.)

---

## Scripts auxiliares

### `scripts/grub-finalize.sh`

Automatiza los pasos 4–7 del procedimiento manual:

```bash
sudo ./scripts/grub-finalize.sh
```

Acciones que ejecuta:
1. Verifica que el tema existe en `/boot/grub/themes/darkmatter/`.
2. Hace backup de `/etc/default/grub` en `/tmp/opencode/`.
3. Añade/actualiza `GRUB_THEME=`, `GRUB_GFXMODE=auto` y
   `GRUB_DISABLE_BOOTNEXT=true` en `/etc/default/grub`.
4. Ejecuta `mkinitcpio -P`.
5. Ejecuta `grub-mkconfig -o /boot/grub/grub.cfg`.
6. Sincroniza el resultado a `dotfiles/grub/grub.cfg`.
7. Verifica que el tema, el UKI y los initramfs estén bien.

## Modificaciones manuales registradas

A lo largo del proceso, se hicieron los siguientes ajustes manuales al
`grub.cfg` autogenerado:

| Cambio | Ubicación | Razón |
|--------|-----------|-------|
| Eliminar `quiet` | líneas del kernel | se omitió manualmente para ver mensajes |
| Añadir UKI dentro de submenú Advanced | submenú "Advanced options" | decisión UX (mantener menú raíz limpio) |
| Remover `--class icon-*` de Memtest/Reboot/Shutdown | bloque `40_custom` | no se renderizaban correctamente |
| Comentar chainloaders sdb/sdc | bloque `40_custom` | placeholders para Fase 2 (no activos aún) |

---

## Entradas del menú final

Tras la configuración, el menú muestra:

```
Arch Linux                              ← entrada principal
Advanced options for Arch Linux         ← submenú
  ├─ Arch Linux, with Linux linux
  └─ Arch Linux (UKI)                   ← chainloader al UKI
UEFI Firmware Settings                  ← fwsetup
Memtest86+                              ← /EFI/memtest
Reboot                                  ← reboot
Shutdown                                ← halt
```

---

## Validación

```bash
# Sintaxis del grub.cfg
grub-script-check /boot/grub/grub.cfg

# Tema aplicado
grep "set theme=" /boot/grub/grub.cfg

# Initramfs/UKI detectado
grep -E "initrd|chainloader /EFI/Linux" /boot/grub/grub.cfg

# Sin entradas efi-bootnext (debe ser 0)
grep -c "efi-bootnext" /boot/grub/grub.cfg
```

---

## Limitaciones conocidas

1. **GRUB_DISABLE_BOOTNEXT=true** oculta las 7 entradas auto-generadas.
   Si quiere verlas (para diagnóstico NVRAM), comente esa línea y
   regenere.

2. **Los hints `(<hd>,gptN)`** se detectan al instalar. Son válidos mientras
   el disco de arranque conserve su orden kernel. Si reordena discos, los
   hints pueden cambiar; los `search --fs-uuid` con fallback compensarán
   automáticamente.

3. **El menú GRUB raíz** muestra `Arch Linux` con linux/initrd tradicional
   (kernel + microcode). Esto funciona porque `vmlinuz-linux` y
   `amd-ucode.img` están en `/boot/`. El UKI dentro del submenú Advanced
   ofrece arranque alternativo.

4. **No hay Plymouth/splash** instalado. La transición de GRUB al escritorio
   es directa (imagen de GRUB → texto del kernel → display manager).
   Plymouth se documenta como mejora futura.

---

## Próximas fases (planeadas)

### Fase 2: Chainloaders a `sdb` y `sdc`

Cuando prepare particiones EFI en `sdb` y `sdc`, descomente las entradas
correspondientes en `grub.cfg` (líneas comentadas) y reemplace los
placeholders `@@SDB_BOOT_UUID@@` y `@@SDC_BOOT_UUID@@` con los UUIDs
reales.

### Fase 3: Plymouth

Instalación de `plymouth` con tema spinner (`spinfinity` o custom darkmatter)
para ocultar los mensajes del kernel con una animación.

### Fase 4: Generación automatizada

El `mkgrub.sh` original fue descartado porque se optó por el flujo canónico
de Arch. Si en el futuro se requiere portar la configuración a `sdb` o
`sdc`, ese script puede recuperarse de los archivos de auditoría
(copia local de auditoría).

---

## Referencias

- Arch Wiki — GRUB: https://wiki.archlinux.org/title/GRUB
- Arch Wiki — Unified kernel image: https://wiki.archlinux.org/title/Unified_kernel_image
- Tema `darkmatter`: derivado del proyecto `grub2-theme-darkmatter`.
