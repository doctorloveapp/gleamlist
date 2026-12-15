[CmdletBinding()]
param([switch] $SaveSigningCredential)

$ErrorActionPreference = 'Stop'
$workspace = (Get-Item -LiteralPath (Join-Path $PSScriptRoot '..')).FullName
$directory = Join-Path $env:LOCALAPPDATA 'Gleamlist\Signing'
$config = Join-Path $directory 'gleamlist-signing.properties'
$store = Join-Path $directory 'gleamlist-release.p12'
$aliasName = 'gleamlist-release'
$credentialFile = Join-Path $directory 'gleamlist-signing.dpapi.xml'
$firstReleaseCertificate = 'be9e2e20abd559e891a37de4baa8514c8dccf329b0959eb6cadfb2a7d8c5976a'
$versionLine = Get-Content -LiteralPath (Join-Path $workspace 'pubspec.yaml') |
    Where-Object { $_ -match '^version: \d+\.\d+\.\d+\+\d+$' } | Select-Object -First 1
if (!$versionLine) { throw 'Versione Flutter non trovata.' }
$version = $versionLine.Substring(9)
$versionName = $version.Split('+')[0]
$createdDrives = [System.Collections.Generic.List[string]]::new()

function Assert-NativeSuccess([string] $operation) {
    if ($LASTEXITCODE -ne 0) { throw "$operation non riuscito (codice $LASTEXITCODE)." }
}

function Get-BuildPath([string] $path) {
    if ($path -notmatch '\s') { return $path }
    $parentPath = Split-Path -Parent $path
    foreach ($line in (subst.exe)) {
        if ($line -match '^([A-Z]):\\: => (.+)$' -and $Matches[2] -eq $parentPath) {
            return Join-Path ($Matches[1] + ':\') (Split-Path -Leaf $path)
        }
    }
    foreach ($number in 71..90) {
        $letter = [string][char]$number
        if (Get-PSDrive -Name $letter -ErrorAction SilentlyContinue) { continue }
        $drive = $letter + ':'
        subst.exe $drive $parentPath
        Assert-NativeSuccess 'Mapping temporaneo della toolchain'
        $createdDrives.Add($drive)
        return Join-Path ($drive + '\') (Split-Path -Leaf $path)
    }
    throw 'Nessuna lettera di unità disponibile per la build.'
}

if ($env:GLEAMLIST_SIGNING_PROPERTIES) {
    $config = $env:GLEAMLIST_SIGNING_PROPERTIES
}
if (!(Test-Path -LiteralPath $config -PathType Leaf) -or
    !(Test-Path -LiteralPath $store -PathType Leaf)) {
    throw 'Ripristina la configurazione e il keystore dedicati gia usati per Gleamlist 1.0.0.'
}

$expectedLine = Get-Content -LiteralPath $config -Encoding UTF8 |
    Where-Object { $_ -match '^certificateSha256=[0-9A-Fa-f:]+$' } | Select-Object -First 1
if (!$expectedLine -or $expectedLine.Substring(18).Replace(':', '').ToLowerInvariant() -ne $firstReleaseCertificate) {
    throw 'La configurazione deve indicare il certificato dedicato della 1.0.0.'
}

if ($SaveSigningCredential) {
    $keytool = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME 'bin\keytool.exe' } else {
        (Get-Command keytool.exe -ErrorAction Stop).Source
    }
    $secret = Read-Host 'Password del keystore Gleamlist esistente' -AsSecureString
    $certFile = [IO.Path]::GetTempFileName()
    $pendingCredential = Join-Path $directory ("signing-" + [Guid]::NewGuid().ToString('N') + '.dpapi.xml')
    $pointer = [IntPtr]::Zero
    try {
        if (!$secret -or $secret.Length -eq 0) { throw 'Password vuota.' }
        $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
        $env:GLEAMLIST_SIGNING_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
        $pointer = [IntPtr]::Zero
        $preference = $ErrorActionPreference
        try {
            $ErrorActionPreference = 'Continue'
            & $keytool -exportcert -storetype PKCS12 -keystore $store -alias $aliasName -storepass:env GLEAMLIST_SIGNING_PASSWORD -file $certFile 2>$null | Out-Null
            $keyStatus = $LASTEXITCODE
        } finally {
            $ErrorActionPreference = $preference
            $env:GLEAMLIST_SIGNING_PASSWORD = $null
        }
        if ($keyStatus -ne 0 -or (Get-FileHash -LiteralPath $certFile -Algorithm SHA256).Hash.ToLowerInvariant() -ne $firstReleaseCertificate) {
            throw 'Password non valida o certificato diverso da quello della 1.0.0.'
        }
        Export-Clixml -InputObject $secret -LiteralPath $pendingCredential
        Move-Item -LiteralPath $pendingCredential -Destination $credentialFile -Force
        Write-Output 'Credenziale DPAPI salvata. La build normale usera la chiave esistente senza prompt.'
        return
    } finally {
        if ($pointer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer) }
        if ($secret) { $secret.Dispose() }
        $env:GLEAMLIST_SIGNING_PASSWORD = $null
        Remove-Item -LiteralPath $certFile,$pendingCredential -Force -ErrorAction SilentlyContinue
    }
}

if (!(Test-Path -LiteralPath $credentialFile -PathType Leaf)) {
    throw 'Credenziale DPAPI assente. Esegui una volta lo script locale con -SaveSigningCredential.'
}
try {
    $secret = Import-Clixml -LiteralPath $credentialFile
    if ($secret -isnot [Security.SecureString] -or $secret.Length -eq 0) { throw 'Invalid DPAPI credential' }
} catch {
    throw 'Credenziale DPAPI non utilizzabile. Rieffettua la configurazione con -SaveSigningCredential.'
}

