#!/bin/bash
#===============================================================================
# Script: 02_download_sra.sh
# Descripcion: Descarga datos de RNA-seq desde ENA
# Estudio: RNA-seq de S. cerevisiae
# Muestras (carreras paired-end; se descarga solo la lectura 1 y se analiza
# como single-end):
#   - SRR453566: ~5.7M reads
#   - SRR453567: ~7.6M reads
#===============================================================================

set -e

# Directorio base
BASEDIR="$(dirname "$0")/.."
RAWDIR="${BASEDIR}/raw_data"

# Muestras y URLs de ENA (mas rapido que SRA)
# Compatible con Bash 3.2 (macOS default)
SAMPLES=("SRR453566" "SRR453567")
URLS=(
    "ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR453/SRR453566/SRR453566_1.fastq.gz"
    "ftp://ftp.sra.ebi.ac.uk/vol1/fastq/SRR453/SRR453567/SRR453567_1.fastq.gz"
)

echo "========================================"
echo "Descargando datos de RNA-seq desde ENA"
echo "Organismo: Saccharomyces cerevisiae"
echo "========================================"

cd "${BASEDIR}"
mkdir -p "${RAWDIR}"

for i in "${!SAMPLES[@]}"; do
    SAMPLE="${SAMPLES[$i]}"
    URL="${URLS[$i]}"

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
    echo "URL: ${URL}"
    curl -L -o "${OUTFILE}" "${URL}"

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
echo "Nota: las carreras son paired-end; se descarga solo _1.fastq.gz y se analiza como single-end"
