#!/bin/bash
#===============================================================================
# Script: 06_salmon_pipeline.sh
# Descripcion: Pipeline Salmon - Alineamiento selectivo y cuantificacion
# Pasos:
#   1. Indexacion del transcriptoma
#   2. Cuantificacion de cada muestra
#
# Salmon NO escribe los alineamientos (no hay BAM)
# Determina probabilisticamente de que transcrito proviene cada read
# Mucho mas rapido que STAR pero sin archivo BAM para visualizacion
#===============================================================================

set -e

# Configuracion
THREADS=4
KMER=31
SAMPLES="SRR453566 SRR453567"

# Directorios
# (el script funciona igual desde cualquier carpeta: primero entra en la de la practica)
cd "$(dirname "$0")/.."
BASEDIR="."
REFDIR="${BASEDIR}/reference"
RAWDIR="${BASEDIR}/raw_data"
INDEXDIR="${BASEDIR}/salmon_index"
OUTDIR="${BASEDIR}/salmon_output"

# Archivo de referencia (transcriptoma)
TRANSCRIPTOME="${REFDIR}/Saccharomyces_cerevisiae.R64-1-1.cdna.all.fa"

echo "========================================"
echo "Pipeline Salmon"
echo "Alineamiento selectivo y cuantificacion"
echo "========================================"

# Comprobar que el entorno esta activado
if ! command -v salmon > /dev/null 2>&1; then
    echo "ERROR: no se encuentra salmon."
    echo "Activa primero el entorno: mamba activate rnaseq"
    exit 1
fi

mkdir -p "${OUTDIR}"

# Verificar archivo de referencia
if [ ! -f "${TRANSCRIPTOME}" ]; then
    echo "ERROR: Transcriptoma no encontrado."
    echo "Ejecuta primero: 01_download_reference.sh"
    exit 1
fi

#===============================================================================
# PASO 1: Indexacion del transcriptoma
#===============================================================================
echo ""
echo "========================================"
echo "PASO 1: Generando indice Salmon"
echo "========================================"

# Verificar si el indice ya existe
if [ -f "${INDEXDIR}/info.json" ]; then
    echo "Indice ya existe, saltando generacion..."
else
    echo "Indexando transcriptoma (k-mer size: ${KMER})..."
    # Se genera aparte y se mueve al final: un indice a medias no cuenta como hecho
    rm -rf "${INDEXDIR}.tmp"
    salmon index \
        -t "${TRANSCRIPTOME}" \
        -i "${INDEXDIR}.tmp" \
        -k ${KMER}
    rm -rf "${INDEXDIR}"
    mv "${INDEXDIR}.tmp" "${INDEXDIR}"

    echo "Indice generado correctamente!"
fi

#===============================================================================
# PASO 2: Cuantificacion de muestras
#===============================================================================
echo ""
echo "========================================"
echo "PASO 2: Cuantificando muestras"
echo "========================================"

for SAMPLE in ${SAMPLES}; do
    echo ""
    echo "----------------------------------------"
    echo "Cuantificando: ${SAMPLE}"
    echo "----------------------------------------"

    # Archivos de entrada (single-end)
    READ1="${RAWDIR}/${SAMPLE}_1.fastq.gz"

    # Verificar que existen los reads
    if [ ! -f "${READ1}" ]; then
        echo "ERROR: No se encontraron los archivos FASTQ para ${SAMPLE}"
        echo "Ejecuta primero: 02_download_sra.sh"
        exit 1
    fi

    # Verificar si ya se proceso
    if [ -f "${OUTDIR}/${SAMPLE}/quant.sf" ]; then
        echo "Muestra ya procesada, saltando..."
        continue
    fi

    # Ejecutar Salmon quant (single-end)
    salmon quant \
        -i "${INDEXDIR}" \
        -l A \
        -r "${READ1}" \
        -o "${OUTDIR}/${SAMPLE}" \
        -p ${THREADS}

    echo "Completado: ${SAMPLE}"
done

#===============================================================================
# Resumen de resultados
#===============================================================================
echo ""
echo "========================================"
echo "Pipeline Salmon completado!"
echo "========================================"
echo ""
echo "Archivos generados por muestra:"
echo "  quant.sf              - Cuantificacion por transcrito (TPM, NumReads)"
echo "  aux_info/meta_info.json - Metadatos del analisis"
echo "  lib_format_counts.json  - Tipo de libreria detectada"
echo "  logs/salmon_quant.log   - Log del proceso"
echo ""
echo "Columnas de quant.sf:"
echo "  Name           - Identificador del transcrito"
echo "  Length         - Longitud del transcrito"
echo "  EffectiveLength - Longitud efectiva"
echo "  TPM            - Transcripts Per Million (normalizado)"
echo "  NumReads       - Numero estimado de reads"
echo ""
echo "Resultados en: ${OUTDIR}/"

echo ""
echo "----------------------------------------"
echo "RESUMEN DE CUANTIFICACION:"
echo "----------------------------------------"
for SAMPLE in ${SAMPLES}; do
    QUANT="${OUTDIR}/${SAMPLE}/quant.sf"
    if [ -f "${QUANT}" ]; then
        echo ""
        echo "=== ${SAMPLE} ==="
        echo "Transcritos cuantificados: $(tail -n +2 "${QUANT}" | wc -l)"
        echo "Transcritos con reads >0: $(awk 'NR > 1 && $5 > 0' "${QUANT}" | wc -l)"
        echo "Top 5 transcritos por TPM:"
        tail -n +2 "${QUANT}" | sort -t$'\t' -k4,4gr | head -5 | awk -F'\t' '{printf "  %s: %.2f TPM\n", $1, $4}'
    fi
done

echo ""
echo "PARAMETROS UTILIZADOS:"
echo "  -l A              : Deteccion automatica del tipo de libreria"
echo "  (por defecto)     : Alineamiento selectivo (--sketch: pseudoalineamiento)"
echo "  -k ${KMER}            : Tamano del k-mer"
