# Práctica Guiada: Análisis de RNA-seq
## Cuantificación con STAR, Salmon y Kallisto

**Organismo:** *Saccharomyces cerevisiae* (levadura)
**Duración estimada:** 2-3 horas
**Nivel:** Máster en Bioinformática

---

## Objetivos de Aprendizaje

Al finalizar esta práctica serás capaz de:

1. Comprender la diferencia entre **alineamiento tradicional** (STAR) y **pseudoalineamiento** (Salmon, Kallisto)
2. Realizar control de calidad de datos de secuenciación con FastQC
3. Ejecutar un pipeline de cuantificación de expresión génica con tres herramientas
4. Interpretar los resultados y métricas de calidad
5. Comparar las ventajas y limitaciones de cada enfoque
6. Decidir qué herramienta usar según el caso de uso

---

## Parte 1: Introducción Teórica

### ¿Qué es RNA-seq?

RNA-seq (RNA sequencing) es una técnica que permite cuantificar y caracterizar el transcriptoma de una muestra. Los pasos generales son:

```
Muestra → Extracción RNA → Fragmentación → Síntesis cDNA → Secuenciación → Análisis
```

### Tres herramientas para cuantificar expresión

| Característica | STAR (Alineamiento) | Salmon | Kallisto |
|----------------|---------------------|--------|----------|
| **Tipo** | Alineamiento tradicional | Pseudoalineamiento | Pseudoalineamiento |
| **Qué hace** | Alinea cada read al genoma | Asigna reads a transcritos | Asigna reads a transcritos |
| **Referencia** | Genoma + GTF | Transcriptoma | Transcriptoma |
| **Salida** | BAM + conteos | quant.sf (TPM, counts) | abundance.tsv (TPM, counts) |
| **Velocidad** | Lento (~30 min/muestra) | Rápido (~3 min/muestra) | Rápido (~3 min/muestra) |
| **Memoria** | Alta (32GB humano) | Baja (8GB humano) | Baja (8GB humano) |
| **Detecta** | Variantes, splicing | Solo expresión | Solo expresión |

### ¿Cuándo usar cada uno?

- **STAR**: Visualizar alineamientos (IGV), detectar variantes, analizar splicing alternativo
- **Salmon**: Cuantificación rápida, corrección de sesgos GC, integración con tximport/DESeq2
- **Kallisto**: Similar a Salmon, genera archivos HDF5 para sleuth (herramienta DE del mismo lab)

---

## Parte 2: Preparación del Entorno

### 2.1 Instalación del software

Sigue las instrucciones en `INSTALACION.md`. Resumen:

```bash
# Descargar e instalar Miniforge (ver INSTALACION.md para tu sistema)
# Linux/WSL: Miniforge3-Linux-x86_64.sh
# Mac Intel: Miniforge3-Darwin-x86_64.sh
# Mac ARM:   Miniforge3-Darwin-arm64.sh
curl -L -O "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-$(uname)-$(uname -m).sh"
bash Miniforge3-*.sh -b
~/miniforge3/bin/conda init bash  # o zsh en Mac

# Reiniciar terminal, luego:
mamba create -n rnaseq -c bioconda -c conda-forge \
    fastqc star salmon kallisto samtools sra-tools subread multiqc -y

# Activar entorno
mamba activate rnaseq
```

### 2.2 Crear y preparar el proyecto

```bash
# Crear la carpeta del proyecto
mkdir -p quantification
cd quantification

# Crear la estructura de directorios
mkdir -p raw_data reference fastqc \
         star_index star_output \
         salmon_index salmon_output \
         kallisto_index kallisto_output \
         counts

ls -la
```

Al final de la práctica tendrás:
```
quantification/
├── scripts/          # Scripts del pipeline (01-07)
├── raw_data/         # Datos de secuenciación (FASTQ)
├── reference/        # Genoma y anotaciones
├── fastqc/           # Control de calidad (FastQC/MultiQC)
├── star_index/       # Índice de STAR
├── star_output/      # Resultados STAR (BAM, conteos)
├── salmon_index/     # Índice de Salmon
├── salmon_output/    # Resultados Salmon (quant.sf)
├── kallisto_index/   # Índice de Kallisto
├── kallisto_output/  # Resultados Kallisto (abundance.tsv)
└── counts/           # Matriz featureCounts
```

---

## Parte 3: Obtención de Datos

### 3.1 Descargar datos de referencia

El genoma de referencia y las anotaciones provienen de Ensembl (Release 112).

```bash
mamba activate rnaseq
cd quantification

# Ejecutar script de descarga
bash scripts/01_download_reference.sh
```

