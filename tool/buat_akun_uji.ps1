# Membuat akun uji Saber di Supabase dan menetapkan perannya.
#
# Cara pakai. Kredensial hanya dibaca dari environment, tidak pernah disimpan
# di repo:
#
#   $env:SUPABASE_URL = 'https://<project>.supabase.co'
#   $env:SUPABASE_SERVICE_ROLE_KEY = '<service-role-key>'
#   $env:SABER_EMAIL_WARGA = 'warga@contoh.test'
#   $env:SABER_EMAIL_PETUGAS = 'petugas@contoh.test'
#   $env:SABER_EMAIL_ADMIN = 'admin@contoh.test'
#   $env:SABER_SANDI = '<kata-sandi-akun-uji>'
#   powershell -ExecutionPolicy Bypass -File tool/buat_akun_uji.ps1
#
# Akun yang dibuat memakai email di atas dan kata sandi dari SABER_SANDI.

$ErrorActionPreference = 'Stop'

$url = $env:SUPABASE_URL
$key = $env:SUPABASE_SERVICE_ROLE_KEY
$sandi = $env:SABER_SANDI

if (-not $url -or -not $key) {
    throw 'Isi SUPABASE_URL dan SUPABASE_SERVICE_ROLE_KEY di environment lebih dulu.'
}
if (-not $sandi) {
    throw 'Isi SABER_SANDI di environment lebih dulu.'
}

$akun = @(
    @{ email = $env:SABER_EMAIL_WARGA; role = 'warga' },
    @{ email = $env:SABER_EMAIL_PETUGAS; role = 'petugas' },
    @{ email = $env:SABER_EMAIL_ADMIN; role = 'admin' }
) | Where-Object { $_.email }

if ($akun.Count -eq 0) {
    throw 'Isi SABER_EMAIL_WARGA, SABER_EMAIL_PETUGAS, dan SABER_EMAIL_ADMIN di environment.'
}

$header = @{
    apikey = $key
    Authorization = "Bearer $key"
    'Content-Type' = 'application/json'
}

foreach ($a in $akun) {
    $body = @{
        email = $a.email
        password = $sandi
        email_confirm = $true
    } | ConvertTo-Json

    try {
        $user = Invoke-RestMethod -Method Post -Uri "$url/auth/v1/admin/users" -Headers $header -Body $body
        Write-Host "Dibuat: $($a.email)"
    } catch {
        # Akun yang sudah ada: cari lewat daftar user.
        $daftar = Invoke-RestMethod -Method Get -Uri "$url/auth/v1/admin/users?per_page=200" -Headers $header
        $user = $daftar.users | Where-Object { $_.email -eq $a.email } | Select-Object -First 1
        if (-not $user) { throw "Gagal membuat akun $($a.email): $_" }
        Write-Host "Sudah ada: $($a.email)"
    }

    # Peran hanya boleh diubah lewat database.
    $patch = @{ role = $a.role } | ConvertTo-Json
    Invoke-RestMethod -Method Patch -Uri "$url/rest/v1/profiles?id=eq.$($user.id)" -Headers $header -Body $patch | Out-Null
    Write-Host "  peran -> $($a.role)"
}

Write-Host ''
Write-Host 'Selesai. Kode undangan demo dibuat manual lewat SQL Editor, lihat supabase/README.md.'
