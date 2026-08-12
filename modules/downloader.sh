#!/bin/bash

# Define global variables
browsers=("none" "brave" "chrome" "chromium" "edge" "firefox" "opera" "safari" "vivaldi" "whale")

# Get browser
get_browser() {

    # Check whether browser is previously selected or not
    if [[ -v selected_browser ]]
    then return 0
    fi

    info "YouTube requires additional verification."
    read -r -p "Would you like fetchIT to use browser cookies and retry? (Y/N): " choice

    if [ "$choice" = "Y" ] || [ "$choice" = "y" ]
    then
        echo "1. Brave"
        echo "2. Chrome"
        echo "3. Chromium"
        echo "4. Edge"
        echo "5. Firefox"
        echo "6. Opera"
        echo "7. Safari"
        echo "8. Vivaldi"
        echo "9. Whale"
        echo

        read -r -p "Select the browser you're signed in to: " browser_choice

        if [[ "$browser_choice" =~ ^[1-9]$ ]]
        then
            selected_browser=${browsers[$browser_choice]}
            return 0
        else
            error "Invalid input!"
            pause
            # Call main() function
            main
        fi  

    elif [ "$choice" = "N" ] || [ "$choice" = "n" ]
    then return 1
    else
        error "Invalid input!"
        pause
        # Call main() function
        main
    fi
}

# Verify authentication
verify_auth() {
    local url="$1"
    local log_file
    local status

    # Perform video title extraction simulation & store exit code
    log_file=$(yt-dlp --simulate --print "%(title)s" "$url" 2>&1)
    status=$?

    if [ "$status" -eq 0 ]
    then return 0
    else
        if echo "$log_file" | grep -qiE "Sign in to confirm|not a bot|HTTP Error 429|--cookies-from-browser|--cookies"
        then return 1 # Browser authentication required
        else return 2 # Connection failed
        fi
    fi
}

# Get video info
get_video_info() {
    local url="$1"

    # Verify authentication
    verify_auth "$url"
    auth_status=$?

    if [ "$auth_status" -eq 0 ]
    then
        # Fetch data normally
        local info

        info=$(yt-dlp \
            --skip-download \
            --print "%(title)s" \
            --print "%(uploader)s" \
            --print "%(duration_string)s" \
            "$url")

        TITLE=$(echo "$info" | sed -n '1p')
        CHANNEL=$(echo "$info" | sed -n '2p')
        DURATION=$(echo "$info" | sed -n '3p')

        return 0

    elif [ "$auth_status" -eq 1 ]
    then
        # Get browser
        if ! get_browser
        then
            return 1
        fi

        # Fetch data with authentication fallback
        echo "Using cookies from $selected_browser..."

        local info

        info=$(yt-dlp \
            --cookies-from-browser "$selected_browser" \
            --skip-download \
            --print "%(title)s" \
            --print "%(uploader)s" \
            --print "%(duration_string)s" \
            "$url")

        TITLE=$(echo "$info" | sed -n '1p')
        CHANNEL=$(echo "$info" | sed -n '2p')
        DURATION=$(echo "$info" | sed -n '3p')

        return 0

    else
        error "Something went wrong. Please try again!"
        return 1
    fi
}

# Download video
download_video() {
    read -r -p "Enter video URL: " url

    info "Downloading..."

    # Get video info
    if ! get_video_info "$url"
    then
        error "Download failed. Please try again!"
        return 1
    fi

    if [ "$auth_status" -eq 0 ]
    then
        # Download normally
        if yt-dlp \
        -f "bestvideo+bestaudio/best" \
        -o "$VIDEO_TEMPLATE" \
        "$url"
        then

            save_history "Video" "$url"

            success "Download Complete."

            return 0

        else

            error "Download Failed."
            return 1

        fi

    elif [ "$auth_status" -eq 1 ]
    then
        # Download with authentication fallback
        if yt-dlp \
        --cookies-from-browser "$selected_browser" \
        -f "bestvideo+bestaudio/best" \
        -o "$VIDEO_TEMPLATE" \
        "$url"
        then

            save_history "Video" "$url"

            success "Download Complete."

            return 0

        else

            error "Download Failed."
            return 1

        fi
    else
        error "Something went wrong. Please try again!"
        return 1
    fi
}

