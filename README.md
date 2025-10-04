# UEFI-GPT-image-creator

Este repositorio contiene una utilidad en C, `write_gpt.c`, que genera imágenes de disco con particionado GPT, incluyendo una EFI System Partition (ESP) formateada con FAT32 y una partición de datos básica. La herramienta puede también adjuntar un footer VHD fijo para producir un archivo `.vhd`.

## Descripción rápida
`write_gpt.c` automatiza la creación de una imagen de disco que incluye:
- MBR protector (partición tipo 0xEE).
- Cabeceras y tablas GPT primarias y secundarias (firmadas y con CRC32).
- Partición EFI System Partition (ESP) con un sistema de archivos FAT32 mínimo y la estructura `/EFI/BOOT`.
- Partición Basic Data (Microsoft Basic Data GUID) para almacenar archivos arbitrarios.
- Opción para añadir un footer VHD fijo y renombrar la imagen como `.vhd`.
- Generación de un archivo `FILE.TXT` dentro del ESP con información de la imagen (por ejemplo, tamaño).

## Estructuras y conceptos implementados
- GUID (UUID) versión 4 generada por `new_guid()` (no criptográfica).
- CRC32 estándar para validar tablas GPT (`calculate_crc32()`).
- Estructuras empaquetadas para MBR, GPT, VBR (FAT32), FSInfo, entradas FAT32 y footer VHD.
- Lógica mínima para crear y escribir FAT32: VBR, FSInfo, FATs iniciales y entradas de directorio 8.3.

## Opciones de línea de comandos
- `-i, --image-name <nombre>`: Nombre del archivo de imagen. Por defecto `test.hdd`.
- `-l, --lba-size <512|1024|2048|4096>`: Tamaño del LBA (sector) en bytes.
- `-es, --esp-size <MiB>`: Tamaño de la EFI System Partition en MiB (mínimos dependen del lba size).
- `-ds, --data-size <MiB>`: Tamaño de la partición de datos en MiB.
- `-ae, --add-esp-files <path> <file> ...`: Añadir archivos a la ESP. Debe proveerse en pares `<ruta> <archivo>`; las rutas deben comenzar y terminar con `/`.
- `-ad, --add-data-files <file> ...`: Añadir archivos a la partición de datos.
- `-v, --vhd`: Añadir footer VHD fijo y renombrar imagen a `.vhd`.
- `-h, --help`: Mostrar ayuda.

## Ejemplos de uso
- Compilar (Linux/WSL/MinGW/Cygwin)

```bash
gcc -o write_gpt write_gpt.c
```

- Generar una imagen por defecto:

```bash
./write_gpt
```

- Generar una imagen con ESP de 64 MiB y añadir `BOOTX64.EFI` (si existe en el directorio actual se añade automáticamente):

```bash
./write_gpt -es 64
```

- Generar VHD fijo:

```bash
./write_gpt -v
```

- Añadir archivos a la ESP y a la partición de datos:

```bash
./write_gpt -ae /EFI/BOOT/ BOOTX64.EFI -ad datafile.bin
```

## Mapeo a la documentación en `Documentacion/`
- `fatgen103.doc.pdf`: Corresponde a la especificación y valores relacionados con FAT32 (BPB, FSInfo, cálculo de `BPB_FATSz32`, layout de FAT, entradas de directorio en 8.3). El código implementa VBR y FSInfo conforme a estos campos y escribe FATs iniciales.

- `Protective MBR y GPT disk image.pdf`: Corresponde a la estructura MBR protector, cabeceras GPT primarias/secundarias, ubicación de tablas y cálculo de CRC. El código crea MBR protector, escribe headers GPT y tablas con CRC calculados.

