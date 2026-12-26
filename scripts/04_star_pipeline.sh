#!/bin/bash
#===============================================================================
# Script: 04_star_pipeline.sh
# Descripcion: Pipeline STAR - Alineamiento splice-aware al genoma
# Pasos:
#   1. Generacion del indice de genoma
#   2. Alineamiento de cada muestra
#
# STAR detecta uniones exon-exon automaticamente
# Genera archivos BAM ordenados y conteos por gen
#
# Los FASTQ se leen comprimidos (--readFilesCommand "gunzip -c"), tambien en Mac
#===============================================================================

set -e

# Configuracion
THREADS=4
SAMPLES="SRR453566 SRR453567"

# Directorios
# (el script funciona igual desde cualquier carpeta: primero entra en la de la practica)
cd "$(dirname "$0")/.."
BASEDIR="."
REFDIR="${BASEDIR}/reference"
RAWDIR="${BASEDIR}/raw_data"
INDEXDIR="${BASEDIR}/star_index"
OUTDIR="${BASEDIR}/star_output"

# Archivos de referencia
GENOME="${REFDIR}/Saccharomyces_cerevisiae.R64-1-1.dna.toplevel.fa"
GTF="${REFDIR}/Saccharomyces_cerevisiae.R64-1-1.112.gtf"

echo "========================================"
echo "Pipeline STAR"
echo "Alineamiento splice-aware al genoma"
echo "========================================"

# Comprobar que el entorno esta activado
if ! command -v STAR > /dev/null 2>&1; then
    echo "ERROR: no se encuentra STAR."
    echo "Activa primero el entorno: mamba activate rnaseq"
    exit 1
fi

mkdir -p "${OUTDIR}"

# Verificar archivos de referencia
if [ ! -f "${GENOME}" ] || [ ! -f "${GTF}" ]; then
    echo "ERROR: Archivos de referencia no encontrados."
    echo "Ejecuta primero: 01_download_reference.sh"
    exit 1
fi

#===============================================================================
# PASO 1: Generacion del indice
#===============================================================================
echo ""
echo "========================================"
echo "PASO 1: Generando indice STAR"
echo "========================================"

# Verificar si el indice ya existe
if [ -f "${INDEXDIR}/SA" ]; then
    echo "Indice ya existe, saltando generacion..."
else
    echo "Generando indice (esto puede tardar unos minutos)..."
    # Se genera aparte y se mueve al final: un indice a medias no cuenta como hecho
    rm -rf "${INDEXDIR}.tmp"
    mkdir -p "${INDEXDIR}.tmp"
    STAR --runThreadN ${THREADS} \
         --runMode genomeGenerate \
         --genomeDir "${INDEXDIR}.tmp/" \
         --genomeFastaFiles "${GENOME}" \
         --sjdbGTFfile "${GTF}" \
         --sjdbOverhang 100 \
         --genomeSAindexNbases 10 \
         --outFileNamePrefix "${INDEXDIR}.tmp/"
    rm -rf "${INDEXDIR}"
    mv "${INDEXDIR}.tmp" "${INDEXDIR}"

    echo "Indice generado correctamente!"
fi

#===============================================================================
# PASO 2: Alineamiento de muestras
#===============================================================================
echo ""
echo "========================================"
echo "PASO 2: Alineando muestras"
echo "========================================"

for SAMPLE in ${SAMPLES}; do
    echo ""
    echo "----------------------------------------"
    echo "Alineando: ${SAMPLE}"
    echo "----------------------------------------"

    # Archivos de entrada (single-end)
    READ1="${RAWDIR}/${SAMPLE}_1.fastq.gz"

    # Verificar que existen los reads
    if [ ! -f "${READ1}" ]; then
        echo "ERROR: No se encontraron los archivos FASTQ para ${SAMPLE}"
        echo "Ejecuta primero: 02_download_sra.sh"
        exit 1
    fi

    # Verificar si ya se proceso (STAR escribe Log.final.out solo cuando termina bien)
    if [ -f "${OUTDIR}/${SAMPLE}_Log.final.out" ]; then
        echo "Muestra ya procesada, saltando..."
        continue
    fi

    # Ejecutar STAR (single-end)
    STAR --runThreadN ${THREADS} \
         --genomeDir "${INDEXDIR}/" \
         --readFilesIn "${READ1}" \
         --readFilesCommand "gunzip -c" \
         --outFileNamePrefix "${OUTDIR}/${SAMPLE}_" \
         --outSAMtype BAM SortedByCoordinate \
         --quantMode GeneCounts

    echo "Completado: ${SAMPLE}"
done

#===============================================================================
# Resumen de resultados
#===============================================================================
echo ""
echo "========================================"
echo "Pipeline STAR completado!"
echo "========================================"
echo ""
echo "Archivos generados por muestra:"
echo "  *_Aligned.sortedByCoord.out.bam  - Alineamientos ordenados"
echo "  *_Log.final.out                   - Estadisticas del alineamiento"
echo "  *_ReadsPerGene.out.tab            - Conteos por gen"
echo "  *_SJ.out.tab                      - Splice junctions detectadas"
echo ""
echo "Resultados en: ${OUTDIR}/"
ls -lh "${OUTDIR}"/*.bam 2>/dev/null || echo ""

echo ""
echo "----------------------------------------"
echo "ESTADISTICAS DE ALINEAMIENTO:"
echo "----------------------------------------"
for SAMPLE in ${SAMPLES}; do
    LOG="${OUTDIR}/${SAMPLE}_Log.final.out"
    if [ -f "${LOG}" ]; then
        echo ""
        echo "=== ${SAMPLE} ==="
        grep -E "Uniquely mapped|% of reads mapped|Number of input reads" "${LOG}" || true
    fi
done

echo ""
echo "METRICAS CLAVE A REVISAR:"
echo "  - Uniquely mapped reads %: >70% es ideal"
echo "  - % mapped to multiple loci: <10%"
echo "  - % unmapped: <20%"
