#!/usr/bin/env bash

CITIES=("dusseldorf" "utrecht" "gent")
PHRASE="Ticket sales start soon!"
NTFY_TOPIC="HyroxTickets"

RESULTS=()
HAS_AVAILABLE=false

for CITY in "${CITIES[@]}"; do
	URL="https://hyrox.com/event/hyrox-${CITY}/"

	HTTP_CODE=$(curl -o /tmp/hyrox_html -w "%{http_code}" -sSL --max-time 20 --connect-timeout 10 \
		--retry 4 --retry-max-time 120 \
		-H "User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0 Safari/537.36" \
		"$URL"
	)

	LABEL="$(tr '[:lower:]' '[:upper:]' <<< "${CITY:0:1}")${CITY:1}"

	if [ "$HTTP_CODE" = "404" ]; then
		RESULTS+=("**${LABEL}**: no known event")
	elif [ "$HTTP_CODE" = "200" ]; then
		HTML=$(cat /tmp/hyrox_html)
		if echo "$HTML" | grep -qi "$PHRASE"; then
			RESULTS+=("**${LABEL}** tickets not available")
		else
			RESULTS+=("**${LABEL}** tickets available!")
			HAS_AVAILABLE=true
		fi
	fi
	# other HTTP errors: skip this city
	sleep 5	
done

if [ ${#RESULTS[@]} -eq 0 ]; then
	exit 0
fi

MESSAGE=$(printf '%s\n' "${RESULTS[@]}")

if $HAS_AVAILABLE; then
	curl -fsS -H "Tags: loudspeaker" -H "Markdown: yes" -d "$MESSAGE" "ntfy.sh/${NTFY_TOPIC}"
else
	curl -fsS -H "Tags: -1" -H "Markdown: yes" -d "$MESSAGE" "ntfy.sh/${NTFY_TOPIC}"
fi
