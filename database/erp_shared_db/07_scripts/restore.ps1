param([Parameter(Mandatory=$true)][string]$BackupFile,[string]$Database='platform_db')
$ErrorActionPreference='Stop'
if (-not (Test-Path -LiteralPath $BackupFile -PathType Leaf)) { throw "Backup not found: $BackupFile" }
# Does not drop or clean existing objects. Restore into a prepared target database.
pg_restore -U postgres -d $Database --no-owner --no-privileges $BackupFile
if ($LASTEXITCODE -ne 0) { throw "pg_restore failed with exit code $LASTEXITCODE" }
