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
# (el script funciona igual desde cualquier carpeta: primero entra en la de la practica)
cd "$(dirname "$0")/.."
BASEDIR="."
RAWDIR="${BASEDIR}/raw_data"

# Muestras, con la suma MD5 que publica ENA para cada archivo
# Compatible con Bash 3.2 (macOS default)
SAMPLES=("SRR453566" "SRR453567")
MD5S=("807c55b7badde864a573745b4543dc35" "967db112d961419a74cdf28a694e8130")
ENA="ftp.sra.ebi.ac.uk/vol1/fastq/SRR453"

# Suma MD5 de un archivo (md5sum en Linux y WSL, md5 en macOS)
md5_of() {
    if command -v md5sum > /dev/null 2>&1; then
        md5sum "$1" | cut -d' ' -f1
    else
        md5 -q "$1"
    fi
}

# Descarga $1 (ruta en ENA) en $2 y comprueba que su MD5 es $3.
# Segun la red funciona mejor HTTPS o FTP: se prueban los dos. Si la descarga se
# corta, continua donde se quedo.
download() {
    local path="$1" out="$2" md5="$3" attempt proto rc
    for attempt in 1 2 3; do
        for proto in https ftp; do
            echo "Intento ${attempt} por ${proto}..."
            rc=0
            curl -L --fail --progress-bar --connect-timeout 20 \
                --speed-limit 1000 --speed-time 30 \
                -C - -o "${out}.part" "${proto}://${ENA}/${path}" || rc=$?
            if [ -f "${out}.part" ] && [ "$(md5_of "${out}.part")" = "${md5}" ]; then
                mv "${out}.part" "${out}"
                return 0
            fi
            if [ "${rc}" -eq 0 ] || [ "${rc}" -eq 22 ] || [ "${rc}" -eq 33 ]; then
                # Nada mas que continuar y el archivo sigue mal: se empieza de cero
                rm -f "${out}.part"
            fi
            echo "La descarga no se ha completado; se sigue intentando."
        done
        sleep 5
    done
    return 1
}

echo "========================================"
echo "Descargando datos de RNA-seq desde ENA"
echo "Organismo: Saccharomyces cerevisiae"
echo "========================================"

mkdir -p "${RAWDIR}"

for i in "${!SAMPLES[@]}"; do
    SAMPLE="${SAMPLES[$i]}"
    MD5="${MD5S[$i]}"

    echo ""
    echo "----------------------------------------"
    echo "Descargando: ${SAMPLE}"
    echo "----------------------------------------"

    OUTFILE="${RAWDIR}/${SAMPLE}_1.fastq.gz"

    # Si ya existe, solo se da por bueno cuando esta completo
    if [ -f "${OUTFILE}" ]; then
        if [ "$(md5_of "${OUTFILE}")" = "${MD5}" ]; then
            echo "Archivo ya descargado y verificado, saltando..."
            continue
        fi
        echo "El archivo existe pero esta incompleto: se continua la descarga."
        mv "${OUTFILE}" "${OUTFILE}.part"
    fi

    if ! download "${SAMPLE}/${SAMPLE}_1.fastq.gz" "${OUTFILE}" "${MD5}"; then
        echo ""
        echo "ERROR: no se ha podido descargar ${SAMPLE}."
        echo "Vuelve a ejecutar este script (continua donde se quedo) o pide los datos al profesor."
        exit 1
    fi

    echo "Completado y verificado: ${SAMPLE}"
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
