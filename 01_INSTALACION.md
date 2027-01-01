# Guía de Instalación - Práctica RNA-seq

## Plataformas soportadas

| Sistema | Soporte |
|---------|---------|
| **Linux** | Nativo |
| **macOS** | Nativo (Apple Silicon: M1 o posterior) |
| **Windows** | Via WSL2 (Ubuntu) |

---

## Solo Windows: instalar WSL2 + Ubuntu

> **¿Usas Mac o Linux?** Sáltate este apartado y ve a [Instalación con Miniforge/Mamba](#instalación-con-miniforgemamba).

> **¿Qué es WSL?** Windows Subsystem for Linux permite ejecutar Linux dentro de Windows sin máquina virtual. Es la forma recomendada de hacer bioinformática en Windows.

### Requisitos previos

- Windows 10 (versión 2004+) o Windows 11
- Virtualización habilitada en BIOS (generalmente ya está activa)

### Windows, paso 1: Instalar WSL2

Abre **PowerShell como Administrador** (clic derecho → "Ejecutar como administrador") y ejecuta:

```powershell
wsl --install
```

Esto instala WSL2 y Ubuntu automáticamente. **Reinicia el ordenador** cuando termine.

### Windows, paso 2: Configurar Ubuntu

Después de reiniciar, busca "Ubuntu" en el menú de inicio y ábrelo. La primera vez te pedirá:

1. **Crear un nombre de usuario** (en minúsculas, sin espacios)
2. **Crear una contraseña** (no se muestra mientras escribes, es normal)

### Windows, paso 3: Actualizar Ubuntu

```bash
sudo apt update && sudo apt upgrade -y
```

### Windows, paso 4: Instalar dependencias básicas

```bash
sudo apt install -y curl wget git build-essential
```

### Dónde trabajar

Trabaja siempre en la carpeta personal de Ubuntu (`~`), que es donde se instala la práctica más abajo. Tus archivos de Windows también se ven desde Ubuntu, en `/mnt/c/`, pero allí todo va mucho más lento.

### Abrir carpeta de Ubuntu desde Windows

En el Explorador de Windows, escribe en la barra de direcciones:
```
\\wsl$\Ubuntu\home\TU_USUARIO
```

---

## Software necesario

| Herramienta | Descripción |
|-------------|-------------|
| FastQC | Control de calidad de reads |
| STAR | Alineamiento al genoma (genera BAM) |
| Salmon | Alineamiento selectivo al transcriptoma |
| Kallisto | Pseudoalineamiento al transcriptoma |
| samtools | Manipulación de archivos BAM |
| Subread | featureCounts (cuantificación desde BAM) |
| MultiQC | Informes agregados |

---

## Instalación con Miniforge/Mamba

Mamba es un gestor de paquetes rápido para bioinformática.

Todos los comandos se escriben en una **terminal**: en Mac, la aplicación *Terminal*; en Windows, *Ubuntu* (el apartado anterior); en Linux, tu terminal habitual. Copia cada bloque, pégalo en la terminal y pulsa Intro. Haz los pasos en orden, sin saltarte ninguno.

### Paso 1: Descargar Miniforge

**Linux / Windows (WSL):**
```bash
curl -L -O "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh"
```

**Mac (Apple Silicon - M1/M2/M3/M4):**
```bash
curl -L -O "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Darwin-arm64.sh"
```

### Paso 2: Instalar Miniforge

```bash
bash Miniforge3-*.sh -b
```

### Paso 3: Inicializar la terminal

**Linux / Windows (WSL):**
```bash
~/miniforge3/bin/conda init bash
```

**Mac (zsh):**
```bash
~/miniforge3/bin/conda init zsh
```

> **IMPORTANTE:** Cierra la terminal y abre una nueva para que los cambios surtan efecto.

### Paso 4: Descargar la práctica

```bash
cd ~
git clone https://github.com/acpicornell-teaching/rnaseq-quantification-practical.git
cd rnaseq-quantification-practical
```

Esto crea la carpeta `rnaseq-quantification-practical` en tu carpeta personal, con la guía y los scripts, y te deja dentro de ella.

> En Mac, la primera vez que uses `git` el sistema te ofrecerá instalar las
> herramientas de línea de comandos: acepta y repite el comando.

### Paso 5: Crear el entorno

Sin salir de la carpeta de la práctica, ejecuta **solo** el comando de tu sistema:

**Linux / Windows (WSL):**
```bash
mamba create -n rnaseq --file locks/conda-linux-64.lock -y
```

**Mac (Apple Silicon - M1/M2/M3/M4):**
```bash
mamba create -n rnaseq --file locks/conda-osx-arm64.lock -y
```

Tarda unos minutos: descarga e instala todos los programas de la práctica en un entorno llamado `rnaseq`.

> Las herramientas y sus versiones están en `environment.yml`. Cada fichero de `locks/`
> fija además la versión exacta de todas sus dependencias, así tu entorno es idéntico al
> que se usó para escribir la guía y tus resultados coinciden con los suyos.

### Paso 6: Activar el entorno

```bash
mamba activate rnaseq
```

### Paso 7: Verificar instalación

```bash
bash tools/check_env.sh
```

Deberías ver siete líneas que empiezan por `ok`:
```
ok    STAR 2.7.11b
ok    Salmon 2.14.0
ok    kallisto 0.52.0
ok    FastQC 0.13.0
ok    featureCounts 2.1.1
ok    samtools 1.24
ok    MultiQC 1.35
```

Si alguna empieza por `FAIL`, mira [Problemas comunes](#problemas-comunes).

**Ya está todo instalado. Siguiente paso: [02_GUIA_PRACTICA.md](02_GUIA_PRACTICA.md).**

---

## Uso diario

Cada vez que abras una terminal nueva, entra en la carpeta de la práctica y activa el entorno:

```bash
cd ~/rnaseq-quantification-practical
mamba activate rnaseq
```

Para desactivar:

```bash
mamba deactivate
```

---

## Problemas comunes

### "mamba activate" no funciona / Shell not initialized

Si ves el error `Shell not initialized` o `can't modify the parent shell`:

```bash
# Solución temporal (hay que hacerlo cada vez)
eval "$(mamba shell hook --shell bash)"

# Solución permanente
mamba shell init --shell bash --root-prefix=~/miniforge3
# Cierra y abre una nueva terminal
```

### "command not found: mamba"

Cierra y abre una nueva terminal después del paso 3.

### Las versiones no coinciden con las de la guía

Si `bash tools/check_env.sh` muestra alguna línea `FAIL`, el entorno se creó con otro comando. Bórralo y créalo de nuevo siguiendo el paso 5:

```bash
mamba deactivate
mamba env remove -n rnaseq
```

### WSL: "wsl --install" no funciona

1. Verifica que tengas Windows 10 versión 2004 o superior:
   - Presiona `Win + R`, escribe `winver` y presiona Enter
2. Si tienes una versión anterior, actualiza Windows o sigue la [instalación manual](https://learn.microsoft.com/es-es/windows/wsl/install-manual)

### WSL: Rendimiento lento con archivos en /mnt/c/

Los archivos en `/mnt/c/` (disco de Windows) son más lentos. Si clonaste la práctica allí, cópiala a la carpeta personal de Ubuntu y trabaja desde ella:

```bash
cp -r /mnt/c/Users/TU_USUARIO/rnaseq-quantification-practical ~/
cd ~/rnaseq-quantification-practical
```

### WSL: No tengo suficiente espacio en disco

WSL usa el disco C: por defecto. Para mover a otro disco, consulta la [documentación de Microsoft](https://learn.microsoft.com/es-es/windows/wsl/disk-space).

---

## Plan B: usar Docker

Solo si el entorno no se instala en tu ordenador y [Problemas comunes](#problemas-comunes) no lo arregla.
Tendrás los mismos programas, en las mismas versiones, pero dentro de un contenedor de Docker.

1. Instala [Docker Desktop](https://docs.docker.com/get-started/get-docker/) y ábrelo.
2. Entra en la carpeta de la práctica y descarga la imagen (750 MB; en el disco ocupa unos 3 GB). Se hace una sola vez:

   ```bash
   cd ~/rnaseq-quantification-practical
   docker pull --platform linux/amd64 ghcr.io/acpicornell-teaching/rnaseq-quantification-practical
   docker tag ghcr.io/acpicornell-teaching/rnaseq-quantification-practical rnaseq-practical
   ```

   Si la descarga falla, puedes construirla tú en su lugar (unos minutos):
   `docker build --platform linux/amd64 -t rnaseq-practical .`

3. Comprueba que funciona. Deberías ver las siete líneas `ok` del paso 7:

   ```bash
   docker run --rm --platform linux/amd64 --user "$(id -u):$(id -g)" \
       -v "$PWD":/practical rnaseq-practical bash tools/check_env.sh
   ```

Con Docker no hay entorno que activar. Al seguir la guía de la práctica cambian dos cosas.

**En lugar de `mamba activate rnaseq`**, abre una terminal dentro del contenedor, siempre desde la carpeta de la práctica:

```bash
cd ~/rnaseq-quantification-practical
docker run --rm -it --platform linux/amd64 --user "$(id -u):$(id -g)" \
    -v "$PWD":/practical rnaseq-practical
```

La línea de la terminal pasa a empezar por `I have no name!@`: es lo esperado. Ahí dentro ya estás en la carpeta de
la práctica y funcionan igual los programas de la guía (`fastqc`, `salmon`, `STAR`, `kallisto`...) y los scripts
del 03 al 07. Para salir, escribe `exit`.

**Las descargas se hacen fuera del contenedor**, en una terminal normal y sin activar nada:

```bash
cd ~/rnaseq-quantification-practical
bash scripts/01_download_reference.sh
bash scripts/02_download_sra.sh
```

También fuera se abren los informes HTML de FastQC (`open`, `xdg-open` o `explorer.exe`).

Los datos y los resultados quedan en las carpetas de la práctica, igual que con la instalación normal.
En un Mac con Apple Silicon va más lento: en total, más o menos el doble, y FastQC es el paso que más lo nota.

