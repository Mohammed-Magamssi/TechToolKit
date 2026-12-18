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

    # Bug reports go to a Google Form (answers collect in your Google Sheet).
    #  FormUrl = the form's .../formResponse link; the Field* values are its entry.NNN ids.
    #  While FormUrl is empty, reports are only saved on the PC and copied to the clipboard.
    $bugForm = @{
        FormUrl        = ''
        FieldProblem   = ''
        FieldSystem    = ''
        FieldActivity  = ''
    }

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

    # 5) Commands
    #  Group   = section heading in the list
    #  Name    = short title in the list
    #  Shell   = 'ps' (PowerShell) or 'cmd' (classic Windows command)
    #  Command = exactly what runs (and what is shown before running)
    #  Desc    = up to 3 short lines
    $commands = @(
        # ---- RAM ----
        @{ Group = 'RAM'; Name = 'Memory test (restart)'; Shell = 'cmd'
           Command = 'mdsched.exe'
           Desc = @('Opens the Windows Memory Diagnostic tool.',
                    'It asks to restart now or on the next boot, then tests the RAM',
                    'before Windows starts. Results show after logging in again.') }
        @{ Group = 'RAM'; Name = 'RAM modules info'; Shell = 'ps'
           Command = 'Get-CimInstance Win32_PhysicalMemory | Select-Object Manufacturer, Capacity, Speed, ConfiguredClockSpeed'
           Desc = @('Lists every installed RAM stick: maker, size (in bytes) and speed.',
                    'Useful before an upgrade or to check that all sticks are detected.') }
        @{ Group = 'RAM'; Name = 'Top RAM users'; Shell = 'ps'
           Command = 'Get-Process | Sort-Object WorkingSet -Descending | Select-Object -First 10 Name, WorkingSet'
           Desc = @('Shows the 10 programs using the most RAM right now (in bytes).') }

        # ---- Disk ----
        @{ Group = 'Disk'; Name = 'Disk health (SMART)'; Shell = 'ps'
           Command = 'Get-PhysicalDisk | Get-StorageReliabilityCounter'
           Desc = @('Reads the disk health counters: temperature, read/write errors,',
                    'wear level and power-on hours. Some disks report only part of it.') }
        @{ Group = 'Disk'; Name = 'Disk model & status'; Shell = 'ps'
           Command = 'Get-CimInstance Win32_DiskDrive | Select-Object Model, Status'
           Desc = @('Shows each disk model and its general status.',
                    '"OK" means Windows sees no problem with it.') }
        @{ Group = 'Disk'; Name = 'Drive space'; Shell = 'ps'
           Command = 'Get-Volume'
           Desc = @('Shows the total size and free space of every drive.') }
        @{ Group = 'Disk'; Name = 'Scan C: (PowerShell)'; Shell = 'ps'
           Command = 'Repair-Volume -DriveLetter C -Scan'
           Desc = @('Scans drive C: for file system errors. Scan only, nothing is fixed.',
                    '"NoErrorsFound" means the drive is clean.') }
        @{ Group = 'Disk'; Name = 'Check disk C: (chkdsk)'; Shell = 'cmd'
           Command = 'chkdsk C: /scan'
           Desc = @('Classic check of drive C: for file system errors, while Windows runs.',
                    'Scan only, nothing is fixed. Can take a few minutes.') }

        # ---- Windows ----
        @{ Group = 'Windows'; Name = 'DISM quick check'; Shell = 'cmd'
           Command = 'DISM /Online /Cleanup-Image /CheckHealth'
           Desc = @('Quickly checks whether the Windows image was already marked as damaged.',
                    'Takes seconds and changes nothing.') }
        @{ Group = 'Windows'; Name = 'DISM deep scan'; Shell = 'cmd'
           Command = 'DISM /Online /Cleanup-Image /ScanHealth'
           Desc = @('Deep scan of the Windows image for damage. Changes nothing.',
                    'Can take 5-15 minutes.') }
        @{ Group = 'Windows'; Name = 'System file check (SFC)'; Shell = 'cmd'
           Command = 'sfc /scannow'
           Desc = @('Checks all protected Windows system files and REPAIRS damaged ones',
                    'automatically from a local backup. Takes 5-15 minutes.') }
        @{ Group = 'Windows'; Name = 'Recent system errors'; Shell = 'ps'
           Command = "Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2; StartTime=(Get-Date).AddDays(-3)} | Select-Object -First 30 TimeCreated, Id, ProviderName, Message"
           Desc = @('Shows up to 30 critical and error events from the last 3 days.',
                    'Good starting point for crashes, freezes and sudden restarts.') }
        @{ Group = 'Windows'; Name = 'Stopped auto services'; Shell = 'ps'
           Command = "Get-Service | Where-Object { `$_.StartType -eq 'Automatic' -and `$_.Status -ne 'Running' }"
           Desc = @('Lists services set to start automatically that are not running.',
                    'A few stopped ones are normal; look for ones related to the problem.') }
        @{ Group = 'Windows'; Name = 'Problem devices'; Shell = 'ps'
           Command = 'Get-CimInstance Win32_PnPEntity | Where-Object { $_.ConfigManagerErrorCode -ne 0 } | Select-Object Name, ConfigManagerErrorCode'
           Desc = @('Lists devices with a problem (like a yellow mark in Device Manager),',
                    'usually a missing or broken driver. Empty result = all good.') }
        @{ Group = 'Windows'; Name = 'Defender status'; Shell = 'ps'
           Command = 'Get-MpComputerStatus'
           Desc = @('Shows whether Windows Defender is on, and when its virus',
                    'definitions and last scans were done.') }
        @{ Group = 'Windows'; Name = 'Defender quick scan'; Shell = 'ps'
           Command = 'Start-MpScan -ScanType QuickScan'
           Desc = @('Runs a Windows Defender quick virus scan. Takes a few minutes',
                    'with no progress bar. Threats found show up in Windows Security.') }
    )

    # ----- Checks ---------------------------------------------------------
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host 'Please run PowerShell as Administrator.' -ForegroundColor Red
        return
    }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    # What happened in this run (installs, commands, errors). Added to bug reports.
    $activity = New-Object System.Collections.Generic.List[string]
    function Add-Activity($text) { $activity.Add(('{0:HH:mm}  {1}' -f (Get-Date), $text)) }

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
            Add-Activity "Error in $($app.Name): $($_.Exception.Message)"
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
                $result = Install-FromUrl $app
                Add-Activity "Install $($app.Name): $result"
                [pscustomobject]@{ Program = $app.Name; Result = $result }
            }

            Write-Host ''
            Write-Host '=========== Summary ===========' -ForegroundColor Cyan
            $results | Format-Table -AutoSize | Out-Host
            Wait-Enter
        }
    }

    # Shows one command: the command itself, what it does, then Run / Back
    function Show-CommandDetail($cmd) {
        Show-Header $cmd.Name
        Write-Host ' Command:' -ForegroundColor DarkGray
        Write-Host "   $($cmd.Command)" -ForegroundColor Yellow
        Write-Host ''
        Write-Host ' What it does:' -ForegroundColor DarkGray
        foreach ($line in $cmd.Desc) { Write-Host "   $line" }
        Write-Host ''
        Write-Host ' 1) Run          B) Back' -ForegroundColor DarkGray
        Write-Host ''
        while ($true) {
            $choice = "$(Read-Host 'Choose')".Trim()
            if ($choice -match '^[Bb]$') { return }
            if ($choice -eq '1') { break }
            Write-Host 'Invalid choice.' -ForegroundColor Red
        }

        Write-Host ''
        Write-Host ">>> Running: $($cmd.Name)..." -ForegroundColor Cyan
        Write-Host ''
        try {
            if ($cmd.Shell -eq 'cmd') {
                # Runs straight in this window so its own progress/output shows correctly
                $p = Start-Process cmd.exe -ArgumentList "/c $($cmd.Command)" -NoNewWindow -Wait -PassThru
                $ok = ($p.ExitCode -eq 0)
            } else {
                & ([scriptblock]::Create($cmd.Command)) | Out-Host
                $ok = $true
            }
            Write-Host ''
            if ($ok) { Write-Host 'Done.' -ForegroundColor Green; Add-Activity "Command $($cmd.Name): Done" }
            else     { Write-Host "Finished with code $($p.ExitCode)." -ForegroundColor Yellow; Add-Activity "Command $($cmd.Name): code $($p.ExitCode)" }
        }
        catch {
            Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
            Add-Activity "Command $($cmd.Name): Error: $($_.Exception.Message)"
        }
        Wait-Enter
    }

    # Numbered list of commands grouped under headings; pick one number, B = back
    function Show-CommandMenu($title, $list) {
        while ($true) {
            Show-Header $title
            $group = $null
            for ($i = 0; $i -lt $list.Count; $i++) {
                if ($list[$i].Group -ne $group) {
                    $group = $list[$i].Group
                    if ($i -gt 0) { Write-Host '' }
                    Write-Host " [$group]" -ForegroundColor Cyan
                    $col = 0
                }
                $item = '{0,3}) {1}' -f ($i + 1), $list[$i].Name
                if ($col -eq 0) {
                    $row = $item.PadRight(34)
                    $col = 1
                    $last = ($i + 1 -ge $list.Count) -or ($list[$i + 1].Group -ne $group)
                    if ($last) { Write-Host $row }
                } else {
                    Write-Host ($row + $item)
                    $col = 0
                }
            }
            Write-Host ''
            Write-Host ' B) Back' -ForegroundColor DarkGray
            Write-Host ''
            $choice = "$(Read-Host 'Choose a number')".Trim()

            if ($choice -match '^[Bb]$') { return }
            $n = 0
            if ([int]::TryParse($choice, [ref]$n) -and $n -ge 1 -and $n -le $list.Count) {
                Show-CommandDetail $list[$n - 1]
            } else {
                Write-Host 'Invalid choice.' -ForegroundColor Red
                Start-Sleep -Seconds 1
            }
        }
    }

    # Report bug: you describe the problem, the toolkit adds system info and what
    # happened in this run, and sends it to the Google Form (copy kept on the PC if it cannot send).
    function Show-ReportBug {
        Show-Header 'Report bug'
        Write-Host ' Describe the problem: what you did, what you expected, what happened.'
        Write-Host ' Any language is fine. Press Enter on an empty line to finish.'
        Write-Host ' (Empty right away = back)' -ForegroundColor DarkGray
        Write-Host ''
        $lines = @()
        while ($true) {
            $line = Read-Host '>'
            if (-not $line) { break }
            $lines += $line
        }
        if ($lines.Count -eq 0) { return }
        $text = $lines -join "`n"

        # System info (no user name or computer name)
        $info = @()
        try {
            $os = Get-CimInstance Win32_OperatingSystem
            $pc = Get-CimInstance Win32_ComputerSystem
            $info += "Windows: $($os.Caption) $($os.Version) ($($os.OSArchitecture))"
            $info += "PC: $($pc.Manufacturer) $($pc.Model)"
        } catch { $info += 'Windows: (could not read)' }
        $info += "PowerShell: $($PSVersionTable.PSVersion)"
        $info += 'Time: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm')

        $recent = @($activity | Select-Object -Last 20)
        if ($recent.Count -eq 0) { $recent = @('(nothing yet)') }

        $body = "## Problem`n$text`n`n## System`n" + ($info -join "`n") +
                "`n`n## What happened in this run`n" + '```' + "`n" + ($recent -join "`n") + "`n" + '```'

        # 1) Local copy, so nothing is lost even without internet or GitHub
        $saved = $null
        try {
            $dir = Join-Path $env:ProgramData 'TechToolkit\BugReports'
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            $saved = Join-Path $dir ('bug-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.txt')
            Set-Content -Path $saved -Value $body -Encoding UTF8
        } catch { $saved = $null }

        # 2) Clipboard, as a backup if sending fails
        try { Set-Clipboard -Value $body } catch { }

        # 3) Send to the Google Form (no sign-in needed)
        Write-Host ''
        $sent = $false
        if ($bugForm.FormUrl) {
            $fields = [ordered]@{
                $bugForm.FieldProblem  = $text
                $bugForm.FieldSystem   = ($info -join "`n")
                $bugForm.FieldActivity = ($recent -join "`n")
            }
            $pairs = foreach ($k in $fields.Keys) {
                [uri]::EscapeDataString($k) + '=' + [uri]::EscapeDataString([string]$fields[$k])
            }
            try {
                Write-Host ' Sending...' -ForegroundColor Cyan
                Invoke-WebRequest -Uri $bugForm.FormUrl -Method Post -Body ($pairs -join '&') `
                    -ContentType 'application/x-www-form-urlencoded; charset=utf-8' -UseBasicParsing | Out-Null
                $sent = $true
            } catch { }
        }

        if ($sent) {
            Write-Host ' Sent. Thank you!' -ForegroundColor Green
            # Already delivered, so do not leave a copy on this PC
            if ($saved) { Remove-Item $saved -Force -ErrorAction SilentlyContinue; $saved = $null }
        } elseif ($bugForm.FormUrl) {
            Write-Host ' Could not send (no internet?). The report is in the clipboard,' -ForegroundColor Yellow
            Write-Host ' you can paste it somewhere and send it later.' -ForegroundColor Yellow
        } else {
            Write-Host ' Sending is not set up yet. The report is in the clipboard.' -ForegroundColor Yellow
        }
        if ($saved) { Write-Host " A copy was saved here: $saved" -ForegroundColor DarkGray }
        Add-Activity 'Bug report written'
        Wait-Enter
    }

    # ----- Main menu ------------------------------------------------------
    while ($true) {
        Show-Header 'Tech Toolkit'
        Write-Host ' 1) Basic applications'
        Write-Host ' 2) Advanced applications'
        Write-Host ' 3) Driver support tools'
        Write-Host ' 4) Office'
        Write-Host ' 5) Run commands'
        Write-Host ' 6) Report bug'
        Write-Host ''
        Write-Host ' Q) Quit' -ForegroundColor DarkGray
        Write-Host ''
        $choice = "$(Read-Host 'Choose')".Trim()

        switch -Regex ($choice) {
            '^1$'    { Show-AppMenu 'Basic applications' $basicApps }
            '^2$'    { Show-AppMenu 'Advanced applications' $advancedApps }
            '^3$'    { Show-AppMenu 'Driver support tools' $driverApps }
            '^4$'    { Show-AppMenu 'Office' $officeApps }
            '^5$'    { Show-CommandMenu 'Run commands' $commands }
            '^6$'    { Show-ReportBug }
            '^[Qq]$' { return }
            default  { Write-Host 'Invalid choice.' -ForegroundColor Red; Start-Sleep -Seconds 1 }
        }
    }
}
