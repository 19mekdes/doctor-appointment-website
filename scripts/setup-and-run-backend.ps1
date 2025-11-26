
Set-StrictMode -Version Latest

$backendPath = Join-Path -Path $PSScriptRoot -ChildPath "..\backend"
$backendPath = (Resolve-Path $backendPath).ProviderPath
Write-Host "Backend path:" $backendPath

Push-Location $backendPath

try {
    Write-Host "Stopping node processes (if any)..."
    Get-Process node -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
} catch {
    Write-Warning "Could not stop node processes: $_"
}

function SafeRemove([string]$path) {
    if (Test-Path $path) {
        Write-Host "Removing: $path"
        try {
            Remove-Item -Recurse -Force -ErrorAction Stop $path
            Write-Host "Removed $path"
        } catch {
            Write-Warning "Failed to remove $path — you may need to close programs or pause OneDrive and retry. Error: $_"
        }
    }
}

SafeRemove .\node_modules
SafeRemove .\package-lock.json

Write-Host "Cleaning npm cache..."
npm cache clean --force

Write-Host "Configuring npm fetch retry/timeouts..."
npm set fetch-retries 5
npm set fetch-retry-factor 2
npm set fetch-retry-mintimeout 2000
npm set fetch-retry-maxtimeout 60000

Write-Host "Installing backend dependencies (this may take a few minutes)..."
$install = npm install --network-timeout=600000
if ($LASTEXITCODE -ne 0) {
    Write-Warning "npm install exited with code $LASTEXITCODE. If you see ECONNRESET or other network errors, try again later or check your network/proxy settings."
    Write-Host "You can also run: npm --prefix $backendPath install"
    Pop-Location
    exit $LASTEXITCODE
}

Write-Host "Starting backend using nodemon (npm run server). If nodemon isn't available, this will fail — fallback is: npm start"
npm run server

Pop-Location
