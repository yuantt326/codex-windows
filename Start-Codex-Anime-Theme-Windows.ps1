$ErrorActionPreference = "Stop"

# Windows-only launcher. Keep this file beside the injector and PNG assets.
$themeDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$imagePath = Join-Path $themeDir "codex-anime-background.png"
$injectorPath = Join-Path $themeDir "inject-theme.js"

$port = 9223
if ($env:CODEX_THEME_PORT) {
    $parsedPort = 0
    if (-not [int]::TryParse($env:CODEX_THEME_PORT, [ref]$parsedPort) -or
        $parsedPort -lt 1 -or $parsedPort -gt 65535) {
        throw "CODEX_THEME_PORT must be a number from 1 to 65535."
    }
    $port = $parsedPort
}

foreach ($requiredFile in @($imagePath, $injectorPath)) {
    if (-not (Test-Path -LiteralPath $requiredFile -PathType Leaf)) {
        throw "Required theme file not found: $requiredFile"
    }
}

$testProfile = $env:CODEX_THEME_TEST_PROFILE
$runningCodex = Get-Process -Name "ChatGPT", "Codex" -ErrorAction SilentlyContinue
if ($runningCodex -and -not $testProfile) {
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show(
        "Close Codex completely, then run START-WINDOWS.bat again.",
        "Codex Anime Theme - Windows Version"
    ) | Out-Null
    exit 1
}

$package = Get-AppxPackage -Name "OpenAI.Codex" -ErrorAction SilentlyContinue |
    Sort-Object -Property Version -Descending |
    Select-Object -First 1

$usePackagedActivation = $false
if ($env:CODEX_EXE) {
    $codexExe = [Environment]::ExpandEnvironmentVariables($env:CODEX_EXE)
} elseif ($package -and $package.InstallLocation) {
    $codexExe = Join-Path $package.InstallLocation "app\ChatGPT.exe"
    $usePackagedActivation = $true
} else {
    throw "The Codex Windows app could not be found. Install the Store/Appx version or set CODEX_EXE."
}

if (-not (Test-Path -LiteralPath $codexExe -PathType Leaf)) {
    throw "The Codex executable could not be found: $codexExe"
}

