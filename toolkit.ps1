& {
    # =====================================================================
    #  Tech Toolkit
    #  Run as Administrator:   irm <link-to-this-file> | iex
    # =====================================================================

    # ----- Basic applications --------------------------------------------
    #  Url    = direct download link to the installer (.exe or .msi)
    #  Args   = silent-install switches (leave '' to show the normal installer)
    #  Sha256 = file fingerprint; if set, the file is checked before it runs
    #  An app with an empty Url shows as "not ready yet".
    $basicApps = @(
        @{ Name = 'Google Chrome'; Url = ''; Args = ''; Sha256 = '' }
        @{ Name = 'AnyDesk';       Url = ''; Args = ''; Sha256 = '' }
        @{ Name = 'VLC';           Url = ''; Args = ''; Sha256 = '' }
        @{ Name = 'WinRAR';        Url = ''; Args = ''; Sha256 = '' }
        @{ Name = 'Zoom';          Url = ''; Args = ''; Sha256 = '' }
        @{ Name = 'PDF Reader';    Url = ''; Args = ''; Sha256 = '' }
    )

    # ----- Checks ---------------------------------------------------------
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host 'Please run PowerShell as Administrator.' -ForegroundColor Red
        return
    }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    # ----- Helpers --------------------------------------------------------
    function Show-Header($title) {
        Clear-Host
        Write-Host "=========== $title ===========" -ForegroundColor Cyan
        Write-Host ''
    }

    function Wait-Enter {
        Write-Host ''
        Read-Host 'Press Enter to go back' | Out-Null
    }

    function Show-ComingSoon($title) {
        Show-Header $title
        Write-Host ' Coming soon...' -ForegroundColor Yellow
        Wait-Enter
    }

    # Download -> verify -> install -> delete. Returns a short result text.
    function Install-FromUrl($app) {
        Write-Host ''
        if (-not $app.Url) {
            Write-Host "Not ready yet: $($app.Name) (installer not added)" -ForegroundColor Yellow
            return 'Not ready yet'
        }

        $ext = [IO.Path]::GetExtension(([uri]$app.Url).AbsolutePath)
        if (-not $ext) { $ext = '.exe' }
        $file = Join-Path $env:TEMP ('TechToolkit_' + [guid]::NewGuid().ToString('N') + $ext)

        try {
            Write-Host ">>> Downloading $($app.Name)..." -ForegroundColor Cyan
            $ProgressPreference = 'SilentlyContinue'   # much faster downloads
            Invoke-WebRequest -Uri $app.Url -OutFile $file -UseBasicParsing

            if ($app.Sha256) {
                $hash = (Get-FileHash $file -Algorithm SHA256).Hash
                if ($hash -ne $app.Sha256) {
                    Write-Host "File check failed for $($app.Name). It was NOT run." -ForegroundColor Red
                    return 'FAILED (file check)'
                }
            }

            Write-Host ">>> Installing $($app.Name)..." -ForegroundColor Cyan
            if ($ext -eq '.msi') {
                $p = Start-Process msiexec.exe -ArgumentList "/i `"$file`" $($app.Args)" -Wait -PassThru
            } elseif ($app.Args) {
                $p = Start-Process $file -ArgumentList $app.Args -Wait -PassThru
            } else {
                $p = Start-Process $file -Wait -PassThru
            }

            if ($p.ExitCode -eq 0 -or $p.ExitCode -eq 3010) {
                Write-Host "OK: $($app.Name)" -ForegroundColor Green
                return 'OK'
            }
            Write-Host "FAILED: $($app.Name) (code $($p.ExitCode))" -ForegroundColor Red
            return "FAILED (code $($p.ExitCode))"
        }
        catch {
            Write-Host "FAILED: $($app.Name) - $($_.Exception.Message)" -ForegroundColor Red
            return 'FAILED'
        }
        finally {
            # Always delete the installer, even if something went wrong
            if (Test-Path $file) { Remove-Item $file -Force -ErrorAction SilentlyContinue }
        }
    }

    # Shows a numbered two-column list; lets you pick several (1,3,4), A = all, B = back
    function Show-AppMenu($title, $apps) {
        while ($true) {
            Show-Header $title
            for ($i = 0; $i -lt $apps.Count; $i += 2) {
                $line = ('{0,2}) {1}' -f ($i + 1), $apps[$i].Name).PadRight(32)
                if ($i + 1 -lt $apps.Count) {
                    $line += '{0,2}) {1}' -f ($i + 2), $apps[$i + 1].Name
                }
                Write-Host $line
            }
            Write-Host ''
            Write-Host ' A) Install all          B) Back' -ForegroundColor DarkGray
            Write-Host ''
            $choice = "$(Read-Host 'Choose (example: 1,3,4)')".Trim()

            if ($choice -match '^[Bb]$') { return }

            if ($choice -match '^[Aa]$') {
                $selected = $apps
            } else {
                $selected = @()
                foreach ($part in ($choice -split '[,\s]+')) {
                    $n = 0
                    if ([int]::TryParse($part, [ref]$n) -and $n -ge 1 -and $n -le $apps.Count) {
                        $selected += $apps[$n - 1]
                    }
                }
            }

            if ($selected.Count -eq 0) {
                Write-Host 'Invalid choice.' -ForegroundColor Red
                Start-Sleep -Seconds 1
                continue
            }

            $results = foreach ($app in $selected) {
                [pscustomobject]@{ Program = $app.Name; Result = (Install-FromUrl $app) }
            }

            Write-Host ''
            Write-Host '=========== Summary ===========' -ForegroundColor Cyan
            $results | Format-Table -AutoSize | Out-Host
            Wait-Enter
        }
    }

    # ----- Main menu ------------------------------------------------------
    while ($true) {
        Show-Header 'Tech Toolkit'
        Write-Host ' 1) Run commands'
        Write-Host ' 2) Download basic applications'
        Write-Host ' 3) Download advanced applications'
        Write-Host ''
        Write-Host ' Q) Quit' -ForegroundColor DarkGray
        Write-Host ''
        $choice = "$(Read-Host 'Choose')".Trim()

        switch -Regex ($choice) {
            '^1$'    { Show-ComingSoon 'Run commands' }
            '^2$'    { Show-AppMenu 'Basic applications' $basicApps }
            '^3$'    { Show-ComingSoon 'Advanced applications' }
            '^[Qq]$' { return }
            default  { Write-Host 'Invalid choice.' -ForegroundColor Red; Start-Sleep -Seconds 1 }
        }
    }
}
