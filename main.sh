#!/bin/bash

# Define project directory
export PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load modules
source "$PROJECT_DIR/modules/config.sh"
source "$PROJECT_DIR/modules/ui.sh"
source "$PROJECT_DIR/modules/history.sh"
source "$PROJECT_DIR/modules/downloader.sh"
source "$PROJECT_DIR/modules/manager.sh"
source "$PROJECT_DIR/modules/stats.sh"

# Check dependencies
check_dependencies() {
    for app in yt-dlp ffmpeg deno
    do
        if ! command -v "$app" >/dev/null 2>/dev/null
        then
            error "$app is not installed."
            read -r -p "Do you want to install the program? (Y/N): " choice

            if [ "$choice" = "Y" ] || [ "$choice" = "y" ]
            then
                # Install the required program
                if [ "$app" = "yt-dlp" ]
                then
                    sudo wget https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -O /usr/local/bin/yt-dlp
                    sudo chmod a+rx /usr/local/bin/yt-dlp
                elif [ "$app" = "ffmpeg" ]
                then sudo snap install ffmpeg
                else
                    if ! command -v curl >/dev/null 2>/dev/null
                    then sudo apt install curl
                    fi

                    curl -fsSL https://deno.land/install.sh | sh -s -- -y
                fi

                # Check whether the program installed or not
                if command -v "$app" >/dev/null 2>/dev/null
                then
                    success "$app installed successfully."
                    pause
                else
                    error "Failed to install $app"
                    exit 1
                fi

            elif [ "$choice" = "N" ] || [ "$choice" = "n" ]
            then exit 1
            else
                error "Invalid input!"
                exit 1
            fi
        fi
    done
}

# Update dependencies
update_dependencies() {
    sudo yt-dlp --update
    sudo snap refresh ffmpeg
    deno upgrade
}

# Define main() funciton
main() {

    while true
    do

        # Show banner
        banner

        # Show options
        echo "1. Download Video"
        echo "2. Download Audio"
        echo "3. Download Playlist"
        echo "4. Show Video Details"
        echo "5. View Downloads"
        echo "6. History"
        echo "7. Statistics"
        echo "8. Update Dependencies (Recommended if Downloads Fail)"
        echo "9. Exit"
        echo

        # Take choice input
        read -p "Choose an option: " choice

        if [ "$choice" = "1" ]
        then download_video

        elif [ "$choice" = "2" ]
        then download_audio

        elif [ "$choice" = "3" ]
        then download_playlist

        elif [ "$choice" = "4" ]
        then video_info

        elif [ "$choice" = "5" ]
        then view_downloads

        elif [ "$choice" = "6" ]
        then view_history

        elif [ "$choice" = "7" ]
        then show_statistics

        elif [ "$choice" = "8" ]
        then update_dependencies

        elif [ "$choice" = "9" ]
        then
            clear
            success "Goodbye!"
            exit
        else error "Invalid operation!"
        fi

        # Pause after each operation
        pause

    done
}

### PROGRAM STARTS HERE ###

# Check dependencies each time program starts
check_dependencies

# Call main() function
main
