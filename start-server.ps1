param(
    [int]$Port = 8080
)

$Root = $PSScriptRoot
$Url  = "http://localhost:$Port"

Write-Host "======================================" -ForegroundColor Cyan
Write-Host "  SkillPage Local Server" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "URL : $Url" -ForegroundColor Yellow
Write-Host "Stop: Ctrl+C or close this window" -ForegroundColor Gray
Write-Host ""

Set-Location $Root

# Open browser after a delay (run in background job)
function Open-Browser {
    param([string]$Target)
    Start-Job -ScriptBlock {
        param($u)
        Start-Sleep -Seconds 1
        Start-Process $u
    } -ArgumentList $Target | Out-Null
}

# --- Try Python ---
$pythonCmd = $null
foreach ($cmd in @("python", "py", "python3")) {
    if (Get-Command $cmd -ErrorAction SilentlyContinue) {
        $pythonCmd = $cmd
        break
    }
}

if ($pythonCmd) {
    Write-Host "[Python] Starting server on port $Port ..." -ForegroundColor Green
    Open-Browser $Url
    & $pythonCmd -m http.server $Port
    exit
}

# --- Try Node.js (npx serve) ---
if (Get-Command npx -ErrorAction SilentlyContinue) {
    Write-Host "[Node.js] Starting server on port $Port ..." -ForegroundColor Green
    Open-Browser $Url
    npx --yes serve -p $Port .
    exit
}

# --- Fallback: Pure PowerShell HttpListener ---
Write-Host "[PowerShell] Starting built-in HTTP server on port $Port ..." -ForegroundColor Green

$mimeTypes = @{
    ".html"  = "text/html; charset=utf-8"
    ".css"   = "text/css; charset=utf-8"
    ".js"    = "application/javascript; charset=utf-8"
    ".json"  = "application/json; charset=utf-8"
    ".png"   = "image/png"
    ".jpg"   = "image/jpeg"
    ".ico"   = "image/x-icon"
    ".svg"   = "image/svg+xml"
    ".woff2" = "font/woff2"
    ".woff"  = "font/woff"
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")

try {
    $listener.Start()
    Write-Host "Listening: $Url" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Failed to bind port $Port" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    Write-Host "Solution: Install Python (https://www.python.org/downloads/) and retry." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

Open-Browser $Url

try {
    while ($listener.IsListening) {
        $context  = $listener.GetContext()
        $request  = $context.Request
        $response = $context.Response

        $rawPath = $request.Url.LocalPath
        if ($rawPath -eq "/") { $rawPath = "/index.html" }

        $relPath  = $rawPath.TrimStart('/').Replace('/', [IO.Path]::DirectorySeparatorChar)
        $filePath = [IO.Path]::GetFullPath((Join-Path $Root $relPath))

        if (-not $filePath.StartsWith($Root)) {
            $response.StatusCode = 403
            $bytes = [Text.Encoding]::UTF8.GetBytes("403 Forbidden")
            $response.ContentType     = "text/plain; charset=utf-8"
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
        } elseif (Test-Path $filePath -PathType Leaf) {
            $ext         = [IO.Path]::GetExtension($filePath).ToLower()
            $contentType = if ($mimeTypes.ContainsKey($ext)) { $mimeTypes[$ext] } else { "application/octet-stream" }
            $bytes = [IO.File]::ReadAllBytes($filePath)
            $response.ContentType     = $contentType
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
            Write-Host "200 $rawPath" -ForegroundColor DarkGray
        } else {
            $response.StatusCode = 404
            $bytes = [Text.Encoding]::UTF8.GetBytes("404 Not Found: $rawPath")
            $response.ContentType     = "text/plain; charset=utf-8"
            $response.ContentLength64 = $bytes.Length
            $response.OutputStream.Write($bytes, 0, $bytes.Length)
            Write-Host "404 $rawPath" -ForegroundColor Red
        }

        $response.OutputStream.Close()
    }
} finally {
    $listener.Stop()
    Write-Host "Server stopped." -ForegroundColor Cyan
}
