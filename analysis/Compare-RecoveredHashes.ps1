param(
    [Parameter(Mandatory = $true)]
    [string]$GroundTruth,

    [Parameter(Mandatory = $true)]
    [string]$RecoveredDirectory,

    [Parameter(Mandatory = $true)]
    [string]$OutputCsv
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $GroundTruth -PathType Leaf)) {
    throw "Ground Truth file not found: $GroundTruth"
}

if (-not (Test-Path -LiteralPath $RecoveredDirectory -PathType Container)) {
    throw "Recovered directory not found: $RecoveredDirectory"
}

$Required = @("FileName", "Group", "SHA256")

$Rows = @(Import-Csv -LiteralPath $GroundTruth)

if ($Rows.Count -eq 0) {
    throw "Ground Truth contains no data rows."
}

$Columns = @($Rows[0].PSObject.Properties.Name)

foreach ($Column in $Required) {
    if ($Column -notin $Columns) {
        throw "Missing required column: $Column"
    }
}

$RecoveredFiles = Get-ChildItem -LiteralPath $RecoveredDirectory `
    -File -Recurse

$Results = foreach ($Item in $Rows) {

    $ExpectedHash = $Item.SHA256.Trim().ToUpperInvariant()
    $Candidates = @(
        $RecoveredFiles | Where-Object {
            $_.Name -ieq $Item.FileName
        }
    )

    if ($Candidates.Count -eq 0) {
        [PSCustomObject]@{
            FileName = $Item.FileName
            Group = $Item.Group
            ExpectedSHA256 = $ExpectedHash
            RecoveredPath = ""
            RecoveredSHA256 = ""
            Result = "NOT_FOUND"
        }
        continue
    }

    foreach ($Candidate in $Candidates) {
        $ActualHash = (
            Get-FileHash -LiteralPath $Candidate.FullName -Algorithm SHA256
        ).Hash.ToUpperInvariant()

        $Status = if ($ActualHash -eq $ExpectedHash) {
            "MATCH"
        } else {
            "MISMATCH"
        }

        [PSCustomObject]@{
            FileName = $Item.FileName
            Group = $Item.Group
            ExpectedSHA256 = $ExpectedHash
            RecoveredPath = $Candidate.FullName
            RecoveredSHA256 = $ActualHash
            Result = $Status
        }
    }
}

$OutputDirectory = Split-Path -Parent $OutputCsv

if ($OutputDirectory -and -not (Test-Path -LiteralPath $OutputDirectory)) {
    New-Item -ItemType Directory -Path $OutputDirectory -Force |
        Out-Null
}

$Results | Export-Csv -LiteralPath $OutputCsv `
    -NoTypeInformation -Encoding UTF8

Write-Host "`n===== HASH COMPARISON SUMMARY ====="
$Results | Group-Object Result |
    Select-Object Name, Count |
    Format-Table -AutoSize

Write-Host "`nReport saved to: $OutputCsv"
