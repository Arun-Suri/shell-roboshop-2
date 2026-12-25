#!/bin/bash

source ./common.sh

check_root

echo "--------------user service--------------"
app_name=user
app_setup /app
nodejs_setup /app
systemd_setup /app

echo "--------------cart service--------------"
app_name=cart
app_setup /opt/cart
cd /opt/cart && npm install &>>"$LOG_FILE"
VALIDATE $? "Install cart dependencies"
chown -R roboshop:roboshop /opt/cart
VALIDATE $? "Setting ownership on /opt/cart"
systemd_setup /opt/cart

print_time