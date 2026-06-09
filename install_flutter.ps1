Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Mulai Instalasi Flutter SDK di PC Kentang" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

$InstallDir = "$Home\flutter-sdk"
$ZipPath = "$Home\flutter_windows.zip"
$DownloadUrl = "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.22.2-stable.zip"

# 1. Create directory if not exists
if (!(Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
}

# 2. Download Flutter SDK Zip
if (Test-Path $ZipPath) {
    Write-Host "Menghapus file zip lama yang rusak..." -ForegroundColor Yellow
    Remove-Item $ZipPath -Force
}

Write-Host "Mengunduh Flutter SDK (sekitar 900MB)..." -ForegroundColor Yellow
Write-Host "Silakan tunggu, proses download sedang berjalan..." -ForegroundColor Yellow
# Using curl.exe for maximum speed and progress feedback
& curl.exe -L -o $ZipPath $DownloadUrl

if (!(Test-Path $ZipPath)) {
    Write-Host "[ERROR] Gagal mengunduh Flutter SDK. Silakan periksa koneksi internet Anda." -ForegroundColor Red
    Exit 1
}

Write-Host "Pengunduhan selesai! Mengekstrak Flutter SDK ke $InstallDir..." -ForegroundColor Yellow
Write-Host "Proses ekstraksi mungkin memakan waktu 1-3 menit..." -ForegroundColor Yellow

# Extracting zip content
if (Test-Path "$InstallDir\flutter") {
    Write-Host "Membersihkan instalasi flutter lama..." -ForegroundColor Yellow
    Remove-Item "$InstallDir\flutter" -Recurse -Force
}

# Using PowerShell Expand-Archive
Expand-Archive -Path $ZipPath -DestinationPath $InstallDir -Force

Write-Host "Ekstraksi selesai! Menghapus file zip sementara..." -ForegroundColor Yellow
Remove-Item $ZipPath -Force

# 3. Add to User PATH Environment Variable
$UserPath = [System.Environment]::GetEnvironmentVariable("PATH", "User")
$FlutterBin = "$InstallDir\flutter\bin"

if ($UserPath -like "*$FlutterBin*") {
    Write-Host "Flutter PATH sudah terdaftar sebelumnya." -ForegroundColor Green
} else {
    Write-Host "Mendaftarkan Flutter ke Environment Variable PATH..." -ForegroundColor Yellow
    $NewPath = $UserPath + ";" + $FlutterBin
    [System.Environment]::SetEnvironmentVariable("PATH", $NewPath, "User")
    $env:PATH += ";" + $FlutterBin
    Write-Host "Flutter PATH berhasil didaftarkan!" -ForegroundColor Green
}

Write-Host "=========================================" -ForegroundColor Green
Write-Host "Instalasi Berhasil!" -ForegroundColor Green
Write-Host "Flutter SDK dipasang di: $InstallDir\flutter" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green

Write-Host "Menjalankan flutter doctor untuk verifikasi awal..." -ForegroundColor Yellow
& "$FlutterBin\flutter.bat" doctor