## Limitaciones y recomendaciones
- La generación de GUID usa `rand()`; no es adecuada para requerimientos criptográficos o entornos donde la unicidad fuerte sea crítica.
- No se implementa LFN (Long File Name) — los nombres se adaptan/truncan a 8.3.
- El programa usa `BPB_SecPerClus = 1` (1 sector por clúster). Esto puede ser ineficiente; se recomienda ajustar según el tamaño del ESP.
- `write_full_lba_size()` y la inicialización de FATs deben revisarse: actualmente pueden no inicializar correctamente toda la región esperada para LBAs distintos de 512.
- Validar las imágenes resultantes con herramientas como `gdisk`, `parted` o montarlas en QEMU/VirtualBox para comprobar arrancabilidad.

## Posibles mejoras
- Reemplazar `rand()` con una fuente de entropía mejor (`/dev/urandom` o funciones UUID del sistema).
- Implementar nombres LFN o usar una lógica mejor para truncar nombres 8.3.
- Inicializar completamente las FATs y mejorar el cálculo de `BPB_FATSz32` para evitar inconsistencias.
- Añadir tests automatizados y validaciones post-proceso (verificación CRC GPT, offsets y existencia de directorios).

## Cómo contribuir
1. Haz fork del repositorio.
2. Crea una rama con la mejora o corrección.
3. Envía un pull request con una descripción clara del cambio y pruebas cuando sea posible.

## Compilación rápida y salida
A continuación se muestra una compilación rápida realizada en este repositorio usando `gcc` en PowerShell. Esta salida sirve como "captura" textual que puedes usar en el README; también doy instrucciones para generar capturas gráficas en Windows.

Salida de compilación (PowerShell, MinGW GCC):

```
PS C:\Users\sambo\Documents\Programacion\GitHub\UEFI-GPT-image-creator> gcc -Wall -Wextra -o write_gpt write_gpt.c 2>&1 | Out-String -Width 4096; if ($LASTEXITCODE -ne 0) { Write-Output "GCC exit code: $LASTEXITCODE" } else { Write-Output "GCC completed successfully" }; Get-Item -Force write_gpt* -ErrorAction SilentlyContinue | Format-List Name, Length, LastWriteTime
write_gpt.c:6:20: fatal error: uchar.h: No such file or directory
 #include <uchar.h>
                    ^
compilation terminated.

GCC exit code: 1

Name          : write_gpt
Length        : 35080
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v1
Length        : 16496
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v1.c
Length        : 2418
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v2
Length        : 17208
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v2.c
Length        : 10252
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v3
Length        : 21464
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v3.c
Length        : 20022
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt.c
Length        : 56794
LastWriteTime : 04/10/2025 12:23:32 a. m.
```

Observación: la compilación falló debido a `#include <uchar.h>` no encontrado en tu MinGW GCC (esto es común en algunos entornos Windows). A continuación recomendaciones y cómo generar capturas de pantalla en Windows si quieres imágenes reales en el README.

### Opciones para resolver el error de compilación
- El encabezado `uchar.h` está definido en C11 para tipos char16_t/char32_t. En entornos MinGW/Windows puede no existir. Opciones:
  1. Eliminar o sustituir el include y usar `uint16_t` en lugar de `char16_t` en las estructuras (si no necesitas soporte completo de char16_t).
  2. Instalar un toolchain que implemente C11 `<uchar.h>` (por ejemplo, una versión más nueva de MinGW-w64 o usar MSYS2 pacman para obtener toolchain actualizado).
  3. Definir un typedef local cuando `<uchar.h>` no esté disponible, por ejemplo:

```c
#ifndef __STDC_UTF_16__
typedef uint16_t char16_t;
#endif
```

Añadir esto antes de usar `char16_t` puede ser suficiente.

### Generar capturas de pantalla en Windows (instrucciones rápidas)
- Usando la herramienta de recorte (Snipping Tool) manualmente: presiona Win+Shift+S y guarda la captura.
- Desde PowerShell para capturar la consola a texto (ya hecho arriba) y convertir a imagen con una herramienta externa (por ejemplo, usando ShareX, puush, o un script Python que renderice texto a PNG).

Ejemplo simple para guardar la salida de compilación a un archivo de texto y luego convertirlo a PNG con Python (requiere `Pillow`):

