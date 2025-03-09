function log {
    param(
        [string]$build,
        [string]$action
    )
    Write-Output "========> $build $action"
}

$logFileDir="build-logs"
$scriptDir = Split-Path $PSCommandPath

New-Item -Path $logFileDir -ItemType "directory" -Force
Write-Output "Writing logs to $logFileDir"

log "compile and UTs" "starting"
# ./mvnw clean install *> $logFileDir\compile-and-UTs.log
log "compile and UTs" "done"
timeout /T 4

# create an array to store process objects
# $processes = @()

# NOTE using Start-Process

# $dbProfiles = Get-Content -Path ".\database-profiles.txt"
# Foreach ($dbProfile in $dbProfiles) {
#     log $dbProfile "starting"
#     $process = Start-Process -FilePath ".\mvnw.cmd" -ArgumentList @("verify", "-P$dbProfile") *> $($logFileDir + "\" + $dbProfile + ".log") -PassThru
#     $processes += $process

#     foreach ($process in $processes) {
#         $process.WaitForExit()
#         if ($process.ExitCode -ne 0) {
#             log $process.ProcessName "Build error with profile=" + ($process.Arguments -join ' ') + ", exitCode=" + $process.ExitCode
#         }

#         log $process.ProcessName "done"
#     }
# }


# NOTE using Start-Job

# create an array to store job objects
$jobs = @()

$dbProfiles = Get-Content -Path ".\database-profiles.txt"
foreach ($dbProfile in $dbProfiles) {
    $job = Start-Job -ScriptBlock {
        param (
            [string]$scriptDir,
            [string]$dbProfile,
            [string]$logFile
        )

        function log {
            param(
                [string]$build,
                [string]$action
            )
            Write-Output "========> $build $action"
        }

        Set-Location $scriptDir

        log $dbProfile "starting"
        .\mvnw.cmd verify "-P$dbProfile" *> $logFile
        $exitCode = $LastExitCode
        log $dbProfile "done"

        if ($exitCode -ne 0) {
            log $dbProfile "Build error with dbProfile=$dbProfile, exitCode=$exitCode"
        }
    } -ArgumentList $scriptDir, $dbProfile, ($logFileDir + "\" + $dbProfile + ".log")
    $jobs += $job
}

Wait-Job -Job $jobs
Receive-Job -Job $jobs
