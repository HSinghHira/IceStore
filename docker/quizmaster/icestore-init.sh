#!/bin/sh
# IceStore start script for Quizmaster. Runs once per start:
#   - first start: copies the demo quiz (quiz-config.yml and its assets)
#     into /app/conf/quiz, the data folder; edit quiz-config.yml there and
#     restart the app to load your own quiz;
#   - the demo's master password ("quiz") is replaced with a made one;
#     the CREDENTIALS box in the log shows the one in quiz-config.yml;
#   - makes Play's secret key on the first start and keeps it in
#     /app/conf/quiz/.icestore-secret, then writes it into application.conf.
set -eu
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
rand() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

QUIZ=/app/conf/quiz
mkdir -p "$QUIZ"
if [ ! -s "$QUIZ/quiz-config.yml" ]; then
  echo "[icestore] first start: copying the demo quiz into $QUIZ"
  cp -a /opt/quiz-demo/. "$QUIZ/"
  sed -i "s|^masterSecret: quiz |masterSecret: $(rand 6) |" "$QUIZ/quiz-config.yml"
fi

if [ ! -s "$QUIZ/.icestore-secret" ]; then
  (umask 077; rand 32 > "$QUIZ/.icestore-secret")
fi
KEY=$(cat "$QUIZ/.icestore-secret")
sed -i "s|^play.http.secret.key=.*|play.http.secret.key=\"$KEY\"|" /app/conf/application.conf

# Remove Play's RUNNING_PID left behind by a container that was stopped hard.
rm -f /app/RUNNING_PID

MASTER=$(sed -n 's/^masterSecret: *\([^ #]*\).*/\1/p' "$QUIZ/quiz-config.yml" | head -n 1)
cred_reset
cred_add "QUIZ PAGE" "http://<your ZimaOS IP>:7947/"
if [ -n "$MASTER" ]; then
  cred_add "MASTER PASSWORD" "$MASTER"
  cred_note "Click the padlock on the quiz page and type it to get the quizmaster controls."
else
  cred_note "quiz-config.yml has no masterSecret: anyone can open the quizmaster controls."
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:9000/ &

cd /app
exec "$@"
