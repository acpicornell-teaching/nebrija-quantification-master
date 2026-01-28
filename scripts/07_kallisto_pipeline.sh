#!/bin/bash
#===============================================================================
# Script: 07_kallisto_pipeline.sh
# Descripcion: Pipeline Kallisto - Pseudoalineamiento al transcriptoma
#
# Kallisto es similar a Salmon: usa pseudoalineamiento para cuantificar
# expresion sin generar archivos BAM.
#===============================================================================

set -e

# Configuracion
THREADS=4
SAMPLES="SRR453566 SRR453567"

# Parametros para single-end (estimados)
FRAGMENT_LENGTH=200
FRAGMENT_SD=20

# Directorios
BASEDIR="$(dirname "$0")/.."
REFDIR="${BASEDIR}/reference"
RAWDIR="${BASEDIR}/raw_data"
INDEXDIR="${BASEDIR}/kallisto_index"
OUTDIR="${BASEDIR}/kallisto_output"

# Transcriptoma
TRANSCRIPTOME="${REFDIR}/Saccharomyces_cerevisiae.R64-1-1.cdna.all.fa"

echo "========================================"
echo "Pipeline Kallisto"
echo "Pseudoalineamiento al transcriptoma"
echo "========================================"

cd "${BASEDIR}"
mkdir -p "${INDEXDIR}" "${OUTDIR}"

#===============================================================================
# PASO 1: Crear indice
#===============================================================================
echo ""
echo "PASO 1: Creando indice Kallisto"
echo "========================================"

if [ -f "${INDEXDIR}/transcriptome.idx" ]; then
    echo "Indice ya existe, saltando..."
else
    kallisto index \
        -i "${INDEXDIR}/transcriptome.idx" \
        "${TRANSCRIPTOME}"
    echo "Indice creado!"
fi

#===============================================================================
# PASO 2: Cuantificar muestras
#===============================================================================
echo ""
echo "PASO 2: Cuantificando muestras"
echo "========================================"

for SAMPLE in ${SAMPLES}; do
    echo ""
    echo "--- ${SAMPLE} ---"

    READ="${RAWDIR}/${SAMPLE}_1.fastq.gz"

    if [ ! -f "${READ}" ]; then
        echo "ERROR: No se encuentra ${READ}"
        exit 1
    fi

    if [ -f "${OUTDIR}/${SAMPLE}/abundance.tsv" ]; then
        echo "Ya procesado, saltando..."
        continue
    fi

    # Single-end requiere -l (fragment length) y -s (sd)
    kallisto quant \
        -i "${INDEXDIR}/transcriptome.idx" \
        -o "${OUTDIR}/${SAMPLE}" \
        --single \
        -l ${FRAGMENT_LENGTH} \
        -s ${FRAGMENT_SD} \
        -t ${THREADS} \
        "${READ}"

    echo "Completado: ${SAMPLE}"
done

#===============================================================================
# Resumen
#===============================================================================
echo ""
echo "========================================"
echo "Pipeline Kallisto completado!"
echo "========================================"
echo ""
echo "Archivos generados por muestra:"
echo "  abundance.tsv  - Cuantificacion (similar a quant.sf de Salmon)"
echo "  abundance.h5   - Formato HDF5 para sleuth"
echo "  run_info.json  - Informacion del procesamiento"
echo ""

for SAMPLE in ${SAMPLES}; do
    if [ -f "${OUTDIR}/${SAMPLE}/abundance.tsv" ]; then
        MAPPED=$(grep -c "." "${OUTDIR}/${SAMPLE}/abundance.tsv" 2>/dev/null || echo "0")
        echo "${SAMPLE}: $(cat ${OUTDIR}/${SAMPLE}/run_info.json | grep -o '"n_pseudoaligned": [0-9]*' | grep -o '[0-9]*') reads pseudoalineados"
    fi
done
