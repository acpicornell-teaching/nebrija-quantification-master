# Guía de Instalación - Práctica RNA-seq

## Plataformas soportadas

| Sistema | Soporte |
|---------|---------|
| **Linux** | Nativo |
| **macOS** | Nativo (Intel y Apple Silicon) |
| **Windows** | Via WSL2 (Ubuntu) |

---

## Windows: Instalación de WSL2 + Ubuntu

> **¿Qué es WSL?** Windows Subsystem for Linux permite ejecutar Linux dentro de Windows sin máquina virtual. Es la forma recomendada de hacer bioinformática en Windows.

### Requisitos previos

- Windows 10 (versión 2004+) o Windows 11
- Virtualización habilitada en BIOS (generalmente ya está activa)

### Paso 1: Instalar WSL2

Abre **PowerShell como Administrador** (clic derecho → "Ejecutar como administrador") y ejecuta:

```powershell
wsl --install
```

Esto instala WSL2 y Ubuntu automáticamente. **Reinicia el ordenador** cuando termine.

### Paso 2: Configurar Ubuntu

Después de reiniciar, busca "Ubuntu" en el menú de inicio y ábrelo. La primera vez te pedirá:

1. **Crear un nombre de usuario** (en minúsculas, sin espacios)
2. **Crear una contraseña** (no se muestra mientras escribes, es normal)

### Paso 3: Actualizar Ubuntu

```bash
sudo apt update && sudo apt upgrade -y
```

### Paso 4: Instalar dependencias básicas

```bash
sudo apt install -y curl wget git build-essential
```

### Acceder a tus archivos de Windows

Desde Ubuntu, tus archivos de Windows están en `/mnt/c/`:

```bash
# Ir a tu carpeta de usuario de Windows
cd /mnt/c/Users/TU_USUARIO/

# Crear carpeta para la práctica
mkdir -p Work
cd Work
```

> **Recomendación:** Trabaja en el sistema de archivos de Linux (`~/`) para mejor rendimiento, no en `/mnt/c/`.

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
| SRA Toolkit | Descarga de datos de NCBI |
| MultiQC | Informes agregados |

---

## Instalación con Miniforge/Mamba

Mamba es un gestor de paquetes rápido para bioinformática.

### Paso 1: Descargar Miniforge

**Linux / Windows (WSL):**
```bash
curl -L -O "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh"
```

**Mac (Intel):**
```bash
curl -L -O "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Darwin-x86_64.sh"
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

### Paso 4: Crear el entorno

**Linux / Windows (WSL):**
```bash
mamba create -n rnaseq -c bioconda -c conda-forge \
    fastqc star salmon samtools sra-tools subread multiqc kallisto -y
```

**Mac (Intel o Apple Silicon):**
```bash
CONDA_SUBDIR=osx-64 mamba create -n rnaseq -c bioconda -c conda-forge \
    star=2.7.9a fastqc salmon samtools sra-tools subread multiqc kallisto -y
```

> **Nota para Mac:** Usamos `CONDA_SUBDIR=osx-64` y `star=2.7.9a` porque versiones
> más recientes pueden tener problemas leyendo archivos FASTQ comprimidos.

### Paso 5: Activar el entorno

```bash
mamba activate rnaseq
```

### Paso 6: Verificar instalación

```bash
STAR --version
salmon --version
kallisto version
fastqc --version
```

Deberías ver (versiones aproximadas):
```
STAR 2.7.11b (Linux/WSL) o 2.7.9a (Mac)
salmon 1.10.x
kallisto 0.51.x
FastQC v0.12.x
```

---

## Uso diario

Cada vez que abras una terminal nueva:

```bash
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

### STAR no lee los archivos FASTQ (0 reads) - Solo Mac

En Mac, usa STAR 2.7.9a. Verifica con:
```bash
STAR --version  # Mac: debe mostrar 2.7.9a
```

Si tienes otra versión en Mac, reinstala el entorno siguiendo el paso 4.

### Error al leer archivos .gz en Mac

Descomprime los FASTQ antes de usar STAR:
```bash
gunzip -k raw_data/*.fastq.gz
```

### SRA Toolkit: "prefetch" no funciona

```bash
vdb-config --interactive
# Presiona 's' para guardar y 'x' para salir
```

### WSL: "wsl --install" no funciona

1. Verifica que tengas Windows 10 versión 2004 o superior:
   - Presiona `Win + R`, escribe `winver` y presiona Enter
2. Si tienes una versión anterior, actualiza Windows o sigue la [instalación manual](https://learn.microsoft.com/es-es/windows/wsl/install-manual)

### WSL: Rendimiento lento con archivos en /mnt/c/

Los archivos en `/mnt/c/` (disco de Windows) son más lentos. Solución:

```bash
# Copiar el proyecto al sistema de archivos de Linux
cp -r /mnt/c/Users/TU_USUARIO/rnaseq_practice ~/
cd ~/rnaseq_practice
```

### WSL: No tengo suficiente espacio en disco

WSL usa el disco C: por defecto. Para mover a otro disco, consulta la [documentación de Microsoft](https://learn.microsoft.com/es-es/windows/wsl/disk-space).

---

## Verificación rápida

```bash
mamba activate rnaseq
echo "=== Verificando instalación ==="
STAR --version
salmon --version
kallisto version
fastqc --version
featureCounts -v
echo "=== Todo instalado correctamente ==="
```
