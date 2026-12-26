# Práctica RNA-seq: Cuantificación de Expresión Génica

Pipeline de análisis RNA-seq para *Saccharomyces cerevisiae* comparando tres métodos de cuantificación.

## Métodos incluidos

| Herramienta | Tipo | Descripción |
|-------------|------|-------------|
| **STAR** + featureCounts | Alineamiento | Alinea reads al genoma y cuenta sobre anotación GTF |
| **Salmon** | Alineamiento selectivo | Cuantifica directamente sobre el transcriptoma |
| **Kallisto** | Pseudoalineamiento | Similar a Salmon, genera archivos para sleuth |

## Objetivo didáctico

Comparar las diferencias entre:
- **Alineamiento tradicional** (STAR): Más lento, genera BAM visualizable, detecta splicing
- **Cuantificación sobre el transcriptoma** (Salmon/Kallisto): Más rápida, solo cuantificación, ideal para DE

## Documentación

| Documento | Descripción |
|-----------|-------------|
| **[GUIA_PRACTICA.md](GUIA_PRACTICA.md)** | Ejercicio guiado paso a paso |
| [INSTALACION.md](INSTALACION.md) | Instalación del software (Linux, Mac, Windows) |
| SOLUCIONES.md | Respuestas de los ejercicios. Está cifrado: la clave se facilita después de la entrega (ver [Soluciones de los ejercicios](#soluciones-de-los-ejercicios)) |

## Inicio Rápido

```bash
# 1. Instalar software (ver INSTALACION.md)
mamba activate rnaseq

# 2. Ejecutar paso a paso:
bash scripts/01_download_reference.sh   # Genoma y anotaciones
bash scripts/02_download_sra.sh         # Datos RNA-seq
bash scripts/03_fastqc.sh               # Control de calidad
bash scripts/04_star_pipeline.sh        # STAR (alineamiento)
bash scripts/05_featurecounts.sh        # Conteos desde BAM de STAR
bash scripts/06_salmon_pipeline.sh      # Salmon (alineamiento selectivo)
bash scripts/07_kallisto_pipeline.sh    # Kallisto (pseudoalineamiento)
```

## Estructura

```
quantification/
├── scripts/            # Pipeline (01-07)
├── raw_data/           # FASTQ (se descargan)
├── reference/          # Genoma y GTF (se descargan)
├── fastqc/             # Informes de calidad
├── star_index/         # Índice STAR
├── star_output/        # BAM y conteos STAR
├── counts/             # Matriz featureCounts
├── salmon_index/       # Índice Salmon
├── salmon_output/      # Cuantificación Salmon (quant.sf)
├── kallisto_index/     # Índice Kallisto
└── kallisto_output/    # Cuantificación Kallisto (abundance.tsv)
```

## Requisitos

- 8 GB RAM mínimo
- 10 GB espacio en disco
- **Linux**, **macOS** o **Windows** (via WSL2)
- Conexión a internet

## Resultados esperados

| Muestra | Reads | STAR | Salmon | Kallisto |
|---------|-------|------|--------|----------|
| SRR453566 | 5.7M | 88% | 80% | 77% |
| SRR453567 | 7.6M | 88% | 81% | 78% |

> STAR tiene mayor tasa porque alinea al genoma completo (incluye regiones no anotadas).
> Salmon y Kallisto solo mapean al transcriptoma conocido.

## Soluciones de los ejercicios

Las respuestas están en `SOLUCIONES.md`, que se guarda **cifrado** con [git-crypt](https://github.com/AGWA/git-crypt).
Sin la clave es un fichero binario ilegible, tanto en GitHub como en tu copia. Después de la entrega de los
ejercicios recibirás la clave; con ella lo descifras en cuatro pasos.

### 1. Instala git-crypt

Con mamba, como el resto del software (ver [INSTALACION.md](INSTALACION.md)), en un entorno propio:

```bash
mamba create -n gitcrypt -c conda-forge git-crypt
mamba activate gitcrypt
git-crypt --version
```

En Ubuntu o WSL2 también vale `sudo apt install git-crypt`.

### 2. Ten el repositorio clonado con git

Hace falta un clon hecho con `git clone`; el ZIP descargado desde GitHub no sirve.

```bash
git clone https://github.com/acpicornell-teaching/nebrija-quantification-master.git
cd nebrija-quantification-master
```

Si ya lo tenías clonado, entra en la carpeta y actualízalo con `git pull`.

### 3. Guarda la clave en un fichero

Guárdala **fuera** de la carpeta del repositorio, por ejemplo en tu carpeta personal.

- Si recibes un fichero, cópialo como `~/clave.key`.
- Si recibes una línea de texto, conviértela en el fichero:

  ```bash
  echo 'TEXTO_RECIBIDO' | base64 --decode > ~/clave.key
  ```

### 4. Descifra

Dentro de la carpeta del repositorio:

```bash
git-crypt unlock ~/clave.key
```

Si todo va bien no imprime nada. Desde ese momento `SOLUCIONES.md` se lee como cualquier otro fichero:

```bash
less SOLUCIONES.md
```

A partir de aquí, activa el entorno `gitcrypt` cada vez que uses git en esta carpeta.

### Si algo falla

| Mensaje | Qué hacer |
|---------|-----------|
| `Error: Working directory not clean.` | Has modificado algún fichero del repositorio. Ejecuta `git stash`, repite `git-crypt unlock ~/clave.key` y recupera tus cambios con `git stash pop` |
| `git-crypt: command not found` | Activa el entorno: `mamba activate gitcrypt` |
| `SOLUCIONES.md` sigue ilegible | Comprueba que ejecutas el comando dentro de la carpeta del repositorio y que la clave es la de este curso |

## Licencia

Material educativo para el Máster en Bioinformática.
