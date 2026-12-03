#!/usr/bin/env bash
#
# Print the number of DNAnexus projects and samples visible to you.
#
# Usage: dx_sample_summary.sh
# Requires: dx, jq, and an existing `dx login`.

set -euo pipefail

readonly FASTQ_GLOB="*_L001_R1_*.fastq.gz"
readonly SAMPLE_REGEX='[0-9]{5}[SRKZ][0-9]{4}'

#######################################
# Count all projects the user can see.
# Outputs:
#   The number of projects, to STDOUT.
#######################################
count_projects() {
  dx find projects --brief | wc -l
}

#######################################
# Count the samples: one R1 lane-1 FASTQ per sample, in any project.
# Outputs:
#   The number of samples, to STDOUT.
#######################################
count_samples() {
  dx find data --class file --name "${FASTQ_GLOB}" --all-projects --json \
    | jq -r '.[].describe.name' \
    | { grep -oE "${SAMPLE_REGEX}" || true; } \
    | sort -u \
    | wc -l
}

#######################################
# Print the summary message.
# Arguments:
#   Number of projects, number of samples.
#######################################
print_summary() {
  local title
  title="DNAnexus summary - $(date +%Y-%m-%d)"
  echo "${title}"
  printf '%*s\n' "${#title}" '' | tr ' ' '='
  echo "Projects : $1"
  echo "Samples  : $2"
}

main() {
  command -v jq > /dev/null || { echo "jq is required" >&2; exit 1; }
  dx whoami > /dev/null
  print_summary "$(count_projects)" "$(count_samples)"
}

main "$@"
