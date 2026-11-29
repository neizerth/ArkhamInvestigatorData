#!/bin/bash
set -e

CACHE_DIR="./cache/downloads/thumbnails"

AVIF_PROCESS="./cli/convert/avif/_process.sh"
WEBP_PROCESS="./cli/convert/webp/_process.sh"

out_dir="./dist/images"
failed=0

# Check if cache directory exists
if [[ ! -d "$CACHE_DIR" ]]; then
    echo "Error: Cache directory $CACHE_DIR does not exist"
    exit 1
fi

convert_to_avif() {
    local infile="$1"
    local avif_out="$2"
    local extension="${infile##*.}"

    # avifenc cannot read WebP — decode to PNG first
    if [[ "$extension" == "webp" ]]; then
        local tmp_png
        tmp_png=$(mktemp "${TMPDIR:-/tmp}/thumbXXXXXX.png")
        if ! dwebp "$infile" -o "$tmp_png" >/dev/null 2>&1; then
            echo "Error: failed to decode WebP: $(basename "$infile")"
            rm -f "$tmp_png"
            return 1
        fi
        bash "$AVIF_PROCESS" "$tmp_png" "$avif_out"
        local status=$?
        rm -f "$tmp_png"
        return $status
    fi

    bash "$AVIF_PROCESS" "$infile" "$avif_out"
}

# Process each file in the cache directory
for infile in "$CACHE_DIR"/*; do
    # Skip if no files found
    [[ ! -f "$infile" ]] && continue
    
    # Get base filename without extension
    filename=$(basename "$infile")
    base_name="${filename%.*}"
    extension="${filename##*.}"
    
    # Skip already-encoded sources
    [[ "$extension" == "avif" ]] && continue
    
    # Generate output filenames
    avif_out="${out_dir}/avif/square/${base_name}.avif"
    webp_out="${out_dir}/webp/square/${base_name}.webp"
    
    # Create output directories
    mkdir -p "${out_dir}/avif/square"
    mkdir -p "${out_dir}/webp/square"
    
    # Convert to AVIF (skip if already exists)
    if [[ ! -f "$avif_out" ]]; then
        echo "Converting to AVIF: $(basename "$infile") -> $(basename "$avif_out")"
        if ! convert_to_avif "$infile" "$avif_out"; then
            echo "Error: AVIF conversion failed for $(basename "$infile")"
            failed=1
        fi
    else
        echo "Skipping AVIF conversion (already exists): $(basename "$avif_out")"
    fi
    
    # Convert to WebP (skip if already exists)
    if [[ ! -f "$webp_out" ]]; then
        if [[ "$extension" == "webp" ]]; then
            echo "Copying WebP: $(basename "$infile") -> $(basename "$webp_out")"
            cp "$infile" "$webp_out"
        else
            echo "Converting to WebP: $(basename "$infile") -> $(basename "$webp_out")"
            if ! bash "$WEBP_PROCESS" "$infile" "$webp_out"; then
                echo "Error: WebP conversion failed for $(basename "$infile")"
                failed=1
            fi
        fi
    else
        echo "Skipping WebP conversion (already exists): $(basename "$webp_out")"
    fi
done

if [[ "$failed" -ne 0 ]]; then
    echo "Conversion completed with errors!"
    exit 1
fi

echo "Conversion completed!"
