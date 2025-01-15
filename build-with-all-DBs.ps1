$LOG_FILE_DIR="build-logs"

New-Item -Path $LOG_FILE_DIR -ItemType "directory" -Force

./mvnw clean install *> $LOG_FILE_DIR\compile-and-UTs.log
Write-Output "compile and UTs done"
timeout /T 4

$platforms = @('derby','h2','hsqldb','mssql2019','mysql','oracle-18','oracle-21','oracle-23','postgresql-16')
Foreach ($platform in $platforms) {
    ./mvnw verify "-P$platform" *> $LOG_FILE_DIR\$platform.log
    Write-Output "$platform done"
    timeout /T 4
}
