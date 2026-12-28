# Keyboard Layout Cleaner

A Windows console utility for people who want **US English and their existing Sinhala keyboards** in the Win + Space menu. It previews changes for the signed-in account before saving anything.

[Download the latest Windows executable](https://github.com/udaradhananjaya/keyboard-layout-cleaner/releases/latest/download/Keyboard.Layout.Cleaner.exe) | [Releases and checksums](https://github.com/udaradhananjaya/keyboard-layout-cleaner/releases)

## Run it

1. Download `Keyboard.Layout.Cleaner.exe` and double-click it. No separate script or icon is needed. The launcher uses Windows PowerShell 5.1 and .NET Framework.
2. Review **KEEP**, **ADD** and **REMOVE**. If you need another layout, such as US-International, press Enter to cancel.
3. Type **y** or **yes** and press Enter to apply. Any other answer cancels. If nothing needs changing, the tool skips the prompt.
4. Check the saved settings and press **Win + Space**. If the menu has not refreshed, sign out and back in.

> **Before applying:** The tool removes preferred language entries that have no keyboards left, including entries that were already empty. This can change which language apps use. There is no automatic undo. Save a screenshot of your current list first.

## What it keeps

- Standard US (`0409:00000409`) under `en-US`. It adds the language or layout if missing.
- Existing Sinhala inputs identified by keyboard ID, Sinhala or Helakuru labels, or Sinhala input registrations. It does not install a Sinhala keyboard. Check the preview for custom layouts.

Other keyboards are marked for removal. For example, if you have US, US-International and Sinhala Wij 9, the tool proposes removing US-International and keeping the other two.

## Verification and recovery

After applying, the script reads the language list back from Windows and compares it with the requested configuration. If verification fails, inspect **Settings > Time & language > Language & region**. Add missing languages there, or open a language's **Language options** to add a keyboard back.

Exit codes: `0` = verified, already configured or cancelled; `1` = error; `2` = Windows returned different settings.

To check a download, run this in PowerShell from the download folder and compare the hash with the release notes:

```powershell
Get-FileHash .\Keyboard.Layout.Cleaner.exe -Algorithm SHA256
```

## Build from source

On Windows with the .NET Framework 4.x C# compiler, open PowerShell in the repository and run:

```powershell
.\build.cmd
& '.\Keyboard Layout Cleaner.exe'
```

[build.cmd](build.cmd) compiles [Launcher.cs](Launcher.cs) with the icon and embeds [KeyboardCleanup.ps1](KeyboardCleanup.ps1). The launcher starts Windows PowerShell without loading a profile and returns the script's exit code. Rebuild after editing the script. The release download uses dots instead of spaces in the filename.
