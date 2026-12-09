[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$CommitMessage,

    [switch]$Preview,

    [switch]$Push
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = "D:\Projects\WEBSITES\Skybuild\skybuild.uk"
Set-Location $repoRoot

Write-Output "=== 1. Running pytest suite ==="
python -m pytest -q
if ($LASTEXITCODE -ne 0) {
    throw "pytest failed with exit code $LASTEXITCODE. Aborting before build or push."
}

Write-Output "=== 2. Running Vite production build ==="
npm run build
if ($LASTEXITCODE -ne 0) {
    throw "npm run build failed with exit code $LASTEXITCODE. Aborting before push."
}

Write-Output "=== 3. Checking Git working tree ==="
$gitStatus = @(git status --porcelain)
if ($gitStatus.Count -eq 0) {
    Write-Output "No uncommitted source or tracked changes detected."
    if (-not $Preview) {
        exit 0
    }
} else {
    Write-Output "Changed files:"
    $gitStatus | ForEach-Object { Write-Output "  $_" }
}

if ($Preview) {
    Write-Output ""
    Write-Output "=== Starting local Vite preview on http://localhost:4173 ==="
    Write-Output "Press Ctrl+C in this terminal when finished inspecting to stop the preview server."
    Start-Process "http://localhost:4173"
    npm run preview -- --port 4173
    exit 0
}

if (-not $Push) {
    Write-Output ""
    Write-Output "PRE-DEPLOY SUMMARY:"
    Write-Output "  Proposed commit message: $CommitMessage"
    Write-Output "  Next options:"
    Write-Output "    - Run with -Preview to inspect locally at http://localhost:4173"
    Write-Output "    - Run with -Push to commit and deploy to origin/main"
    exit 0
}

Write-Output "=== 4. Staging, committing, and pushing to origin main ==="
git add -A
git commit -m $CommitMessage
if ($LASTEXITCODE -ne 0) {
    throw "git commit failed with exit code $LASTEXITCODE."
}

$commitHash = (git rev-parse --short HEAD).Trim()
git push origin main
if ($LASTEXITCODE -ne 0) {
    throw "git push origin main failed with exit code $LASTEXITCODE."
}

[PSCustomObject]@{
    Repository   = $repoRoot
    CommitHash   = $commitHash
    CommitMsg    = $CommitMessage
    PytestStatus = "PASSED"
    BuildStatus  = "PASSED (./dist)"
    PushStatus   = "PUSHED to origin/main (GitHub Pages workflow triggered)"
} | Format-List
