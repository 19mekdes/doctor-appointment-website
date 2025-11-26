

Set-StrictMode -Version Latest

$repoRoot = (Resolve-Path "$PSScriptRoot\..").ProviderPath
Write-Host "Repo root:" $repoRoot

$projects = @('backend','frontend','admin')

Push-Location $repoRoot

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

foreach ($p in $projects) {
    $projPath = Join-Path $repoRoot $p
    if (-not (Test-Path $projPath)) {
        Write-Warning "Project folder not found: $projPath. Skipping."
        continue
    }
    Push-Location $projPath
    SafeRemove .\node_modules
    SafeRemove .\package-lock.json
    Pop-Location
}

Write-Host "Cleaning npm cache..."
npm cache clean --force

Write-Host "Configuring npm fetch retry/timeouts..."
npm set fetch-retries 5
npm set fetch-retry-factor 2
npm set fetch-retry-mintimeout 2000
npm set fetch-retry-maxtimeout 60000

Write-Host "Installing dependencies for all projects..."
foreach ($p in $projects) {
    $projPath = Join-Path $repoRoot $p
    if (-not (Test-Path $projPath)) { continue }
    Write-Host "Installing in: $projPath"
    Push-Location $projPath
    npm install --network-timeout=600000
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "npm install failed in $projPath with exit code $LASTEXITCODE. You may need to retry or fix network/permission issues."
        Pop-Location
        Pop-Location
        exit $LASTEXITCODE
    }
    Pop-Location
}

Write-Host "All installs completed. Starting all projects using npx concurrently..."
# Start all using concurrently via npx so the root doesn't need a global install.
# This will run until you stop it (Ctrl+C)
npx concurrently "npm run start:backend" "npm run start:frontend" "npm run start:admin"

Pop-Location
