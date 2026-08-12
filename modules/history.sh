#!/bin/bash

# Save history
save_history() {

    local type="$1"
    local url="$2"

    # Create the CSV file with a header if it doesn't exist or is empty
    if [ ! -f "$HISTORY_FILE" ] || [ ! -s "$HISTORY_FILE" ]
    then  echo "Date,Type,Title,Channel,Info,URL" > "$HISTORY_FILE"
    fi

    # Insert new record
    echo "$(date '+%d-%m-%Y %H:%M:%S'),$type,\"$TITLE\",\"$CHANNEL\",\"$DURATION\",$url" >> "$HISTORY_FILE"
}

# View history
view_history(){

    # Check whether history file exists or not
    if [ ! -f "$HISTORY_FILE" ] || [ ! -s "$HISTORY_FILE" ]
    then
        error "History is empty."
        return
    fi

    # Show history
    clear
    column -s, -t "$HISTORY_FILE"
}

# Save playlist history
save_playlist_history() {

    local title="$1"
    local channel="$2"
    local count="$3"
    local url="$4"

    # Check whether history file exists or not
    if [ ! -f "$HISTORY_FILE" ] || [ ! -s "$HISTORY_FILE" ]
    then echo "Date,Type,Title,Channel,Info,URL" > "$HISTORY_FILE"
    fi

    # Insert new record
    echo "$(date '+%d-%m-%Y %H:%M:%S'),Playlist,\"$title\",\"$channel\",\"$count videos\",$url" >> "$HISTORY_FILE"
}