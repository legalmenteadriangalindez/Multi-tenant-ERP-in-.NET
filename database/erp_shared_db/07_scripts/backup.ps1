param([string]$Database='platform_db',[string]$OutputDirectory='.\backups')
$ErrorActionPreference='Stop'
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null
$stamp=Get-Date -Format 'yyyyMMdd_HHmmss'
$out=Join-Path $OutputDirectory "$Database`_$stamp.dump"
pg_dump -U postgres -Fc -d $Database -f $out
if ($LASTEXITCODE -ne 0) { throw "pg_dump failed with exit code $LASTEXITCODE" }
Write-Output $out
