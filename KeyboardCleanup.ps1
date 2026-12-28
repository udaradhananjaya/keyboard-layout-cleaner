# Windows PowerShell 5.1 | Current account only
$ErrorActionPreference = 'Stop'
$us = '0409:00000409'
$writing = $false

function Get-LayoutLabel([string]$tip) {
    switch ($tip) {
        '0409:00000409' { return 'English (US) - US' }
        '0409:00020409' { return 'United States-International' }
        '045B:0000045B' { return 'Sinhala' }
        '045B:0001045B' { return 'Sinhala - Wij 9' }
    }
    if ($tip -match ':([A-F0-9]{8})$') {
        $path = 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts\' + $Matches[1]
        $name = Get-ItemPropertyValue -LiteralPath $path -Name 'Layout Text' -ErrorAction SilentlyContinue
        if ($name) { return $name }
    }
    if ($tip -match '^045B:') { return 'Sinhala input method' }
    return 'Input method'
}

function Test-SinhalaInput([string]$tip, [string]$label) {
    # Sinhala keyboard IDs, including custom layouts under other languages.
    if ($tip -match '^[A-F0-9]{4}:[A-F0-9]{4}045B$') { return $true }
    if ($label -match 'Sinhala|Helakuru') { return $true }
    # Preserve Sinhala IMEs and custom registrations. A standard foreign
    # keyboard assigned under Sinhala is still a foreign keyboard.
    if ($tip -match '^045B:') {
        if ($tip -match '^045B:0[0-9A-F]{7}$' -and $label -ne 'Sinhala input method') { return $false }
        return $true
    }
    return $false
}

function Show-Layouts($list) {
    foreach ($lang in $list) {
        if ($lang.InputMethodTips.Count -eq 0) {
            Write-Host ('  {0,-10} (no keyboard)' -f $lang.LanguageTag)
        }
        foreach ($tip in $lang.InputMethodTips) {
            Write-Host ('  {0,-10} {1}  [{2}]' -f $lang.LanguageTag, (Get-LayoutLabel $tip), $tip)
        }
    }
}

function Get-ConfigurationKey($list) {
    $keys = foreach ($lang in $list) {
        $lang.LanguageTag + '=' + (@($lang.InputMethodTips | Sort-Object) -join ',')
    }
    return ($keys -join '|')
}

try {
    Write-Host 'KEYBOARD CLEANUP  /  Current Windows account' -ForegroundColor Cyan
    Write-Host ('User: {0}   |   Effective PowerShell policy: {1}' -f $env:USERNAME, (Get-ExecutionPolicy))
    Write-Host 'Keep US English and existing Sinhala inputs. Remove empty language entries.'
    Write-Host ''
    $list = Get-WinUserLanguageList
    if ($null -eq $list) { throw 'Windows did not return a language list.' }
    $before = Get-ConfigurationKey $list
    Write-Host 'CURRENT SETTINGS' -ForegroundColor Cyan
    Show-Layouts $list
    Write-Host ''
    Write-Host 'PROPOSED CHANGES' -ForegroundColor Cyan
    $removed = 0
    $added = 0
    $empty = 0
    $sinhala = 0
    $english = $null
    foreach ($lang in $list) {
        if ($lang.LanguageTag -eq 'en-US') { $english = $lang }
        foreach ($tip in @($lang.InputMethodTips)) {
            $label = Get-LayoutLabel $tip
            $line = '{0,-10} {1}  [{2}]' -f $lang.LanguageTag, $label, $tip
            if ($tip -eq $us -and $lang.LanguageTag -eq 'en-US') {
                Write-Host ('  KEEP    ' + $line) -ForegroundColor Green
            } elseif (Test-SinhalaInput $tip $label) {
                $sinhala++
                Write-Host ('  KEEP    ' + $line) -ForegroundColor Green
            } else {
                [void]$lang.InputMethodTips.Remove($tip)
                $removed++
                Write-Host ('  REMOVE  ' + $line) -ForegroundColor Yellow
            }
        }
    }
    if ($null -eq $english) {
        $newUS = New-WinUserLanguageList -Language 'en-US'
        $english = $newUS[0]
        $english.InputMethodTips.Clear()
        [void]$list.Add($english)
        Write-Host '  ADD     en-US language' -ForegroundColor Green
    }
    if ($english.InputMethodTips -notcontains $us) {
        [void]$english.InputMethodTips.Add($us)
        $added++
        Write-Host '  ADD     en-US      English (US) - US  [0409:00000409]' -ForegroundColor Green
    }
    for ($i = $list.Count - 1; $i -ge 0; $i--) {
        if ($list[$i].InputMethodTips.Count -eq 0) {
            Write-Host ('  REMOVE  Empty preferred language: ' + $list[$i].LanguageTag) -ForegroundColor Yellow
            $list.RemoveAt($i)
            $empty++
        }
    }
    $expected = Get-ConfigurationKey $list
    Write-Host ''
    Write-Host ('Keyboards to add: {0}   Remove: {1}   Sinhala kept: {2}' -f $added, $removed, $sinhala)
    Write-Host ('Empty languages to remove: {0}' -f $empty)
    if ($before -eq $expected) {
        Write-Host 'Already configured. No changes made.' -ForegroundColor Green
        exit 0
    }
    Write-Host 'Removing a preferred language may affect the language used by apps.'
    $choice = Read-Host 'Apply these changes? [y/N]'
    if ($choice -notin @('y','yes')) {
        Write-Host 'Cancelled. No changes made.' -ForegroundColor Yellow
        exit 0
    }
    $current = Get-WinUserLanguageList
    if ((Get-ConfigurationKey $current) -ne $before) {
        throw 'Your settings changed during preview. Run again to review the new list.'
    }
    Write-Host 'Applying language and keyboard settings...'
    $writing = $true
    Set-WinUserLanguageList -LanguageList $list -Force
    $actual = Get-WinUserLanguageList
    Write-Host ''
    Write-Host 'SAVED SETTINGS REPORTED BY WINDOWS' -ForegroundColor Cyan
    Show-Layouts $actual
    if ((Get-ConfigurationKey $actual) -ne $expected) {
        Write-Host 'WARNING: Windows returned different settings. Compare with the requested list below.' -ForegroundColor Yellow
        Show-Layouts $list
        Write-Host 'Check Win + Space after signing out and back in.'
        exit 2
    }
    Write-Host ('Verified. Added {0} keyboard(s), removed {1} keyboard(s) and {2} empty language(s).' -f $added,$removed,$empty) -ForegroundColor Green
    Write-Host 'Press Win + Space to check. Sign out and back in if the menu has not refreshed.'
    exit 0
} catch {
    Write-Host ('ERROR: ' + $_.Exception.Message) -ForegroundColor Red
    if ($writing) {
        Write-Host 'Could not verify completion. Check Settings > Time & language > Language & region.'
    } else {
        Write-Host 'No changes were submitted.'
    }
    exit 1
}
