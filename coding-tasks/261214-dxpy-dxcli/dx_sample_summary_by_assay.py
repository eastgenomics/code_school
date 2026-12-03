#!/usr/bin/env python3
"""Print the number of DNAnexus samples for one assay.

In the FASTQ file name the sample is followed by a batch id (7-9
characters: a delimiter and 6-8 characters, never a dash), then a dash and
the 4-digit assay code, for example ``12345S6789-BATCH123-1256``.

Example:
    $ python3 dx_sample_summary_by_assay.py 1256
"""

import argparse
import re

import dxpy

from dx_sample_summary import FASTQ_GLOB

SAMPLE_PATTERN = r"[0-9]{5}[SRKZ][0-9]{4}"
BATCH_PATTERN = r".{7,9}"


def parse_args() -> argparse.Namespace:
    """
    Parse the command line arguments given

    Returns
    -------
    args : Namespace
        Namespace object of passed command line argument inputs
    """
    parser = argparse.ArgumentParser(description="Print the number of DNAnexus samples for one assay.")

    parser.add_argument(
        "assay",
        type=assay_code,
        help="4-digit assay code, e.g. 1256",
    )

    args = parser.parse_args()
    return args


def assay_code(value):
    """Check that a command-line value is a 4-digit assay code.

    Args:
        value: The text given by the user.

    Returns:
        The same text, if valid.

    Raises:
        argparse.ArgumentTypeError: If it is not exactly 4 digits.
    """
    if not re.fullmatch(r"[0-9]{4}", value):
        raise argparse.ArgumentTypeError(f"{value!r} is not a 4-digit code")
    return value


def count_samples_for_assay(assay):
    """Count the unique samples that were run with one assay.

    Args:
        assay: A 4-digit assay code, e.g. ``"1256"``.

    Returns:
        The number of samples, in any project.
    """
    pattern = re.compile(f"({SAMPLE_PATTERN})-{BATCH_PATTERN}-{assay}")
    files = dxpy.find_data_objects(
        classname="file",
        name=FASTQ_GLOB,
        name_mode="glob",
        describe={"fields": {"name": True}},
    )
    samples = {
        sample
        for item in files
        for sample in pattern.findall(item["describe"]["name"])
    }
    return len(samples)





def main():
    """Read the assay code, count its samples and print the result."""
    args = parse_args()
    n_samples = count_samples_for_assay(args.assay)
    print(f"Samples for assay {args.assay} : {n_samples}")


if __name__ == "__main__":
    main()
