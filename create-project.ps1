# Laravel Project Creator
# Script untuk membuat project Laravel baru dari template

$ErrorActionPreference = "Stop"

# Check for Administrator privileges
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "WARNING: Script ini tidak berjalan sebagai Administrator." -ForegroundColor Yellow
    Write-Host "Fitur edit HOSTS dan setup Domain Local mungkin tidak berfungsi." -ForegroundColor Yellow
    
    $relaunch = Read-Host "Relaunch sebagai Admin? (y/n)"
    if ($relaunch -eq 'y') {
        Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
        Exit
    }
}

function Show-Header {
    Clear-Host
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  Laravel Project Creator" -ForegroundColor Cyan
    Write-Host "  Laravel + Inertia + Svelte + Sanctum" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
}

function Pause-Script {
    Write-Host ""
    Read-Host "Tekan Enter untuk kembali ke menu utama..."
}

function Check-Prerequisites {
    Write-Host "Memeriksa tools..." -ForegroundColor Yellow
    $missing = $false
    
    if (-not (Get-Command composer -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: Composer tidak ditemukan!" -ForegroundColor Red
        $missing = $true
    } else {
        Write-Host "[OK] Composer" -ForegroundColor Green
    }

    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: NPM tidak ditemukan!" -ForegroundColor Red
        $missing = $true
    } else {
        Write-Host "[OK] NPM" -ForegroundColor Green
    }

    if (-not (Get-Command php -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: PHP tidak ditemukan!" -ForegroundColor Red
        $missing = $true
    } else {
        Write-Host "[OK] PHP" -ForegroundColor Green
    }

    return -not $missing
}

function Ensure-Laragon {
    Write-Host "Memeriksa Status Laragon..." -ForegroundColor Yellow
    $laragonPath = "C:\laragon\laragon.exe"
    
    $mysql = Get-Process mysqld -ErrorAction SilentlyContinue
    $nginx = Get-Process nginx -ErrorAction SilentlyContinue

    if ($mysql -and $nginx) {
        Write-Host "[OK] Laragon Services (MySQL & Nginx) running." -ForegroundColor Green
        return
    }

    if (Test-Path $laragonPath) {
        Write-Host "Laragon (atau service) belum aktif. Mencoba menjalankan Laragon..." -ForegroundColor Yellow
        try {
            Start-Process $laragonPath
            
            # Polling wait for mysqld
            Write-Host "Menunggu service MySQL..." -NoNewline
            for ($i=0; $i -lt 15; $i++) {
                Start-Sleep -Seconds 1
                if (Get-Process mysqld -ErrorAction SilentlyContinue) { 
                    Write-Host " Done." -ForegroundColor Green
                    return 
                }
                Write-Host "." -NoNewline
            }
            Write-Host ""
            Write-Host "WARNING: Laragon terbuka tapi MySQL belum terdeteksi running." -ForegroundColor Yellow
            Write-Host "Silakan klik 'Start All' di Laragon sekarang." -ForegroundColor Yellow
            Pause-Script
        } catch {
            Write-Host "Gagal membuka Laragon otomatis." -ForegroundColor Red
        }
    } else {
        Write-Host "WARNING: Laragon tidak ditemukan di $laragonPath." -ForegroundColor Yellow
        Write-Host "Pastikan MySQL dan Nginx sudah berjalan manual." -ForegroundColor Yellow
    }
}

function Setup-LocalDomain {
    param (
        [string]$ProjectPath,
        [string]$ProjectName
    )

    Write-Host ""
    Write-Host "--- Setup Local Domain (Laragon) ---" -ForegroundColor Cyan
    $setup = Read-Host "Setup domain lokal untuk project ini? (y/n)"
    if ($setup -ne 'y') { return }

    $domain = Read-Host "Masukkan nama domain (default: ${ProjectName}.test)"
    if ([string]::IsNullOrWhiteSpace($domain)) { $domain = "${ProjectName}.test" }

    # 1. Nginx Config
    $nginxSitesPath = "C:\laragon\etc\nginx\sites-enabled"
    if (-not (Test-Path $nginxSitesPath)) {
        Write-Host "Folder Nginx Laragon tidak ditemukan: $nginxSitesPath" -ForegroundColor Red
        return
    }

    $confFile = Join-Path $nginxSitesPath "auto.$domain.conf"
    
    # Convert path to forward slashes for Nginx
    $publicPath = Join-Path $ProjectPath "public"
    $publicPath = $publicPath -replace "\\", "/"
    
    $nginxConfig = @"
server {
    listen                    80;
    listen                    [::]:80;

    server_name               $domain;
    server_tokens             off;

    client_max_body_size      256m;

    add_header Access-Control-Allow-Origin *;
    add_header X-Frame-Options *;
    add_header X-XSS-Protection "0; mode=block";

    root "$publicPath";
    index index.php index.html index.htm;

    location / {
        try_files `$uri `$uri/ /index.php?`$query_string;
    }

    # Hidden files
    location ~ /\. {
        deny all;
        access_log off;
        log_not_found off;
    }

    location = /favicon.ico {
        log_not_found off;
    }

    # Static files cache
    location ~ .*\.(ico|css|gif|jpe?g|png|gz|zip|rar|wmv|avi|js|swf|htc|mpeg|mpg|txt|otf|ttf|eot|woff|woff2|svg|webp)$ {
        expires       1M;
        add_header    Cache-Control "public";
        try_files `$uri `$uri/ /index.php?`$query_string;
    }

    # HTML cache
    location ~ .*\.(html)$ {
        expires       24h;
        add_header    Cache-Control "public";
        try_files     `$uri `$uri/ /index.php?`$query_string;
    }

    # PHP-FPM
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass php_upstream;   # Laragon default upstream
        fastcgi_param SCRIPT_FILENAME `$document_root`$fastcgi_script_name;
    }

    # Fonts CORS
    location ~* \.(eot|ttf|woff|woff2)$ {
        add_header Access-Control-Allow-Origin '*';
    }

    # No HTTPS redirect in Laragon (biarin http saja)
    if (`$scheme = http) {
        # Nothing
    }
}
"@

    try {
        Set-Content -Path $confFile -Value $nginxConfig -Force
        Write-Host "[OK] Config Nginx dibuat: $confFile" -ForegroundColor Green
    } catch {
        Write-Host "Gagal membuat config Nginx: $_" -ForegroundColor Red
        return
    }

    # 2. Hosts File
    $hostsPath = "C:\Windows\System32\drivers\etc\hosts"
    try {
        # Cek apakah domain sudah ada
        $hostsContent = Get-Content $hostsPath -Raw
        if ($hostsContent -notmatch $domain) {
            $entry = "`r`n127.0.0.1 $domain # Laragon Project - $ProjectName"
            Add-Content -Path $hostsPath -Value $entry -ErrorAction Stop
            Write-Host "[OK] Hosts file updated: $domain -> 127.0.0.1" -ForegroundColor Green
        } else {
            Write-Host "[INFO] Domain '$domain' sudah ada di hosts file." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Gagal update hosts file (Butuh Administrator): $_" -ForegroundColor Red
        Write-Host "Silahkan tambahkan manual: 127.0.0.1 $domain" -ForegroundColor Yellow
    }

    # 3. Reload Nginx
    Write-Host "Reloading Nginx..." -ForegroundColor Yellow
    try {
        $nginxProc = Get-Process nginx -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($nginxProc) {
            $nginxExe = $nginxProc.Path
            Start-Process -FilePath $nginxExe -ArgumentList "-s reload" -NoNewWindow -Wait
            Write-Host "[OK] Nginx Reloaded" -ForegroundColor Green
        } else {
             # Fallback manual path search
             $nginxDir = Get-ChildItem "C:\laragon\bin\nginx" -Directory | Select-Object -First 1
             if ($nginxDir) {
                 $nginxExePath = Join-Path $nginxDir.FullName "nginx.exe"
                 if (Test-Path $nginxExePath) {
                    Start-Process -FilePath $nginxExePath -ArgumentList "-s reload" -NoNewWindow -Wait
                    Write-Host "[OK] Nginx Reloaded" -ForegroundColor Green
                 }
             }
        }
    } catch {
        Write-Host "Gagal reload Nginx: $_" -ForegroundColor Red
    }
    
    Write-Host ""
    Write-Host "Domain siap! http://$domain" -ForegroundColor Magenta
}

function Create-Project {
    Show-Header
    Ensure-Laragon


    # 1. Input Nama Project
    $projectName = ""
    while ([string]::IsNullOrWhiteSpace($projectName)) {
        $projectName = Read-Host "Masukkan nama project (contoh: my-app)"
        if ([string]::IsNullOrWhiteSpace($projectName)) {
            Write-Host "Nama project tidak boleh kosong!" -ForegroundColor Red
        }
    }

    # 2. Input Path Tujuan (dengan validasi anti-crash)
    $targetPath = ""
    $validPath = $false
    
    while (-not $validPath) {
        Write-Host ""
        Write-Host "Default: d:\project" -ForegroundColor Yellow
        $inputPath = Read-Host "Masukkan path folder tujuan (default: d:\project)"
        
        if ([string]::IsNullOrWhiteSpace($inputPath)) {
            $inputPath = "d:\project"
        }

        # Coba validasi path syntax
        try {
            $pathExists = Test-Path $inputPath -ErrorAction Stop
            
            if (-not $pathExists) {
                Write-Host "Path '$inputPath' tidak ditemukan." -ForegroundColor Yellow
                $create = Read-Host "Buat folder baru? (y/n)"
                if ($create -eq 'y') {
                    try {
                        New-Item -Path $inputPath -ItemType Directory -Force | Out-Null
                        $targetPath = $inputPath
                        $validPath = $true
                        Write-Host "Folder berhasil dibuat!" -ForegroundColor Green
                    } catch {
                        Write-Host "Gagal membuat folder (Izin ditolak atau path invalid)." -ForegroundColor Red
                    }
                }
            } else {
                $targetPath = $inputPath
                $validPath = $true
            }
        } catch {
            Write-Host "Format path tidak valid! Jangan gunakan karakter aneh." -ForegroundColor Red
        }
    }

    # 3. Database Configuration (MySQL Only)
    Write-Host ""
    Write-Host "Konfigurasi Database (MySQL)" -ForegroundColor Yellow
    
    $dbData = @{
        Connection = "mysql"
        Host = ""
        Port = ""
        Database = ""
        Username = ""
        Password = ""
    }

    $dbData.Host = Read-Host "Database Host (default: 127.0.0.1)"
    if ([string]::IsNullOrWhiteSpace($dbData.Host)) { $dbData.Host = "127.0.0.1" }
    
    $dbData.Port = Read-Host "Database Port (default: 3306)"
    if ([string]::IsNullOrWhiteSpace($dbData.Port)) { $dbData.Port = "3306" }

    while ([string]::IsNullOrWhiteSpace($dbData.Database)) {
        $dbData.Database = Read-Host "Nama Database"
        if ([string]::IsNullOrWhiteSpace($dbData.Database)) { Write-Host "Harus diisi!" -ForegroundColor Red }
    }

    $dbData.Username = Read-Host "Database Username (default: root)"
    if ([string]::IsNullOrWhiteSpace($dbData.Username)) { $dbData.Username = "root" }
    
    $dbData.Password = Read-Host "Database Password"

    # Konfirmasi Path Akhir
    try {
        $projectPath = Join-Path $targetPath $projectName
    } catch {
        Write-Host "Gagal menggabungkan path. Cek input anda." -ForegroundColor Red
        Pause-Script
        return
    }

    # Cek Existing Project
    if (Test-Path $projectPath) {
        Write-Host ""
        Write-Host "Folder '$projectName' sudah ada!" -ForegroundColor Red
        $overwrite = Read-Host "Hapus dan buat ulang? (y/n)"
        if ($overwrite -eq 'y') {
            try {
                Remove-Item -Path $projectPath -Recurse -Force -ErrorAction Stop
                Write-Host "Folder lama dihapus." -ForegroundColor Yellow
            } catch {
                Write-Host "Gagal menghapus folder. Coba tutup editor/folder lalu coba lagi." -ForegroundColor Red
                Pause-Script
                return
            }
        } else {
            return # Kembali ke menu
        }
    }

    # --- EKSEKUSI ---
    Write-Host ""
    Write-Host "Mulai pembuatan project..." -ForegroundColor Cyan
    
    # 1. Copy
    $templatePath = Join-Path $PSScriptRoot "laravel-base"
    if (-not (Test-Path $templatePath)) {
        Write-Host "Template 'laravel-base' tidak ditemukan!" -ForegroundColor Red
        Pause-Script
        return
    }
    
    try {
        Copy-Item -Path $templatePath -Destination $projectPath -Recurse -ErrorAction Stop
        Write-Host "[OK] Template disalin" -ForegroundColor Green
    } catch {
        Write-Host "Gagal copy template: $_" -ForegroundColor Red
        Pause-Script
        return
    }

    Push-Location $projectPath

    # 2. .ENV
    try {
        $env = Get-Content ".env.example" -Raw
        $env = $env -replace "APP_NAME=Laravel", "APP_NAME=$projectName"
        
        $env = $env -replace "DB_CONNECTION=sqlite", "DB_CONNECTION=$($dbData.Connection)"
        
        if ($dbData.Connection -ne "sqlite") {
             $env = $env -replace "# DB_HOST=.*", "DB_HOST=$($dbData.Host)"
             $env = $env -replace "# DB_PORT=.*", "DB_PORT=$($dbData.Port)"
             $env = $env -replace "# DB_DATABASE=.*", "DB_DATABASE=$($dbData.Database)"
             $env = $env -replace "# DB_USERNAME=.*", "DB_USERNAME=$($dbData.Username)"
             $env = $env -replace "# DB_PASSWORD=.*", "DB_PASSWORD=$($dbData.Password)"
             # Case if they are already uncommented
             $env = $env -replace "^DB_HOST=.*", "DB_HOST=$($dbData.Host)"
             $env = $env -replace "^DB_PORT=.*", "DB_PORT=$($dbData.Port)"
             $env = $env -replace "^DB_DATABASE=.*", "DB_DATABASE=$($dbData.Database)"
             $env = $env -replace "^DB_USERNAME=.*", "DB_USERNAME=$($dbData.Username)"
             $env = $env -replace "^DB_PASSWORD=.*", "DB_PASSWORD=$($dbData.Password)"
        }
        
        Set-Content ".env" -Value $env
        Write-Host "[OK] Konfigurasi .env" -ForegroundColor Green
    } catch {
        Write-Host "Gagal setup .env: $_" -ForegroundColor Red
        Pop-Location
        Pause-Script
        return
    }

    # 3. Composer
    Write-Host "Running Composer Install..." -ForegroundColor Yellow
    cmd /c "composer install --no-interaction --quiet"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Composer Install Gagal!" -ForegroundColor Red
        Pop-Location
        Pause-Script
        return
    }
    Write-Host "[OK] Composer Install" -ForegroundColor Green

    # 4. Key
    cmd /c "php artisan key:generate"

    # 5. DB SQLite (Removed - Using MySQL)
    # Block removed as we force MySQL

    # 6. Migrate
    Write-Host "Running Migrations..." -ForegroundColor Yellow
    cmd /c "php artisan migrate:fresh --seed --force --no-interaction"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "MIGRATION GAGAL!" -ForegroundColor Red
        Write-Host "Project dibuat tapi database gagal disetup." -ForegroundColor Yellow
        Write-Host "Pastikan database settings benar dan service nyala." -ForegroundColor Yellow
        # Kita tidak return disini, lanjut ke NPM biar project tetap jadi setengah jalan
        $inputs = Read-Host "Tekan Enter untuk lanjut ke NPM install (atau CTRL+C untuk stop)"
    } else {
        Write-Host "[OK] Migrations" -ForegroundColor Green
    }

    # 7. NPM
    Write-Host "Running NPM Install..." -ForegroundColor Yellow
    cmd /c "npm install --silent"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "NPM Install Gagal. Cek internet." -ForegroundColor Red
    } else {
        Write-Host "[OK] NPM Install" -ForegroundColor Green
    }

    Pop-Location
    
    # 8. Setup Domain
    Setup-LocalDomain -ProjectPath $projectPath -ProjectName $projectName

    Write-Host ""
    Write-Host "PROJECT CREATED!" -ForegroundColor Green
    Write-Host "Path: $projectPath" -ForegroundColor White
    Pause-Script
}

# --- MAIN LOOP ---
while ($true) {
    Show-Header
    
    # Cek Tool Terlebih Dahulu
    if (-not (Check-Prerequisites)) {
        Write-Host ""
        Write-Host "Beberapa tools tidak ditemukan. Mohon install terlebih dahulu." -ForegroundColor Red
        Write-Host "1. Cek Lagi"
        Write-Host "2. Exit"
    } else {
        Write-Host "1. Buat Project Baru"
        Write-Host "2. Exit"
    }

    Write-Host ""
    $menu = Read-Host "Pilihan"

    if ($menu -eq "1") {
        if (Check-Prerequisites) {
            Create-Project
        }
    } elseif ($menu -eq "2") {
        Write-Host "Bye!"
        break
    } else {
        # Jika user memilih menu 'Check Lagi' (yang sebenernya cuma refresh loop)
        continue
    }
}
