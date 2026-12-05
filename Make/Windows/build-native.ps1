param(
    [ValidateSet('Debug', 'Develop', 'Release')]
    [string]$Configuration = 'Release',
    [string]$Generator = 'Visual Studio 18 2026'
)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$version = '1.22.0'
$expectedHash = 'd571e63a2329baacb713f441e65ad75284de354db6e1ac435fe4bebbb417986a'
$runtime = Join-Path $repo 'Util/onnxruntime/lib/Windows'
$stamp = Join-Path $runtime 'installed_version'

if (-not (Test-Path (Join-Path $runtime 'onnxruntime.dll')) -or
    -not (Test-Path (Join-Path $runtime 'onnxruntime.lib')) -or
    -not (Test-Path $stamp) -or
    (Get-Content $stamp -Raw).Trim() -ne $version) {
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName())
    New-Item -ItemType Directory -Path $temp | Out-Null
    try {
        $archive = Join-Path $temp 'onnxruntime.zip'
        $url = "https://api.nuget.org/v3-flatcontainer/microsoft.ml.onnxruntime/$version/microsoft.ml.onnxruntime.$version.nupkg"
        Invoke-WebRequest -Uri $url -OutFile $archive
        $actualHash = (Get-FileHash $archive -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actualHash -ne $expectedHash) { throw 'ONNX Runtime checksum mismatch.' }
        Expand-Archive -Path $archive -DestinationPath $temp
        New-Item -ItemType Directory -Path $runtime -Force | Out-Null
        Copy-Item (Join-Path $temp 'runtimes/win-x64/native/onnxruntime.dll') $runtime -Force
        Copy-Item (Join-Path $temp 'runtimes/win-x64/native/onnxruntime.lib') $runtime -Force
        Set-Content -Path $stamp -Value $version -NoNewline
    }
    finally {
        Remove-Item $temp -Recurse -Force
    }
}

$build = Join-Path $repo 'Build/Windows/CMake'
& cmake -G $Generator -A x64 -DBH_NATIVE_WINDOWS=ON -S (Join-Path $repo 'Make/CMake') -B $build
if ($LASTEXITCODE -ne 0) { throw 'CMake configuration failed.' }
& cmake --build $build --target SimRobot --config $Configuration --parallel 8
if ($LASTEXITCODE -ne 0) { throw 'SimRobot build failed.' }

$output = Join-Path $repo "Build/Windows/SimRobot/$Configuration"
if (-not (Test-Path (Join-Path $output 'SimRobot.exe'))) { throw 'SimRobot.exe was not produced.' }

$dist = Join-Path $repo "dist/BHuman-SimRobot-Windows-x64-$Configuration"
New-Item -ItemType Directory -Path $dist -Force | Out-Null
Copy-Item (Join-Path $output '*') $dist -Recurse -Force
Copy-Item (Join-Path $repo 'Config') $dist -Recurse -Force
Copy-Item (Join-Path $repo 'License.md') $dist -Force
Copy-Item (Join-Path $repo 'LicenseNaoDevils.txt') $dist -Force
Copy-Item (Join-Path $repo 'BUILD_RU.md') $dist -Force
@'
B-Human 2026 SimRobot for Windows x64
Run SimRobot.exe and open a scene from Config/Scenes.
3D scenes require a graphics driver with OpenGL 3.3 support.
The test framework can evaluate robot behavior in simulation.
This package does not train a policy or deploy code to Roki 2.
This product includes software developed by B-Human (http://www.b-human.de).
'@ | Set-Content (Join-Path $dist 'README.txt')
$zip = "$dist.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path (Join-Path $dist '*') -DestinationPath $zip
Write-Host "Created $zip"
