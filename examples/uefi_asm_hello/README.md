UEFI Assembly - Ejemplo "Hello World"
=====================================

Resumen
-------
Este ejemplo muestra una aplicación UEFI escrita en ensamblador (estilo
FASM). La intención es dar un punto de partida didáctico para entender cómo se
reciben `ImageHandle` y `SystemTable` y cómo invocar el servicio de texto para
imprimir una cadena en la consola UEFI.

Advertencia: el ejemplo usa sintaxis y directivas compatibles con FASM. Si
prefieres usar otra herramienta (NASM + GNU-EFI o EDK2) tendrás que adaptar las
instrucciones de compilación y los includes.

Archivos
--------
- `efi.inc`  : fragmento mínimo de definiciones necesarias (solo para ejemplo).
- `hello.asm`: código fuente del ejemplo en ensamblador.
- `Makefile` : instrucciones prácticas para compilar con `fasm` en WSL/Windows.
- `build.sh` : script POSIX para compilar y crear una imagen FAT (requiere
  `mkfs.vfat` y `mtools` o permisos de root para montar).
- `build.ps1`: script PowerShell para compilar en Windows (solo genera
  `hello.efi`; copia manual a FAT32 requerida para probar en hardware/QEMU).

Requisitos
---------
- FASM (flat assembler) instalado y en PATH (https://flatassembler.net/).
- Para crear una imagen FAT (opcional): `mkfs.vfat` (dosfstools) y `mtools`.
- OVMF/OVMF_CODE.fd para probar en QEMU (en Linux suele estar en
  `/usr/share/OVMF/OVMF_CODE.fd`).
- QEMU para arrancar la imagen EFI en modo virtualizado.

Compilación (ejemplo rápido con fasm)
-------------------------------------

En WSL / Linux (con `fasm` instalado):

```sh
cd examples/uefi_asm_hello
./build.sh
```

En Windows (PowerShell), si `fasm.exe` está en PATH:

```powershell
cd .\examples\uefi_asm_hello
.\build.ps1
```

Si quieres crear una imagen FAT con `BOOTX64.EFI` dentro (para probar en QEMU):

```sh
./build.sh  # intentará crear uefi-hello.img de 16MiB y copiar BOOTX64.EFI
```

Probar en QEMU (ejemplo):

```sh
qemu-system-x86_64 -bios /usr/share/OVMF/OVMF_CODE.fd -drive file=uefi-hello.img,format=raw,if=virtio -m 512M -net none
```

Notas
-----
- El `efi.inc` incluido es deliberadamente mínimo y pensado para propósitos
  pedagógicos; para proyectos reales usa los headers oficiales del EDK2 o
  `gnu-efi`.
- Si tienes problemas para compilar, revisa que `fasm` esté en el PATH y que
  uses la versión de 64 bits (pe64 target).
