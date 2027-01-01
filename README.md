# Práctica RNA-seq: Cuantificación de Expresión Génica

Pipeline de análisis RNA-seq para *Saccharomyces cerevisiae* comparando tres métodos de cuantificación.

## Empieza aquí

Sigue los documentos en este orden, de arriba abajo:

| Paso | Qué haces | Documento |
|------|-----------|-----------|
| 1 | **Instalar** el software y descargar la práctica (una sola vez) | [01_INSTALACION.md](01_INSTALACION.md) |
| 2 | **Hacer la práctica** y contestar a sus ejercicios | [02_GUIA_PRACTICA.md](02_GUIA_PRACTICA.md) |
| 3 | **Entregar** tus respuestas al profesor | |
| 4 | **Abrir las soluciones** con la clave que recibirás tras la entrega | [03_DESCIFRAR_SOLUCIONES.md](03_DESCIFRAR_SOLUCIONES.md) |
| 5 | **Comparar** tus respuestas con las soluciones | `04_SOLUCIONES.md` |

`04_SOLUCIONES.md` está cifrado: hasta el paso 4 se ve como un fichero ilegible. Es lo esperado.

¿El entorno del paso 1 no se instala en tu ordenador? La guía de instalación tiene un
[plan B con Docker](01_INSTALACION.md#plan-b-usar-docker).

## Requisitos

- **Linux**, **macOS** (Apple Silicon) o **Windows** (via WSL2)
- 8 GB RAM mínimo
- 10 GB espacio en disco
- Conexión a internet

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

## Scripts, en orden

La guía los ejecuta uno a uno, con el entorno `rnaseq` activado:

```bash
bash scripts/01_download_reference.sh   # Genoma y anotaciones
bash scripts/02_download_sra.sh         # Datos RNA-seq
bash scripts/03_fastqc.sh               # Control de calidad
bash scripts/04_star_pipeline.sh        # STAR (alineamiento)
bash scripts/05_featurecounts.sh        # Conteos desde BAM de STAR
bash scripts/06_salmon_pipeline.sh      # Salmon (alineamiento selectivo)
bash scripts/07_kallisto_pipeline.sh    # Kallisto (pseudoalineamiento)
```

## Estructura

Las carpetas de datos y resultados se crean durante la práctica.

```
rnaseq-quantification-practical/
├── 01_ … 04_ *.md      # Los documentos de arriba
├── environment.yml     # Herramientas y versiones
├── locks/              # Entorno exacto por plataforma (conda-lock)
├── Dockerfile          # Plan B: el mismo entorno en un contenedor de Docker
├── scripts/            # Pipeline (01-07)
├── tools/              # Comprobaciones del entorno y del repositorio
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

## Resultados esperados

| Muestra | Reads | STAR | Salmon | Kallisto |
|---------|-------|------|--------|----------|
| SRR453566 | 5.7M | 88% | 80% | 77% |
| SRR453567 | 7.6M | 88% | 81% | 78% |

> STAR tiene mayor tasa porque alinea al genoma completo (incluye regiones no anotadas).
> Salmon y Kallisto solo mapean al transcriptoma conocido.
