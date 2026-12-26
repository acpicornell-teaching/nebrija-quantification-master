#!/bin/bash
#===============================================================================
# Script: 05_featurecounts.sh
# Descripcion: Cuantificacion alternativa con featureCounts (Subread)
# Cuenta reads sobre los BAMs generados por STAR
# Este paso es OPCIONAL - STAR ya genera conteos con --quantMode GeneCounts
#===============================================================================

set -e

# Configuracion
THREADS=4

# Directorios
# (el script funciona igual desde cualquier carpeta: primero entra en la de la practica)
cd "$(dirname "$0")/.."
BASEDIR="."
REFDIR="${BASEDIR}/reference"
STARDIR="${BASEDIR}/star_output"
OUTDIR="${BASEDIR}/counts"

# Archivo de anotacion
GTF="${REFDIR}/Saccharomyces_cerevisiae.R64-1-1.112.gtf"

echo "========================================"
echo "Cuantificacion con featureCounts"
echo "(Paso opcional)"
echo "========================================"

# Comprobar que el entorno esta activado
if ! command -v featureCounts > /dev/null 2>&1; then
    echo "ERROR: no se encuentra featureCounts."
    echo "Activa primero el entorno: mamba activate rnaseq"
    exit 1
fi

mkdir -p "${OUTDIR}"

# Verificar anotacion
if [ ! -f "${GTF}" ]; then
    echo "ERROR: Archivo GTF no encontrado."
    echo "Ejecuta primero: 01_download_reference.sh"
    exit 1
fi

# Verificar BAMs (filtrar archivos vacíos)
BAMS=""
for bam in "${STARDIR}"/*_Aligned.sortedByCoord.out.bam; do
    if [ -f "$bam" ] && [ -s "$bam" ]; then
        BAMS="${BAMS} ${bam}"
    else
        echo "ADVERTENCIA: Ignorando BAM vacío o inexistente: $bam"
    fi
done

BAMS=$(echo "${BAMS}" | xargs)  # Limpiar espacios

if [ -z "${BAMS}" ]; then
    echo "ERROR: No se encontraron archivos BAM válidos (no vacíos)."
    echo "Ejecuta primero: 04_star_pipeline.sh"
    exit 1
fi

echo ""
echo "Archivos BAM válidos encontrados:"
echo "${BAMS}" | tr ' ' '\n'

echo ""
echo "Ejecutando featureCounts..."

# Ejecutar featureCounts (single-end)
# -s 0: Unstranded (cambiar a 1 o 2 si la libreria es stranded)
# -t exon: Feature type a contar
# -g gene_id: Atributo para agrupar
# NOTA: Para paired-end, agregar: -p --countReadPairs

featureCounts -T ${THREADS} \
    -s 0 \
    -t exon \
    -g gene_id \
    -a "${GTF}" \
    -o "${OUTDIR}/counts_matrix.txt" \
    ${BAMS}

echo ""
echo "========================================"
echo "featureCounts completado!"
echo "========================================"
echo ""
echo "Archivos generados:"
echo "  counts_matrix.txt         - Matriz de conteos"
echo "  counts_matrix.txt.summary - Resumen de asignacion"
echo ""
echo "Resultados en: ${OUTDIR}/"
ls -lh "${OUTDIR}/"

echo ""
echo "----------------------------------------"
echo "RESUMEN DE ASIGNACION:"
echo "----------------------------------------"
cat "${OUTDIR}/counts_matrix.txt.summary"

echo ""
echo "----------------------------------------"
echo "PARAMETROS UTILIZADOS:"
echo "----------------------------------------"
echo "  -s 0: Unstranded"
echo "  -t exon: Cuenta sobre exones"
echo "  -g gene_id: Agrupa por gene_id"
echo ""
echo "NOTA: Para librerias stranded, cambiar -s a:"
echo "  -s 1: Forward (ej: Illumina Stranded mRNA)"
echo "  -s 2: Reverse (ej: dUTP/Illumina TruSeq)"
echo ""
echo "NOTA: Para paired-end, agregar: -p --countReadPairs"
