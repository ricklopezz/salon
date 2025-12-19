#!/bin/bash
# freeCodeCamp Salon Appointment Scheduler

# Use -X to ignore any ~/.psqlrc that may change output formatting
PSQL="psql -X --username=freecodecamp --dbname=salon -t --no-align -c"
PSQL_PIPE="psql -X --username=freecodecamp --dbname=salon -t --no-align -F '|' -c"

print_services() {
  # Print numbered list: "1) cut"
  
$PSQL_PIPE "SELECT service_id, name FROM services ORDER BY service_id;" \
    | sed -E "s/^([0-9]+)'\|'(.*)$/\1) \2/" \
    | while read LINE
    do
      echo "$LINE"
    done
}

main() {
  echo -e "\nWelcome to My Salon, how can I help you?\n"

  # Show list of services before first prompt
  print_services

  # Prompt for service_id (must be valid)
  echo -e "\nPlease enter the service_id:"
  read SERVICE_ID_SELECTED

  # Validate selected service
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;")
  while [[ -z "$SERVICE_NAME" ]]
  do
    echo -e "\nI could not find that service. What would you like today?"
    print_services
    echo -e "\nPlease enter the service_id:"
    read SERVICE_ID_SELECTED
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED;")
  done

  # Prompt for phone
  echo -e "\nWhat is your phone number?"
  read CUSTOMER_PHONE

  # Lookup customer by phone
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';")
  CUSTOMER_NAME=""
  if [[ -z "$CUSTOMER_ID" ]]
  then
    # Not found: get name and insert
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    INSERT_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';")
  else
    # Found: get name
    CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id = $CUSTOMER_ID;")
  fi

  # Prompt for time
  echo -e "\nWhat time would you like your appointment?"
  read SERVICE_TIME

  # Create appointment
  INSERT_APPT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")

  # Confirm to user
  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

# Run the program
main
