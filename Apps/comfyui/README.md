---
name: ComfyUI
site: https://www.comfy.org/
source: https://github.com/Comfy-Org/ComfyUI
keywords: [ai, image generation, stable diffusion, flux, ai art, video generation, Midjourney, Automatic1111]
screenshots: [Default workflow, Templates]
services:
  - { name: Web UI, path: /, icon: globe }
variables:
  - name: COMFYUI_MANAGER
    group: ComfyUI-Manager
    default: "true"
    description: >-
      Set to false to turn off ComfyUI-Manager, the built-in tool that
      installs custom nodes and downloads models.
  - name: COMFYUI_MANAGER_NETWORK_MODE
    group: ComfyUI-Manager
    default: personal_cloud
    description: >-
      personal_cloud lets the Manager install custom nodes when you open
      ComfyUI from another device on your network. public blocks most
      installs from other devices, private uses your own node list only,
      offline turns off downloads.
  - name: COMFYUI_MANAGER_SECURITY_LEVEL
    group: ComfyUI-Manager
    default: normal
    description: >-
      How careful the Manager is: strong, normal, normal- or weak. weak also
      allows installs from any git address and pip packages. Leave it at
      normal unless you know you need more.
  - name: COMFYUI_INSTALL_NODE_REQS
    group: Custom nodes
    default: "true"
    description: >-
      Set to false to skip reinstalling the Python packages your custom
      nodes need (their requirements.txt) when the container starts after
      an update.
  - name: COMFYUI_MULTI_USER
    group: Server
    default: "false"
    description: >-
      Set to true to keep separate settings and workflows for each user
      (pick a user on the first page). This is not a password.
  - name: COMFYUI_PREVIEW_METHOD
    group: Server
    default: auto
    description: >-
      Live previews while a picture is made: auto, latent2rgb, taesd or none.
      taesd needs the TAESD files in models/vae_approx.
  - name: COMFYUI_ARGS
    group: Server
    default: ""
    description: >-
      Extra ComfyUI command-line flags, separated by spaces, like
      --fp32-vae --cache-lru 10. The address, port, data folder and --cpu are
      already set.
---

# ComfyUI

ComfyUI lets you build image, video and audio generation pipelines by connecting nodes on a canvas, and runs them on your own server. Built here from upstream's source with the CPU version of PyTorch and ComfyUI-Manager. It runs on the CPU, so expect minutes per image; small models like SD 1.5 work best.

## Features

- Graph and node editor for Stable Diffusion 1.x, SDXL, SD3, Flux, Wan, Hunyuan and many more models
- Only re-runs the parts of a workflow that changed
- Loads ckpt and safetensors checkpoints, LoRAs, VAEs, ControlNets, upscalers and embeddings
- Saves the full workflow inside every PNG it makes; drag one back in to load it
- ComfyUI-Manager to install custom nodes and download models from the web page
- Built-in workflow templates and an HTTP and WebSocket API

## How to use

1. Open ComfyUI from your dashboard.
2. Put a model file in `/DATA/AppData/comfyui/data/models/checkpoints` with your file manager, or download one from the Manager's Model Manager.
3. Pick a template from the Templates menu, or use the default workflow, choose your model in Load Checkpoint and press Run.
4. Your images are saved in `/DATA/AppData/comfyui/data/output`.

## Before you install

There is nothing to set first. Open `http://[ZIMAOS-IP-ADDRESS]:7258` about two minutes after the first start; the address is also in the app's logs, in the box marked CREDENTIALS. ComfyUI comes with no models, so copy a checkpoint into `models/checkpoints` in the data folder (other model types have their own folders next to it). This build uses the CPU only: one picture can take a few minutes and big models like Flux need a lot of memory. ComfyUI has no password and ComfyUI-Manager can install code from the web page, so only use it on your home network. More settings are in the Variables tab and are added in the app settings.
