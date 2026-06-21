# Windows Power Configuration Audit Toolkit

PowerShell tools for Windows power-plan, battery and sleep reporting plus guarded power configuration repair.

## Audit

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\Windows_Power_Configuration_Audit_Toolkit.ps1
```

## Repair

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\Windows_Power_Configuration_Repair_Toolkit.ps1 -PowerPlan Balanced -DryRun
```

Examples:

```powershell
.\Windows_Power_Configuration_Repair_Toolkit.ps1 -PowerPlan Balanced
.\Windows_Power_Configuration_Repair_Toolkit.ps1 -SleepAfterMinutesAC 30 -DisplayOffMinutesAC 10
.\Windows_Power_Configuration_Repair_Toolkit.ps1 -RestoreDefaultSchemes
.\Windows_Power_Configuration_Repair_Toolkit.ps1 -DisableHibernation
```

The repair script captures active plans, sleep states and battery context before and after repair. It supports `-DryRun`, confirmation, logs and clear exit codes. Restoring default schemes removes custom power plans, and disabling hibernation also disables Fast Startup on many systems.

## Author

Dewald Pretorius — L2 IT Support Engineer
