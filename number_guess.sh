#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -X -q -t --no-align -v ON_ERROR_STOP=1"

echo "Enter your username:"
read -r USERNAME

if [[ -z $USERNAME || ${#USERNAME} -gt 22 ]]
then
  echo "Username must be 1 to 22 characters."
  exit 1
fi
