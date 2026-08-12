#!/bin/bash

# Show statistics
show_statistics(){

    clear

    echo -e "${CYAN}${BOLD}"
    echo " =============================="
    echo "|          STATISTICS          |"
    echo " =============================="
    echo -e "${RESET}"

    # Check whether history file exists or not
    if [ ! -f "$HISTORY_FILE" ] || [ ! -s "$HISTORY_FILE" ]
    then

        error "No history found."
        return

    fi

    # Extract necessary infos
    history_count=$(tail -n +2 "$HISTORY_FILE" | wc -l)

    video_count=$(tail -n +2 "$HISTORY_FILE" | grep -c ",Video,")

    audio_count=$(tail -n +2 "$HISTORY_FILE" | grep -c ",Audio,")

    playlist_count=$(tail -n +2 "$HISTORY_FILE" | grep -c ",Playlist,")

    storage=$(du -s -h "$DOWNLOAD_DIR" | cut -f1)

    # Show stats
    echo "Videos Downloaded    : $video_count"

    echo "Audio Downloaded     : $audio_count"

    echo "Playlists Downloaded : $playlist_count"

    echo "History Entries      : $history_count"

    echo "Storage Used         : $storage"
}