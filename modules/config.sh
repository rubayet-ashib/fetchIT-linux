#!/bin/bash

# Define directories
DATA_DIR="$PROJECT_DIR/data"
DOWNLOAD_DIR="$PROJECT_DIR/downloads"
VIDEO_DIR="$DOWNLOAD_DIR/videos"
AUDIO_DIR="$DOWNLOAD_DIR/audios"
PLAYLIST_DIR="$DOWNLOAD_DIR/playlists"

# Create required directories if they don't exist
mkdir -p "$DATA_DIR"
mkdir -p "$DOWNLOAD_DIR"
mkdir -p "$VIDEO_DIR"
mkdir -p "$AUDIO_DIR"
mkdir -p "$PLAYLIST_DIR"

# Define history.csv
HISTORY_FILE="$DATA_DIR/history.csv"

# Create history file if it doesn't exist
if [[ ! -f "$HISTORY_FILE" ]]
then touch "$HISTORY_FILE"
fi

# Define templates
VIDEO_TEMPLATE="$VIDEO_DIR/%(title)s.%(ext)s"
AUDIO_TEMPLATE="$AUDIO_DIR/%(title)s.%(ext)s"
PLAYLIST_TEMPLATE="$PLAYLIST_DIR/%(playlist)s/%(playlist_index)s - %(title)s.%(ext)s"
