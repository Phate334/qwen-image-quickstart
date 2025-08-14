# Qwen-Image Lightning Quickstart

This project provides a quickstart for running ComfyUI inference with Qwen-Image Lightning.

## Download Models

```bash
./download_model.sh
```

This script downloads four files to `./models`:
- diffusion_models: [qwen_image_fp8_e4m3fn.safetensors](https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/diffusion_models/qwen_image_fp8_e4m3fn.safetensors) (20.4 GB)
- loras: [Qwen-Image-Lightning-4steps-V1.0-bf16.safetensors](https://huggingface.co/lightx2v/Qwen-Image-Lightning/resolve/main/Qwen-Image-Lightning-4steps-V1.0-bf16.safetensors) (850 MB)
- text_encoders: [qwen_2.5_vl_7b_fp8_scaled.safetensors](https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors) (9.38 GB)
- vae: [qwen_image_vae.safetensors](https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI/resolve/main/split_files/vae/qwen_image_vae.safetensors) (254 MB)

## Run ComfyUI Container

```bash
docker compose up -d
docker compose logs -f
# wait until all startup tasks complete
```

Open http://localhost:8188 and enter your prompts in the Prompt node.

## Update ComfyUI

This project uses the [zhangp365/comfyui](https://hub.docker.com/r/zhangp365/comfyui) image, which is built daily. To update to the latest version, run:

```bash
docker compose pull
```

## Benchmark Results

Using the 4-step Lightning LoRA model to generate 1328×1328 images:

- L40 48GB: ~9s per image. 
- A40 48GB: ~11s per image.
- V100 32GB: transfers data during the VAE step and takes ~60s per image. Caching the model in RAM and generating 768×768 images can reduce the time to ~15s.
