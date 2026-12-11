#!/usr/bin/env python3
"""Print the number of DNAnexus projects and samples visible to you.

A sample name is 5 digits, a letter (S, R, K or Z) and 4 digits, such as
``12345S6789``. It is found in the name of an R1 lane-1 FASTQ file.
Authentication comes from ``dx login``; nothing secret is read or
printed.

Example:
    $ python3 dx_sample_summary.py
"""

import re
from datetime import date

import dxpy

FASTQ_GLOB = "*_L001_R1_*.fastq.gz"
SAMPLE_REGEX = re.compile(r"[0-9]{5}[SRKZ][0-9]{4}")


def count_projects():
    """Count all projects the current user can see.

    Returns:
        The number of projects.
    """
    return sum(1 for _ in dxpy.find_projects())


def get_sample_names(filename):
    """Return the sample names found in a FASTQ file name.

    Args:
        filename: A name such as ``12345S6789_S1_L001_R1_001.fastq.gz``.

    Returns:
        A list of matches (``["12345S6789"]``); empty if there is none.
    """
    return SAMPLE_REGEX.findall(filename)


def count_samples():
    """Count the unique samples with an R1 lane-1 FASTQ, in any project.

    Returns:
        The number of samples.
    """
    files = dxpy.find_data_objects(
        classname="file",
        name=FASTQ_GLOB,
        name_mode="glob",
        describe={"fields": {"name": True}},
    )
    names = (item["describe"]["name"] for item in files)
    samples = {
        sample
        for name in names
        for sample in get_sample_names(name)
    }
    return len(samples)


def format_summary(n_projects, n_samples):
    """Build the summary message.

    Args:
        n_projects: Number of projects.
        n_samples: Number of samples.

    Returns:
        The message as a single string.
    """
    title = f"DNAnexus summary - {date.today():%Y-%m-%d}"
    return "\n".join([
        title,
        "=" * len(title),
        f"Projects : {n_projects}",
        f"Samples  : {n_samples}",
    ])


def main():
    """Count projects and samples, then print the summary."""
    print(format_summary(count_projects(), count_samples()))


if __name__ == "__main__":
    main()
