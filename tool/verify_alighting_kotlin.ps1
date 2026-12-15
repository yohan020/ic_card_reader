param(
    [string]$FlutterSdk = (Split-Path (Split-Path (Get-Command flutter -ErrorAction Stop).Source -Parent) -Parent),
    [string]$AndroidSdk = (Join-Path $env:LOCALAPPDATA 'Android/Sdk'),
    [string]$Java = 'C:/Program Files/Android/Android Studio/jbr/bin/java.exe',
    [switch]$TestProtectedTimetable
)
$ErrorActionPreference = 'Stop'
$moduleRoot = Join-Path $env:USERPROFILE '.gradle/caches/modules-2/files-2.1'
function Find-Jar([string]$relative) {
    $jar = Get-ChildItem (Join-Path $moduleRoot $relative) -Recurse -Filter *.jar |
        Select-Object -First 1
    if (!$jar) { throw "Missing cached dependency: $relative" }
    $jar.FullName
}
$stdlib = Find-Jar 'org.jetbrains.kotlin/kotlin-stdlib/2.3.20'
$annotations = Find-Jar 'org.jetbrains/annotations/13.0'
$compiler = @(
    (Find-Jar 'org.jetbrains.kotlin/kotlin-compiler-embeddable/2.3.20'),
    $stdlib,
    (Find-Jar 'org.jetbrains.kotlin/kotlin-script-runtime/2.3.20'),
    (Find-Jar 'org.jetbrains.kotlin/kotlin-reflect/1.6.10'),
    (Find-Jar 'org.jetbrains.kotlinx/kotlinx-coroutines-core-jvm/1.10.2'),
    $annotations
)
$classpath = @(
    (Join-Path $AndroidSdk 'platforms/android-36/android.jar'),
    (Join-Path $FlutterSdk 'bin/cache/artifacts/engine/android-arm64/flutter.jar'),
    (Find-Jar 'androidx.lifecycle/lifecycle-common/2.7.0'),
    $stdlib, $annotations
)
$sources = @(Get-ChildItem 'android/app/src/main/kotlin/app/iccardreader/ic_card_reader' -Filter *.kt |
    ForEach-Object FullName)
if ($TestProtectedTimetable) { $sources += (Resolve-Path 'tool/test/ProtectedTimetableCodecTest.kt').Path }
& $Java -cp ($compiler -join ';') org.jetbrains.kotlin.cli.jvm.K2JVMCompiler -no-stdlib -no-reflect -jvm-target 17 -classpath ($classpath -join ';') -d .dart_tool/alighting-kotlin-check @sources
if ($LASTEXITCODE -eq 0 -and $TestProtectedTimetable) {
    & $Java -cp ('.dart_tool/alighting-kotlin-check;' + $stdlib) app.iccardreader.ic_card_reader.ProtectedTimetableCodecTestKt
}
exit $LASTEXITCODE
