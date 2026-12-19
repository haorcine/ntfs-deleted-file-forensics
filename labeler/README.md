# Evidence Labeling Rules

This directory documents the qualitative labels used to summarize forensic
findings.

## Labels

### Phục hồi khớp

A recovered file has a SHA-256 hash matching the corresponding original
Ground Truth record.

This confirms content equality for that recovered file.

### Có dấu hiệu xóa

One or more artifacts indicate a deletion-related operation, such as
filesystem metadata changes or relevant USN Journal records.

This label does not imply that file content was securely erased.

### Nghi xóa an toàn

Multiple independent or complementary artifacts support the hypothesis
that a secure-deletion operation was performed.

Examples may include execution traces, filesystem metadata, USN records,
and recovery/hash-comparison results.

This is an evidence-based assessment, not an absolute guarantee.

### Chưa đủ bằng chứng

Available artifacts are incomplete, ambiguous, inconsistent, or insufficient
to support a reliable classification.

## Labeling principles

- Do not infer successful wiping from Prefetch alone.
- Do not equate a missing directory with unrecoverable file content.
- Do not treat a single USN record as conclusive without correlation.
- Distinguish observed facts from interpretation.
- Record missing evidence and experimental deviations.
- Preserve original evidence and avoid modifying source files.

## Hash comparison

A matching SHA-256 hash indicates that the recovered content matches the
corresponding Ground Truth content.

A non-matching hash does not, by itself, establish secure deletion.
It may indicate partial recovery, altered content, or an incorrect match.

A file not found in the recovery output must be recorded as NOT_FOUND,
not automatically described as securely erased.
