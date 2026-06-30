# Trash Remover Tool

A PowerShell script that removes Microsoft Copilot from Windows 10, with an interactive confirmation prompt and a styled terminal interface.

Developed by **Timoteo** of **Timt**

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

1. Open PowerShell as Administrator.
2. Allow script execution for the current session:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```
3. Run the script:
   ```powershell
   .\Remove-Copilot.ps1
   ```
4. Confirm the prompt when asked.
5. Reboot your computer once the script finishes.

## Notes

- The script asks for confirmation before making any changes. Answering anything other than `Y`/`Yes` cancels the operation with no changes made.
- Windows Update may reinstall Copilot in future updates. If that happens, simply run the script again.