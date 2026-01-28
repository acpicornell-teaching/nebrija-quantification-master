#!/bin/bash
#===============================================================================
# Script: 02_download_sra.sh
# Descripcion: Descarga datos de RNA-seq desde ENA
# Estudio: RNA-seq de S. cerevisiae
# Muestras (single-end):
#   - SRR453566: ~5.7M reads
#   - SRR453567: ~7.6M reads
#===============================================================================

set -e

# Directorio base
BASEDIR="$(dirname "$0")/.."
RAWDIR="${BASEDIR}/raw_data"

# URLs de ENA (mas rapido que SRA)
declare -A URLS
URLS["SRR453566"]="ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR453/SRR453566/SRR453566_1.fastq.gz"
URLS["SRR453567"]="ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR453/SRR453567/SRR453567_1.fastq.gz"

echo "========================================"
echo "Descargando datos de RNA-seq desde ENA"
echo "Organismo: Saccharomyces cerevisiae"
echo "========================================"

cd "${BASEDIR}"
mkdir -p "${RAWDIR}"

for SAMPLE in "${!URLS[@]}"; do
    echo ""
    echo "----------------------------------------"
    echo "Descargando: ${SAMPLE}"
    echo "----------------------------------------"

    OUTFILE="${RAWDIR}/${SAMPLE}_1.fastq.gz"

    # Verificar si ya existe
    if [ -f "${OUTFILE}" ]; then
        echo "Archivo ya existe, saltando..."
        continue
    fi

    # Descargar con curl
    echo "URL: ${URLS[$SAMPLE]}"
    curl -L -o "${OUTFILE}" "${URLS[$SAMPLE]}"

    echo "Completado: ${SAMPLE}"
done

echo ""
echo "========================================"
echo "Descarga completada!"
echo "========================================"
echo ""
echo "Archivos en: ${RAWDIR}/"
ls -lh "${RAWDIR}/"

echo ""
echo "Nota: Estos datos son single-end (solo _1.fastq.gz)"
