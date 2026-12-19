# Data Generation

This directory contains scripts and documentation for generating controlled
test datasets used in the NTFS forensic experiments.

## Dataset design

The experiment dataset uses two groups:

- DEL: files subjected to deletion or secure-deletion procedures.
- CTRL: control files retained for comparison.

The recorded ground-truth information includes file names, relative paths,
file sizes, SHA-256 hashes, and timestamps.

## Reproducibility

Dataset-generation scripts must document their parameters and must not
overwrite existing experimental evidence without explicit confirmation.

The original experiment data and ground-truth records are preserved under
the corresponding run directories.
