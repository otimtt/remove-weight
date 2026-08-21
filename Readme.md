# Trash Remover Tool

A PowerShell script that removes Microsoft Copilot from Windows 10, with an interactive confirmation prompt and a styled terminal interface.

Developed by **Timóteo** of **Timt**

## What it does

- Uninstalls the Copilot AppX package (current user, all users, and provisioned packages)
- Applies a registry policy to prevent Copilot from reappearing after updates
- Removes the Copilot icon from the taskbar
- Attempts removal via `winget` as an additional safety net
- Restarts Explorer to apply taskbar changes

## Requirements

- Windows 10
- PowerShell running as Administrator

## Usage

Open PowerShell as Administrator and run:

```powershell
irm https://raw.githubusercontent.com/timoteofish/remove-weight/main/remove-copilot.ps1 | iex
```

Confirm the prompt when asked, then reboot your computer once the script finishes.

## Notes

- The script asks for confirmation before making any changes. Answering anything other than `Y`/`Yes` cancels the operation with no changes made.
- Windows Update may reinstall Copilot in future updates... 
- If that happens, simply run the command again!
