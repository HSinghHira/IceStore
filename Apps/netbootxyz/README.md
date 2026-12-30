---
site: https://netboot.xyz
source: https://github.com/netbootxyz/docker-netbootxyz
screenshots: [Web page]
keywords: [PXE, network boot, TFTP, iPXE, OS installer, live CD, Linux, homelab]
variables:
  - name: MENU_VERSION
    group: Menus
    default: ""
    description: >-
      A fixed netboot.xyz menu version. Empty means the latest.
  - name: TFTPD_OPTS
    group: TFTP
    default: ""
    description: >-
      Extra TFTP options such as --tftp-single-port
---

# netboot.xyz

netboot.xyz lets the computers on your network start over the network and pick an operating system from a menu, with no USB stick or disc. Install Linux distributions, run live systems and tools, or boot your own images. This app runs the TFTP server and a web page where you edit the boot menus and download live images to keep on your server.

## Features

- A PXE boot menu with dozens of operating systems and tools
- TFTP server for network booting
- Web page to edit menus and upgrade menu versions
- Local copies of live images served from your server
- Works with BIOS and UEFI computers
- Your own custom menu entries

## How to use

1. Open http://[ZIMAOS-IP-ADDRESS]:8630 in your browser to see the netboot.xyz page.
2. In your router's DHCP settings, set the next server to your ZimaOS IP address and the boot file to netboot.xyz.kpxe for BIOS or netboot.xyz.efi for UEFI.
3. Start a computer and choose network boot or PXE in its boot menu.
4. Pick an operating system from the menu.

## Before you install

netboot.xyz uses the host network. It uses port 69 for TFTP and ports 8630 and 8631 on your ZimaOS. Network booting also needs a DHCP setting on your router. See the netboot.xyz docs for your router. More settings are in the Variables tab; add them in the app settings.
