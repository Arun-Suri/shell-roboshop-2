#!/bin/bash

source ./common.sh
app_name=mongodb-redis

check_root

cp mongo.repo /etc/yum.repos.d/mongo.repo
VALIDATE $? "Copying MongoDB repo"

dnf install mongodb-org -y &>>$LOG_FILE
VALIDATE $? "iNSTALLING mongodb server"

systemctl enable mongod &>>$LOG_FILE
VALIDATE $? "enabling mongodb server"

systemctl start mongod &>>$LOG_FILE
VALIDATE $? "Starting mongodb server"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
VALIDATE $? "Editing MongoDB conf file for remote connections"

systemctl restart mongod
VALIDATE $? "Restarting MongoDB"

echo "-------------------Installing redis--------------------------"

dnf module disable redis -y &>>$LOG_FILE
VALIDATE $? "Disabling default redis version"

dnf module enable redis:7 -y &>>$LOG_FILE
VALIDATE $? "Enabling redis 7 version"

dnf install redis -y  &>>$LOG_FILE
VALIDATE $? "Installing redis 7 version"

sed -i -e 's/127.0.0.1/0.0.0.0/g' -e '/protected-mode/ c protected-mode no' /etc/redis/redis.conf
VALIDATE $? "edited redis.conf to accept remote connections"

systemctl enable redis  &>>$LOG_FILE
VALIDATE $? "enable redis"

systemctl start redis  &>>$LOG_FILE 
VALIDATE $? "start redis"

print_time