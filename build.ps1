<#
.SYNOPSIS
    Baut den Sorgenkompass ueber apk-builder und haengt die Sprach-Bruecke an.
.DESCRIPTION
    Aufbau wie speed-reader\build.ps1. apps\Sorgenkompass unter apk-builder wird
    bei jedem Lauf per -Force neu aus dem Template erzeugt, der Patch laeuft
    deshalb jedes Mal erneut. Throw-Guards: Aendert sich das Template, bricht
    der Build laut ab, statt still eine APK ohne Bruecke zu bauen.

    - android-src\VoiceBridge.java (Vorlesen + Spracheingabe) wird mit dem
      echten Paketnamen kopiert und als window.SkAndroid registriert.
    - Manifest: <queries> fuer TTS_SERVICE und RECOGNIZE_SPEECH, sonst findet
      Android ab targetSdk 30 keine Stimme bzw. keinen Sprachdienst.
    - Manifest: RECORD_AUDIO (seit v1.1 hoert die App selbst zu, ohne
      Google-Dialog) und <queries> fuer RecognitionService.
    - Keine Internet-Berechtigung.

    Mit -Release landet die signierte APK zusaetzlich als
    dist\sorgenkompass-<Version>.apk (aeltere dist-APKs werden entfernt).
.EXAMPLE
    .\build.ps1 -VersionName 1.1 -VersionCode 2 -Release
#>
[CmdletBinding()]
param(
    [string]$VersionName = '1.9',
    [int]$VersionCode = 10,
    [switch]$Release,
    [switch]$Install
)

$ErrorActionPreference = 'Stop'

