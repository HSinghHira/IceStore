---
site: https://github.com/AlexxIT/go2rtc
source: https://github.com/AlexxIT/go2rtc
screenshots: [Config editor, Network map]
keywords: [go2rtc, camera, rtsp, webrtc, streaming, frigate, home assistant]
---

# go2rtc

go2rtc is a small camera streaming app. It reads RTSP, ONVIF, HomeKit, USB and many other camera sources and sends them out again as RTSP, WebRTC, MSE or HLS with almost no delay, so Home Assistant, Frigate or a browser can show them.

## Features

- RTSP, RTMP, HTTP, HomeKit and ONVIF sources
- WebRTC, MSE, HLS and RTSP output
- Near zero delay
- Web page to test streams
- Two-way audio for some cameras

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8254.
2. Add your streams in go2rtc.yaml in /DATA/AppData/go2rtc/config, or in the Config tab.
3. Watch a stream from the web page or use rtsp://[ZIMAOS-IP-ADDRESS]:8255/<name>.

## Before you install

Open http://[ZIMAOS-IP-ADDRESS]:8254 after installing. The web page has no password. Set api username and password in go2rtc.yaml if others use your network.
