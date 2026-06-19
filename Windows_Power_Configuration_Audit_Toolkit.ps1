#requires -Version 5.1
[CmdletBinding()]
param([string]$OutputPath)
$stamp=Get-Date -Format 'yyyyMMdd_HHmmss'
if([string]::IsNullOrWhiteSpace($OutputPath)){$OutputPath=Join-Path ([Environment]::GetFolderPath('Desktop')) 'Power_Configuration_Reports'}
New-Item -ItemType Directory -Path $OutputPath -Force|Out-Null
$active=powercfg.exe /getactivescheme 2>$null
$schemes=powercfg.exe /list 2>$null
$sleep=powercfg.exe /a 2>$null
$active|Out-File (Join-Path $OutputPath "active_power_scheme_$stamp.txt") -Encoding UTF8
$schemes|Out-File (Join-Path $OutputPath "power_schemes_$stamp.txt") -Encoding UTF8
$sleep|Out-File (Join-Path $OutputPath "sleep_states_$stamp.txt") -Encoding UTF8
$batteries=Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue|Select-Object Name,Status,EstimatedChargeRemaining,EstimatedRunTime,BatteryStatus,DesignVoltage
$batteries|Export-Csv (Join-Path $OutputPath "battery_status_$stamp.csv") -NoTypeInformation -Encoding UTF8
$summary=[PSCustomObject]@{Computer=$env:COMPUTERNAME;ActiveScheme=($active -join ' ');BatteryCount=@($batteries).Count;Generated=Get-Date}
@{Summary=$summary;Batteries=$batteries;PowerSchemes=$schemes;SleepStates=$sleep}|ConvertTo-Json -Depth 6|Set-Content (Join-Path $OutputPath "power_configuration_$stamp.json") -Encoding UTF8
$html="<h1>Windows Power Configuration - $env:COMPUTERNAME</h1><p>Generated $(Get-Date)</p><h2>Summary</h2>$(@($summary)|ConvertTo-Html -Fragment)<h2>Battery</h2>$($batteries|ConvertTo-Html -Fragment)"
$html|ConvertTo-Html -Title 'Windows Power Configuration'|Set-Content (Join-Path $OutputPath "power_configuration_$stamp.html") -Encoding UTF8
$summary|Format-List
Write-Host "Reports saved to: $OutputPath" -ForegroundColor Green
