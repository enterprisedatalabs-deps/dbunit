#!/bin/sh

LOG_FILE_DIR="build-logs"

mkdir $LOG_FILE_DIR


./mvnw clean install 2>&1 | tee $LOG_FILE_DIR/compile-and-UTs.log
echo "compile and UTs done"
sleep 4

for build in h2 hsqldb mssql2019 mysql oracle-18 oracle-21 oracle-23 postgresql-16
do
./mvnw verify -P$build 2>&1 | tee $LOG_FILE_DIR/$build.log
echo "$build done"
sleep 4
done
