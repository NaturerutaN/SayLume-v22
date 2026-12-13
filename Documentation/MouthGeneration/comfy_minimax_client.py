from __future__ import annotations

import argparse
import json
import time
import urllib.parse
import urllib.request
import uuid
from pathlib import Path


COMFY = "http://127.0.0.1:8188"
OUTPUT_DIR = Path(__file__).resolve().parent / "comfy-minimax-raw"


def request_json(path: str, payload=None):
    body = None
    headers = {}
    if payload is not None:
        body = json.dumps(payload).encode("utf-8")
        headers["Content-Type"] = "application/json"
    request = urllib.request.Request(COMFY + path, body, headers)
    with urllib.request.urlopen(request, timeout=60) as response:
        return json.loads(response.read().decode("utf-8"))


def graph(
    image_name: str,
    prompt: str,
    prefix: str,
    seed: int,
    width: int,
    height: int,
    length: int,
):
    return {
        "1": {
            "class_type": "CLIPLoader",
            "inputs": {
                "clip_name": "qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors",
                "type": "minimax",
                "device": "default",
            },
        },
        "2": {
            "class_type": "VAELoader",
            "inputs": {"vae_name": "minimax_h3_video_vae_int8_convrot.safetensors"},
        },
        "3": {
            "class_type": "UNETLoader",
            "inputs": {
                "unet_name": "MiniMax-H3\\minimax_h3_fl2va_pruned_w6a8.safetensors",
                "weight_dtype": "default",
            },
        },
        "4": {
            "class_type": "MiniMaxH3TurboLoRA",
            "inputs": {
                "model": ["3", 0],
                "lora_name": "MiniMax-H3\\minimax_h3_turbo_v4_step600_ema.safetensors",
                "strength": 1.0,
                "low_vram": True,
            },
        },
        "5": {
            "class_type": "MiniMaxLowVRAMAttention",
            "inputs": {"model": ["4", 0], "head_chunks": 4},
        },
        "6": {
            "class_type": "LoadImage",
            "inputs": {"image": image_name, "upload": "image"},
        },
        "7": {
            "class_type": "MiniMaxH3ImageToVideo",
            "inputs": {
                "clip": ["1", 0],
                "vae": ["2", 0],
                "prompt": prompt,
                "width": width,
                "height": height,
                "length": length,
                "first_frame": ["6", 0],
            },
        },
        "8": {
            "class_type": "BasicGuider",
            "inputs": {"model": ["5", 0], "conditioning": ["7", 0]},
        },
        "9": {
            "class_type": "BasicScheduler",
            "inputs": {
                "model": ["5", 0],
                "scheduler": "simple",
                "steps": 4,
                "denoise": 1.0,
            },
        },
        "10": {
            "class_type": "RandomNoise",
            "inputs": {"noise_seed": seed},
        },
        "11": {
            "class_type": "MiniMaxH3TurboSampler",
            "inputs": {},
        },
        "12": {
            "class_type": "SamplerCustomAdvanced",
            "inputs": {
                "noise": ["10", 0],
                "guider": ["8", 0],
                "sampler": ["11", 0],
                "sigmas": ["9", 0],
                "latent_image": ["7", 1],
            },
        },
        "13": {
            "class_type": "VAEDecode",
            "inputs": {"samples": ["12", 0], "vae": ["2", 0]},
        },
        "14": {
            "class_type": "SaveImage",
            "inputs": {"images": ["13", 0], "filename_prefix": prefix},
        },
        "15": {
            "class_type": "VAELoader",
            "inputs": {"vae_name": "minimax_h3_audio_vae_fp32.safetensors"},
        },
        "16": {
            "class_type": "VAEDecodeAudio",
            "inputs": {"samples": ["12", 0], "vae": ["15", 0]},
        },
        "17": {
            "class_type": "SaveAudio",
            "inputs": {"audio": ["16", 0], "filename_prefix": prefix + "_audio"},
        },
    }


def generate(
    image_name: str,
    prompt: str,
    prefix: str,
    seed: int,
    width: int,
    height: int,
    length: int,
):
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    payload = {
        "prompt": graph(image_name, prompt, prefix, seed, width, height, length),
        "client_id": str(uuid.uuid4()),
    }
    prompt_id = request_json("/prompt", payload)["prompt_id"]
    print(f"QUEUED {prompt_id} {prefix}", flush=True)
    deadline = time.time() + 3600
    while time.time() < deadline:
        history = request_json(f"/history/{prompt_id}")
        if prompt_id in history:
            record = history[prompt_id]
            if record.get("status", {}).get("status_str") == "error":
                raise RuntimeError(json.dumps(record.get("status"), ensure_ascii=False))
            media = []
            for output in record.get("outputs", {}).values():
                media.extend(output.get("images", []))
                media.extend(output.get("audio", []))
            saved = []
            for item in media:
                query = urllib.parse.urlencode(
                    {
                        "filename": item["filename"],
                        "subfolder": item.get("subfolder", ""),
                        "type": item.get("type", "output"),
                    }
                )
                target = OUTPUT_DIR / item["filename"]
                with urllib.request.urlopen(f"{COMFY}/view?{query}", timeout=120) as response:
                    target.write_bytes(response.read())
                saved.append(str(target))
            print(f"SAVED {len(saved)} frames for {prefix}", flush=True)
            return saved

        queue = request_json("/queue")
        running = any(item[1] == prompt_id for item in queue.get("queue_running", []))
        pending = any(item[1] == prompt_id for item in queue.get("queue_pending", []))
        print(f"WAIT {prefix} running={running} pending={pending}", flush=True)
        time.sleep(8)
    raise TimeoutError(prefix)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("image_name")
    parser.add_argument("prompt")
    parser.add_argument("prefix")
    parser.add_argument("--seed", type=int, default=880424)
    parser.add_argument("--width", type=int, default=640)
    parser.add_argument("--height", type=int, default=384)
    parser.add_argument("--length", type=int, default=22)
    args = parser.parse_args()
    generate(
        args.image_name,
        args.prompt,
        args.prefix,
        args.seed,
        args.width,
        args.height,
        args.length,
    )


if __name__ == "__main__":
    main()