# Download audio
download_audio() {
    read -r -p "Enter video URL: " url

    info "Downloading..."
    
    # Get video info
    if ! get_video_info "$url"
    then
        error "Download failed. Please try again!"
        return 1
    fi

    if [ "$auth_status" -eq 0 ]
    then
        # Download normally
        if yt-dlp \
        -x \
        --audio-format mp3 \
        -o "$AUDIO_TEMPLATE" \
        "$url"
        then

            save_history "Audio" "$url"

            success "Download Complete."

            return 0

        else

            error "Download Failed."
            return 1

        fi

    elif [ "$auth_status" -eq 1 ]
    then
        # Download with authentication fallback
        if yt-dlp \
        --cookies-from-browser "$selected_browser" \
        -x \
        --audio-format mp3 \
        -o "$AUDIO_TEMPLATE" \
        "$url"
        then

            save_history "Audio" "$url"

            success "Download Complete."

            return 0

        else

            error "Download Failed."
            return 1

        fi
        
    else
        error "Something went wrong. Please try again!"
        return 1
    fi
}

# Download playlist
download_playlist() {
    read -r -p "Enter playlist URL: " url

    info "Fetching playlist information..."

    # Verify authentication
    verify_auth "$url"
    auth_status=$?

    if [ "$auth_status" -eq 0 ]
    then
        # Fetch data normally
        local info

        info=$(yt-dlp \
            --flat-playlist --playlist-items 1 \
            --print "%(playlist_title)s" \
            --print "%(channel)s" \
            "$url")

        playlist_title=$(echo "$info" | sed -n '1p')
        playlist_channel=$(echo "$info" | sed -n '2p')

        video_count=$(yt-dlp --flat-playlist --print "%(id)s" "$url" | wc -l)

    elif [ "$auth_status" -eq 1 ]
    then
        # Get browser
        if ! get_browser
        then
            error "Video metadata extraction failed. Please try again!"
            return 1
        fi
        
        # Fetch data with authentication fallback
        echo "Using cookies from $selected_browser..."

        local info

        info=$(yt-dlp \
            --cookies-from-browser "$selected_browser" \
            --flat-playlist --playlist-items 1 \
            --print "%(playlist_title)s" \
            --print "%(channel)s" \
            "$url")

        playlist_title=$(echo "$info" | sed -n '1p')
        playlist_channel=$(echo "$info" | sed -n '2p')

        video_count=$(yt-dlp --cookies-from-browser "$selected_browser" --flat-playlist --print "%(id)s" "$url" | wc -l)
            
    else
        error "Something went wrong. Please try again!"
        return 1
    fi

    info "Downloading playlist..."

    if [ "$auth_status" -eq 0 ]
    then
        # Download normally
        if yt-dlp \
        -o "$PLAYLIST_TEMPLATE" \
        "$url"
        then

            save_playlist_history "$playlist_title" "$playlist_channel" "$video_count" "$url"

            success "Playlist Download Complete."

            return 0

        else

            error "Download Failed."
            return 1

        fi

    elif [ "$auth_status" -eq 1 ]
    then
        # Download with authentication fallback
        if yt-dlp \
        --cookies-from-browser "$selected_browser" \
        -o "$PLAYLIST_TEMPLATE" \
        "$url"
        then

            save_playlist_history "$playlist_title" "$playlist_channel" "$video_count" "$url"

            success "Playlist Download Complete."

            return 0

        else

            error "Download Failed."
            return 1

        fi
    else
        error "Something went wrong. Please try again!"
        return 1
    fi
}

# Video Info
video_info() {
    read -r -p "Enter video URL: " url

    info "Fetching video information. Please wait..."

    # Verify authentication
    verify_auth "$url"
    auth_status=$?

    if [ "$auth_status" -eq 0 ]
    then
        # Show banner
        clear
        echo -e "${CYAN}${BOLD}"
        echo " ============================="
        echo "|           DETAILS           |"
        echo " ============================="
        echo -e "${RESET}"

        # Fetch data normally
        yt-dlp \
        --skip-download \
        --print "Title       : %(title)s" \
        --print "Channel     : %(uploader)s" \
        --print "Duration    : %(duration_string)s" \
        --print "Views       : %(view_count)s" \
        --print "Upload Date : %(upload_date)s" \
        --print "Resolution  : %(resolution)s" \
        "$url"

        return 0

    elif [ "$auth_status" -eq 1 ]
    then
        # Get browser
        if ! get_browser
        then
            error "Video metadata extraction failed. Please try again!"
            return 1
        fi
        
        # Fetch data with authentication fallback
        echo "Using cookies from $selected_browser..."

        # Show banner
        clear
        echo -e "${CYAN}${BOLD}"
        echo " ============================="
        echo "|           DETAILS           |"
        echo " ============================="
        echo -e "${RESET}"

        yt-dlp \
        --cookies-from-browser "$selected_browser" \
        --skip-download \
        --print "Title       : %(title)s" \
        --print "Channel     : %(uploader)s" \
        --print "Duration    : %(duration_string)s" \
        --print "Views       : %(view_count)s" \
        --print "Upload Date : %(upload_date)s" \
        --print "Resolution  : %(resolution)s" \
        "$url"

        return 0

    else
        error "Something went wrong. Please try again!"
        return 1
    fi
}