1) Guardar salida en `build_output.txt`:

```powershell
gcc -Wall -Wextra -o write_gpt write_gpt.c 2>&1 | Out-File build_output.txt -Width 4096
```

2) Script Python (requiere Pillow) para convertir a imagen:

```python
from PIL import Image, ImageDraw, ImageFont
import textwrap

with open('build_output.txt', 'r', encoding='utf-8') as f:
    text = f.read()

font = ImageFont.load_default()
lines = text.splitlines()
max_width = max(font.getsize(line)[0] for line in lines) + 20
line_height = font.getsize('A')[1] + 2
img = Image.new('RGB', (max_width, line_height*len(lines) + 20), color='white')
draw = ImageDraw.Draw(img)

y = 10
for line in lines:
    draw.text((10, y), line, fill='black', font=font)
    y += line_height

img.save('build_output.png')
```

Esto generará `build_output.png` que puedes enlazar/insertar en `README.md`.

## Compilación en WSL Debian
Probamos compilar el proyecto en WSL (Debian). Esto suele ser la opción recomendada si tu entorno Windows/MinGW tiene incompatibilidades (por ejemplo con `<uchar.h>`). A continuación muestro la salida de una compilación usando Debian WSL.

Salida de compilación (WSL Debian):

```
gcc -std=c17 -Wall -Wextra -Wpedantic -O2    write_gpt.c   -o write_gpt
```

Listado de archivos generados:

```
--- ls -l output ---
-rwxrwxrwx 1 rodrigo rodrigo 35080 Oct  4 00:50 write_gpt
-rwxrwxrwx 1 rodrigo rodrigo 56794 Oct  4 00:23 write_gpt.c
-rwxrwxrwx 1 rodrigo rodrigo 16496 Oct  4 00:23 write_gpt_v1
-rwxrwxrwx 1 rodrigo rodrigo  2418 Oct  4 00:23 write_gpt_v1.c
-rwxrwxrwx 1 rodrigo rodrigo 17208 Oct  4 00:23 write_gpt_v2
-rwxrwxrwx 1 rodrigo rodrigo 10252 Oct  4 00:23 write_gpt_v2.c
-rwxrwxrwx 1 rodrigo rodrigo 21464 Oct  4 00:23 write_gpt_v3
-rwxrwxrwx 1 rodrigo rodrigo 20022 Oct  4 00:23 write_gpt_v3.c
```

**Conclusión:** la compilación en WSL Debian fue exitosa y generó el ejecutable `write_gpt`. Si prefieres, puedo ahora:

- Añadir la imagen PNG de la salida (usaré el archivo `build_output.txt` creado en WSL y lo convertiré a PNG con Python y Pillow), o
- Aplicar un fix en el código para hacerlo compatible con MinGW (añadir typedef condicional para `char16_t`) y compilar en Windows también.

Indica cuál prefieres y lo hago a continuación.

## Compilación en Windows (MinGW)
También probamos compilar directamente en Windows usando MinGW (PowerShell). Para mejorar compatibilidad con MinGW el archivo fuente recibió pequeñas modificaciones (uso de `uint16_t` en lugar de tipos opcionales y conversiones seguras para nombres GPT). A continuación se muestra la salida de compilación en PowerShell.

Salida de compilación (PowerShell, MinGW):

```
GCC completed successfully

Name          : write_gpt
Length        : 35080
LastWriteTime : 04/10/2025 12:50:35 a. m.

Name          : write_gpt_v1
Length        : 16496
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v1.c
Length        : 2418
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v2
Length        : 17208
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v2.c
Length        : 10252
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v3
Length        : 21464
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt_v3.c
Length        : 20022
LastWriteTime : 04/10/2025 12:23:32 a. m.

Name          : write_gpt.c
Length        : 57408
LastWriteTime : 04/10/2025 12:57:45 a. m.

Name          : write_gpt.exe
Length        : 112880
LastWriteTime : 04/10/2025 12:58:03 a. m.
```

