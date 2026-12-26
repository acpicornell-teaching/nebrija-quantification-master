#!/bin/bash
#===============================================================================
# Script: 01_download_reference.sh
# Descripcion: Descarga genoma, anotacion GTF y transcriptoma de S. cerevisiae
# Fuente: Ensembl Release 112
#===============================================================================

set -e  # Salir si hay error

# Directorio base
# (el script funciona igual desde cualquier carpeta: primero entra en la de la practica)
cd "$(dirname "$0")/.."
BASEDIR="."
REFDIR="${BASEDIR}/reference"

echo "========================================"
echo "Descargando referencias de Ensembl"
echo "Organismo: Saccharomyces cerevisiae"
echo "Release: 112"
echo "========================================"


# Crear directorio si no existe
mkdir -p "${REFDIR}"

# URL base de Ensembl
ENSEMBL_BASE="https://ftp.ensembl.org/pub/release-112"

# Descarga un archivo en el directorio de referencias (curl viene con Linux, WSL y macOS)
download() {
    curl -L --fail --progress-bar -o "${REFDIR}/$(basename "$1")" "$1"
}

# Genoma (FASTA)
echo ""
echo "[1/3] Descargando genoma (DNA)..."
download \
    "${ENSEMBL_BASE}/fasta/saccharomyces_cerevisiae/dna/Saccharomyces_cerevisiae.R64-1-1.dna.toplevel.fa.gz"

# Anotacion (GTF)
echo ""
echo "[2/3] Descargando anotacion (GTF)..."
download \
    "${ENSEMBL_BASE}/gtf/saccharomyces_cerevisiae/Saccharomyces_cerevisiae.R64-1-1.112.gtf.gz"

# Transcriptoma (cDNA para Salmon)
echo ""
echo "[3/3] Descargando transcriptoma (cDNA)..."
download \
    "${ENSEMBL_BASE}/fasta/saccharomyces_cerevisiae/cdna/Saccharomyces_cerevisiae.R64-1-1.cdna.all.fa.gz"

# Descomprimir archivos
echo ""
echo "Descomprimiendo archivos..."
gunzip -f "${REFDIR}"/*.gz

echo ""
echo "========================================"
echo "Descarga completada!"
echo "Archivos en: ${REFDIR}/"
echo "========================================"
ls -lh "${REFDIR}/"
