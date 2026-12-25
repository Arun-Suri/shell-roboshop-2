#!/bin/bash

source ./common.sh
app_name=catalogue

check_root
app_setup
nodejs_setup
systemd_setup

cp $SCRIPT_DIR/mongo.repo /etc/yum.repos.d/mongo.repo

dnf install mongodb-mongosh -y &>>$LOG_FILE
VALIDATE $? "Installing MongoDB Client"

STATUS=$(mongosh --host mongodb-redis.arunsubramani8467.shop -eval 'db.getMongo().getDBNames().indexOf("catalogue")')
if [ $STATUS -lt 0 ] #it can from 0 to n index, if your db at 0th position it is 0, if at 1st index it is 1 etc, if DB is not there  it will be -1
then
    mongosh --host mongodb-redis.arunsubramani8467.shop </app/db/master-data.js &>>$LOG_FILE
    VALIDATE $? "Loading data into MongoDB"
else
    echo -e "Data is already loaded ... $Y SKIPPING $N"
fi

print_time



