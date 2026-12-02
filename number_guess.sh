#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

USER_INFO=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_INFO ]]
then
  NEW_USER=true
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  NEW_USER=false
  IFS='|' read GAMES_PLAYED BEST_GAME <<< "$USER_INFO"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"
TRIES=0

while true
do
  read GUESS
  if [[ ! $GUESS =~ ^-?[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  TRIES=$(( TRIES + 1 ))

  if [[ $GUESS -gt $SECRET ]]
  then
    echo "It's lower than that, guess again:"
  elif [[ $GUESS -lt $SECRET ]]
  then
    echo "It's higher than that, guess again:"
  else
    break
  fi
done

if [[ $NEW_USER == true ]]
then
  $PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 1, $TRIES)" > /dev/null
else
  $PSQL "UPDATE users SET games_played = games_played + 1, best_game = CASE WHEN best_game IS NULL OR $TRIES < best_game THEN $TRIES ELSE best_game END WHERE username='$USERNAME'" > /dev/null
fi

echo "You guessed it in $TRIES tries. The secret number was $SECRET. Nice job!"
# validates guesses are integers
# stores games played and best game
# higher/lower hints
