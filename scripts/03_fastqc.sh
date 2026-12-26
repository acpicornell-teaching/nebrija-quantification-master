#!/bin/bash
#===============================================================================
# Script: 03_fastqc.sh
# Descripcion: Control de calidad de reads con FastQC
# Metricas importantes a revisar:
#   - Per base sequence quality (Phred >28)
#   - Per sequence quality scores (pico >30)
#   - Adapter content (<5%)
#   - Sequence duplication levels
#===============================================================================

set -e

# Configuracion
THREADS=4

# Directorios
# (el script funciona igual desde cualquier carpeta: primero entra en la de la practica)
cd "$(dirname "$0")/.."
BASEDIR="."
RAWDIR="${BASEDIR}/raw_data"
QCDIR="${BASEDIR}/fastqc"

echo "========================================"
echo "Control de calidad con FastQC"
echo "========================================"

# Comprobar que el entorno esta activado
if ! command -v fastqc > /dev/null 2>&1; then
    echo "ERROR: no se encuentra fastqc."
    echo "Activa primero el entorno: mamba activate rnaseq"
    exit 1
fi

mkdir -p "${QCDIR}"

# Verificar que existen archivos FASTQ
if ! ls "${RAWDIR}"/*.fastq.gz 1> /dev/null 2>&1; then
    echo "ERROR: No se encontraron archivos FASTQ en ${RAWDIR}/"
    echo "Ejecuta primero: 02_download_sra.sh"
    exit 1
fi

# Ejecutar FastQC
echo ""
echo "Ejecutando FastQC con ${THREADS} threads..."
fastqc --outdir "${QCDIR}/" -t ${THREADS} "${RAWDIR}"/*.fastq.gz

echo ""
echo "========================================"
echo "FastQC completado!"
echo "========================================"

# Generar informe agregado con MultiQC si esta disponible
if command -v multiqc &> /dev/null; then
    echo ""
    echo "Generando informe MultiQC..."
    multiqc "${QCDIR}/" -o "${QCDIR}/" -f
    echo "Informe MultiQC generado: ${QCDIR}/multiqc_report.html"
else
    echo ""
    echo "Nota: MultiQC no esta instalado."
    echo "Para instalar: pip install multiqc"
fi

echo ""
echo "Resultados en: ${QCDIR}/"
ls -lh "${QCDIR}"/*.html 2>/dev/null || echo "Ver archivos en ${QCDIR}/"

echo ""
echo "----------------------------------------"
echo "METRICAS A REVISAR EN LOS INFORMES:"
echo "----------------------------------------"
echo "1. Per base sequence quality: Phred score >28"
echo "2. Per sequence quality scores: Pico centrado >30"
echo "3. Adapter content: <5% (o realizar trimming)"
echo "4. Sequence duplication: Esperado alto en RNA-seq"
echo "----------------------------------------"
