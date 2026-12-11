#!/usr/bin/env python3
"""Print the number of DNAnexus samples created in each year.

Example:
    $ python3 dx_sample_summary_by_year.py --first-year 2023
"""

import argparse
from datetime import date

import dxpy

from dx_sample_summary import FASTQ_GLOB, get_sample_names

BAR_WIDTH = 20


def count_samples_for_year(year):
    """Count the unique samples whose FASTQ was created in one year.

    Args:
        year: A four-digit year, e.g. 2025.

    Returns:
        The number of samples.
    """
    files = dxpy.find_data_objects(
        classname="file",
        name=FASTQ_GLOB,
        name_mode="glob",
        created_after=f"{year}-01-01",
        created_before=f"{year + 1}-01-01",
        describe={"fields": {"name": True}},
    )
    names = (item["describe"]["name"] for item in files)
    samples = {
        sample
        for name in names
        for sample in get_sample_names(name)
    }
    return len(samples)


def format_by_year(samples_by_year):
    """Format the per-year totals as a text bar chart.

    Args:
        samples_by_year: A dict mapping year to number of samples.

    Returns:
        A multi-line string.
    """
    peak = max(samples_by_year.values(), default=0) or 1
    lines = ["Samples by year"]
    for year, n_samples in sorted(samples_by_year.items()):
        bar = "#" * max(1, round(BAR_WIDTH * n_samples / peak))
        lines.append(f"  {year}  {bar:<{BAR_WIDTH}}  {n_samples}")
    return "\n".join(lines)


def main():
    """Count samples for each year and print the bar chart."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--first-year", type=int, default=2020)
    args = parser.parse_args()
    samples_by_year = {
        year: count_samples_for_year(year)
        for year in range(args.first_year, date.today().year + 1)
    }
    print(format_by_year(samples_by_year))


if __name__ == "__main__":
    main()
