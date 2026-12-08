B=$1
c() { curl -s -m 10 "$@"; echo " [$(curl -s -o /dev/null -m 10 -w '%{http_code}' "$@")]"; }
echo "--- verbs"; for v in GET POST PUT PATCH DELETE QUERY; do echo -n "$v: "; c -X $v $B/api/echo/x; done
for v in PROPFIND MOVE BREW; do echo -n "$v: "; curl -s -m 10 -o /dev/null -w '%{http_code}\n' -X $v $B/api/echo/x; done
echo "--- paths"
echo -n "a%2Fb: "; c "$B/api/echo/a%2Fb"
echo -n "caf%C3%A9: "; c "$B/api/echo/caf%C3%A9"
echo -n "/api/x/../ping: "; curl -s -m 10 --path-as-is -o /dev/null -w '%{http_code}\n' "$B/api/x/../ping"
echo -n "/api/echo/%2E%2E: "; curl -s -m 10 -o /dev/null -w '%{http_code}\n' "$B/api/echo/%2E%2E"
echo -n "/api/echo/%2E%2E%2Fping body: "; c "$B/api/echo/..%2Fping"
echo "--- query"
for q in '100%' '50%25off' '50%off' '%u003Cb%u003E' 'a+b'; do echo -n "q=$q: "; c "$B/api/echo/x?q=$q"; done
echo "--- cookie"; rm -f jar.txt
curl -s -m 10 -D - -c jar.txt $B/api/cookie | grep -iE "set-cookie|^\{"; echo
curl -s -m 10 -b jar.txt $B/api/cookie; echo
echo "--- duplicate headers"
echo -n "dup Content-Type: "; curl -s -m 10 -o /dev/null -w '%{http_code}\n' -X POST -H "Content-Type: application/json" -H "Content-Type: text/plain" --data-binary @small.json $B/api/echo/x
echo -n "dup Authorization: "; curl -s -m 10 -o /dev/null -w '%{http_code}\n' -H "Authorization: Bearer a" -H "Authorization: Bearer b" $B/api/echo/x
echo "--- 6 MB body"
curl -s -m 20 -D - -o body413.txt -X POST -H "Content-Type: text/plain" --data-binary @big.txt $B/api/echo/x | head -1; echo "body: $(head -c 200 body413.txt)"
echo -n "6 MB chunked: "; curl -s -m 20 -o /dev/null -w '%{http_code}\n' -X POST -H "Content-Type: text/plain" -H "Transfer-Encoding: chunked" --data-binary @big.txt $B/api/echo/x
