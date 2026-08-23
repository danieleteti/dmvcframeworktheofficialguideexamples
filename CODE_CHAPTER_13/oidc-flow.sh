#!/usr/bin/env bash
# Drives the whole OIDC authorization code flow with curl, the way a browser
# would, so every step can be observed.
set -e
cd "$(dirname "$0")"
rm -f app.jar kc.jar kcform.html
APP=http://localhost:8112

echo "### 1. GET /profile without a session"
curl -s -o /dev/null -w "   -> %{http_code} Location: %{redirect_url}\n" -c app.jar $APP/profile

echo "### 2. GET /auth/login"
AUTHURL=$(curl -s -o /dev/null -w "%{redirect_url}" -b app.jar -c app.jar $APP/auth/login)
echo "   -> redirect to the provider:"
echo "$AUTHURL" | tr '&' '\n' | sed 's/^/      /'
echo "   state cookie now held by the client:"
grep dmvc_oidc_session_state app.jar | awk '{print "      " $6 " = " substr($7,1,40) "..."}'

echo "### 3. the provider authenticates the user"
curl -s -c kc.jar "$AUTHURL" -o kcform.html
ACTION=$(python -c "
import re,html
s=open('kcform.html',encoding='utf-8').read()
print(html.unescape(re.search(r'action=\"([^\"]+)\"', s).group(1)))")
CB=$(curl -s -o /dev/null -w "%{redirect_url}" -b kc.jar -c kc.jar -X POST "$ACTION" \
      --data-urlencode "username=bruce" --data-urlencode "password=banner-secret")
echo "   -> back to the app:"
echo "$CB" | tr '&' '\n' | sed 's/^/      /' | cut -c1-100

echo "### 4. GET /auth/callback (code exchange happens here)"
curl -s -o /dev/null -w "   -> %{http_code} Location: %{redirect_url}\n" -b app.jar -c app.jar "$CB"
echo "   session cookie:"
grep dmvc_oidc_session app.jar | grep -v _state | awk '{print "      " $6 " = " substr($7,1,45) "..."}'

echo "### 5. GET /profile with the session cookie"
curl -s -b app.jar $APP/profile | sed 's/></>\n</g' | grep "<li>" | sed 's/^/      /'

echo "### 6. GET /api/me with the same cookie"
curl -s -b app.jar $APP/api/me | sed 's/^/      /'
echo

echo "### 7. GET /auth/logout"
curl -s -o /dev/null -w "   -> %{http_code} Location: %{redirect_url}\n" -b app.jar -c app.jar $APP/auth/logout

echo "### 8. GET /profile after logout"
curl -s -o /dev/null -w "   -> %{http_code} Location: %{redirect_url}\n" -b app.jar $APP/profile
