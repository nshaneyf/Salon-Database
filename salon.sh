#! /bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t -c"
PSQL_A="psql --username=freecodecamp --dbname=salon -A -t -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"
echo -e "Welcome to my salon. How can I help you?\n"

MAIN_MENU() {
  SERVICES=$($PSQL "SELECT * FROM services")
  #display list of services
  echo "$SERVICES" | while read SERVICE_ID BAR NAME
    do
    echo "$SERVICE_ID) $NAME"
  done

  #prompt for a selection
  read SERVICE_ID_SELECTED

  #does the service exist?
  SERVICE_EXISTS=$($PSQL "SELECT service_id FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  if [[ -z $SERVICE_EXISTS ]]
    then
      echo -e "\nI could not find that service. What would you like today?"
      MAIN_MENU
    else
      SCHEDULE_APPT
  fi
}

SCHEDULE_APPT() {
  SERVICE=$($PSQL_A "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")

  #Prompt for phone number
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE

  #query database for customer by phone
  CUSTOMER_ID=$($PSQL_A "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

  #if empty, get their name and add to database
  if [[ -z $CUSTOMER_ID ]]
    then
      echo -e "\nI don't have a record for that number, what's your name?"
      read CUSTOMER_NAME
      #echo -e "Inserting |$CUSTOMER_NAME| and |$CUSTOMER_PHONE| into database."
      INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
      #echo "|$INSERT_CUSTOMER_RESULT|"
      CUSTOMER_ID=$($PSQL_A "SELECT customer_id FROM customers WHERE name='$CUSTOMER_NAME'")
    else
      CUSTOMER_NAME=$($PSQL_A "SELECT name FROM customers WHERE customer_id=$CUSTOMER_ID")
  fi
  #echo -e "The customer is |$CUSTOMER_ID|"

  #pick a time
  echo -e "\nWhat time would you like your $SERVICE, $CUSTOMER_NAME?"
  read SERVICE_TIME

  #add the time to the database
  INSERT_TIME_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
  #echo $INSERT_TIME_RESULT

  #confirm the submission
  echo -e "\nI have put you down for a $SERVICE at $SERVICE_TIME, $CUSTOMER_NAME.\n"
}

MAIN_MENU
