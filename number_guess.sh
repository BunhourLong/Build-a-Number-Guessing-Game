#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -X -q -t --no-align -v ON_ERROR_STOP=1"

echo "Enter your username:"
read -r USERNAME

if [[ -z $USERNAME || ${#USERNAME} -gt 22 ]]
then
  echo "Username must be 1 to 22 characters."
  exit 1
fi

# SQL goes through stdin so psql can safely quote :'name'
STATS=$($PSQL -v name="$USERNAME" <<< "SELECT COUNT(*), MIN(g.guesses)
  FROM users u JOIN games g USING (user_id)
  WHERE u.username = :'name'
  GROUP BY u.user_id;") || exit 1

if [[ -z $STATS ]]
then
  GREETING="Welcome, $USERNAME! It looks like this is your first time here."
else
  IFS="|" read -r GAMES_PLAYED BEST_GAME <<< "$STATS"
  GREETING="Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
NUMBER_OF_GUESSES=0
WON=

# cat writes both lines at once; the tests send one input per chunk of output
cat <<MSG
$GREETING
Guess the secret number between 1 and 1000:
MSG

while read -r GUESS
do
  if [[ ! $GUESS =~ ^-?[0-9]{1,18}$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  (( NUMBER_OF_GUESSES += 1 ))

  # [ ] reads 08 as decimal eight, not as octal
  if [ "$GUESS" -gt "$SECRET_NUMBER" ]
  then
    echo "It's lower than that, guess again:"
  elif [ "$GUESS" -lt "$SECRET_NUMBER" ]
  then
    echo "It's higher than that, guess again:"
  else
    WON=1
    break
  fi
done
