param (
    [Parameter(Mandatory=$true)]
    [string]$TargetDirectory
)

# Ensure absolute path
$TargetDirectory = Resolve-Path -Path $TargetDirectory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Path
if (-not $TargetDirectory) {
    # If the path doesn't exist, use the provided string as absolute if possible
    if (-not [System.IO.Path]::IsPathRooted($TargetDirectory)) {
        $TargetDirectory = Join-Path (Get-Location) $TargetDirectory
    }
}

Write-Host "Setting up new Firebase site at: $TargetDirectory" -ForegroundColor Cyan

# 1. Scaffold Directory Structure
if (-not (Test-Path $TargetDirectory)) {
    New-Item -ItemType Directory -Force -Path $TargetDirectory | Out-Null
}

$SrcDir = Join-Path $TargetDirectory "src"
New-Item -ItemType Directory -Force -Path $SrcDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $SrcDir "css") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $SrcDir "js") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $SrcDir "img") | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $SrcDir "favicons") | Out-Null
Write-Host "Created src directory structure." -ForegroundColor Green

# 2. Copy Templates
$TemplateDir = Join-Path $PSScriptRoot "SiteTemplates"
if (Test-Path $TemplateDir) {
    Copy-Item -Path "$TemplateDir\*" -Destination $TargetDirectory -Recurse -Force
    Write-Host "Copied template files (gulpfile.js, package.json, etc.)." -ForegroundColor Green
} else {
    Write-Host "Warning: Template directory not found at $TemplateDir" -ForegroundColor Yellow
}

# 3. Generate Default HTML
$IndexHtmlPath = Join-Path $SrcDir "index.html"
if (-not (Test-Path $IndexHtmlPath)) {
    $HtmlContent = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Site Coming Soon</title>
    <!-- Favicon Tags will be generated and can be pasted here -->
    <style>
        body {
            font-family: system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, 'Open Sans', 'Helvetica Neue', sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
            background-color: #f8f9fa;
            color: #333;
        }
        h1 {
            font-size: 3rem;
            font-weight: 600;
        }
    </style>
</head>
<body>
    <h1>Site Coming Soon</h1>
</body>
</html>
"@
    Set-Content -Path $IndexHtmlPath -Value $HtmlContent
    Write-Host "Created default src/index.html." -ForegroundColor Green
}

# 4. Install Dependencies
Write-Host "Installing NPM dependencies..." -ForegroundColor Cyan
Set-Location $TargetDirectory
# Use cmd /c to ensure npm runs correctly in powershell
cmd /c "npm ci"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Warning: 'npm ci' failed. Trying 'npm install'..." -ForegroundColor Yellow
    cmd /c "npm install"
}
Write-Host "NPM dependencies installed." -ForegroundColor Green

# 5. Initialize Firebase & GitHub
Write-Host "Initializing Firebase Hosting and GitHub Actions..." -ForegroundColor Cyan
Write-Host ">>> PLEASE FOLLOW THE INTERACTIVE PROMPTS <<<" -ForegroundColor Yellow
Write-Host "Note: When asked 'What script should be run before every deploy?', hit Enter to accept (npm ci && npm run build)." -ForegroundColor Yellow
cmd /c "firebase init hosting:github"

# 6. Patch GitHub Actions for Node 24 warning
$WorkflowsDir = Join-Path $TargetDirectory ".github\workflows"
if (Test-Path $WorkflowsDir) {
    Write-Host "Patching GitHub Actions to force Node 24..." -ForegroundColor Cyan
    $WorkflowFiles = Get-ChildItem -Path $WorkflowsDir -Filter "*.yml"
    
    foreach ($File in $WorkflowFiles) {
        $Content = Get-Content -Path $File.FullName -Raw
        
        # Check if we already injected the env var
        if ($Content -notmatch "FORCE_JAVASCRIPT_ACTIONS_TO_NODE24") {
            # Inject env right before 'jobs:'
            $PatchedContent = $Content -replace '(?m)^jobs:', "env:`r`n  FORCE_JAVASCRIPT_ACTIONS_TO_NODE24: true`r`njobs:"
            Set-Content -Path $File.FullName -Value $PatchedContent
            Write-Host "Patched $($File.Name)" -ForegroundColor Green
        }
    }
} else {
    Write-Host "Warning: No GitHub workflows found to patch. Did you complete the firebase init setup?" -ForegroundColor Yellow
}

Write-Host "Setup complete!" -ForegroundColor Green