# javac lehnt eine UTF-8-BOM ab; PS 5.1 schreibt mit -Encoding utf8 immer eine.
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
function Write-TextNoBom {
    param([string]$Path, [string]$Content)
    [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
}
function Replace-Once {
    param([string]$Text, [string]$Needle, [string]$Replacement, [string]$What)
    $idx = $Text.IndexOf($Needle)
    if ($idx -lt 0) {
        throw "Patchziel '$What' nicht gefunden - hat sich das apk-builder-Template geaendert?"
    }
    return $Text.Substring(0, $idx) + $Replacement + $Text.Substring($idx + $Needle.Length)
}

$ProjectRoot = $PSScriptRoot
$ApkBuilder  = "D:\claude code projects\apk-builder"
$PackageId   = "com.daniel.sorgenkompass"
$AppName     = "Sorgenkompass"
$appDir      = Join-Path $ApkBuilder "apps\$AppName"

& "$ApkBuilder\new-app.ps1" -Name $AppName -PackageId $PackageId `
    -WebRoot (Join-Path $ProjectRoot 'web') `
    -Icon (Join-Path $ProjectRoot 'icon.xml') `
    -IconBackground "#12171E" -Portrait -KeepScreenOn `
    -VersionName $VersionName -VersionCode $VersionCode -Force

$mainDir = Join-Path $appDir 'app\src\main'
$javaDir = Join-Path $mainDir ("java\" + $PackageId.Replace('.', '\'))

# --- AndroidManifest.xml: Sprachdienste sichtbar machen ----------------------
$manifestPath = Join-Path $mainDir 'AndroidManifest.xml'
$manifest = [System.IO.File]::ReadAllText($manifestPath)
$manifest = Replace-Once $manifest '    <application' @'
    <queries>
        <intent>
            <action android:name="android.intent.action.TTS_SERVICE" />
        </intent>
        <intent>
            <action android:name="android.speech.action.RECOGNIZE_SPEECH" />
        </intent>
        <intent>
            <action android:name="android.speech.RecognitionService" />
        </intent>
    </queries>

    <application
'@.TrimEnd() 'application-Tag'
# Mikrofon fuer die Spracheingabe ohne Google-Dialog (SpeechRecognizer, seit v1.1).
$manifest = Replace-Once $manifest '<uses-permission android:name="android.permission.VIBRATE" />' @'
<uses-permission android:name="android.permission.VIBRATE" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
'@.TrimEnd() 'VIBRATE-Berechtigung'
Write-TextNoBom -Path $manifestPath -Content $manifest

# --- VoiceBridge.java --------------------------------------------------------
$bridge = [System.IO.File]::ReadAllText((Join-Path $ProjectRoot 'android-src\VoiceBridge.java'))
$bridge = Replace-Once $bridge 'package __PACKAGE__;' "package $PackageId;" 'package-Platzhalter'
Write-TextNoBom -Path (Join-Path $javaDir 'VoiceBridge.java') -Content $bridge
$thor = [System.IO.File]::ReadAllText((Join-Path $ProjectRoot 'android-src\ThorstenVoice.java'))
$thor = Replace-Once $thor 'package __PACKAGE__;' "package $PackageId;" 'package-Platzhalter ThorstenVoice'
Write-TextNoBom -Path (Join-Path $javaDir 'ThorstenVoice.java') -Content $thor
$kroko = [System.IO.File]::ReadAllText((Join-Path $ProjectRoot 'android-src\KrokoListener.java'))
$kroko = Replace-Once $kroko 'package __PACKAGE__;' "package $PackageId;" 'package-Platzhalter KrokoListener'
Write-TextNoBom -Path (Join-Path $javaDir 'KrokoListener.java') -Content $kroko

# --- Eingebaute Stimme Thorsten (seit v1.3) ----------------------------------
# sherpa-onnx 1.13.8 (Apache-2.0) + Piper-Stimme de_DE-thorsten-medium (CC0).
# Dieselben Dateien wie in Fundus: ..\second-brain\android-tts (gitignored,
# dort einmalig 'node tools\fetch-voice.mjs'). NICHT auf sherpa-onnx 2.x heben:
# dort fehlt espeak-ng (deutsche Aussprache).
$ttsSrc = Join-Path $ProjectRoot '..\second-brain\android-tts'
$aar = Join-Path $ttsSrc 'sherpa-onnx-1.13.8.aar'
$voiceDir = Join-Path $ttsSrc 'voice'
if (-not (Test-Path $aar) -or -not (Test-Path (Join-Path $voiceDir 'de_DE-thorsten-medium.onnx'))) {
    throw "Stimme fehlt - in ..\second-brain 'node tools\fetch-voice.mjs' ausfuehren"
}
$libs = Join-Path $appDir 'app\libs'
if (-not (Test-Path $libs)) { New-Item -ItemType Directory -Path $libs | Out-Null }
Copy-Item $aar $libs -Force
$ttsDst = Join-Path $mainDir 'assets\tts'
if (Test-Path $ttsDst) { Remove-Item $ttsDst -Recurse -Force }
New-Item -ItemType Directory -Path $ttsDst | Out-Null
foreach ($f in 'de_DE-thorsten-medium.onnx', 'tokens.txt', 'MODEL_CARD') { Copy-Item (Join-Path $voiceDir $f) $ttsDst -Force }
Copy-Item (Join-Path $voiceDir 'espeak-ng-data') $ttsDst -Recurse -Force
# Eingebaute Spracherkennung (seit v1.5, Test): Kroko Deutsch Streaming (Banafo, CC BY-SA 4.0)
$asrSrc = Join-Path $ttsSrc 'asr-de'
if (-not (Test-Path (Join-Path $asrSrc 'encoder.onnx'))) { throw "Erkennungsmodell fehlt - in ..\second-brain 'node tools\fetch-voice.mjs' ausfuehren" }
$asrDst = Join-Path $mainDir 'assets\asr'
if (Test-Path $asrDst) { Remove-Item $asrDst -Recurse -Force }
New-Item -ItemType Directory -Path $asrDst | Out-Null
foreach ($f in 'encoder.onnx', 'decoder.onnx', 'joiner.onnx', 'tokens.txt') { Copy-Item (Join-Path $asrSrc $f) $asrDst -Force }

$gradlePath = Join-Path $appDir 'app\build.gradle.kts'
$gradle = [System.IO.File]::ReadAllText($gradlePath)
$gradle = Replace-Once $gradle 'dependencies {' @'
// Stimme: Modell unkomprimiert, nur 64-Bit-ARM (Pixel)
android.androidResources.noCompress += listOf("onnx")
android.defaultConfig.ndk.abiFilters += listOf("arm64-v8a")

dependencies {
    implementation(files("libs/sherpa-onnx-1.13.8.aar"))
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.1.0")
'@.TrimEnd() 'dependencies-Block'
Write-TextNoBom -Path $gradlePath -Content $gradle
Write-Host "  [ok] Stimme Thorsten eingebunden" -ForegroundColor Green

# --- MainActivity.java -------------------------------------------------------
$mainActivityPath = Join-Path $javaDir 'MainActivity.java'
$java = [System.IO.File]::ReadAllText($mainActivityPath)

$java = Replace-Once $java 'webView.setWebViewClient(new LocalWebViewClient());' @'
webView.setWebViewClient(new LocalWebViewClient());

        // Sprach-Bruecke: siehe sorgen-kompass\android-src\VoiceBridge.java.
        voiceBridge = new VoiceBridge(this, webView);
        webView.addJavascriptInterface(voiceBridge, "SkAndroid");
'@.TrimEnd() 'setWebViewClient'

$java = Replace-Once $java '    /** Haelt lokale Seiten im WebView' @'
    // ---- Sprach-Bruecke (eingefuegt von sorgen-kompass\build.ps1) ------
    private VoiceBridge voiceBridge;

    @SuppressWarnings("deprecation")
    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (voiceBridge != null) voiceBridge.onResult(requestCode, resultCode, data);
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (voiceBridge != null) voiceBridge.onPermission(requestCode, grantResults);
    }

    // Stimme der Sprachausgabe wieder freigeben.
    @Override
    protected void onDestroy() {
        if (voiceBridge != null) voiceBridge.shutdown();
        super.onDestroy();
    }

    /** Haelt lokale Seiten im WebView
'@ 'LocalWebViewClient-Kommentar'

Write-TextNoBom -Path $mainActivityPath -Content $java
Write-Host "  [ok] Sprach-Bruecke eingebaut" -ForegroundColor Green

# --- Health-OS-Tagesbericht: heutigen Export still an HealthLog liefern --------
# (android-src\HealthOsBridge.java, Original in ..\health-logger; Briefkasten
# HealthOsInbox nimmt nur Apps mit derselben Signatur an)
$hosSrc = [System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'android-src\HealthOsBridge.java'))
$hosSrc = $hosSrc.Replace('package __PACKAGE__;', "package $PackageId;")
Write-TextNoBom -Path (Join-Path $javaDir 'HealthOsBridge.java') -Content $hosSrc
$hosMain = Join-Path $javaDir 'MainActivity.java'
$hosJava = [System.IO.File]::ReadAllText($hosMain)
$hosNeedle = 'webView.setWebViewClient(new LocalWebViewClient());'
if ($hosJava.IndexOf($hosNeedle) -lt 0) { throw "HealthOS: Patchziel in MainActivity fehlt" }
$hosJava = $hosJava.Replace($hosNeedle, $hosNeedle + "`n        webView.addJavascriptInterface(new HealthOsBridge(this), `"HealthOS`");")
Write-TextNoBom -Path $hosMain -Content $hosJava
$hosManPath = Join-Path $appDir 'app\src\main\AndroidManifest.xml'
$hosMan = [System.IO.File]::ReadAllText($hosManPath)
$hosIdx = $hosMan.IndexOf('<application')
if ($hosIdx -lt 0) { throw "HealthOS: <application fehlt im Manifest" }
$hosMan = $hosMan.Substring(0, $hosIdx) + "<queries><package android:name=`"com.daniel.healthlog`" /></queries>`n    " + $hosMan.Substring($hosIdx)
Write-TextNoBom -Path $hosManPath -Content $hosMan
Write-Host "  [ok] Health-OS-Tagesbericht eingebunden" -ForegroundColor Green

$buildArgs = @{ App = $AppName }
if ($Release) { $buildArgs.Release = $true }
if ($Install) { $buildArgs.Install = $true }
& "$ApkBuilder\build-apk.ps1" @buildArgs

if ($Release) {
    $latest = Get-ChildItem (Join-Path $ApkBuilder 'out') -Filter "$AppName-release-*.apk" |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if (-not $latest) { throw "Keine Release-APK in apk-builder\out gefunden" }
    $dist = Join-Path $ProjectRoot 'dist'
    if (-not (Test-Path $dist)) { New-Item -ItemType Directory -Path $dist | Out-Null }
    Get-ChildItem $dist -Filter 'sorgenkompass-*.apk' | Remove-Item -Force
    $target = Join-Path $dist "sorgenkompass-$VersionName.apk"
    Copy-Item $latest.FullName $target -Force
    Write-Host "  [ok] $target" -ForegroundColor Green
}
