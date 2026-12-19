# Methodology

This directory documents the research methodology.

## Evidence sources

The project considers multiple NTFS and Windows evidence sources, including
MFT records, USN Journal records, Prefetch artifacts, recovered file content,
and SHA-256 comparisons.

## Interpretation

Conclusions should be based on correlated evidence.
A missing file, a deletion record, or an execution artifact alone does not
prove that file content was securely erased.

The study uses controlled virtual-machine experiments and does not claim
to represent every physical storage device or SSD behavior.
