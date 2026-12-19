# NTFS Deleted File Forensics

## Overview

This project studies the forensic traces left by deleted files on the NTFS
filesystem. It combines multiple evidence sources to examine file deletion,
content recovery, and indicators associated with secure deletion.

The experiments were conducted in a controlled virtual-machine environment
using Windows and SIFT Workstation.

## Research objectives

- Examine metadata associated with deleted files.
- Analyze NTFS artifacts related to file operations.
- Compare recovered file content with original SHA-256 hashes.
- Evaluate indicators of secure deletion using multiple evidence sources.
- Document limitations and differences between experimental scenarios.

## Experimental scenarios

| ID | Scenario | Purpose |
|---|---|---|
| K1 | Shift+Delete | Examine ordinary permanent deletion |
| K2 | Recycle Bin | Examine deletion through the Recycle Bin |
| K3 | Eraser | Examine the execution and observable effects of Eraser |
| K4 | SDelete | Examine secure-deletion-related traces from SDelete |
| K5 | Natural overwrite | Examine file recovery under different volume fill levels |

The project does not include K6.

## Evidence sources

The analysis considers:

- Master File Table (MFT)
- USN Change Journal
- Windows Prefetch
- Recovered file content
- SHA-256 hash comparison
- Experiment logs and screenshots

No single artifact is treated as conclusive proof of secure deletion.
Conclusions are based on the available and correlated evidence.

## Repository structure

```text
.
├── analysis/
│   ├── MFT/
│   ├── Prefetch/
│   ├── RecycleBin/
│   ├── Reports/
│   └── USN/
├── data-gen/
├── docs/
│   ├── experiment-protocol/
│   └── methodology/
├── environment/
│   ├── baseline/
│   ├── logs/
│   └── screenshots/
├── labeler/
├── runs/
│   ├── K1-ShiftDelete/
│   ├── K2-RecycleBin/
│   ├── K3-Eraser/
│   ├── K4-SDelete/
│   └── K5-Natural-Overwrite/
└── tests/
```

## Tools and environment

The experimental environment includes:

- Windows virtual machine
- SIFT Workstation virtual machine
- Oracle VirtualBox
- Sleuth Kit
- dislocker
- Eraser
- SDelete
- PowerShell

## Analysis workflow

1. Preserve the original experimental evidence.
2. Examine filesystem and Windows artifacts.
3. Extract recoverable file content where possible.
4. Calculate SHA-256 hashes of recovered files.
5. Compare recovered hashes with the corresponding ground truth.
6. Correlate findings and document limitations.

## Limitations

- Experiments were performed in virtual machines, not on a representative
  range of physical storage devices.
- The experiment runs are not independent repeated trials.
- Recovery results do not establish the state of every file or storage cluster.
- Prefetch indicates executable activity but does not independently prove
  successful wiping of a target file.
- Secure deletion conclusions must be treated as evidence-based assessments,
  not universal guarantees.

## Repository usage

Analysis scripts and documentation are organized under `analysis/`,
`labeler/`, `tests/`, and `docs/`.

Original experimental evidence is retained under `runs/`.
Large disk images and other unsuitable binary artifacts should not be committed
to Git.
