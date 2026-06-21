[CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='High')]
param(
 [ValidateSet('Balanced','HighPerformance','PowerSaver')][string]$PowerPlan,
 [int]$SleepAfterMinutesAC,
 [int]$DisplayOffMinutesAC,
 [switch]$RestoreDefaultSchemes,
 [switch]$DisableHibernation,
 [switch]$DryRun,
 [switch]$Yes,
 [string]$OutputPath=(Join-Path $env:ProgramData 'PowerConfigurationRepair')
)
$ErrorActionPreference='Stop';$script:Failures=0;$script:Actions=0
$run=Join-Path $OutputPath (Get-Date -Format yyyyMMdd_HHmmss);New-Item -ItemType Directory $run -Force|Out-Null
$log=Join-Path $run 'repair.log';$before=Join-Path $run 'before.txt';$after=Join-Path $run 'after.txt'
function Log($m){"$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $m"|Tee-Object -FilePath $log -Append}
function Admin{$p=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent());$p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)}
function State($path){@("Collected: $(Get-Date -Format o)",(& powercfg.exe /getactivescheme|Out-String),(& powercfg.exe /list|Out-String),(& powercfg.exe /availablesleepstates|Out-String),(Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue|Format-List|Out-String))|Set-Content $path -Encoding UTF8}
function Act($d,[scriptblock]$a){$script:Actions++;Log $d;if($DryRun){Log "DRY-RUN: $d";return};try{&$a;Log "SUCCESS: $d"}catch{$script:Failures++;Log "FAILED: $d - $($_.Exception.Message)"}}
if(-not($PowerPlan -or $SleepAfterMinutesAC -or $DisplayOffMinutesAC -or $RestoreDefaultSchemes -or $DisableHibernation)){Write-Error 'Choose at least one repair action.';exit 2}
if($SleepAfterMinutesAC -lt 0 -or $DisplayOffMinutesAC -lt 0){Write-Error 'Timeout values must be zero or greater.';exit 2}
if(-not $DryRun -and -not(Admin)){Write-Error 'Run from elevated PowerShell.';exit 4}
State $before
if(-not $Yes -and -not $DryRun){if((Read-Host 'Apply selected power configuration changes? Type YES') -ne 'YES'){Log 'Cancelled.';exit 10}}
if($RestoreDefaultSchemes){Act 'Restoring default Windows power schemes' {& powercfg.exe /restoredefaultschemes|Out-Null;if($LASTEXITCODE){throw "powercfg exited $LASTEXITCODE"}}}
if($PowerPlan){$guid=switch($PowerPlan){Balanced{'381b4222-f694-41f0-9685-ff5bb260df2e'}HighPerformance{'8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'}PowerSaver{'a1841308-3541-4fab-bc81-f71556f20b4a'}};Act "Activating $PowerPlan power plan" {& powercfg.exe /setactive $guid|Out-Null;if($LASTEXITCODE){throw "powercfg exited $LASTEXITCODE"}}}
if($PSBoundParameters.ContainsKey('SleepAfterMinutesAC')){Act "Setting AC sleep timeout to $SleepAfterMinutesAC minutes" {& powercfg.exe /change standby-timeout-ac $SleepAfterMinutesAC|Out-Null}}
if($PSBoundParameters.ContainsKey('DisplayOffMinutesAC')){Act "Setting AC display timeout to $DisplayOffMinutesAC minutes" {& powercfg.exe /change monitor-timeout-ac $DisplayOffMinutesAC|Out-Null}}
if($DisableHibernation){Act 'Disabling hibernation' {& powercfg.exe /hibernate off|Out-Null;if($LASTEXITCODE){throw "powercfg exited $LASTEXITCODE"}}}
Start-Sleep 1;State $after
if($script:Failures){exit 20};Log "Repair completed. Actions: $script:Actions";exit 0