$flutterCommand = (Get-Command flutter.bat -ErrorAction Stop).Source
$flutterSdk = Split-Path (Split-Path $flutterCommand -Parent) -Parent
$androidSdk = $env:ANDROID_SDK_ROOT
if (!$androidSdk) { $androidSdk = $env:ANDROID_HOME }
if (!$androidSdk) {
    $local = Get-Content -LiteralPath (Join-Path $workspace 'android/local.properties') |
        Where-Object { $_ -like 'sdk.dir=*' } | Select-Object -First 1
    if ($local) { $androidSdk = $local.Substring(8).Replace('\\', '\') }
}
if (!$androidSdk) { throw 'Android SDK non trovato. Imposta ANDROID_SDK_ROOT nella sessione locale.' }
$buildTools = Get-ChildItem -LiteralPath (Join-Path $androidSdk 'build-tools') -Directory |
    Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' } |
    Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1
if (!$buildTools) { throw 'Android Build Tools non trovati.' }
$aapt = Join-Path $buildTools.FullName 'aapt2.exe'
$signer = Join-Path $buildTools.FullName 'apksigner.bat'
$zipalign = Join-Path $buildTools.FullName 'zipalign.exe'
$python = (Get-Command python.exe -ErrorAction Stop).Source

$originalConfig = $env:GLEAMLIST_SIGNING_PROPERTIES
$originalGradle = $env:GRADLE_OPTS
$pointer = [IntPtr]::Zero
Push-Location
try {
    Set-Location -LiteralPath (Get-BuildPath $workspace)
    $flutter = Join-Path (Get-BuildPath $flutterSdk) 'bin\flutter.bat'
    $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
    $env:GLEAMLIST_SIGNING_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
    $pointer = [IntPtr]::Zero

    $expected = $firstReleaseCertificate
    $env:GLEAMLIST_SIGNING_PROPERTIES = $config
    $env:GRADLE_OPTS = "$originalGradle -Dorg.gradle.daemon=false -Dorg.gradle.configuration-cache=false -Dorg.gradle.project.kotlin.incremental=false"

    $buildArgs = @('build', 'apk', '--release', '--no-pub', '--split-per-abi',
        '--target-platform', 'android-arm64', '--obfuscate',
        '--split-debug-info', "build/release-symbols/$version")
    & $flutter @buildArgs
    Assert-NativeSuccess 'Build release ARM64'
    $env:GLEAMLIST_SIGNING_PASSWORD = $null

    $apk = (Get-Item -LiteralPath 'build/app/outputs/flutter-apk/app-arm64-v8a-release.apk').FullName
    & $zipalign -c -P 16 4 $apk
    Assert-NativeSuccess 'Allineamento ZIP a 16 KB'
    $signatures = & $signer verify --verbose --print-certs $apk
    Assert-NativeSuccess 'Verifica della firma APK'
    $certificates = @($signatures | ForEach-Object {
        if ($_ -match '^Signer #\d+ certificate SHA-256 digest: ([0-9a-fA-F]+)$') {
            $Matches[1].ToLowerInvariant()
        }
    })
    if ($certificates.Count -ne 1 -or $certificates[0] -ne $expected) {
        throw 'Il certificato APK non coincide con il certificato dedicato.'
    }
    $manifest = (& $aapt dump badging $apk) -join [Environment]::NewLine
    Assert-NativeSuccess 'Lettura del manifest APK'
    if ($manifest -notmatch "(?m)^package: name='com\.danilo\.gleamlist'[^\r\n]*compileSdkVersion='37'" -or
        $manifest -notmatch "(?m)^minSdkVersion:'24'" -or
        $manifest -notmatch "(?m)^targetSdkVersion:'37'" -or
        $manifest -notmatch "(?m)^native-code: 'arm64-v8a'\s*$") {
        throw 'Package, SDK o ABI inattesi nel file APK.'
    }
    $permissions = (& $aapt dump permissions $apk) -join [Environment]::NewLine
    Assert-NativeSuccess 'Verifica dei permessi APK'
    if ($permissions -notmatch "name='android\.permission\.INTERNET'" -or
        $permissions -match 'android\.permission\.(MANAGE_EXTERNAL_STORAGE|READ_EXTERNAL_STORAGE|WRITE_EXTERNAL_STORAGE|READ_MEDIA_IMAGES|READ_MEDIA_VIDEO|READ_MEDIA_VISUAL_USER_SELECTED)\b') {
        throw 'Permessi del manifest inattesi.'
    }
    & $python 'tool/verify_release_elf.py' $apk
    Assert-NativeSuccess 'Verifica ELF a 16 KB e modello OCR'
    $output = New-Item -ItemType Directory -Force -Path 'output/release'
    $target = Join-Path $output.FullName "Gleamlist-$versionName-arm64.apk"
    Copy-Item -LiteralPath $apk -Destination $target -Force
    Write-Output "APK: $(Join-Path $workspace "output/release/Gleamlist-$versionName-arm64.apk")"
    Write-Output "Certificato SHA-256: $expected"
    Write-Output "APK SHA-256: $((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash)"
} finally {
    if ($pointer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer) }
    if ($secret) { $secret.Dispose() }
    $env:GLEAMLIST_SIGNING_PASSWORD = $null
    $env:GLEAMLIST_SIGNING_PROPERTIES = $originalConfig
    $env:GRADLE_OPTS = $originalGradle
    Pop-Location
    foreach ($drive in $createdDrives) { subst.exe $drive /D }
}
