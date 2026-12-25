#!/bin/bash

sorce ./common.sh
app_name=mysql
check_root


echo "Please enter root password to setup"
read -s MYSQL_ROOT_PASSOWRD

dnf install mysql-server -y &>>"$LOG_FILE"
VALIDATE $? "Installing mysql server"

systemctl enable mysqld &>>"$LOG_FILE"
VALIDATE $? "Enabling mysqld server"


systemctl start mysqld &>>"$LOG_FILE"
VALIDATE $? "Starting mysqld server"

mysql_secure_installation --set-root-pass $MYSQL_ROOT_PASSOWRD &>>"$LOG_FILE"
VALIDATE $? "Setting mysql root password"

print_time
