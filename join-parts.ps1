# join-parts.ps1 - Rejoin split files (*.001, .002, ...) in this layout folder.
# Run:  powershell -ExecutionPolicy Bypass -File join-parts.ps1
# Or simply double-click join-parts.cmd

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $root) { $root = $PSScriptRoot }

Write-Host "============================================"
Write-Host "  VS2022 MFC offline layout - join script"
Write-Host "  Folder: $root"
Write-Host "============================================"
Write-Host ""

$parts = Get-ChildItem -LiteralPath $root -Recurse -File -Filter *.001
if (-not $parts) {
    Write-Host "No split files (*.001) found. Nothing to do."
    exit 0
}

$joined = 0
$failed = 0
foreach ($p1 in $parts) {
    $target = $p1.FullName -replace '\.001$', ''
    $allParts = @($p1)
    $n = 2
    while ($true) {
        $next = '{0}.{1:D3}' -f $target, $n
        if (-not (Test-Path -LiteralPath $next)) { break }
        $allParts += Get-Item -LiteralPath $next
        $n++
    }

    # expected size = sum of parts
    $expected = ($allParts | Measure-Object Length -Sum).Sum

    try {
        $out = [System.IO.File]::Create($target)
        try {
            foreach ($part in $allParts) {
                $in = [System.IO.File]::OpenRead($part.FullName)
                try { $in.CopyTo($out) } finally { $in.Dispose() }
            }
        } finally { $out.Dispose() }

        $actual = (Get-Item -LiteralPath $target).Length
        if ($actual -ne $expected) {
            throw "size mismatch: got $actual, expected $expected"
        }

        foreach ($part in $allParts) { Remove-Item -LiteralPath $part.FullName -Force }
        Write-Host ("Joined: {0}  ({1} parts, {2:N1} MB)" -f (Split-Path $target -Leaf), $allParts.Count, ($actual/1MB))
        $joined++
    } catch {
        Write-Warning "FAILED: $target - $($_.Exception.Message)"
        $failed++
    }
}

Write-Host ""
Write-Host "Done. $joined file(s) rejoined, $failed failed."
if ($failed -gt 0) { exit 1 }
exit 0
