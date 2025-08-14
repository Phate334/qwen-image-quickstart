#!/usr/bin/env bash

# Detect available download tool and define a download() helper
if command -v wget >/dev/null 2>&1; then
    download() { wget -nv -O "$2" "$1"; }
elif command -v curl >/dev/null 2>&1; then
    download() { curl -fL --retry 3 -o "$2" "$1"; }
else
    echo "[ERROR] Neither wget nor curl is available. Please install one of them." >&2
    exit 1
fi

script_dir="$(CDPATH= cd -- "$(dirname -- "$0")" >/dev/null 2>&1 && pwd -P)"
models_dir="$script_dir/models"

mkdir -p "$models_dir" || { echo "Failed to ensure $models_dir" >&2; exit 1; }

for d in diffusion_models loras text_encoders vae; do
    mkdir -p "$models_dir/$d" || { echo "Failed to ensure $models_dir/$d" >&2; exit 1; }
done

# Ensure at least 50GB free space on the filesystem hosting models_dir
required_gb=40
required_kb=$(( required_gb * 1024 * 1024 ))
avail_kb="$(df -Pk "$models_dir" | awk 'NR==2{print $4}')"

if [ -z "$avail_kb" ] || ! [[ "$avail_kb" =~ ^[0-9]+$ ]]; then
    echo "[ERROR] Failed to determine free space for $models_dir" >&2
    exit 1
fi

if [ "$avail_kb" -lt "$required_kb" ]; then
    avail_gb="$(awk -v kb="$avail_kb" 'BEGIN{printf "%.2f", kb/1024/1024}')"
    echo "[ERROR] Not enough free space on filesystem for $models_dir. Required: ${required_gb}GB, Available: ${avail_gb}GB" >&2
    exit 1
fi

# Download each model into its corresponding directory
while read -r subdir url; do
    [ -z "$subdir" ] && continue
    filename="$(basename "$url")"
    dest="$models_dir/$subdir/$filename"
    tmp="${dest}.part"

    if [ -f "$dest" ]; then
        echo "[SKIP] Already exists: $dest"
        continue
    fi

    echo "[INFO] Downloading $url -> $dest"
    if download "$url" "$tmp"; then
        mv -f "$tmp" "$dest"
    else
        echo "[ERROR] Failed to download: $url" >&2
        rm -f "$tmp"
        exit 1
    fi
done <<'EOF'
diffusion_models https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/diffusion_models/qwen_image_fp8_e4m3fn.safetensors
loras https://huggingface.co/lightx2v/Qwen-Image-Lightning/resolve/main/Qwen-Image-Lightning-4steps-V1.0-bf16.safetensors
text_encoders https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors
vae https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/vae/qwen_image_vae.safetensors
EOF
