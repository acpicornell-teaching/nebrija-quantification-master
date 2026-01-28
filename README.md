# Práctica RNA-seq: STAR + Salmon

Pipeline de análisis RNA-seq para *Saccharomyces cerevisiae*.

## Documentación

| Documento | Descripción |
|-----------|-------------|
| **[GUIA_PRACTICA.md](GUIA_PRACTICA.md)** | Ejercicio guiado paso a paso con explicaciones y preguntas |
| [INSTALACION.md](INSTALACION.md) | Instrucciones de instalación del software |

## Inicio Rápido

```bash
# 1. Instalar software (ver INSTALACION.md)
mamba activate rnaseq

# 2. Seguir la guía práctica
# Abrir GUIA_PRACTICA.md y seguir los pasos
```

## Estructura

```
rnaseq_practice/
├── GUIA_PRACTICA.md    # ← EMPEZAR AQUÍ
├── INSTALACION.md      # Guía de instalación
├── SESION_ESTADO.md    # Estado actual del proyecto
├── scripts/            # Scripts del pipeline (01-07)
├── raw_data/           # Datos FASTQ
├── reference/          # Genoma y anotaciones
├── fastqc/             # Control de calidad
├── star_index/         # Índice STAR
├── star_output/        # Resultados STAR (BAM)
├── salmon_index/       # Índice Salmon
├── salmon_output/      # Resultados Salmon
├── kallisto_index/     # Índice Kallisto
├── kallisto_output/    # Resultados Kallisto
└── counts/             # Matriz de conteos (featureCounts)
```

## Requisitos

- 8 GB RAM mínimo
- 10 GB espacio en disco
- **Linux**, **macOS** o **Windows** (via WSL2)
- Conexión a internet (para descargar datos)

## Notas

- **Salmon/Kallisto**: Funcionan en todos los sistemas sin problemas
- **STAR**: Funciona en Linux/WSL. En Mac puede requerir versión específica (ver INSTALACION.md)
- **Windows**: Requiere instalar WSL2 primero (instrucciones en INSTALACION.md)