**📝 Ejercicio 1:** Examina los archivos descargados:

```bash
ls -lh reference/
```

**Preguntas:**
1. ¿Cuánto ocupa el genoma de levadura? ¿Es grande o pequeño comparado con humano (~3GB)?
2. ¿Qué diferencia hay entre el archivo `.fa` (genoma) y `.gtf` (anotación)?
3. ¿Para qué sirve el archivo `cdna.all.fa`?

### 3.2 Descargar datos de RNA-seq

Usaremos datos reales de RNA-seq de *S. cerevisiae* del repositorio ENA.

```bash
bash scripts/02_download_sra.sh
```

> ⏱️ **Nota:** La descarga puede tardar 5-10 minutos (~500MB total)

**📝 Ejercicio 2:** Examina los datos descargados:

```bash
# Ver tamaño de archivos
ls -lh raw_data/

# Ver primeras líneas de un archivo FASTQ
zcat raw_data/SRR453566_1.fastq.gz | head -8
```

**Preguntas:**
1. ¿Cuántos archivos FASTQ hay? ¿Son paired-end o single-end?
2. En un archivo FASTQ, ¿qué representa cada una de las 4 líneas por read?
3. ¿Qué significa la línea de calidades (la cuarta línea)?

---

## Parte 4: Control de Calidad

Antes de analizar los datos, debemos verificar su calidad.

### 4.1 Ejecutar FastQC

```bash
bash scripts/03_fastqc.sh
```

### 4.2 Interpretar resultados

Abre los informes HTML generados:

```bash
# Linux
xdg-open fastqc/*.html

# Mac
open fastqc/*.html

# WSL (abre en navegador de Windows)
explorer.exe fastqc/

# O lista los archivos y abre manualmente
ls fastqc/*.html
```

**📝 Ejercicio 3:** Analiza el informe de FastQC

Revisa las siguientes secciones y responde:

| Sección | ¿Qué buscar? | Tu observación |
|---------|--------------|----------------|
| Per base sequence quality | Phred > 28 en la mayoría | |
| Per sequence quality scores | Pico centrado > 30 | |
| Sequence length distribution | Longitud de los reads | |
| Adapter content | < 5% idealmente | |
| Overrepresented sequences | ¿Hay contaminación? | |

**Preguntas:**
1. ¿Los datos tienen buena calidad para continuar el análisis?
2. ¿Sería necesario hacer trimming de adaptadores?
3. ¿Hay alguna "advertencia" (warning) en el informe? ¿Es preocupante?

---

## Parte 5: Cuantificación con Salmon

Salmon usa **pseudoalineamiento**: en lugar de alinear cada read base por base, determina probabilísticamente de qué transcrito proviene.

### 5.1 Crear el índice

Salmon necesita un índice del transcriptoma (no del genoma).

```bash
# Ver el comando que se ejecutará
head -30 scripts/06_salmon_pipeline.sh

# Ejecutar solo la indexación
salmon index \
    -t reference/Saccharomyces_cerevisiae.R64-1-1.cdna.all.fa \
    -i salmon_index \
    -k 31
```

**📝 Ejercicio 4:** Entiende los parámetros

| Parámetro | Significado |
|-----------|-------------|
| `-t` | Archivo de transcritos (FASTA) |
| `-i` | Directorio de salida del índice |
| `-k 31` | Tamaño del k-mer |

**Pregunta:** ¿Por qué Salmon usa el transcriptoma y no el genoma como referencia?

### 5.2 Cuantificar las muestras

```bash
# Cuantificar primera muestra
salmon quant \
    -i salmon_index \
    -l A \
    -r raw_data/SRR453566_1.fastq.gz \
    -o salmon_output/SRR453566 \
    --validateMappings \
    -p 4

# Cuantificar segunda muestra
salmon quant \
    -i salmon_index \
    -l A \
    -r raw_data/SRR453567_1.fastq.gz \
    -o salmon_output/SRR453567 \
    --validateMappings \
    -p 4
```

**📝 Ejercicio 5:** Entiende los parámetros de Salmon

| Parámetro | Significado |
|-----------|-------------|
| `-i` | Índice de Salmon |
| `-l A` | Detectar automáticamente el tipo de librería |
| `-r` | Archivo de reads (single-end) |
| `-o` | Directorio de salida |
| `--validateMappings` | Validación adicional para mayor precisión |
| `-p 4` | Usar 4 threads |

### 5.3 Examinar resultados

```bash
# Ver archivos generados
ls salmon_output/SRR453566/

# Ver las primeras líneas del archivo de cuantificación
head salmon_output/SRR453566/quant.sf
```

