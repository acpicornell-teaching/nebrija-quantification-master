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
| SOLUCIONES.md | Respuestas de los ejercicios, cifradas. Se abren con la clave que se facilita tras la entrega: [DESCIFRAR_SOLUCIONES.md](DESCIFRAR_SOLUCIONES.md) |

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
nebrija-quantification-master/
├── environment.yml     # Herramientas y versiones
├── locks/              # Entorno exacto por plataforma (conda-lock)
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
