#!/bin/bash

source ./common.sh
app_name=shipping

check_root

echo "Please enter MySQL root password to setup"
read -rs MYSQL_ROOT_PASSWORD
echo ""


app_setup

maven_setup

chown -R roboshop:roboshop /app &>>"$LOG_FILE"
VALIDATE $? "Setting ownership on /app"

cp "$SCRIPT_DIR/shipping.service" /etc/systemd/system/shipping.service &>>"$LOG_FILE"
VALIDATE $? "Copying shipping service"

systemctl daemon-reload &>>"$LOG_FILE"
VALIDATE $? "Daemon reload"

systemctl enable shipping &>>"$LOG_FILE"
VALIDATE $? "Enabling shipping"

systemctl start shipping &>>"$LOG_FILE"
VALIDATE $? "Starting shipping"

dnf install mysql -y &>>"$LOG_FILE"
VALIDATE $? "Install mysql"

if ! mysql -h mysql.arunsubramani8467.shop -u root -p"$MYSQL_ROOT_PASSWORD" --connect-timeout=10 -e 'use cities' &>>"$LOG_FILE"; then
    mysql -h mysql.arunsubramani8467.shop -u root -p"$MYSQL_ROOT_PASSWORD" < /app/db/schema.sql &>>"$LOG_FILE"
    VALIDATE $? "Loading schema.sql into MySQL"
    mysql -h mysql.arunsubramani8467.shop -u root -p"$MYSQL_ROOT_PASSWORD" < /app/db/app-user.sql &>>"$LOG_FILE"
    VALIDATE $? "Loading app-user.sql into MySQL"
    mysql -h mysql.arunsubramani8467.shop -u root -p"$MYSQL_ROOT_PASSWORD" < /app/db/master-data.sql &>>"$LOG_FILE"
    VALIDATE $? "Loading master-data.sql into MySQL"
else
    echo -e "Data is already loaded into MySQL... $Y SKIPPING $N" | tee -a "$LOG_FILE"
fi

systemctl restart shipping &>>"$LOG_FILE"
VALIDATE $? "Restart shipping"

END_TIME=$(date +%s)
TOTAL_TIME=$((END_TIME - START_TIME))
echo -e "Script execution completed successfully, $Y time taken: $TOTAL_TIME seconds $N" | tee -a "$LOG_FILE"