> Nota: Para compilar en Windows con MinGW se aplicaron pequeñas modificaciones en el código fuente para evitar dependencias en `<uchar.h>` y literales `u"..."` que no están disponibles en todas las toolchains.

---

He añadido ambas salidas (WSL Debian y Windows MinGW) al `README.md`.

¿Quieres que también cree la imagen PNG con la salida de WSL (`build_output.txt`) y la agregue al README como imagen embebida? Si es así, procederé a:
- instalar Pillow en WSL (si falta) y ejecutar el script para generar `build_output.png`,
- mover o copiar esa imagen al repositorio (`images/build_output_wsl.png`) y actualizar el README para mostrarla.

Indica si quieres que haga esa generación de PNG y la inclusión en el README.

### Captura de la salida de compilación (WSL)

La siguiente imagen fue generada a partir del archivo `build_output.txt` (salida de la compilación en WSL Debian) y se encuentra en `images/build_output_wsl.png`.

![Build output WSL](images/build_output_wsl.png)

## Probar la imagen en QEMU
A continuación tienes ejemplos prácticos para ejecutar y verificar la imagen de disco generada (`test.hdd` o el nombre que hayas elegido) en QEMU, tanto desde WSL/Linux como desde Windows.

### 1) Ejecutar la imagen en QEMU (WSL / Linux)
Si estás en WSL o Linux (QEMU instalado en Linux), puedes ejecutar:

```bash
# Ejecuta QEMU y usa la BIOS/UEFI OVMF si la tienes disponible
qemu-system-x86_64 \
  -drive file=test.hdd,format=raw,if=virtio \
  -m 512 \
  -bios OVMF.fd \
  -net none \
  -display sdl
```

Si no tienes `OVMF.fd` disponible, QEMU en muchas distribuciones proporciona `OVMF` como paquete (p. ej. `ovmf` o `ovmf-x86_64`) que instala la firmware UEFI. Ajusta la ruta a `-bios` o `-drive` según tu configuración.

### 2) Ejecutar la imagen en QEMU (Windows)
En Windows con QEMU instalado, usa PowerShell:

```powershell
qemu-system-x86_64.exe -drive file=test.hdd,format=raw,if=virtio -m 512 -bios OVMF.fd -net none
```

Ajusta la ruta a `OVMF.fd` según tu instalación de QEMU/OVMF.

### 3) Inspeccionar particiones desde WSL (sin arrancar)
Puedes analizar la imagen con herramientas de Linux para verificar MBR/GPT y particiones:

```bash
# En WSL o Linux
sudo apt install kpartx gdisk -y   # si no los tienes

# Ver particiones con gdisk
gdisk -l test.hdd

# Mapear particiones a loop devices (requiere root)
sudo losetup --show -fP test.hdd   # muestra el dispositivo, p.ej. /dev/loop0
ls /dev/loop0*

# Si necesitas montar la partición ESP (ej. /dev/loop0p1)
sudo mount -o ro /dev/loop0p1 /mnt
ls -la /mnt/EFI/BOOT
sudo umount /mnt

# Cuando termines, liberar loop
sudo losetup -d /dev/loop0
```

Nota: el número de partición (/dev/loop0p1, p2, etc.) puede variar según cómo tu kernel represente los dispositivos; usa `ls /dev/loop0*` para confirmar.

### 4) Ver la tabla GPT con herramientas de Windows
- Usa `gdisk` en WSL o Git Bash para ver la GPT.
- En Windows nativo puedes usar herramientas como `OSFMount` o `Win32 Disk Imager` para montar/ver la imagen.

---

He añadido estas instrucciones al `README.md`. ¿Quieres que también añada un script `scripts/qemu_run.sh` y `scripts/qemu_run.ps1` (pequeños wrappers) que ejecuten QEMU con rutas comunes y verificaciones básicas? Si te interesa, los creo y los pruebo (por ejemplo ejecutando la versión de WSL).