function Test-CompatibleNode {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return $false
    }

    try {
        & $Path -e "process.exit(typeof fetch === 'function' && typeof WebSocket === 'function' ? 0 : 1)" *> $null
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

# Search dynamic Codex runtimes first so version/hash directory changes do not break the launcher.
$nodeCandidates = @()
if ($env:CODEX_THEME_NODE) {
    $nodeCandidates += [Environment]::ExpandEnvironmentVariables($env:CODEX_THEME_NODE)
}

$runtimeRoot = Join-Path $env:LOCALAPPDATA "OpenAI\Codex\runtimes\cua_node"
if (Test-Path -LiteralPath $runtimeRoot -PathType Container) {
    $nodeCandidates += @(
        Get-ChildItem -LiteralPath $runtimeRoot -Filter "node.exe" -File -Recurse -ErrorAction SilentlyContinue |
            Sort-Object -Property LastWriteTime -Descending |
            Select-Object -ExpandProperty FullName
    )
}

# Keep compatibility with older Codex desktop builds.
$nodeCandidates += Join-Path $env:LOCALAPPDATA "OpenAI\Codex\bin\node.exe"

$pathNode = Get-Command node.exe -ErrorAction SilentlyContinue
if ($pathNode -and $pathNode.Source) {
    $nodeCandidates += $pathNode.Source
}

if ($package -and $package.InstallLocation) {
    $nodeCandidates += Join-Path $package.InstallLocation "app\resources\cua_node\bin\node.exe"
}

$nodePath = $null
$seenNodePaths = @{}
foreach ($candidate in $nodeCandidates) {
    if ([string]::IsNullOrWhiteSpace($candidate)) {
        continue
    }

    try {
        $normalizedCandidate = [System.IO.Path]::GetFullPath($candidate)
    } catch {
        continue
    }

    if ($seenNodePaths.ContainsKey($normalizedCandidate)) {
        continue
    }
    $seenNodePaths[$normalizedCandidate] = $true

    if (Test-CompatibleNode -Path $normalizedCandidate) {
        $nodePath = $normalizedCandidate
        break
    }
}

if (-not $nodePath) {
    throw "No compatible Node.js runtime was found. Codex runtime folders and Node.js on PATH were checked. Install Node.js 22 or newer, or set CODEX_THEME_NODE."
}

Write-Host "Using Node.js runtime: $nodePath"

function Start-PackagedCodex {
    param(
        [Parameter(Mandatory = $true)]$Package,
        [Parameter(Mandatory = $true)][string]$Arguments
    )

    $manifest = Get-AppxPackageManifest -Package $Package
    $application = @($manifest.Package.Applications.Application) |
        Where-Object { $_.Executable -and $_.Executable.Replace("/", "\").EndsWith("app\ChatGPT.exe") } |
        Select-Object -First 1

    if (-not $application) {
        $application = @($manifest.Package.Applications.Application) | Select-Object -First 1
    }
    if (-not $application -or -not $application.Id) {
        throw "The Codex Appx application identity could not be found."
    }

    $appUserModelId = "$($Package.PackageFamilyName)!$($application.Id)"

    if (-not ("CodexThemeActivation.ApplicationActivator" -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

namespace CodexThemeActivation {
    [Flags]
    public enum ActivateOptions {
        None = 0
    }

    [ComImport]
    [Guid("2e941141-7f97-4756-ba1d-9decde894a3d")]
    [InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IApplicationActivationManager {
        [PreserveSig]
        int ActivateApplication(
            [MarshalAs(UnmanagedType.LPWStr)] string appUserModelId,
            [MarshalAs(UnmanagedType.LPWStr)] string arguments,
            ActivateOptions options,
            out uint processId);

        [PreserveSig]
        int ActivateForFile(string appUserModelId, IntPtr itemArray, string verb, out uint processId);

        [PreserveSig]
        int ActivateForProtocol(string appUserModelId, IntPtr itemArray, out uint processId);
    }

    [ComImport]
    [Guid("45BA127D-10A8-46EA-8AB7-56EA9078943C")]
    class ApplicationActivationManager {
    }

    public static class ApplicationActivator {
        public static uint Activate(string appUserModelId, string arguments) {
            var manager = (IApplicationActivationManager)new ApplicationActivationManager();
            try {
                uint processId;
                int result = manager.ActivateApplication(
                    appUserModelId,
                    arguments,
                    ActivateOptions.None,
                    out processId);

                if (result < 0) {
                    Marshal.ThrowExceptionForHR(result);
                }
                return processId;
            } finally {
                Marshal.ReleaseComObject(manager);
            }
        }
    }
}
'@
    }

    return [CodexThemeActivation.ApplicationActivator]::Activate($appUserModelId, $Arguments)
}

$debugArguments = @(
    "--remote-debugging-port=$port",
    "--remote-allow-origins=http://127.0.0.1:$port"
)

if ($testProfile) {
    $testProfilePath = [System.IO.Path]::GetFullPath(
        [Environment]::ExpandEnvironmentVariables($testProfile)
    )
    $debugArguments += "--user-data-dir=`"$testProfilePath`""
}

if ($usePackagedActivation) {
    $launchedProcessId = Start-PackagedCodex -Package $package -Arguments ($debugArguments -join " ")
    Write-Host "Started packaged Codex process: $launchedProcessId"
} else {
    $process = Start-Process -FilePath $codexExe -ArgumentList $debugArguments -PassThru
    Write-Host "Started Codex process: $($process.Id)"
}

& $nodePath $injectorPath $imagePath $port
$result = $LASTEXITCODE
if ($result -ne 0) {
    exit $result
}

Write-Host "Codex anime background applied for this Windows session."
exit 0
