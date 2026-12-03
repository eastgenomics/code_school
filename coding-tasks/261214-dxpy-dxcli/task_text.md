# Codeschool task: How many samples do we have in DNAnexus?

Using the DNAnexus `dx` command line (bash) and `dxpy` (Python), report the
**total number of projects** you can access and the **total number of
samples**. Write both scripts following best practice (PEP8 / shellcheck,
docstrings, small functions).


## Main task

Print both numbers as a formatted message (example numbers):

```
DNAnexus summary - 2026-11-23
=============================
Projects : 412
Samples  : 9634
```

## Stretch goal

Print the number of samples per year (example numbers):

```
Samples by year
  2020 0
  2021 789
  2022 1900
  2023 4736
  2024 3172
  2025 13717
  2026 18576
```

## Stretch goal 2

Print the number of samples for **one assay** [Epic-Testcode e.g.1256 or assay name e.g. TWE]
(example numbers):

```
Samples for assay 1256 : 1204
```
