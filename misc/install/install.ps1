# Installs cttt from the GitHub releases of mouseless/ctt, or uninstalls it.
#
#   install.ps1               the latest release
#   install.ps1 <version>     release v<version>, e.g. 0.0.0
#   install.ps1 uninstall     removes it
#
# CTT_INSTALL_DIR picks the folder, %LOCALAPPDATA%\Programs\cttt by default,
# kept on the user's PATH.
param([string]$Version)

# A scope of its own, so 'irm ... | iex' leaves the user's session as it was.
& {
    $ErrorActionPreference = 'Stop'

    $Repo = 'mouseless/ctt'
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
    $Release = if ($Version) { "download/v$Version" } else { 'latest/download' }
    $Url = "https://github.com/$Repo/releases/$Release"

    $Tmp = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid())
    New-Item -ItemType Directory $Tmp | Out-Null
    try {
        $Sums = Join-Path $Tmp 'SHA256SUMS'
        Invoke-WebRequest "$Url/SHA256SUMS" -OutFile $Sums -UseBasicParsing
        $Line = Get-Content $Sums | Where-Object { $_ -match "cttt-\S+-$Platform\.zip$" }
        if (-not $Line) { throw "the release has no build for $Platform" }

        $Hash, $Name = -split $Line
        $Archive = Join-Path $Tmp $Name
        Invoke-WebRequest "$Url/$Name" -OutFile $Archive -UseBasicParsing
        if ((Get-FileHash $Archive -Algorithm SHA256).Hash -ne $Hash) { throw "$Name doesn't match SHA256SUMS" }

        Expand-Archive $Archive -DestinationPath (Join-Path $Tmp 'out')
        New-Item -ItemType Directory $Dir -Force | Out-Null
        Copy-Item (Join-Path $Tmp 'out\cttt.exe') $Dir -Force
        Write-Host "installed $Dir\cttt.exe, $($Name -replace '\.zip$')"

        if ($Paths -notcontains $Dir) {
            [Environment]::SetEnvironmentVariable('Path', (($Paths + $Dir) -join ';'), 'User')
            Write-Host "added $Dir to PATH; open a new terminal to run cttt"
        }
    } finally {
        Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
