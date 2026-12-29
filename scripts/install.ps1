# Installs gloamy on Windows. In PowerShell:
#
#   irm https://gloamy.antinet.co/install.ps1 | iex
#
# It downloads the latest release, checks it, and puts it in
# %LOCALAPPDATA%\Programs\gloamy. It does not need an administrator.
# Run it again to update.
#
# Settings:
#   $env:GLOAMY_VERSION = '1.0.0'       install one version instead of the latest
#   $env:GLOAMY_INSTALL_DIR = 'C:\...'  install somewhere else
#   $env:GLOAMY_NO_MODIFY_PATH = '1'    leave your PATH alone

# A function, so this never closes the window or changes the user's session.
function Install-Gloamy {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    if (-not [Environment]::Is64BitOperatingSystem) { throw 'gloamy needs 64-bit Windows.' }

    $repo = 'https://github.com/antinet-ai/gloamy'
    $file = 'gloamy-x86_64-pc-windows-msvc.zip'
    if ($env:GLOAMY_VERSION) { $from = "$repo/releases/download/v$($env:GLOAMY_VERSION.TrimStart('v'))" }
    else { $from = "$repo/releases/latest/download" }
    if ($env:GLOAMY_INSTALL_DIR) { $dir = $env:GLOAMY_INSTALL_DIR }
    else { $dir = Join-Path $env:LOCALAPPDATA 'Programs\gloamy' }

    $tmp = Join-Path ([IO.Path]::GetTempPath()) "gloamy-$([Guid]::NewGuid())"
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        Write-Host 'Downloading gloamy for Windows'
        Invoke-WebRequest -UseBasicParsing "$from/$file" -OutFile "$tmp\$file"
        Invoke-WebRequest -UseBasicParsing "$from/SHA256SUMS" -OutFile "$tmp\SHA256SUMS"
        $expected = Get-Content "$tmp\SHA256SUMS" | Where-Object { ($_ -split '\s+')[1] -eq $file } | ForEach-Object { ($_ -split '\s+')[0] }
        if (-not $expected) { throw "The release has no checksum for $file." }
        if ((Get-FileHash "$tmp\$file" -Algorithm SHA256).Hash -ne $expected) {
            throw 'The download does not match its checksum, so nothing was installed.'
        }

        Expand-Archive "$tmp\$file" -DestinationPath "$tmp\out"
        # Try it before replacing anything.
        $version = & "$tmp\out\gloamy.exe" --version
        if ($LASTEXITCODE -ne 0) { throw 'gloamy does not run on this system, so nothing was installed.' }

        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $exe = Join-Path $dir 'gloamy.exe'
        $old = "$exe.old"
        $updating = Test-Path $exe
        if (Test-Path $old) { Remove-Item $old -Force -ErrorAction SilentlyContinue }
        # Windows cannot overwrite a running program, but it can rename one.
        if ($updating) { Move-Item $exe $old -Force }
        try { Copy-Item "$tmp\out\gloamy.exe" $exe }
        catch {
            if ($updating) { Move-Item $old $exe -Force }
            throw
        }
        if ($updating) { Remove-Item $old -Force -ErrorAction SilentlyContinue }
        Write-Host "Installed $version in $dir"

        if (-not $env:GLOAMY_NO_MODIFY_PATH) {
            # Read PATH unexpanded, so entries such as %USERPROFILE% survive.
            $key = Get-Item 'HKCU:\Environment'
            $path = [string]$key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
            if (($path -split ';') -notcontains $dir) {
                $new = (@($path.TrimEnd(';'), $dir) | Where-Object { $_ }) -join ';'
                Set-ItemProperty 'HKCU:\Environment' -Name Path -Value $new -Type ExpandString
                # Setting any variable this way tells Windows that PATH changed.
                [Environment]::SetEnvironmentVariable('GLOAMY_INSTALLER', $null, 'User')
                Write-Host "Added $dir to your PATH"
            }
        }
        if (($env:Path -split ';') -notcontains $dir) { $env:Path = "$dir;$env:Path" }

        Write-Host ''
        if ($updating) { Write-Host 'If gloamy runs in the background, restart it: gloamy service stop; gloamy service start' }
        else { Write-Host 'Set it up: gloamy onboard --interactive' }
    }
    finally {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Install-Gloamy
