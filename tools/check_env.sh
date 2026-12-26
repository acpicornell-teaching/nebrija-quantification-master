#!/usr/bin/env bash
# Checks that the active environment runs each tool at the version pinned in environment.yml.
# Usage: mamba activate rnaseq && bash tools/check_env.sh

set -euo pipefail

cd "$(dirname "$0")/.."

status=0

# check <label> <package in environment.yml> <command that prints the version>
check() {
  local label="$1" package="$2" wanted found
  shift 2
  wanted="$(sed -n "s/^  - ${package}=\([^= ]*\).*/\1/p" environment.yml)"
  found="$("$@" 2>&1 | grep -v '^$' | head -n 1 || true)"
  if [[ -n "${wanted}" && "${found}" == *"${wanted}"* ]]; then
    echo "ok    ${label} ${wanted}"
  else
    echo "FAIL  ${label}: expected ${wanted:-a version in environment.yml}, found '${found}'"
    status=1
  fi
}

check STAR star STAR --version
check Salmon salmon salmon --version
check kallisto kallisto kallisto version
check FastQC fastqc fastqc --version
check featureCounts subread featureCounts -v
check samtools samtools samtools --version
check MultiQC multiqc multiqc --version

if [[ "${status}" -ne 0 ]]; then
  echo "The environment does not match environment.yml: create it again from locks/ (01_INSTALACION.md)."
fi
exit "${status}"
