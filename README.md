# Windows Power Configuration Audit Toolkit

A read-only PowerShell toolkit for Windows power-plan, battery, and sleep configuration reporting.

## Features

- Active power plan detection
- Available power scheme inventory
- Battery health and charge context where supported
- Sleep-state availability reporting
- TXT, CSV, JSON, and HTML reports

## Run

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\Windows_Power_Configuration_Audit_Toolkit.ps1
```

## Safety

Read-only reporting only. No power settings are changed.
