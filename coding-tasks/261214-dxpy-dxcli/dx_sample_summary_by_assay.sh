#!/usr/bin/env bash
#
# Print the number of DNAnexus samples for one assay.
#
# In the FASTQ file name the sample is followed by a batch id (7-9
# characters: a delimiter and 6-8 characters, never a dash), then a dash and
# the 4-digit assay code, e.g. 12345S6789-BATCH123-1256.
#
# Usage: dx_sample_summary_by_assay.sh ASSAY
#   ASSAY  4-digit assay code, e.g. 1256
#
# Requires: dx, jq, and an existing `dx login`.

set -euo pipefail

readonly FASTQ_GLOB="*_L001_R1_*.fastq.gz"
readonly SAMPLE_REGEX='[0-9]{5}[SRKZ][0-9]{4}'
readonly BATCH_REGEX='.{7,9}'

#######################################
# Print the usage message to STDERR.
#######################################
usage() {
  echo "Usage: $(basename "$0") ASSAY   (e.g. $(basename "$0") 1256)" >&2
}

#######################################
# Count the unique samples that were run with one assay, in any project.
# Arguments:
#   A 4-digit assay code, e.g. 1256.
# Outputs:
#   The number of samples, to STDOUT.
#######################################
count_samples_for_assay() {
  local assay="$1"
  dx find data --class file --name "${FASTQ_GLOB}" --all-projects --json \
    | jq -r '.[].describe.name' \
    | { grep -oE "${SAMPLE_REGEX}-${BATCH_REGEX}-${assay}" || true; } \
    | cut -d '-' -f 1 \
    | sort -u \
    | wc -l
}

main() {
  if [[ $# -ne 1 || ! "$1" =~ ^[0-9]{4}$ ]]; then
    usage
    exit 1
  fi
  local assay="$1"

  command -v jq > /dev/null || { echo "jq is required" >&2; exit 1; }
  dx whoami > /dev/null
  echo "Samples for assay ${assay} : $(count_samples_for_assay "${assay}")"
}

main "$@"
