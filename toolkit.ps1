& {
    # =====================================================================
    #  Tech Toolkit
    #  Run as Administrator:   irm <link-to-this-file> | iex
    # =====================================================================

    # ----- Program lists --------------------------------------------------
    #  Url    = direct download link to the installer (.exe or .msi)
    #  Args   = silent-install switches (leave '' to show the normal installer)
    #  Sha256 = file fingerprint; if set, the file is checked before it runs
    #  An app with an empty Url shows as "not ready yet".
    $repo = 'https://raw.githubusercontent.com/Mohammed-Magamssi/TechToolKit/main/apps'

    # 1) Basic applications  (folder: apps/basic)
    $basicApps = @(
        @{ Name = 'Google Chrome'; Url = "$repo/basic/Chrome/ChromeSetup.exe"
           Args = '/silent /install'
           Sha256 = '2cfb75f4a67cb4e321dfb0e94bfa19b0b7208cfb9fed7dfd86604bc06c12ba7f' }
        @{ Name = 'AnyDesk';       Url = "$repo/basic/AnyDesk/AnyDesk.exe"
           Args = '--install "C:\Program Files (x86)\AnyDesk" --start-with-win --create-shortcuts --create-desktop-icon --silent'
           Sha256 = 'd491cba96d705dc81d5fdf190d83c1b7409337e12c81a611339b5a0276b14528' }
        @{ Name = 'VLC';           Url = "$repo/basic/VLC/vlc-3.0.24-win64.exe"
           Args = '/L=1033 /S'
           Sha256 = 'd711e1e1fe52052748c39080c7dce63f6b7e4c315efedf1774a3f1957b782ff3' }
        @{ Name = 'WinRAR';        Url = "$repo/basic/WinRAR/winrar-x64-600.exe"
           Args = '/S'
           Sha256 = '702676c3e5471ffb649daf7306b89c8a87936aba3654e262789fc1d3b6653afd' }
        @{ Name = 'Zoom';          Url = "$repo/basic/Zoom/ZoomInstaller.exe"
           Args = '/silent'
           Sha256 = '02a6d6c34b332fedbcd0efad99d36e7c5570932bfaff575f95443f38cbdb31d8' }
        @{ Name = 'PDF Reader';    Url = "$repo/basic/PDF-Reader/Reader_en_install.exe"
           Args = ''   # Adobe's small online installer has no reliable silent mode
           Sha256 = 'd5d81c218bccee321094b404826470e356680a27364f0d9e4d854bdc747e6577' }
    )

    # 2) Advanced applications  (folder: apps/advanced)
    $advancedApps = @(
        @{ Name = 'WhatsApp';      Url = "$repo/advanced/WhatsApp/WhatsAppInstaller.exe"
           Args = ''   # Microsoft Store installer: opens its own window
           Sha256 = '8913ad27d23b35c7bb49e5488e78023d3434edf994a11f60116a956223c50231' }
        @{ Name = 'SignAndVerify'; Url = "$repo/advanced/SignAndVerify/SignVerifySetup.msi"
           Args = '/qn /norestart'
           Sha256 = 'bc2a069bc7b3907a78f9f13a2afa1b3dec6df2538dab82f0bce00c6efadd5520' }
    )

    # 3) Driver support tools  (folder: apps/drivers)
    $driverApps = @(
        @{ Name = 'HP';     Url = ''; Args = ''; Sha256 = '' }
        @{ Name = 'Dell';   Url = ''; Args = ''; Sha256 = '' }
        @{ Name = 'Lenovo'; Url = ''; Args = ''; Sha256 = '' }
        @{ Name = 'ASUS';   Url = ''; Args = ''; Sha256 = '' }
    )

    # 4) Office  (folder: apps/office)
    $officeApps = @(
        #  Office installers download Office from Microsoft and show their own progress window.
        @{ Name = 'Microsoft Office 2021'; Url = "$repo/office/Office-2021/Office2021Setup.exe"
           Args = ''
           Sha256 = '5cec3ef451be08bdb72dc23b653a2bd7d4176a8027d93cf6b3b2cb19227402c4' }
        @{ Name = 'Microsoft Office 2024'; Url = "$repo/office/Office-2024/Office2024Setup.exe"
           Args = ''
           Sha256 = '5c361cab52b9eb62b86e8f8db4dc64f7e97233ad6647eb39915432d5a986417e' }
        @{ Name = 'Microsoft Office 365';  Url = "$repo/office/Office-365/OfficeSetup.exe"
           Args = ''
           Sha256 = 'c085ef668cdedfc37a70664e345506ebba0a87ccb8c1e866e39c533b9f6216a7' }
        @{ Name = 'OnlyOffice';            Url = "$repo/office/OnlyOffice/ONLYOFFICEDesktopInstaller.exe"
           Args = ''
           Sha256 = 'd9e0d2295c976371a5b07be66c9b6814c7440a87d104fa7430583aa61fb2e59d' }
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
        Write-Host ' 1) Basic applications'
        Write-Host ' 2) Advanced applications'
        Write-Host ' 3) Driver support tools'
        Write-Host ' 4) Office'
        Write-Host ' 5) Run commands'
        Write-Host ''
        Write-Host ' Q) Quit' -ForegroundColor DarkGray
        Write-Host ''
        $choice = "$(Read-Host 'Choose')".Trim()

        switch -Regex ($choice) {
            '^1$'    { Show-AppMenu 'Basic applications' $basicApps }
            '^2$'    { Show-AppMenu 'Advanced applications' $advancedApps }
            '^3$'    { Show-AppMenu 'Driver support tools' $driverApps }
            '^4$'    { Show-AppMenu 'Office' $officeApps }
            '^5$'    { Show-ComingSoon 'Run commands' }
            '^[Qq]$' { return }
            default  { Write-Host 'Invalid choice.' -ForegroundColor Red; Start-Sleep -Seconds 1 }
        }
    }
}
