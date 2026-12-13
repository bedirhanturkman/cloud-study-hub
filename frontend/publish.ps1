# Run only in an approved production deployment, after a successful configured build.
$ErrorActionPreference = 'Stop'
if (-not (Test-Path (Join-Path $PSScriptRoot 'dist/index.html'))) { throw 'Build the frontend first.' }
az storage blob upload-batch --account-name cshweb1jzpe9no --auth-mode login --destination '$web' --source (Join-Path $PSScriptRoot 'dist') --overwrite true --only-show-errors --output none
exit $LASTEXITCODE
