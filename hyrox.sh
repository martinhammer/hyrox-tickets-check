#!/usr/bin/env bash

URL="https://hyrox.com/event/hyrox-rotterdam/"
PHRASE="Ticket sales start soon!"

HTML=$(curl -fsSL --max-time 20 --connect-timeout 10 \
	-H "User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0 Safari/537.36" \
	"$URL"
)

CURL_STATUS=$?

if [ $CURL_STATUS -ne 0 ] || [ -z "$HTML" ]; then
	# do something to show error
	exit 2
fi

if echo "$HTML" | grep -qi "$PHRASE"; then
	# do nothing, the tickets are still not on sale
	# echo "still nothing..."
	curl -H "Tags: -1" -d "Rotterdam tickets still not available" ntfy.sh/HyroxTickets
	exit 0
else
	# do something!
	curl -H "Tags: loudspeaker" -d "Rotterdam tickets might be available!" ntfy.sh/HyroxTickets
	exit 0
fi
