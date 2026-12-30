# Builds the CPU and GPU programs on Windows, times them, and writes results.md
Set-Location $PSScriptRoot
Start-Transcript -Path "run-log.txt" -Force | Out-Null

function Stop-WithMessage($message) {
    Write-Host "`nSTOPPED: $message" -ForegroundColor Red
    Stop-Transcript | Out-Null
    exit 1
}

if (-not (Get-Command nvidia-smi -ErrorAction SilentlyContinue)) {
    Stop-WithMessage "No NVIDIA driver found (nvidia-smi is missing)."
}
$gpu = @(nvidia-smi --query-gpu=name,memory.free --format=csv,noheader,nounits)[0]
$gpuName, $gpuFreeMB = $gpu -split ",\s*"
$ramFreeMB = [math]::Floor((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1024)
$cpuName = @(Get-CimInstance Win32_Processor)[0].Name.Trim()
Write-Host "GPU: $gpuName ($gpuFreeMB MB free)"
Write-Host "CPU: $cpuName ($ramFreeMB MB RAM free)"

# Find nvcc and the Visual Studio C++ compiler
$nvcc = (Get-Command nvcc -ErrorAction SilentlyContinue).Source
if (-not $nvcc -and $env:CUDA_PATH) { $nvcc = Join-Path $env:CUDA_PATH "bin\nvcc.exe" }
if (-not $nvcc -or -not (Test-Path $nvcc)) { Stop-WithMessage "The CUDA Toolkit is not installed (nvcc not found)." }

$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
if (-not (Test-Path $vswhere)) { Stop-WithMessage "Visual Studio was not found." }
$vs = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (-not $vs) { Stop-WithMessage "Visual Studio is missing the 'Desktop development with C++' workload." }

@"
@echo off
call "$vs\VC\Auxiliary\Build\vcvars64.bat" || exit /b 1
cl /nologo /O2 /EHsc /std:c++17 iota.cpp /Fe:iota-cpu.exe || exit /b 1
cl /nologo /O2 /EHsc /std:c++17 julia.cpp /Fe:julia-cpu.exe || exit /b 1
"$nvcc" -O2 -std=c++17 iota.cu -o iota-gpu.exe || exit /b 1
"$nvcc" -O2 -std=c++17 julia.cu -o julia-gpu.exe || exit /b 1
"@ | Set-Content -Path "build-temp.bat" -Encoding ASCII
Write-Host "`nBuilding..."
cmd /c build-temp.bat
$buildExit = $LASTEXITCODE
Remove-Item build-temp.bat
if ($buildExit -ne 0) { Stop-WithMessage "The build failed. The messages above say why." }

# Median wall-clock seconds of three runs, or 'failed'
function Measure-Program($program, $arguments) {
    $times = @()
    foreach ($run in 1..3) {
        $seconds = (Measure-Command { & $program @arguments | Out-Default }).TotalSeconds
        if ($LASTEXITCODE -ne 0) { return "failed" }
        $times += $seconds
    }
    return "{0:N3}" -f ($times | Sort-Object)[1]
}

$lines = @("# Results", "", "- GPU: $gpuName", "- CPU: $cpuName", "- Date: $(Get-Date -Format yyyy-MM-dd)",
           "- Median wall-clock seconds of three runs", "", "| Program | GPU (s) | CPU (s) |", "|---|---:|---:|")

foreach ($n in 10, 1000, 1000000, 5000000, 100000000, 500000000, 1000000000) {
    $neededMB = $n * 8 / 1MB
    # Leave headroom, so that the PC does not run out of memory
    if ($neededMB -gt 0.8 * [double]$gpuFreeMB -or $neededMB -gt 0.6 * $ramFreeMB) {
        Write-Host "iota $n skipped: needs $([math]::Round($neededMB)) MB"
        continue
    }
    $g = Measure-Program ".\iota-gpu.exe" @("$n")
    $c = Measure-Program ".\iota-cpu.exe" @("$n")
    Write-Host "iota $n  GPU $g s  CPU $c s"
    $lines += "| iota, $('{0:N0}' -f $n) values | $g | $c |"
}

$c = Measure-Program ".\julia-cpu.exe" @()
if (Test-Path julia.ppm) { Move-Item julia.ppm julia-cpu.ppm -Force }
$g = Measure-Program ".\julia-gpu.exe" @()
if (Test-Path julia.ppm) { Move-Item julia.ppm julia-gpu.ppm -Force }
Write-Host "fractal  GPU $g s  CPU $c s"
$lines += "| Fractal, 1024 x 1024 | $g | $c |"

$lines | Set-Content -Path "results.md" -Encoding UTF8
Write-Host "`nDone. Results are in results.md" -ForegroundColor Green
Stop-Transcript | Out-Null
