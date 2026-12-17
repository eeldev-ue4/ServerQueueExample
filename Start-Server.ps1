param(
    [int]$Slots = 0,
    [int]$ReservedSlots = -1,
    [int]$MaxQueueLength = 0,
    [int]$Port = 7777,
    [int]$BeaconPort = 15000,
    [switch]$LendReservedSlots,
    [string]$PriorityFile = "",
    [string]$BeaconDriver = "",
    [switch]$Steam,
    [switch]$SteamSockets,
    [string]$Engine = "C:\Program Files\Epic Games\UE_5.8",
    [string[]]$ExtraArgs = @()
)

$Project = Join-Path $PSScriptRoot "ServerQueueExample.uproject"
$Editor = Join-Path $Engine "Engine\Binaries\Win64\UnrealEditor.exe"
if (-not (Test-Path $Editor)) { throw "Unreal Editor not found at $Editor. Pass -Engine <engine folder>." }

$ServerArgs = @("`"$Project`"", "/Game/ServerQueueExample/Maps/Game", "-server", "-log", "-port=$Port", "-BeaconPort=$BeaconPort")
if ($Slots -gt 0) { $ServerArgs += "-QueueTotalSlots=$Slots" }
if ($ReservedSlots -ge 0) { $ServerArgs += "-QueueReservedSlots=$ReservedSlots" }
if ($MaxQueueLength -gt 0) { $ServerArgs += "-QueueMaxLength=$MaxQueueLength" }
if ($LendReservedSlots) { $ServerArgs += "-QueueLendReservedSlots" }
if ($BeaconDriver) { $ServerArgs += "-QueueBeaconDriver=$BeaconDriver" }
if ($PriorityFile) { $ServerArgs += "-QueuePriorityFile=`"$((Resolve-Path $PriorityFile).Path)`"" }
if ($SteamSockets) { $Steam = $true; $ServerArgs += @("-ini:Engine:[OnlineSubsystemSteam]:bUseSteamNetworking=true", "-ini:Engine:[OnlineSubsystemSteam]:bAllowP2PPacketRelay=true") }
if ($Steam) {
    $ServerArgs += @("-ini:Engine:[OnlineSubsystem]:DefaultPlatformService=Steam", "-ini:Engine:[OnlineSubsystemSteam]:bEnabled=true", "-InternetSession")
}
$ServerArgs += $ExtraArgs

Write-Host "Starting the server on port $Port, queue beacon on $BeaconPort"
Start-Process -FilePath $Editor -ArgumentList $ServerArgs
