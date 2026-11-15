# Installs cttt from the GitHub releases of cihandeniz/ctt, or uninstalls it.
#
#   install.ps1               the latest release
#   install.ps1 <version>     release v<version>, e.g. 0.0.0
#   install.ps1 uninstall     removes it
#
# CTT_INSTALL_DIR picks the folder, %LOCALAPPDATA%\Programs\cttt by default,
# kept on the user's PATH. When the GitHub CLI is logged in, it downloads the
# release, as a private repository needs.
param([string]$Version)
$ErrorActionPreference = 'Stop'

$Repo = 'cihandeniz/ctt'
$Dir = if ($env:CTT_INSTALL_DIR) { $env:CTT_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\cttt' }
$Paths = @([Environment]::GetEnvironmentVariable('Path', 'User') -split ';' | Where-Object { $_ })

if ($Version -eq 'uninstall') {
    $Exe = Join-Path $Dir 'cttt.exe'
    if (Test-Path $Exe) {
        Remove-Item $Exe -Force
        Write-Host "removed $Exe"
    } else {
        Write-Host "no cttt in $Dir"
    }
    [Environment]::SetEnvironmentVariable('Path', (($Paths | Where-Object { $_ -ne $Dir }) -join ';'), 'User')
    return
}

$Arch = switch ($env:PROCESSOR_ARCHITECTURE) {
    'AMD64' { 'x86_64' }
    'ARM64' { 'arm64' }
    default { throw "no release for $env:PROCESSOR_ARCHITECTURE" }
}
$Platform = "windows-$Arch"
$Tag = if ($Version) { "v$Version" } else { '' }

# Whether the GitHub CLI is there and logged in; its stderr must not stop the
# script, as Windows PowerShell turns it into errors.
function Test-Gh {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { return $false }
    $ErrorActionPreference = 'Continue'
    gh auth status *> $null

    return $LASTEXITCODE -eq 0
}

$Tmp = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid())
New-Item -ItemType Directory $Tmp | Out-Null
try {
    if (Test-Gh) {
        $GhArgs = @('release', 'download')
        if ($Tag) { $GhArgs += $Tag }
        gh @GhArgs -R $Repo -D $Tmp -p "cttt-*-$Platform.zip" -p SHA256SUMS
        if ($LASTEXITCODE -ne 0) { throw "gh couldn't download the release" }
    } else {
        if (-not $Tag) {
            try {
                $Tag = (Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest").tag_name
            } catch {
                throw "no release found; while the repository is private, log in with 'gh auth login'"
            }
        }
        $Base = "https://github.com/$Repo/releases/download/$Tag"
        $Name = "cttt-$($Tag.TrimStart('v'))-$Platform.zip"
        Invoke-WebRequest "$Base/$Name" -OutFile (Join-Path $Tmp $Name) -UseBasicParsing
        Invoke-WebRequest "$Base/SHA256SUMS" -OutFile (Join-Path $Tmp 'SHA256SUMS') -UseBasicParsing
    }

    $Archive = Get-ChildItem $Tmp -Filter "cttt-*-$Platform.zip" | Select-Object -First 1
    $Hash = (Get-FileHash $Archive.FullName -Algorithm SHA256).Hash.ToLower()
    $Line = Get-Content (Join-Path $Tmp 'SHA256SUMS') | Where-Object { $_ -match " $([regex]::Escape($Archive.Name))$" }
    if (-not $Line -or $Line.Split(' ')[0] -ne $Hash) { throw "$($Archive.Name) doesn't match SHA256SUMS" }

    Expand-Archive $Archive.FullName -DestinationPath (Join-Path $Tmp 'out')
    New-Item -ItemType Directory $Dir -Force | Out-Null
    Copy-Item (Join-Path $Tmp 'out\cttt.exe') $Dir -Force
    Write-Host "installed $Dir\cttt.exe, $($Archive.BaseName)"

    if ($Paths -notcontains $Dir) {
        [Environment]::SetEnvironmentVariable('Path', (($Paths + $Dir) -join ';'), 'User')
        Write-Host "added $Dir to PATH; open a new terminal to run cttt"
    }
} finally {
    Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
}
