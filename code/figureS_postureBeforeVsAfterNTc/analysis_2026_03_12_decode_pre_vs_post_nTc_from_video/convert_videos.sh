#!/bin/bash

# Define the directories
INPUT_DIR="/Users/thomas/data/Video/raw"
OUTPUT_DIR="/Users/thomas/data/Video"

# Loop through all .mp4 files in the raw folder
for input_path in "$INPUT_DIR"/*.mp4; do
    
    # Extract the filename without the path and without the extension
    filename=$(basename "$input_path" .mp4)
    output_path="$OUTPUT_DIR/${filename}_fixed.mp4"
    
    # Check if the output file already exists
    if [[ -f "$output_path" ]]; then
        echo "Skipping: '$filename' (Fixed version already exists)"
    else
        echo "Processing: $filename"
        
        ffmpeg -i "$input_path" \
               -c:v libx264 -crf 18 -pix_fmt yuv420p \
               -vsync 0 -copyts -sws_flags neighbor \
               "$output_path"
    fi

done

echo "Done!"