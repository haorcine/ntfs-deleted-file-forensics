param(
    [string]$RepoRoot = (Split-Path $PSScriptRoot -Parent)
)

$ErrorActionPreference = "Stop"

$RequiredColumns = @(
    "RunID",
    "Group",
    "FileName",
    "RelativePath",
    "SizeBytes",
    "SHA256",
    "CreationTimeUtc",
    "LastWriteTimeUtc"
)

$GroundTruthFiles = Get-ChildItem `
    -LiteralPath (Join-Path $RepoRoot "runs") `
    -Recurse -File -Filter "ground-truth.csv"

if (-not $GroundTruthFiles) {
    Write-Host "ERROR: No ground-truth.csv files found."
    exit 1
}

$Results = @()

foreach ($File in $GroundTruthFiles) {

    Write-Host "`n========================================"
    Write-Host "FILE: $($File.FullName)"
    Write-Host "========================================"

    $Errors = @()
    $Warnings = @()

    try {
        $Rows = @(Import-Csv -LiteralPath $File.FullName)

        if ($Rows.Count -eq 0) {
            $Errors += "CSV contains no data rows."
            throw "Empty dataset"
        }

        $Columns = @($Rows[0].PSObject.Properties.Name)

        foreach ($Column in $RequiredColumns) {
            if ($Column -notin $Columns) {
                $Errors += "Missing required column: $Column"
            }
        }

        if ($Errors.Count -gt 0) {
            throw "Required columns are missing."
        }

        $InvalidGroups = @(
            $Rows | Where-Object {
                $_.Group.Trim().ToUpperInvariant() -notin @("DEL", "CTRL")
            }
        )

        if ($InvalidGroups.Count -gt 0) {
            $Errors += "$($InvalidGroups.Count) row(s) have invalid Group."
        }

        $InvalidHashes = @(
            $Rows | Where-Object {
                $_.SHA256 -notmatch '^[A-Fa-f0-9]{64}$'
            }
        )

        if ($InvalidHashes.Count -gt 0) {
            $Errors += "$($InvalidHashes.Count) invalid SHA256 value(s)."
        }

        $InvalidSizes = @(
            $Rows | Where-Object {
                $Size = 0L
                (-not [long]::TryParse($_.SizeBytes, [ref]$Size)) -or
                $Size -lt 0
            }
        )

        if ($InvalidSizes.Count -gt 0) {
            $Errors += "$($InvalidSizes.Count) invalid SizeBytes value(s)."
        }

        $MissingFields = @(
            $Rows | Where-Object {
                [string]::IsNullOrWhiteSpace($_.RunID) -or
                [string]::IsNullOrWhiteSpace($_.FileName) -or
                [string]::IsNullOrWhiteSpace($_.RelativePath) -or
                [string]::IsNullOrWhiteSpace($_.CreationTimeUtc) -or
                [string]::IsNullOrWhiteSpace($_.LastWriteTimeUtc)
            }
        )

        if ($MissingFields.Count -gt 0) {
            $Errors += "$($MissingFields.Count) row(s) contain missing required values."
        }

        $Normalized = @(
            foreach ($Row in $Rows) {
                [PSCustomObject]@{
                    RunID = $Row.RunID.Trim()
                    Group = $Row.Group.Trim().ToUpperInvariant()
                    FileName = $Row.FileName.Trim()
                    RelativePath = $Row.RelativePath.Trim()
                    SizeBytes = $Row.SizeBytes
                    SHA256 = $Row.SHA256.Trim().ToUpperInvariant()
                }
            }
        )

        $DelCount = @($Normalized | Where-Object Group -eq "DEL").Count
        $CtrlCount = @($Normalized | Where-Object Group -eq "CTRL").Count

        if ($DelCount -ne 20) {
            $Warnings += "Expected 20 DEL rows; found $DelCount."
        }

        if ($CtrlCount -ne 10) {
            $Warnings += "Expected 10 CTRL rows; found $CtrlCount."
        }

        $DuplicatePaths = @(
            $Normalized |
            Group-Object { $_.RelativePath.ToLowerInvariant() } |
            Where-Object Count -gt 1
        )

        if ($DuplicatePaths.Count -gt 0) {
            $Errors += "$($DuplicatePaths.Count) duplicated RelativePath value(s)."
        }

        $DuplicateNames = @(
            $Normalized |
            Group-Object { $_.FileName.ToLowerInvariant() } |
            Where-Object Count -gt 1
        )

        if ($DuplicateNames.Count -gt 0) {
            $Warnings += "$($DuplicateNames.Count) duplicated FileName group(s)."
        }

        $RunIDs = @($Normalized | Select-Object -ExpandProperty RunID -Unique)

        if ($RunIDs.Count -ne 1) {
            $Errors += "CSV contains $($RunIDs.Count) distinct RunID values."
        }

        $FileHash = (Get-FileHash -LiteralPath $File.FullName -Algorithm SHA256).Hash

        [PSCustomObject]@{
            File = $File.FullName
            Rows = $Rows.Count
            DEL = $DelCount
            CTRL = $CtrlCount
            RunID = ($RunIDs -join ", ")
            CSV_SHA256 = $FileHash
            Errors = ($Errors -join " | ")
            Warnings = ($Warnings -join " | ")
            Status = if ($Errors.Count -gt 0) {
                "FAIL"
            } elseif ($Warnings.Count -gt 0) {
                "CHECK"
            } else {
                "PASS"
            }
        }
    }
    catch {
        [PSCustomObject]@{
            File = $File.FullName
            Rows = if ($Rows) { $Rows.Count } else { 0 }
            DEL = 0
            CTRL = 0
            RunID = ""
            CSV_SHA256 = ""
            Errors = ($Errors -join " | ")
            Warnings = $_.Exception.Message
            Status = "FAIL"
        }
    }
}

Write-Host "`n===== GROUND TRUTH VALIDATION SUMMARY ====="

$Results |
    Format-Table Status, Rows, DEL, CTRL, RunID, File -AutoSize -Wrap

Write-Host "`n===== DETAILS ====="

foreach ($Result in $Results) {
    Write-Host "`n$($Result.File)"
    Write-Host "Status: $($Result.Status)"
    Write-Host "CSV SHA256: $($Result.CSV_SHA256)"

    if ($Result.Errors) {
        Write-Host "ERROR: $($Result.Errors)" -ForegroundColor Red
    }

    if ($Result.Warnings) {
        Write-Host "WARNING: $($Result.Warnings)" -ForegroundColor Yellow
    }
}

Write-Host "`n===== IDENTICAL CSV COPIES ====="

$Results |
    Where-Object { $_.CSV_SHA256 } |
    Group-Object CSV_SHA256 |
    Where-Object Count -gt 1 |
    ForEach-Object {
        Write-Host "`nIdentical content ($($_.Count) files):"
        $_.Group | ForEach-Object { Write-Host $_.File }
    }

Write-Host "`n===== DIFFERENT CSV COPIES WITH SAME RUN ID ====="

$Results |
    Where-Object { $_.RunID -and $_.CSV_SHA256 } |
    Group-Object RunID |
    Where-Object {
        @($_.Group.CSV_SHA256 | Select-Object -Unique).Count -gt 1
    } |
    ForEach-Object {
        Write-Host "`nRunID: $($_.Name)"
        $_.Group | ForEach-Object {
            Write-Host "SHA256: $($_.CSV_SHA256) | $($_.File)"
        }
    }
