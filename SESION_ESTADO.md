# Estado de la Sesión - Práctica RNA-seq

**Fecha:** 28 enero 2026
**Estado:** Completado y funcional
**Plataforma:** Linux (WSL2)

---

## Resumen

Pipeline de RNA-seq completamente funcional con tres métodos de cuantificación:
- **STAR** + featureCounts (alineamiento tradicional)
- **Salmon** (pseudoalineamiento)
- **Kallisto** (pseudoalineamiento)

---

## Entorno conda

```bash
# Activar
mamba activate rnaseq

# Herramientas instaladas
STAR 2.7.11b, Salmon 1.10.3, Kallisto 0.51.1,
FastQC 0.12.1, samtools, featureCounts (Subread), MultiQC
```

---

## Datos procesados

| Muestra | Reads | STAR | Salmon | Kallisto |
|---------|-------|------|--------|----------|
| SRR453566 | 5,725,730 | 88.43% | 81.11% | 77.5% |
| SRR453567 | 7,615,732 | 88.29% | 80.78% | 78.4% |

---

## Estructura del proyecto

```
rnaseq_practice/
├── scripts/                   # Pipeline scripts (01-07)
│   ├── 01_download_reference.sh
│   ├── 02_download_sra.sh
│   ├── 03_fastqc.sh
│   ├── 04_star_pipeline.sh
│   ├── 05_salmon_pipeline.sh
│   ├── 06_featurecounts.sh
│   ├── 07_kallisto_pipeline.sh
│   └── run_full_pipeline.sh
├── raw_data/                  # FASTQ comprimidos
├── reference/                 # Genoma y anotaciones S. cerevisiae
├── fastqc/                    # Informes de calidad
├── star_index/                # Índice STAR (genoma)
├── star_output/               # Alineamientos STAR (.bam)
├── salmon_index/              # Índice Salmon (transcriptoma)
├── salmon_output/             # Cuantificación Salmon (quant.sf)
├── kallisto_index/            # Índice Kallisto (transcriptoma)
├── kallisto_output/           # Cuantificación Kallisto (abundance.tsv)
├── counts/                    # Matriz de conteos (featureCounts)
├── GUIA_PRACTICA.md          # Ejercicio guiado para alumnos
├── INSTALACION.md            # Guía de instalación
├── README.md                  # Documentación principal
└── SESION_ESTADO.md          # Este archivo
```

---

## Re-ejecutar el pipeline

```bash
mamba activate rnaseq
cd rnaseq_practice

# Pipeline completo
bash scripts/run_full_pipeline.sh

# O paso a paso:
bash scripts/01_download_reference.sh
bash scripts/02_download_sra.sh
bash scripts/03_fastqc.sh
bash scripts/04_star_pipeline.sh
bash scripts/05_salmon_pipeline.sh
bash scripts/06_featurecounts.sh
bash scripts/07_kallisto_pipeline.sh
```

---

## Comparación de métodos

| Aspecto | STAR + featureCounts | Salmon | Kallisto |
|---------|---------------------|--------|----------|
| **Enfoque** | Alineamiento | Pseudoalineamiento | Pseudoalineamiento |
| **Referencia** | Genoma + GTF | Transcriptoma | Transcriptoma |
| **Salida** | BAM + counts | quant.sf | abundance.tsv |
| **Velocidad** | Lento (~2 min) | Rápido (~5 seg) | Rápido (~5 seg) |
| **Mapping rate** | ~88% | ~81% | ~78% |
| **Genera BAM** | Sí | No | No |

### ¿Cuándo usar cada uno?

| Necesidad | Herramienta recomendada |
|-----------|------------------------|
| Expresión diferencial (muchas muestras) | Salmon o Kallisto |
| Visualizar alineamientos en IGV | STAR |
| Detectar variantes (SNPs) | STAR |
| Análisis de splicing alternativo | STAR |
| Recursos computacionales limitados | Salmon o Kallisto |

---

## Comandos útiles

```bash
# Ver top genes expresados
echo "=== Salmon ===" && \
tail -n +2 salmon_output/SRR453566/quant.sf | sort -t'	' -k4 -nr | head -5

echo "=== Kallisto ===" && \
tail -n +2 kallisto_output/SRR453566/abundance.tsv | sort -t'	' -k5 -nr | head -5

# Ver estadísticas STAR
cat star_output/SRR453566_Log.final.out | grep -E "Uniquely mapped|Number of input"

# Ver matriz de conteos (featureCounts)
head counts/counts_matrix.txt
```