El archivo `quant.sf` contiene:

| Columna | Significado |
|---------|-------------|
| Name | ID del transcrito |
| Length | Longitud del transcrito |
| EffectiveLength | Longitud efectiva (considerando fragmentos) |
| TPM | Transcripts Per Million (normalizado) |
| NumReads | Número estimado de reads |

**📝 Ejercicio 6:** Análisis de resultados

```bash
# Ver los 10 transcritos más expresados
sort -t$'\t' -k4 -nr salmon_output/SRR453566/quant.sf | head -11

# Contar transcritos con expresión > 0
awk '$5 > 0' salmon_output/SRR453566/quant.sf | wc -l

# Ver tasa de mapeo
grep "Mapping rate" salmon_output/SRR453566/logs/salmon_quant.log
```

**Preguntas:**
1. ¿Cuál es la tasa de mapeo (mapping rate)? ¿Es aceptable?
2. ¿Cuántos transcritos tienen al menos 1 read asignado?
3. ¿Qué genes están más expresados? (Puedes buscar los IDs en [SGD](https://www.yeastgenome.org/))

---

## Parte 6: Alineamiento con STAR (Opcional)

> **Nota:** El script `04_star_pipeline.sh` maneja automáticamente archivos comprimidos (.gz).
> Los comandos manuales de abajo usan archivos descomprimidos para simplificar.

### 6.1 Crear el índice de STAR

```bash
STAR --runThreadN 4 \
     --runMode genomeGenerate \
     --genomeDir star_index \
     --genomeFastaFiles reference/Saccharomyces_cerevisiae.R64-1-1.dna.toplevel.fa \
     --sjdbGTFfile reference/Saccharomyces_cerevisiae.R64-1-1.112.gtf \
     --sjdbOverhang 100 \
     --genomeSAindexNbases 10
```

**Nota:** `--genomeSAindexNbases 10` es necesario para genomas pequeños como levadura.

### 6.2 Alinear las muestras

```bash
# Primera muestra (con archivos comprimidos)
STAR --runThreadN 4 \
     --genomeDir star_index \
     --readFilesIn raw_data/SRR453566_1.fastq.gz \
     --readFilesCommand "gunzip -c" \
     --outFileNamePrefix star_output/SRR453566_ \
     --outSAMtype BAM SortedByCoordinate \
     --quantMode GeneCounts

# Segunda muestra
STAR --runThreadN 4 \
     --genomeDir star_index \
     --readFilesIn raw_data/SRR453567_1.fastq.gz \
     --readFilesCommand "gunzip -c" \
     --outFileNamePrefix star_output/SRR453567_ \
     --outSAMtype BAM SortedByCoordinate \
     --quantMode GeneCounts
```

**Nota:** `--quantMode GeneCounts` genera conteos por gen directamente (archivo `*_ReadsPerGene.out.tab`).

### 6.3 Examinar estadísticas

```bash
cat star_output/SRR453566_Log.final.out
```

**Métricas importantes:**
- `Uniquely mapped reads %`: > 70% es ideal
- `% of reads mapped to multiple loci`: < 10% generalmente
- `% of reads unmapped`: < 20% idealmente

---

## Parte 7: Cuantificación con Kallisto

Kallisto es otra herramienta de pseudoalineamiento, desarrollada por el laboratorio de Lior Pachter (UC Berkeley). Es conceptualmente similar a Salmon.

### 7.1 Crear el índice

```bash
kallisto index \
    -i kallisto_index/transcriptome.idx \
    reference/Saccharomyces_cerevisiae.R64-1-1.cdna.all.fa
```

### 7.2 Cuantificar las muestras

```bash
# Muestra 1 (single-end requiere -l y -s)
kallisto quant \
    -i kallisto_index/transcriptome.idx \
    -o kallisto_output/SRR453566 \
    --single -l 200 -s 20 \
    -t 4 \
    raw_data/SRR453566_1.fastq.gz

# Muestra 2
kallisto quant \
    -i kallisto_index/transcriptome.idx \
    -o kallisto_output/SRR453567 \
    --single -l 200 -s 20 \
    -t 4 \
    raw_data/SRR453567_1.fastq.gz
```

**Parámetros single-end:**
- `-l 200`: Longitud estimada del fragmento
- `-s 20`: Desviación estándar del fragmento

### 7.3 Examinar resultados

```bash
head kallisto_output/SRR453566/abundance.tsv
```

El archivo `abundance.tsv` contiene:

| Columna | Significado |
|---------|-------------|
| target_id | ID del transcrito |
| length | Longitud del transcrito |
| eff_length | Longitud efectiva |
| est_counts | Conteos estimados |
| tpm | Transcripts Per Million |

**📝 Ejercicio:** Compara el formato de salida de Kallisto (`abundance.tsv`) con el de Salmon (`quant.sf`). ¿Qué diferencias y similitudes observas?

---

## Parte 8: Comparación de los Tres Métodos

### 8.1 Comparar tasas de mapeo

```bash
echo "=== STAR ==="
grep "Uniquely mapped" star_output/SRR453566_Log.final.out

echo "=== Salmon ==="
grep "Mapping rate" salmon_output/SRR453566/logs/salmon_quant.log

echo "=== Kallisto ==="
cat kallisto_output/SRR453566/run_info.json | grep "n_pseudoaligned"
```

### 8.2 Comparar top genes expresados

```bash
echo "=== Salmon TOP 5 ==="
tail -n +2 salmon_output/SRR453566/quant.sf | sort -t'	' -k4 -nr | head -5

echo "=== Kallisto TOP 5 ==="
tail -n +2 kallisto_output/SRR453566/abundance.tsv | sort -t'	' -k5 -nr | head -5
```

### 8.3 Tabla comparativa

| Característica | STAR | Salmon | Kallisto |
|----------------|------|--------|----------|
| **Tipo** | Alineamiento | Pseudoalineamiento | Pseudoalineamiento |
| **Referencia** | Genoma + GTF | Transcriptoma | Transcriptoma |
| **Salida principal** | BAM | quant.sf | abundance.tsv |
| **Mapping rate** | ~88% | ~80% | ~78% |
| **Velocidad** | Lento | Rápido | Rápido |
| **Memoria** | Alta | Baja | Baja |
| **Visualización** | Sí (IGV) | No | No |

### 8.4 Preguntas de reflexión

1. **¿Por qué STAR tiene mayor tasa de mapeo que Salmon y Kallisto?**

2. **¿Por qué Salmon y Kallisto dan resultados ligeramente diferentes si ambos usan pseudoalineamiento?**

3. **Si tuvieras 100 muestras de tejido humano para análisis de expresión diferencial, ¿qué herramienta elegirías?**

4. **¿Qué ventaja tiene Kallisto sobre Salmon (o viceversa)?**

5. **¿Qué información se "pierde" al usar pseudoalineamiento?**

---

## Parte 9: Ejercicio Final

### Escenario

Tienes dos condiciones experimentales (los dos archivos SRR que analizaste representan condiciones diferentes). Tu objetivo es identificar genes candidatos para estudios posteriores.

### Tareas

1. **Identifica los 5 transcritos más expresados en cada muestra**

```bash
# Muestra 1
echo "=== SRR453566 ===" && \
sort -t$'\t' -k4 -nr salmon_output/SRR453566/quant.sf | head -6

# Muestra 2
echo "=== SRR453567 ===" && \
sort -t$'\t' -k4 -nr salmon_output/SRR453567/quant.sf | head -6
```

2. **Busca información sobre estos genes** en [SGD (Saccharomyces Genome Database)](https://www.yeastgenome.org/)

3. **Escribe un breve párrafo** (3-5 oraciones) describiendo:
   - ¿Qué tipo de genes son los más expresados?
   - ¿Tiene sentido biológico? ¿Por qué?

---

## Entregables

Al finalizar la práctica, deberías tener:

1. ✅ Informes de FastQC revisados
2. ✅ Resultados de Salmon en `salmon_output/`
3. ✅ Respuestas a las preguntas de cada ejercicio
4. ✅ Párrafo del ejercicio final

---

## Recursos Adicionales

- [Manual de Salmon](https://salmon.readthedocs.io/)
- [Manual de STAR](https://github.com/alexdobin/STAR/blob/master/doc/STARmanual.pdf)
- [Tutorial RNA-seq de Harvard](https://hbctraining.github.io/Intro-to-rnaseq-hpc-salmon/)
- [SGD - Saccharomyces Genome Database](https://www.yeastgenome.org/)

---

## Solución de Problemas

### "command not found"
```bash
mamba activate rnaseq  # ¿Activaste el entorno?
```

### STAR no funciona en Mac M1/M2/M3
Usa Salmon como alternativa. El análisis de expresión diferencial downstream es igual.

### La descarga de datos es muy lenta
Los servidores de ENA/SRA pueden estar saturados. Intenta más tarde o pide los datos al profesor.

### Salmon da 0% mapping rate
Verifica que los datos sean de RNA-seq y del organismo correcto (no 16S rRNA, no metagenómica).
