Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")

Write-Host "Checking Node.js syntax"
Get-ChildItem -LiteralPath $Root -Recurse -Filter *.mjs -File | Where-Object { $_.FullName -notmatch "[\\/](node_modules|\.git)[\\/]" } | ForEach-Object {
  & node --check $_.FullName
  if ($LASTEXITCODE -ne 0) { throw "Node syntax failed: $($_.FullName)" }
}

Write-Host "Checking missing-key behavior"
$oldKey = $env:POYO_API_KEY
Remove-Item Env:\POYO_API_KEY -ErrorAction SilentlyContinue
try {
  $previousErrorAction = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  $output = (& node (Join-Path $Root "node/index.mjs") 2>&1 | Out-String)
  $nodeExitCode = $LASTEXITCODE
  $ErrorActionPreference = $previousErrorAction
  if ($nodeExitCode -eq 0 -or $output -notmatch "POYO_API_KEY") { throw "Node example must fail safely without POYO_API_KEY" }
} finally {
  $ErrorActionPreference = "Stop"
  if ($null -ne $oldKey) { $env:POYO_API_KEY = $oldKey }
}

Write-Host "Checking request payloads"
$allowedSizes = @("auto", "1:1", "2:3", "3:2", "3:4", "4:3", "4:5", "5:4", "9:16", "16:9", "21:9", "4:1", "1:4", "8:1", "1:8")
Get-ChildItem -LiteralPath (Join-Path $Root "payloads") -Recurse -Filter *.json -File | ForEach-Object {
  $payload = Get-Content -LiteralPath $_.FullName -Raw | ConvertFrom-Json
  $in = $payload.input
  if ($payload.model -ne "nano-banana-3") { throw "Unexpected model in $($_.Name): $($payload.model)" }
  if (-not $in.prompt -or $in.prompt.Trim().Length -lt 3 -or $in.prompt.Trim().Length -gt 20000) { throw "prompt must be 3-20000 characters in $($_.Name)" }
  $props = $in.PSObject.Properties.Name
  if ($props -contains "image_urls" -and (@($in.image_urls).Count -lt 1 -or @($in.image_urls).Count -gt 14)) { throw "image_urls needs 1-14 URLs in $($_.Name)" }
  if ($props -contains "mask_url" -and -not ($props -contains "image_urls")) { throw "mask_url needs image_urls in $($_.Name)" }
  if ($props -contains "size" -and $allowedSizes -cnotcontains $in.size) { throw "Unexpected size in $($_.Name): $($in.size)" }
  $resolution = if ($props -contains "resolution") { $in.resolution } else { "1K" }
  if (@("1K", "2K", "4K", "8K") -cnotcontains $resolution) { throw "Unexpected resolution in $($_.Name): $resolution" }
  if ($resolution -eq "8K" -and $props -contains "output_format" -and $in.output_format -ne "jpeg") { throw "8K must use jpeg in $($_.Name)" }
  if ($props -contains "background" -and $in.background -eq "transparent") {
    if ($resolution -eq "8K") { throw "transparent background needs 1K-4K in $($_.Name)" }
    if ($props -contains "output_format" -and $in.output_format -ne "png") { throw "transparent background needs png in $($_.Name)" }
  }
}

Write-Host "Checking Python example"
& python -m py_compile (Join-Path $Root "python/generate.py")
if ($LASTEXITCODE -ne 0) { throw "Python syntax failed" }
$oldKey = $env:POYO_API_KEY
Remove-Item Env:\POYO_API_KEY -ErrorAction SilentlyContinue
try {
  $ErrorActionPreference = "Continue"
  $output = (& python (Join-Path $Root "python/generate.py") 2>&1 | Out-String)
  $pythonExitCode = $LASTEXITCODE
  $ErrorActionPreference = "Stop"
  if ($pythonExitCode -eq 0 -or $output -notmatch "POYO_API_KEY") { throw "Python example must fail safely without POYO_API_KEY" }
} finally {
  $ErrorActionPreference = "Stop"
  if ($null -ne $oldKey) { $env:POYO_API_KEY = $oldKey }
}

Write-Host "Scanning for committed secrets"
$files = Get-ChildItem -LiteralPath $Root -Recurse -File | Where-Object { $_.FullName -notmatch "[\\/](node_modules|\.git)[\\/]" }
foreach ($file in $files) {
  $text = [IO.File]::ReadAllText($file.FullName)
  if ($text -match "poyo_[A-Za-z0-9_-]{20,}") { throw "Possible API key in $($file.FullName)" }
}
Write-Host "All checks passed."
exit 0
