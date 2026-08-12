#!/bin/bash

# View downloads
view_downloads() {

    clear

    echo -e "${CYAN}${BOLD}"
    echo "  =============================="
    echo " |       DOWNLOADED FILES       |"
    echo "  =============================="
    echo -e "${RESET}"

    # Show downloaded videos
    echo -e "${RED}${BOLD} ----------> VIDEOS <-----------${RESET}"

    if find "$VIDEO_DIR" -type f | grep -q .
    then

        count=1

        while IFS= read -r file
        do

            size=$(stat -c%s "$file")
            size=$(numfmt --to=iec-i --suffix=B "$size")

            printf " %2d. %-40s %10s\n" \
                "$count" \
                "$(basename "$file")" \
                "$size"

            count=$((count+1))

        done < <(find "$VIDEO_DIR" -type f)

    else

        echo " No videos downloaded."

    fi

    echo
    # Show downloaded audios
    echo -e "${RED}${BOLD} ----------> AUDIOS <-----------${RESET}"

    if find "$AUDIO_DIR" -type f | grep -q .
    then

        count=1

        while IFS= read -r file
        do

            size=$(stat -c%s "$file")
            size=$(numfmt --to=iec-i --suffix=B "$size")

            printf " %2d. %-40s %10s\n" \
                "$count" \
                "$(basename "$file")" \
                "$size"

            count=$((count+1))

        done < <(find "$AUDIO_DIR" -type f)

    else

        echo " No audios downloaded."

    fi

    echo
    # Show downloaded playlists
    echo -e "${RED}${BOLD} ---------> PLAYLISTS <---------${RESET}"

    if find "$PLAYLIST_DIR" -mindepth 1 -maxdepth 1 -type d | grep -q .
    then

        count=1

        while IFS= read -r dir
        do

            videos=$(find "$dir" -type f | wc -l)

            printf " %2d. %-40s (%d videos)\n" \
                "$count" \
                "$(basename "$dir")" \
                "$videos"

            count=$((count+1))

        done < <(find "$PLAYLIST_DIR" -mindepth 1 -maxdepth 1 -type d)

    else

        echo " No playlists downloaded."

    fi
}