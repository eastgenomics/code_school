#!/usr/bin/env bash
#
# Print the number of DNAnexus samples created in each year, as a bar chart.
#
# Usage: dx_sample_summary_by_year.sh [FIRST_YEAR]
#   FIRST_YEAR  first year to report (default: 2020)
#
# Requires: dx, jq, and an existing `dx login`.

set -euo pipefail

readonly DEFAULT_FIRST_YEAR=2020
readonly BAR_WIDTH=20
readonly FASTQ_GLOB="*_L001_R1_*.fastq.gz"
readonly SAMPLE_REGEX='[0-9]{5}[SRKZ][0-9]{4}'

#######################################
# Count the unique samples whose FASTQ was created in one year.
# Arguments:
#   A four-digit year, e.g. 2025.
# Outputs:
#   The number of samples, to STDOUT.
#######################################
count_samples_for_year() {
  local year="$1"
  dx find data --class file --name "${FASTQ_GLOB}" --all-projects \
      --created-after "${year}-01-01" \
      --created-before "$((year + 1))-01-01" --json \
    | jq -r '.[].describe.name' \
    | { grep -oE "${SAMPLE_REGEX}" || true; } \
    | sort -u \
    | wc -l
}

#######################################
# Print the per-year totals as a text bar chart.
# Arguments:
#   "year:samples" pairs, e.g. 2024:3172 2025:13717.
# Outputs:
#   The chart, to STDOUT.
#######################################
print_chart() {
  local peak=1
  local entry year n_samples bar_length bar

  for entry in "$@"; do
    # Shell Parameter Expansion with pattern matching *: keep anything before the first colon
    if (( ${entry#*:} > peak )); then
      peak="${entry#*:}"
    fi
  done

  echo "Samples by year"
  for entry in "$@"; do
    # Shell Parameter Expansion with pattern matching %%:*: keep anything after the first colon
    year="${entry%%:*}"
    n_samples="${entry#*:}"
    bar_length=$(( (BAR_WIDTH * n_samples + peak / 2) / peak ))
    (( bar_length > 0 )) || bar_length=1
    # Transform a string of spaces into a string of hashes, e.g. "     " -> "#####"
    printf -v bar '%*s' "${bar_length}" ''
    printf '  %s  %-*s  %s\n' "${year}" "${BAR_WIDTH}" "${bar// /#}" \
      "${n_samples}"
  done
}

main() {
  local first_year="${1:-${DEFAULT_FIRST_YEAR}}"
  local year
  local entries=()

  if [[ ! "${first_year}" =~ ^[0-9]{4}$ ]]; then
    echo "FIRST_YEAR must be a four-digit year, got: ${first_year}" >&2
    exit 1
  fi
  command -v jq > /dev/null || { echo "jq is required" >&2; exit 1; }
  dx whoami > /dev/null

  for ((year = first_year; year <= $(date +%Y); year++)); do
    entries+=("${year}:$(count_samples_for_year "${year}")")
  done
  print_chart "${entries[@]}"
}

main "$@"
