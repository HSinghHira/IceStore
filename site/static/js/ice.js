{
const I = {"search": "<circle cx=\"11\" cy=\"11\" r=\"8\" /> <path d=\"m21 21-4.3-4.3\" />", "arrow-left": "<path d=\"m12 19-7-7 7-7\" /> <path d=\"M19 12H5\" />", "arrow-right": "<path d=\"M5 12h14\" /> <path d=\"m12 5 7 7-7 7\" />", "copy": "<rect width=\"14\" height=\"14\" x=\"8\" y=\"8\" rx=\"2\" ry=\"2\" /> <path d=\"M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2\" />", "check": "<path d=\"M20 6 9 17l-5-5\" />", "link": "<path d=\"M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71\" /> <path d=\"M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71\" />", "github": "<path d=\"M15 22v-4a4.8 4.8 0 0 0-1-3.5c3 0 6-2 6-5.5.08-1.25-.27-2.48-1-3.5.28-1.15.28-2.35 0-3.5 0 0-1 0-3 1.5-2.64-.5-5.36-.5-8 0C6 2 5 2 5 2c-.3 1.15-.3 2.35 0 3.5A5.403 5.403 0 0 0 4 9c0 3.5 3 5.5 6 5.5-.39.49-.68 1.05-.85 1.65-.17.6-.22 1.23-.15 1.85v4\" /> <path d=\"M9 18c-4.51 2-5-2-7-2\" />", "rss": "<path d=\"M4 11a9 9 0 0 1 9 9\" /> <path d=\"M4 4a16 16 0 0 1 16 16\" /> <circle cx=\"5\" cy=\"19\" r=\"1\" />", "plus": "<path d=\"M5 12h14\" /> <path d=\"M12 5v14\" />", "x": "<path d=\"M18 6 6 18\" /> <path d=\"m6 6 12 12\" />", "chevron-right": "<path d=\"m9 18 6-6-6-6\" />", "chevron-left": "<path d=\"m15 18-6-6 6-6\" />", "chevron-down": "<path d=\"m6 9 6 6 6-6\" />", "external-link": "<path d=\"M15 3h6v6\" /> <path d=\"M10 14 21 3\" /> <path d=\"M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6\" />", "layers": "<path d=\"M12.83 2.18a2 2 0 0 0-1.66 0L2.6 6.08a1 1 0 0 0 0 1.83l8.58 3.91a2 2 0 0 0 1.66 0l8.58-3.9a1 1 0 0 0 0-1.83z\" /> <path d=\"M2 12a1 1 0 0 0 .58.91l8.6 3.91a2 2 0 0 0 1.65 0l8.58-3.9A1 1 0 0 0 22 12\" /> <path d=\"M2 17a1 1 0 0 0 .58.91l8.6 3.91a2 2 0 0 0 1.65 0l8.58-3.9A1 1 0 0 0 22 17\" />", "package": "<path d=\"M11 21.73a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73z\" /> <path d=\"M12 22V12\" /> <path d=\"m3.3 7 7.703 4.734a2 2 0 0 0 1.994 0L20.7 7\" /> <path d=\"m7.5 4.27 9 5.15\" />", "clock": "<circle cx=\"12\" cy=\"12\" r=\"10\" /> <polyline points=\"12 6 12 12 16 14\" />", "refresh-cw": "<path d=\"M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8\" /> <path d=\"M21 3v5h-5\" /> <path d=\"M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16\" /> <path d=\"M8 16H3v5\" />", "memory-stick": "<path d=\"M6 19v-3\" /> <path d=\"M10 19v-3\" /> <path d=\"M14 19v-3\" /> <path d=\"M18 19v-3\" /> <path d=\"M8 11V9\" /> <path d=\"M16 11V9\" /> <path d=\"M12 11V9\" /> <path d=\"M2 15h20\" /> <path d=\"M2 7a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v1.1a2 2 0 0 0 0 3.837V17a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2v-5.1a2 2 0 0 0 0-3.837Z\" />", "cpu": "<rect width=\"16\" height=\"16\" x=\"4\" y=\"4\" rx=\"2\" /> <rect width=\"6\" height=\"6\" x=\"9\" y=\"9\" rx=\"1\" /> <path d=\"M15 2v2\" /> <path d=\"M15 20v2\" /> <path d=\"M2 15h2\" /> <path d=\"M2 9h2\" /> <path d=\"M20 15h2\" /> <path d=\"M20 9h2\" /> <path d=\"M9 2v2\" /> <path d=\"M9 20v2\" />", "server": "<rect width=\"20\" height=\"8\" x=\"2\" y=\"2\" rx=\"2\" ry=\"2\" /> <rect width=\"20\" height=\"8\" x=\"2\" y=\"14\" rx=\"2\" ry=\"2\" /> <line x1=\"6\" x2=\"6.01\" y1=\"6\" y2=\"6\" /> <line x1=\"6\" x2=\"6.01\" y1=\"18\" y2=\"18\" />", "terminal": "<polyline points=\"4 17 10 11 4 5\" /> <line x1=\"12\" x2=\"20\" y1=\"19\" y2=\"19\" />", "book-open": "<path d=\"M12 7v14\" /> <path d=\"M3 18a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h5a4 4 0 0 1 4 4 4 4 0 0 1 4-4h5a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1h-6a3 3 0 0 0-3 3 3 3 0 0 0-3-3z\" />", "globe": "<circle cx=\"12\" cy=\"12\" r=\"10\" /> <path d=\"M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20\" /> <path d=\"M2 12h20\" />", "play": "<polygon points=\"6 3 20 12 6 21 6 3\" />", "command": "<path d=\"M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3\" />", "sun": "<circle cx=\"12\" cy=\"12\" r=\"4\" /> <path d=\"M12 2v2\" /> <path d=\"M12 20v2\" /> <path d=\"m4.93 4.93 1.41 1.41\" /> <path d=\"m17.66 17.66 1.41 1.41\" /> <path d=\"M2 12h2\" /> <path d=\"M20 12h2\" /> <path d=\"m6.34 17.66-1.41 1.41\" /> <path d=\"m19.07 4.93-1.41 1.41\" />", "moon": "<path d=\"M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z\" />", "monitor": "<rect width=\"20\" height=\"14\" x=\"2\" y=\"3\" rx=\"2\" /> <line x1=\"8\" x2=\"16\" y1=\"21\" y2=\"21\" /> <line x1=\"12\" x2=\"12\" y1=\"17\" y2=\"21\" />", "image": "<rect width=\"18\" height=\"18\" x=\"3\" y=\"3\" rx=\"2\" ry=\"2\" /> <circle cx=\"9\" cy=\"9\" r=\"2\" /> <path d=\"m21 15-3.086-3.086a2 2 0 0 0-2.828 0L6 21\" />", "list-filter": "<path d=\"M3 6h18\" /> <path d=\"M7 12h10\" /> <path d=\"M10 18h4\" />", "arrow-up-right": "<path d=\"M7 7h10v10\" /> <path d=\"M7 17 17 7\" />", "info": "<circle cx=\"12\" cy=\"12\" r=\"10\" /> <path d=\"M12 16v-4\" /> <path d=\"M12 8h.01\" />", "circle-alert": "<circle cx=\"12\" cy=\"12\" r=\"10\" /> <line x1=\"12\" x2=\"12\" y1=\"8\" y2=\"12\" /> <line x1=\"12\" x2=\"12.01\" y1=\"16\" y2=\"16\" />", "arrow-up-down": "<path d=\"m21 16-4 4-4-4\" /> <path d=\"M17 20V4\" /> <path d=\"m3 8 4-4 4 4\" /> <path d=\"M7 4v16\" />", "sparkle": "<path d=\"M9.937 15.5A2 2 0 0 0 8.5 14.063l-6.135-1.582a.5.5 0 0 1 0-.962L8.5 9.936A2 2 0 0 0 9.937 8.5l1.582-6.135a.5.5 0 0 1 .963 0L14.063 8.5A2 2 0 0 0 15.5 9.937l6.135 1.581a.5.5 0 0 1 0 .964L15.5 14.063a2 2 0 0 0-1.437 1.437l-1.582 6.135a.5.5 0 0 1-.963 0z\" />", "circle-help": "<circle cx=\"12\" cy=\"12\" r=\"10\" /> <path d=\"M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3\" /> <path d=\"M12 17h.01\" />", "shield-check": "<path d=\"M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z\" /> <path d=\"m9 12 2 2 4-4\" />", "scale": "<path d=\"m16 16 3-8 3 8c-.87.65-1.92 1-3 1s-2.13-.35-3-1Z\" /> <path d=\"m2 16 3-8 3 8c-.87.65-1.92 1-3 1s-2.13-.35-3-1Z\" /> <path d=\"M7 21h10\" /> <path d=\"M12 3v18\" /> <path d=\"M3 7h2c2 0 5-1 7-2 2 1 5 2 7 2h2\" />", "box": "<path d=\"M21 8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16Z\" /> <path d=\"m3.3 7 8.7 5 8.7-5\" /> <path d=\"M12 22V12\" />"};
Object.assign(I, {"briefcase": "<path d=\"M16 20V4a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16\" /><rect width=\"20\" height=\"14\" x=\"2\" y=\"6\" rx=\"2\" />", "clipboard-check": "<rect width=\"8\" height=\"4\" x=\"8\" y=\"2\" rx=\"1\" ry=\"1\" /><path d=\"M16 4h2a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2h2\" /><path d=\"m9 14 2 2 4-4\" />", "tv-minimal-play": "<path d=\"M15.033 9.44a.647.647 0 0 1 0 1.12l-4.065 2.352a.645.645 0 0 1-.968-.56V7.648a.645.645 0 0 1 .967-.56z\" /><path d=\"M7 21h10\" /><rect width=\"20\" height=\"14\" x=\"2\" y=\"3\" rx=\"2\" />", "square-terminal": "<path d=\"m7 11 2-2-2-2\" /><path d=\"M11 13h4\" /><rect width=\"18\" height=\"18\" x=\"3\" y=\"3\" rx=\"2\" ry=\"2\" />", "globe": "<circle cx=\"12\" cy=\"12\" r=\"10\" /><path d=\"M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20\" /><path d=\"M2 12h20\" />", "bot": "<path d=\"M12 8V4H8\" /><rect width=\"16\" height=\"12\" x=\"4\" y=\"8\" rx=\"2\" /><path d=\"M2 14h2\" /><path d=\"M20 14h2\" /><path d=\"M15 13v2\" /><path d=\"M9 13v2\" />", "messages-square": "<path d=\"M16 10a2 2 0 0 1-2 2H6.828a2 2 0 0 0-1.414.586l-2.202 2.202A.71.71 0 0 1 2 14.286V4a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z\" /><path d=\"M20 9a2 2 0 0 1 2 2v10.286a.71.71 0 0 1-1.212.502l-2.202-2.202A2 2 0 0 0 17.172 19H10a2 2 0 0 1-2-2v-1\" />", "blocks": "<path d=\"M10 22V7a1 1 0 0 0-1-1H4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-5a1 1 0 0 0-1-1H2\" /><rect x=\"14\" y=\"2\" width=\"8\" height=\"8\" rx=\"1\" />", "house": "<path d=\"M15 21v-8a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v8\" /><path d=\"M3 10a2 2 0 0 1 .709-1.528l7-6a2 2 0 0 1 2.582 0l7 6A2 2 0 0 1 21 10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z\" />", "users": "<path d=\"M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2\" /><path d=\"M16 3.128a4 4 0 0 1 0 7.744\" /><path d=\"M22 21v-2a4 4 0 0 0-3-3.87\" /><circle cx=\"9\" cy=\"7\" r=\"4\" />", "wallet": "<path d=\"M19 7V4a1 1 0 0 0-1-1H5a2 2 0 0 0 0 4h15a1 1 0 0 1 1 1v4h-3a2 2 0 0 0 0 4h3a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1\" /><path d=\"M3 5v14a2 2 0 0 0 2 2h15a1 1 0 0 0 1-1v-4\" />", "shapes": "<path d=\"M8.3 10a.7.7 0 0 1-.626-1.079L11.4 3a.7.7 0 0 1 1.198-.043L16.3 8.9a.7.7 0 0 1-.572 1.1Z\" /><rect x=\"3\" y=\"14\" width=\"7\" height=\"7\" rx=\"1\" /><circle cx=\"17.5\" cy=\"17.5\" r=\"3.5\" />", "star": "<path d=\"M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.12 2.12 0 0 0 1.595 1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.12 2.12 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.12 2.12 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.12 2.12 0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.12 2.12 0 0 0 1.597-1.16z\" />", "git-fork": "<circle cx=\"12\" cy=\"18\" r=\"3\" /><circle cx=\"6\" cy=\"6\" r=\"3\" /><circle cx=\"18\" cy=\"6\" r=\"3\" /><path d=\"M18 9v2c0 .6-.4 1-1 1H7c-.6 0-1-.4-1-1V9\" /><path d=\"M12 12v3\" />", "map": "<path d=\"M14.106 5.553a2 2 0 0 0 1.788 0l3.659-1.83A1 1 0 0 1 21 4.619v12.764a1 1 0 0 1-.553.894l-4.553 2.277a2 2 0 0 1-1.788 0l-4.212-2.106a2 2 0 0 0-1.788 0l-3.659 1.83A1 1 0 0 1 3 19.381V6.618a1 1 0 0 1 .553-.894l4.553-2.277a2 2 0 0 1 1.788 0z\" /><path d=\"M15 5.764v15\" /><path d=\"M9 3.236v15\" />", "badge-check": "<path d=\"M3.85 8.62a4 4 0 0 1 4.78-4.77 4 4 0 0 1 6.74 0 4 4 0 0 1 4.78 4.78 4 4 0 0 1 0 6.74 4 4 0 0 1-4.77 4.78 4 4 0 0 1-6.75 0 4 4 0 0 1-4.78-4.77 4 4 0 0 1 0-6.76\" /><path d=\"m16 9-5.5 5.5L8 12\" />", "file-code-2": "<path d=\"M4 12.15V4a2 2 0 0 1 2-2h8a2.4 2.4 0 0 1 1.706.706l3.588 3.588A2.4 2.4 0 0 1 20 8v12a2 2 0 0 1-2 2h-3.35\" /><path d=\"M14 2v5a1 1 0 0 0 1 1h5\" /><path d=\"m5 16-3 3 3 3\" /><path d=\"m9 22 3-3-3-3\" />", "file-text": "<path d=\"M6 22a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h8a2.4 2.4 0 0 1 1.704.706l3.588 3.588A2.4 2.4 0 0 1 20 8v12a2 2 0 0 1-2 2z\" /><path d=\"M14 2v5a1 1 0 0 0 1 1h5\" /><path d=\"M10 9H8\" /><path d=\"M16 13H8\" /><path d=\"M16 17H8\" />", "sliders-horizontal": "<path d=\"M10 5H3\" /><path d=\"M12 19H3\" /><path d=\"M14 3v4\" /><path d=\"M16 17v4\" /><path d=\"M21 12h-9\" /><path d=\"M21 19h-5\" /><path d=\"M21 5h-7\" /><path d=\"M8 10v4\" /><path d=\"M8 12H3\" />", "music": "<path d=\"M21 16V3a1 1 0 0 0-1.28-.96l-10 2.917a1 1 0 0 0-.72.96V19\" /><circle cx=\"18\" cy=\"16\" r=\"3\" /><circle cx=\"6\" cy=\"19\" r=\"3\" />", "chart-column": "<path d=\"M3 3v16a2 2 0 0 0 2 2h16\" /><path d=\"M18 17V9\" /><path d=\"M13 17V5\" /><path d=\"M8 17v-3\" />", "message-circle": "<path d=\"M2.992 16.342a2 2 0 0 1 .094 1.167l-1.065 3.29a1 1 0 0 0 1.236 1.168l3.413-.998a2 2 0 0 1 1.099.092 10 10 0 1 0-4.777-4.719\" />", "building-2": "<path d=\"M10 12h4\" /><path d=\"M10 8h4\" /><path d=\"M14 21v-3a2 2 0 0 0-4 0v3\" /><path d=\"M6 10H4a2 2 0 0 0-2 2v7a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-2\" /><path d=\"M6 21V5a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2v16\" />", "wrench": "<path d=\"M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.106-3.105c.32-.322.863-.22.983.218a6 6 0 0 1-8.259 7.057l-7.91 7.91a1 1 0 0 1-2.999-3l7.91-7.91a6 6 0 0 1 7.057-8.259c.438.12.54.662.219.984z\" />", "video": "<path d=\"m16 13 5.223 3.482a.5.5 0 0 0 .777-.416V7.87a.5.5 0 0 0-.752-.432L16 10.5\" /><rect x=\"2\" y=\"6\" width=\"14\" height=\"12\" rx=\"2\" />", "pause": "<rect x=\"14\" y=\"3\" width=\"5\" height=\"18\" rx=\"1\" /><rect x=\"5\" y=\"3\" width=\"5\" height=\"18\" rx=\"1\" />", "arrow-down-a-z": "<path d=\"m3 16 4 4 4-4\" /><path d=\"M7 20V4\" /><path d=\"M20 8h-5\" /><path d=\"M15 10V6.5a2.5 2.5 0 0 1 5 0V10\" /><path d=\"M15 14h5l-5 6h5\" />", "cookie": "<path d=\"M11 17h.01\" /><path d=\"M11.496 2c.324-.016.558.292.529.615a4 4 0 0 0 4.235 4.368.713.713 0 0 1 .758.757 4 4 0 0 0 4.366 4.237c.323-.03.63.204.614.527a10 10 0 0 1-2.915 6.566A1 1 0 1 1 4.93 4.918 10 10 0 0 1 11.496 2\" /><path d=\"M12 12h.01\" /><path d=\"M16 16h.01\" /><path d=\"M16 3h.01\" /><path d=\"M21 4h.01\" /><path d=\"M21 8h.01\" /><path d=\"M7 14h.01\" /><path d=\"M9 8h.01\" />"});
Object.assign(I, {"package-plus": "<path d=\"M16 16h6\" /><path d=\"M19 13v6\" /><path d=\"M21 10V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l2-1.14\" /><path d=\"m7.5 4.27 9 5.15\" /><polyline points=\"3.29 7 12 12 20.71 7\" /><line x1=\"12\" x2=\"12\" y1=\"22\" y2=\"12\" />", "package-check": "<path d=\"m16 16 2 2 4-4\" /><path d=\"M21 10V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l2-1.14\" /><path d=\"m7.5 4.27 9 5.15\" /><polyline points=\"3.29 7 12 12 20.71 7\" /><line x1=\"12\" x2=\"12\" y1=\"22\" y2=\"12\" />", "bookmark": "<path d=\"m19 21-7-4-7 4V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v16z\" />", "bookmark-check": "<path d=\"m19 21-7-4-7 4V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2Z\" /><path d=\"m9 10 2 2 4-4\" />", "sparkles": "<path d=\"M9.937 15.5A2 2 0 0 0 8.5 14.063l-6.135-1.582a.5.5 0 0 1 0-.962L8.5 9.936A2 2 0 0 0 9.937 8.5l1.582-6.135a.5.5 0 0 1 .963 0L14.063 8.5A2 2 0 0 0 15.5 9.937l6.135 1.581a.5.5 0 0 1 0 .964L15.5 14.063a2 2 0 0 0-1.437 1.437l-1.582 6.135a.5.5 0 0 1-.963 0z\" /><path d=\"M20 3v4\" /><path d=\"M22 5h-4\" /><path d=\"M4 17v2\" /><path d=\"M5 18H3\" />"});
const ICE = window.ICE || {};
const BASE = ICE.base || 'https://icestore.app/', REPO = ICE.repo || 'https://github.com/HSinghHira/IceStore';
/* stores/ in main: the stores platforms/generate.py makes for Portainer, Cosmos, Dockge, Komodo and Yacht */
const RAW = 'https://raw.githubusercontent.com/HSinghHira/IceStore/main/stores/';
const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const ic = (n, c = '') => `<svg class="i ${c}" viewBox="0 0 24 24" aria-hidden="true">${I[n] || ''}</svg>`;
const RM = matchMedia('(prefers-reduced-motion: reduce)');
const G = window.gsap, FL = window.Flip;
if (G && FL) G.registerPlugin(FL);
const motion = () => !RM.matches && !!G;
const view = $('#view'), bar = $('#bar');
let D, APPS = [], BY = {}, IDX = {}, BUN = {}, CATS = [], fuse = null, lenis = null;
const OSI = {}, DET = {};
let curKey = null, navs = 0;
const pos = {};

/* ---------- helpers ---------- */
const slugC = c => c.toLowerCase().replace(/[^a-z0-9]+/g, '-');
const catBy = s => CATS.find(c => slugC(c[0]) === s);
const DAY = 86400;
const mdy = new Intl.DateTimeFormat('en', { month: 'short', day: 'numeric' });
const mdyY = new Intl.DateTimeFormat('en', { month: 'short', day: 'numeric', year: 'numeric' });
function when(t) {
  if (!t) return '';
  const d = new Date(t * 1000), now = new Date();
  const a = new Date(d.getFullYear(), d.getMonth(), d.getDate()), b = new Date(now.getFullYear(), now.getMonth(), now.getDate());
  const n = Math.round((b - a) / (DAY * 1000));
  if (n <= 0) return 'Today';
  if (n === 1) return 'Yesterday';
  if (n < 7) return `${n} days ago`;
  return (d.getFullYear() === now.getFullYear() ? mdy : mdyY).format(d);
}
function bytes(n) {
  if (!n) return '';
  const g = n / 1024 ** 3;
  return g >= 1 ? `${+g.toFixed(g >= 10 ? 0 : 1)} GB` : `${Math.round(n / 1024 ** 2)} MB`;
}
const icon = (a, c = '') => a.i
  ? `<span class="ai ${c}" style="--x:${a.i[1] % 12};--y:${Math.floor(a.i[1] / 12)};background-image:var(--s${a.i[0]})" aria-hidden="true"></span>`
  : `<span class="ai no ${c}" aria-hidden="true">${esc(a.n[0])}</span>`;
const port = a => a.p ? `<span class="tape" title="Port">:${esc(a.p)}</span>` : '';
/* list rows: an icon-only Add to bundle button beside the row (the port shows instead when custom bundles are off) */
const bnAdd = a => ICE.custom ? `<button class="ib bnb bna" type="button" data-bn="${a.s}" aria-pressed="${inBundle(a.s)}" aria-label="Add ${esc(a.n)} to your bundle" title="${inBundle(a.s) ? 'In your bundle' : 'Add to bundle'}">${ic('package-plus', 'off')}${ic('package-check', 'on')}</button>` : '';
const portOr = a => ICE.custom ? '' : port(a);
const hb = () => ICE.custom ? ' class="hb"' : '';
function toast(msg, bad) {
  const t = $('#toast');
  t.innerHTML = ic(bad ? 'circle-alert' : 'check') + (bad ? '<b>' + esc(bad) + '</b> ' : '') + esc(msg);
  t.classList.add('on');
  clearTimeout(toast.h);
  toast.h = setTimeout(() => t.classList.remove('on'), 1800);
}
async function copy(text, btn, msg = 'Copied') {
  let ok = false;
  try { await navigator.clipboard.writeText(text); ok = true; } catch (e) {
    try {
      const ta = document.createElement('textarea');
      ta.value = text; ta.setAttribute('readonly', ''); ta.style.position = 'fixed'; ta.style.opacity = '0';
      document.body.appendChild(ta); ta.select(); ok = document.execCommand('copy'); ta.remove();
    } catch (e2) { ok = false; }
  }
  if (ok) {
    toast(msg);
    if (btn) {
      /* the tick replaces the copy icon, and a "Copy" label reads "Copied" until it resets */
      const lbl = [...btn.childNodes].find(n => n.nodeType === 3 && n.textContent.trim());
      if (lbl) { lbl.orig = lbl.orig || lbl.textContent; lbl.textContent = 'Copied'; }
      btn.classList.add('done');
      clearTimeout(btn.doneH);
      btn.doneH = setTimeout(() => { btn.classList.remove('done'); if (lbl) lbl.textContent = lbl.orig; }, 1600);
    }
  } else toast('Select the text and copy it yourself.', 'Couldn\'t copy.');
}
function goTo(target, immediate) {
  const el = typeof target === 'string' ? $(target) : target;
  const y = typeof target === 'number' ? target : el ? el.getBoundingClientRect().top + scrollY - 72 : 0;
  if (lenis) lenis.scrollTo(y, { immediate: !!immediate, duration: 1.1 });
  else scrollTo({ top: y, behavior: immediate || RM.matches ? 'auto' : 'smooth' });
}
/* a data file or icon sheet at its build version (apps.json lists them), so a cached copy from an
   older build is never mixed with this one */
const at = f => D && D.v && D.v[f] ? `${f}?v=${D.v[f]}` : f;
const blob = async url => { const r = await fetch(at(url)); if (!r.ok) throw new Error(url); return URL.createObjectURL(await r.blob()); };

/* ---------- saved choices: one cookie, written only after the visitor accepts ---------- */
const CK_AGE = 180 * 86400;
const jar = {
  get(n) {
    try { const m = document.cookie.match(new RegExp('(?:^|; )' + n + '=([^;]*)')); if (m) return decodeURIComponent(m[1]); } catch (e) {}
    try { return localStorage.getItem(n); } catch (e) { return null; }
  },
  set(n, v) {
    const c = `${n}=${encodeURIComponent(v)}; path=/; max-age=${CK_AGE}`;
    try { document.cookie = c + '; SameSite=Lax'; if (document.cookie.includes(n + '=')) return; } catch (e) {}
    try { document.cookie = c + '; SameSite=None; Secure; Partitioned'; if (document.cookie.includes(n + '=')) return; } catch (e) {}
    try { localStorage.setItem(n, v); } catch (e) {} /* frames that refuse cookies */
  },
  del(n) {
    try { document.cookie = `${n}=; path=/; max-age=0; SameSite=Lax`; document.cookie = `${n}=; path=/; max-age=0; SameSite=None; Secure; Partitioned`; } catch (e) {}
    try { localStorage.removeItem(n); } catch (e) {}
  }
};
let consent = jar.get('ice_consent');
const P = { host: '', sort: 'n', flt: [], mem: 0, saved: '', bundle: '', os: 'zimaos', th: '', bt: 'dark', mo: 1 };
try { P.os = localStorage.getItem('ice2-os') || P.os; P.th = localStorage.getItem('ice2-theme') || ''; } catch (e) {}
try { Object.assign(P, JSON.parse(jar.get('ice_prefs') || '{}')); } catch (e) {}
function save(o) { Object.assign(P, o); if (consent === 'yes') jar.set('ice_prefs', JSON.stringify(P)); }
const ck = $('#ck');
ck.addEventListener('click', e => {
  const b = e.target.closest('[data-ck]'); if (!b) return;
  consent = b.dataset.ck;
  jar.set('ice_consent', consent);
  if (consent === 'yes') save({}); else ['ice_prefs', 'ice2-os', 'ice2-theme'].forEach(jar.del);
  analytics(consent === 'yes');
  ck.hidden = true;
  savedNote();
  hostNote();
  toast(consent === 'yes' ? 'Your choices will be remembered' : 'Only your answer is saved');
});
/* Google Tag Manager loads on every page; Google Analytics may set its cookies only after Accept */
function analytics(on) {
  try { window.gtag && gtag('consent', 'update', { analytics_storage: on ? 'granted' : 'denied' }); } catch (e) {}
  if (on) return;
  const dom = location.hostname.split('.').slice(-2).join('.');
  document.cookie.split('; ').map(c => c.split('=')[0]).filter(n => n === '_ga' || n.startsWith('_ga_') || n === '_gid').forEach(n => {
    [``, `; domain=${location.hostname}`, `; domain=.${dom}`].forEach(d => { document.cookie = `${n}=; path=/; max-age=0${d}`; });
  });
}
function openCk() { ck.hidden = false; if (motion()) G.fromTo(ck, { opacity: 0, y: 20 }, { opacity: 1, y: 0, duration: .45, ease: 'power3.out' }); }
$('#cks').onclick = () => { openCk(); $('button', ck).focus(); };
function savedNote() {
  const n = $('#saved'); if (!n) return;
  const changed = LS.sort !== 'n' || LS.f.size || LS.mem;
  n.innerHTML = LS.temp ? '' : (consent === 'yes' ? (changed ? 'Remembered for next time.' : '') : changed ? 'Not remembered. <button type="button" data-ckopen>Allow cookies</button>' : '') + (changed ? '<button type="button" data-reset>Reset</button>' : '');
}

/* server address: one value for every app page. "http://192.168.1.20:80/x" becomes "192.168.1.20" */
function cleanHost(v) {
  v = String(v || '').trim().replace(/^[a-z]+:\/\//i, '').replace(/[/?#].*$/, '').replace(/[^\w.\-[\]:]/g, '');
  if ((v.match(/:/g) || []).length > 1 && v[0] !== '[') return `[${v}]`; /* bare IPv6 */
  return v.replace(/:\d*$/, '');
}
const svcURL = s => `${s[4] || 'http'}://${cleanHost(P.host) || 'localhost'}:${s[3]}${s[1] && s[1] !== '/' ? s[1] : ''}`;
/* set in the dialog behind the navbar's server icon */
const hd = $('#hd'), hin = $('#host');
let hostApply = () => {};
function hostNote() {
  $('#hostn').innerHTML = !P.host || consent === 'yes' ? "Your server's IP or name. Used for every app." : 'Used for every app until you leave. <button type="button" class="txt" data-ckopen>Allow cookies to keep it</button>';
}
function openHost() { hin.value = P.host; hostNote(); hd.showModal(); lenis && lenis.stop(); hin.focus(); hin.select(); }
$('#hst').onclick = openHost;
hin.addEventListener('input', () => { save({ host: cleanHost(hin.value) }); hostNote(); hostApply(); });
hin.addEventListener('change', () => { hin.value = P.host; });
hd.addEventListener('close', () => lenis && lenis.start());
hd.addEventListener('click', e => { if (e.target === hd) hd.close(); else if (e.target.closest('[data-ckopen]')) { hd.close(); openCk(); } });
function bindHost(svcs) {
  const card = $('#svcs');
  hostApply = () => {};
  if (!card) return;
  hostApply = () => { $$('.svc[data-k]', card).forEach(el => { const u = svcURL(svcs[el.dataset.k]), a = $('a', el); a.href = u; $('code', a).textContent = u; }); $('#hosth').textContent = P.host || 'localhost'; };
  card.addEventListener('click', e => {
    const b = e.target.closest('[data-cu]');
    if (b) copy(svcURL(svcs[b.dataset.cu]), b, 'Address copied');
    else if (e.target.closest('[data-host]')) openHost();
  });
}

/* ---------- categories and numbers ---------- */
const CI = { Productivity: 'clipboard-check', Media: 'tv-minimal-play', Developer: 'square-terminal', Networking: 'globe', AI: 'bot', Home: 'house', Social: 'messages-square', Finance: 'wallet', Others: 'blocks', Business: 'building-2', Utilities: 'wrench', Documents: 'file-text', Chat: 'message-circle', Analytics: 'chart-column', Video: 'video', Music: 'music' };
/* the shape that gets the frosted fill, what the category is for, and the apps on its tile */
const CV = {
  Productivity: ['<rect x="4" y="4" width="16" height="18" rx="2"/>', 'Documents, notes, tasks and automation', 'excalidraw stirling-pdf syncthing affine nextcloud ntfy memos paperless-ngx outline'],
  Media: ['<rect width="20" height="14" x="2" y="3" rx="2"/>', 'Films, music, photos and books', 'jellyfin qbittorrent audiobookshelf photoprism sonarr kavita romm calibre-web metube komga'],
  Developer: ['<rect width="18" height="18" x="3" y="3" rx="2"/>', 'Code, databases, design and deployment', 'gitea penpot elasticsearch coolify nginx it-tools drawdb dokploy'],
  Networking: ['<circle cx="12" cy="12" r="10"/>', 'DNS, VPN, proxies and uptime checks', 'adguard-home caddy uptime-kuma authentik searxng tailscale beszel headscale'],
  AI: ['<rect width="16" height="12" x="4" y="8" rx="2"/>', 'Run models and chat on your own hardware', 'ollama comfyui open-webui nextchat odysseus omniroute lobehub langflow'],
  Home: ['<path d="M3 10a2 2 0 0 1 .709-1.528l7-6a2 2 0 0 1 2.582 0l7 6A2 2 0 0 1 21 10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/>', 'Smart home, recipes and inventory', 'home-assistant mealie node-red frigate tandoor homebox'],
  Social: ['<path d="M16 10a2 2 0 0 1-2 2H6.828a2 2 0 0 0-1.414.586l-2.202 2.202A.71.71 0 0 1 2 14.286V4a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"/>', 'Blogs, forums and team chat', 'ghost discourse rocketchat fluxer halo mumble'],
  Finance: ['<path d="M3 5v14a2 2 0 0 0 2 2h15a1 1 0 0 0 1-1V8a1 1 0 0 0-1-1H5a2 2 0 0 1-2-2z"/>', 'Budgets, invoices and subscriptions', 'firefly-iii invoiceninja ghostfolio wealthfolio dolibarr wallos'],
  Others: ['<path d="M10 14V7a1 1 0 0 0-1-1H4a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-5a1 1 0 0 0-1-1z"/>', 'Files, backups and web analytics', 'rclone windows metabase homepage changedetection kopia']
};
/* the longer line that the large category tile shows */
const CL = {
  Productivity: 'Documents, notes, tasks and automation. Edit PDFs, sync files between your devices, keep a wiki, sketch on a whiteboard and get push alerts from your own server, all without a cloud account.',
  Media: 'Films, music, photos and books. Stream your library to every screen, follow new episodes, read comics and ebooks, and keep your photos at home instead of on someone else\'s servers.',
  Developer: 'Code, databases, design and deployment. Host your own Git, run databases and search engines, design in the browser and deploy apps with a few clicks.',
  Networking: 'DNS, VPN, proxies and uptime checks. Block ads for the whole house, reach your server from anywhere, put apps behind HTTPS and hear when something goes down.',
  AI: 'Run models and chat on your own hardware. Download open models, chat with them in the browser, make images and build simple AI workflows, with your data staying on your machine.',
  Home: 'Smart home, recipes and inventory. Control lights and sensors, watch your cameras, plan meals from your own recipe book and keep track of what is in every box.',
  Social: 'Blogs, forums and team chat. Publish a blog, run a community forum, or give your family or team a chat server that you control.',
  Finance: 'Budgets, invoices and subscriptions. Track spending, send invoices, follow your investments and see what every subscription costs you each month.',
  Others: 'Files, backups and web analytics. Back up to the cloud, run a home dashboard, watch web pages for changes and more.'
};
const cg = c => `<svg class="cg" viewBox="0 0 24 24" aria-hidden="true"><g class="t" stroke="none">${(CV[c] || CV.Others)[0]}</g>${I[CI[c]] || I.blocks}</svg>`;
const cic = c => ic(CI[c] || 'shapes');
const num = n => n >= 1e6 ? +(n / 1e6).toFixed(1) + 'M' : n >= 1e3 ? +(n / 1e3).toFixed(1) + 'k' : String(n);
const stars = a => a.st == null ? '' : `<span class="st" title="${a.st.toLocaleString('en')} GitHub stars">${ic('star')}${num(a.st)}<span class="sr"> stars</span></span>`;
const forks = a => a.fk == null ? '' : `<span class="st" title="${a.fk.toLocaleString('en')} GitHub forks">${ic('git-fork')}${num(a.fk)}<span class="sr"> forks</span></span>`;

/* ---------- search ---------- */
/* Apps are found with MiniSearch over the name, the keywords from each README's front matter, the
   tagline and the category, in that order of weight. Every word is cut to a rough stem (notes and
   note, taker and taking), a query word also looks for its synonyms (site/synonyms.json, in D.syn),
   small typos are forgiven and the last word matches as a prefix while typing. So "note taker"
   finds AFFiNE and "photo backup" finds Immich. Fuse.js is the fallback when nothing matches. */
const stem = w => {
  w = w.toLowerCase().replace(/['\u2019]s$/, '');
  const ok = r => r.length > 2 && /[aeiouy]/.test(r);
  if (w === 'news') return w;
  if (w.endsWith('ies') && ok(w.slice(0, -3))) w = w.slice(0, -3) + 'y';
  else if (w.endsWith('s') && !/(ss|us|is)$/.test(w) && ok(w.slice(0, -1))) w = w.slice(0, -1);
  for (const x of ['ing', 'ed', 'er']) if (w.endsWith(x) && w.length > x.length + 2 && ok(w.slice(0, -x.length))) { w = w.slice(0, -x.length); break; }
  if (w.endsWith('e') && ok(w.slice(0, -1))) w = w.slice(0, -1);
  return w;
};
/* words that say nothing about what an app does: left out of the index and of queries, so
   "app for photos" searches for photos and "the" does not match half the store */
const STOP = new Set('a an the and or of for to in on at by with from into your my our you me it its this that is are be can app apps application applications software tool tools program self hosted selfhosted host'.split(' '));
const CUT = .15, SYN = {}, BOOST = { n: 3, kw: 2, d: 1, c: .5 }, SBOOST = { n: .8, kw: .6, d: .3, c: .2 };
let mini = null;
function searchSetup() {
  for (const g of D.syn || []) {
    const st = [...new Set(g.map(stem))];
    st.forEach(s => { SYN[s] = [...new Set([...(SYN[s] || []), ...st])]; });
  }
  if (!window.MiniSearch) return;
  const tok = MiniSearch.getDefault('tokenize');
  APPS.forEach(a => { a.kp = (a.kw || []).map(k => tok(k).map(stem).join(' ')); }); /* keyword phrases, stemmed */
  mini = new MiniSearch({
    idField: 's', fields: ['n', 'kw', 'd', 'c'],
    extractField: (a, f) => f === 'kw' ? (a.kw || []).join(' ') : a[f],
    processTerm: t => { if (STOP.has(t.toLowerCase())) return null; t = stem(t); return t.length > 1 ? t : null; }
  });
  mini.addAll(APPS);
}
function miniFind(q, filter, combineWith) {
  const words = MiniSearch.getDefault('tokenize')(q).filter(t => !STOP.has(t.toLowerCase())).map(stem).filter(t => t.length > 1);
  if (!words.length) return [];
  const typing = !/\s$/.test(q), same = t => t;
  const queries = words.map((t, i) => {
    const pre = typing && i === words.length - 1 && t.length > 2; /* "ai" is not a prefix of airdrop */
    const own = { queries: [t], processTerm: same, boost: BOOST, prefix: pre, fuzzy: t.length > 4 ? .2 : false };
    const syn = (SYN[t] || []).filter(x => x !== t);
    return syn.length ? { combineWith: 'OR', queries: [own, { queries: syn, processTerm: same, boost: SBOOST, prefix: false, fuzzy: false }] } : own;
  });
  const phrase = words.join(' ');
  return mini.search({ combineWith, queries }, {
    filter, weights: { fuzzy: .45, prefix: .6 },
    /* a keyword that is the whole query ("note taking" for "note taker") counts double; popular and
       featured apps rank a little higher */
    boostDocument: id => {
      const a = BY[id];
      return (words.length > 1 && a.kp.some(p => p === phrase || (typing && p.startsWith(phrase))) ? 3 : 1)
        * (1 + Math.log10(1 + (a.st || 0)) / 8) * (a.f ? 1.15 : 1);
    }
  }).map(r => (r.exact = words.every(t => t in r.match), r));
}
function find(q, list = APPS, n = 8) {
  q = q.replace(/^\s+/, '');
  if (!q.trim()) return null;
  const ql = q.trim().toLowerCase();
  const only = list === APPS ? null : new Set(list.map(a => a.s)), filter = only ? r => only.has(r.id) : undefined;
  let r = mini ? miniFind(q, filter, 'AND') : [];
  if (mini && !r.length) r = miniFind(q, filter, 'OR');
  /* weak hits that only match through a synonym, a typo or a prefix are dropped once there are
     strong ones; an app that has every query word itself always stays */
  if (r.length) { const top = r[0].score; r = r.filter(x => x.exact || x.score >= top * CUT).map(x => BY[x.id]); }
  const real = q.toLowerCase().split(/[^a-z0-9]+/).some(w => w.length > 1 && !STOP.has(w));
  if (!r.length && !real) r = list.filter(a => (' ' + a.n.toLowerCase()).includes(' ' + ql)); /* only words like "the" or "app": names that start a word with it */
  else if (!r.length) {
    const f = list === APPS ? fuse : new Fuse(list, fuse.options);
    r = f.search(ql, { limit: Math.max(n, 40) }).map(x => x.item);
  }
  /* the app whose name is the query, then names that start with it, then the rest in score order */
  const rank = a => { const nm = a.n.toLowerCase(); return nm === ql ? 0 : nm.startsWith(ql) ? 1 : 2; };
  r = r.map((a, k) => [a, k]).sort((x, y) => rank(x[0]) - rank(y[0]) || x[1] - y[1]).map(x => x[0]);
  return r.slice(0, n);
}
const frow = (a, k, cur) => `<li role="option" aria-selected="${k === cur}"><a href="#app-${a.s}" class="${k === cur ? 'cur' : ''}" data-k="${k}">${icon(a)}<span class="t"><b>${esc(a.n)}</b><small>${esc(a.d)}</small></span>${port(a)}</a></li>`;
function emptyHTML(q) {
  const picks = APPS.filter(a => a.f).slice(0, 3);
  return `<li class="empty"><span class="icons">${picks.map(a => `<a href="#app-${a.s}" aria-label="${esc(a.n)}">${icon(a)}</a>`).join('')}</span>
  <span>No app matches “${esc(q)}”.</span>
  <a class="more" href="${REPO}/issues/new?template=app-request.yml&amp;title=%5BApp+request%5D+">Ask for it on GitHub ${ic('arrow-up-right')}</a></li>`;
}
function finder(input, ul, { limit = 6, base, label, onDone, more, onCount } = {}) {
  let list = [], cur = -1, moved = false, nApps = 0;
  const draw = () => {
    const q = input.value;
    moved = false;
    const all = find(q, APPS, APPS.length), r = all && all.slice(0, limit), x = more && r ? findExtra(q, 3) : [];
    list = r ? [...r, ...x] : base();
    nApps = r ? r.length : 0;
    cur = r && list.length ? 0 : -1;
    if (label) label.textContent = r ? (r.length ? (all.length > r.length ? `Top ${r.length} of ${all.length} matches` : `${r.length} match${r.length === 1 ? '' : 'es'}`) : 'No matches') : 'Picked by the maintainer';
    onCount && onCount(q.trim(), all ? all.length : APPS.length);
    ul.innerHTML = r && !list.length ? emptyHTML(q) : (r || list).map((a, k) => frow(a, k, cur)).join('')
      + (x.length ? `<li class="xh" aria-hidden="true">${r.length ? 'Pages and answers' : `No app matches “${esc(q.trim())}”. These might help:`}</li>${x.map((it, j) => xrow(it, r.length + j, cur)).join('')}` : '');
  };
  const mark = () => $$('a[data-k]', ul).forEach(a => { const on = +a.dataset.k === cur; a.classList.toggle('cur', on); a.parentElement.setAttribute('aria-selected', on); if (on) a.scrollIntoView({ block: 'nearest' }); });
  input.addEventListener('input', draw);
  input.addEventListener('keydown', e => {
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
      e.preventDefault();
      if (!list.length) return;
      cur = (cur + (e.key === 'ArrowDown' ? 1 : -1) + list.length) % list.length;
      moved = true;
      mark();
    } else if (e.key === 'Enter') {
      /* Enter on a typed search opens All apps with every match; after picking a row with the arrows it opens that row */
      if (input.value.trim() && nApps && !moved) { e.preventDefault(); onDone && onDone(); showResults(input.value); return; }
      const a = list[Math.max(cur, 0)];
      if (a) { e.preventDefault(); onDone && onDone(); go(a.s ? 'app-' + a.s : a.h.slice(1)); }
    }
  });
  ul.addEventListener('click', e => { if (e.target.closest('a')) onDone && onDone(); });
  draw();
  return { draw };
}

/* All apps, filtered by q */
function showResults(q) {
  list.startQ = q.trim();
  if (keyAt(location) === 'apps') route(curKey); else go('apps');
}

/* ---------- views ---------- */
function setNav(k) {
  $$('.nav a').forEach(a => a.dataset.nav === k ? a.setAttribute('aria-current', 'page') : a.removeAttribute('aria-current'));
}

const OS = {
  zimaos: {
    note: 'Uses the store.json file', url: BASE + 'store.json',
    steps: ['Open App Store in the ZimaOS dashboard.', 'Click the Community store icon, then the + icon.', 'Paste the store URL above.', 'Click Add and refresh the page.'],
    tip: 'Not showing up? Refresh or restart the App Store service.',
    cmd: `curl -s -X POST \\\n  -H "Authorization: $TOKEN" \\\n  -H 'Content-Type: application/json' \\\n  -d '{"url":"${BASE}store.json"}' \\\n  "http://localhost/v3/app_store/repo"`
  },
  casaos: {
    note: 'Uses a zip archive of the store', url: BASE + 'store.zip',
    steps: ['Open App Store in the CasaOS dashboard.', 'Click + Add Source.', 'Paste the store URL above.', 'Click Add.'],
    tip: 'The link stays the same when new apps are added.',
    cmd: `curl -i -sS -X POST \\\n  -H "Authorization: $TOKEN" \\\n  "http://localhost/v2/app_management/web/sync/appstore?url=${BASE}store.zip"`
  },
  recasaos: {
    note: 'Uses the same zip as CasaOS', url: BASE + 'store.zip',
    steps: ['Open App Store in the ReCasaOS dashboard.', 'Click + More apps.', 'Paste the store URL above.', 'Click Add.'],
    tip: 'The link stays the same when new apps are added.',
    cmd: `curl -i -sS -X POST \\\n  -H "Authorization: $TOKEN" \\\n  "http://localhost/v2/app_management/web/sync/appstore?url=${BASE}store.zip"`
  },
  homeio: {
    note: 'Uses the same zip as CasaOS', url: BASE + 'store.zip',
    steps: ['Open App Store in the Homeio dashboard.', 'Click + Install, then Manage Sources.', 'Paste the URL and name it, for example “IceStore”.', 'Click Add Source.'],
    tip: 'The link stays the same when new apps are added.',
    know: ['Homeio, CasaOS and ReCasaOS share one link, so a single zip serves all three.', 'Apps appear in the App Store a few seconds after the source is added.', 'If the source is rejected, try latest.zip in place of store.zip.']
  },
  mos: {
    note: 'Adds IceStore as a MOS Hub repository', url: REPO,
    steps: ['Open Settings, then System Configuration.', 'Open MOS Hub Settings and paste the URL in the MOS Hub section.', 'Click Refresh.', 'Find the apps in Docker, then MOS Hub.'],
    tip: 'The link stays the same when new apps are added.',
    cmd: `read -rsp "MOS API Token: " TOKEN\necho\ncurl -s -X POST http://localhost/api/v1/mos/hub/repositories \\\n  -H "Authorization: Bearer $TOKEN" \\\n  -H "Content-Type: application/json" \\\n  -d '["${REPO}"]' | jq .`,
    know: ['Create an API token in the MOS web UI: Settings, Network, Token, Add, Create.']
  },
  portainer: {
    note: 'Adds IceStore as Portainer App Templates', url: BASE + 'portainer.json',
    steps: ['Open Settings, then General.', 'Paste the URL under App Templates and click Save application settings.', 'Open your environment, then Templates, then Application.', 'Pick an app, check its fields and click Deploy the stack.'],
    tip: 'App data goes to /DATA/AppData/<app> unless you change it in the deploy form.',
    know: ['Each app deploys as a Compose stack, downloaded from the IceStore GitHub repo, so the first deploy takes about a minute.', 'Works on a standalone Docker environment. Swarm environments do not list Compose templates.', 'On ZimaOS or CasaOS the default folders are the same ones IceStore uses there, so run an app from only one of them.']
  },
  cosmos: {
    note: 'Adds IceStore as a Cosmos Market source', url: BASE + 'cosmos.json',
    steps: ['Open Market in the Cosmos dashboard.', 'Click Sources, then Add.', 'Name it IceStore and paste the URL above.', 'Save, then find the apps in the Market.'],
    tip: 'App data goes to the Cosmos storage folder, under the name you give the app.',
    know: ['Cosmos Cloud 0.20 or newer.', 'Apps with more than one container are not in the Cosmos store; use Portainer, Dockge or Komodo for those.']
  },
  dockge: {
    note: 'Ready-made stack folders: Dockge has no app store', url: REPO + '/tree/main/stores/dockge',
    steps: ['Pick the app in the stores/dockge folder (the link above).', 'Run the command on your server, with app-name changed to the app\'s folder name, for example ntfy.', 'Open Dockge: the app is in the stack list.', 'Check the .env values and click Deploy.'],
    tip: 'Or click + Compose in Dockge and paste the app\'s compose.yaml and .env.',
    cmd: `APP=app-name\nmkdir -p /opt/stacks/$APP && cd /opt/stacks/$APP\ncurl -fsSLO ${RAW}dockge/$APP/compose.yaml\ncurl -fsSL -o .env ${RAW}dockge/$APP/.env`,
    know: ['App data goes to ./data inside the stack folder.']
  },
  komodo: {
    note: 'Adds apps as a Komodo Resource Sync', url: REPO,
    steps: ['Open Syncs, then New Resource Sync.', 'Choose Git Repo: repo HSinghHira/IceStore, branch main.', 'Under resource paths, add stores/komodo/<app>.toml for each app you want.', 'Set server in each file to your Komodo server, then execute the sync.'],
    tip: 'Or choose UI Defined and paste an app\'s .toml file.',
    know: ['Each file is one Stack with its compose file inside, so nothing else is downloaded.', 'App data goes to ./data in the stack\'s folder on the server.']
  },
  yacht: {
    note: 'Adds IceStore as a Yacht template', url: BASE + 'yacht.json',
    steps: ['Open Templates, then New Template.', 'Name it IceStore and paste the URL above.', 'Click Submit.', 'Open the template and deploy an app.'],
    tip: 'Folders use your Yacht template variables, like !config and !media.',
    know: ['Yacht templates hold one container, so apps that need privileged mode or a second container are not listed.', 'Yacht is no longer actively developed; the latest image may fail to deploy on a current Docker.']
  }
};
let osSel = OS[P.os] ? P.os : 'zimaos';
/* the app page's "Also on" list: the other platforms that have this app, with its own files for Dockge and Komodo */
const PL_FILE = { dockge: s => [RAW + `dockge/${s}/compose.yaml`, 'compose.yaml'], komodo: s => [RAW + `komodo/${s}.toml`, `${s}.toml`] };
function platformsHTML(a, d) {
  const pl = (d.pl || []).filter(p => D.oses.some(o => o[0] === p));
  if (!pl.length) return '';
  return `<p class="meta" style="margin:14px 0 6px">Also on</p>${pl.map(p => {
    const name = D.oses.find(o => o[0] === p)[1], f = PL_FILE[p] && PL_FILE[p](a.s);
    return `<div class="svc"><a href="#add" data-pl="${p}"><span class="pl"><img data-os="${p}" alt=""> ${esc(name)}</span></a>${f ? `<a class="meta" href="${esc(f[0])}" rel="noopener">${esc(f[1])}</a>` : ''}</div>`;
  }).join('')}`;
}
function osPanel(id) {
  const o = OS[id], name = D.oses.find(x => x[0] === id)[1];
  const right = o.cmd
    ? `<div class="term"><div class="tt"><span>Or add it from a terminal on ${esc(name)}</span><button class="ib" type="button" data-copy="cmd" aria-label="Copy the ${esc(name)} command">${ic('copy', 'cp')}${ic('check', 'ok')}</button></div><pre><span class="p">user@${id}:~$</span> ${esc(o.cmd).replace(/\bapp-name\b/g, '<span class="arg">app-name</span>')}</pre></div>${o.know ? `<div class="know">${o.know.map(k => `<p>${esc(k)}</p>`).join('')}</div>` : ''}`
    : `<div class="card"><h3>Good to know</h3><div class="know" style="margin:0">${o.know.map(k => `<p>${esc(k)}</p>`).join('')}</div></div>`;
  return `<div class="osp" id="osp"><div>
    <p class="osname">${esc(name)}</p>
    <p class="meta" style="margin-bottom:8px">${esc(o.note)}</p>
    <div class="url"><code>${esc(o.url)}</code><button class="btn sm pri" type="button" data-copy="url">${ic('copy', 'cp')}${ic('check', 'ok')}Copy</button></div>
    <ol class="steps">${o.steps.map(s => `<li>${esc(s)}</li>`).join('')}</ol>
    <p class="note">${ic('info')}${esc(o.tip)}</p></div><div>${right}</div></div>`;
}
function bindOS(root) {
  const seg = $('.seg', root);
  if (!seg) return;
  const pick = (id, focus) => {
    osSel = id;
    save({ os: id });
    $$('button', seg).forEach(b => { const on = b.dataset.os === id; b.setAttribute('aria-selected', on); b.tabIndex = on ? 0 : -1; if (on && focus) b.focus(); });
    const old = $('#osp', root);
    old.outerHTML = osPanel(id);
    if (motion()) G.from('#osp > *', { autoAlpha: 0, y: 6, duration: .3, stagger: .05, ease: 'power3.out' });
  };
  seg.addEventListener('click', e => { const b = e.target.closest('button'); if (b) pick(b.dataset.os); });
  /* a soft pill glides behind whichever logo the pointer is on */
  seg.addEventListener('pointerover', e => {
    const b = e.target.closest('button');
    if (!b || e.pointerType === 'touch') return;
    seg.style.setProperty('--hx', b.offsetLeft + 'px');
    seg.style.setProperty('--hw', b.offsetWidth + 'px');
    seg.classList.add('hv');
  });
  seg.addEventListener('pointerleave', () => seg.classList.remove('hv'));
  seg.addEventListener('keydown', e => {
    if (e.key !== 'ArrowRight' && e.key !== 'ArrowLeft') return;
    const ids = Object.keys(OS), k = ids.indexOf(osSel);
    pick(ids[(k + (e.key === 'ArrowRight' ? 1 : -1) + ids.length) % ids.length], true);
  });
  root.addEventListener('click', e => {
    const b = e.target.closest('[data-copy]');
    if (!b || !b.closest('#osp')) return;
    copy(b.dataset.copy === 'url' ? OS[osSel].url : OS[osSel].cmd, b, b.dataset.copy === 'url' ? 'Store link copied' : 'Command copied');
  });
}
const addHTML = () => `<section class="add" id="add"><div class="wrap">
  <div class="sh"><div><h2>Add IceStore to your system</h2><p>Pick your system, copy the link, and paste it into its App Store. You only do this once.</p></div></div>
  <div class="seg" role="tablist" aria-label="System"><span class="hov" aria-hidden="true"></span>${D.oses.map(([id, n]) => `<button type="button" role="tab" data-os="${id}" title="${esc(n)}" aria-selected="${id === osSel}" tabindex="${id === osSel ? 0 : -1}"><img data-os="${id}" alt=""><span class="osn">${esc(n)}</span></button>`).join('')}</div>
  ${osPanel(osSel)}
</div></section>`;

function bundleCard(b) {
  const a = b.a.map(s => BY[s]).filter(Boolean), sh = a.slice(0, 5);
  return `<a class="bcard" href="#b-${b.id}"><span class="fan">${sh.map(x => icon(x)).join('')}${a.length > 5 ? `<span class="meta n">+${a.length - 5}</span>` : ''}</span>
  <span><h3>${esc(b.n)}</h3><p style="margin-top:4px">${esc(b.t)}</p></span><span class="meta">${a.length} apps</span></a>`;
}
function bindFans(root) {
  if (!motion() || !matchMedia('(hover:hover)').matches) return;
  $$('.bcard', root).forEach(c => {
    const icons = $$('.fan .ai', c), n = icons.length;
    c.addEventListener('pointerenter', () => G.to(icons, { x: i => i * 8, rotation: i => (i - (n - 1) / 2) * 4, y: i => -Math.abs(i - (n - 1) / 2) * -2, duration: .35, ease: 'power3.out', overwrite: true }));
    c.addEventListener('pointerleave', () => G.to(icons, { x: 0, rotation: 0, y: 0, duration: .3, ease: 'power3.out', overwrite: true }));
  });
}

/* a decorative way in: the most starred apps in two drifting rows; every app is also in the list, so it stays out of the tab order */
function marquee() {
  const seen = new Set(), l = [...APPS].sort((a, b) => (b.st || 0) - (a.st || 0)).filter(a => a.i && !seen.has(a.st) && seen.add(a.st)).slice(0, 80);
  const row = k => { const h = l.filter((a, i) => i % 2 === k).map(a => `<a href="#app-${a.s}" tabindex="-1" title="${esc(a.n)}">${icon(a)}<span class="sr">${esc(a.n)}</span></a>`).join(''); return `<div>${h}${h}</div>`; };
  return `<div class="mq${P.mo ? '' : ' off'}" id="mq" aria-hidden="true">${row(0)}${row(1)}</div>`;
}
/* Why IceStore: four points in one row under the hero, split by fading rules. Each icon moves in its own way:
   the people bob, the arrows turn, the layers fan out, the box hops */
function whyHTML() {
  const pts = [
    ['users', 'bob', `${APPS.length} apps`, 'Largest community App Store', 'Free, open source apps, each one checked before it ships, with more added every week.'],
    ['refresh-cw', 'spin', 'Every day', 'Always up to date', 'A daily job finds new upstream versions, rebuilds the apps and updates the store by itself.'],
    ['layers', 'fan', 'Your own store', 'Custom bundles', 'Pick the apps you want and get your own store link that holds only those apps.'],
    ['box', 'hop', 'One container', 'All-in-one apps', 'Apps that need a database, cache and workers come packed into one container, ready to run.']
  ];
  const art = (n, m) => {
    let k = 0;
    const s = m === 'fan' ? I[n].replace(/<path /g, () => `<path class="l${++k}" `) : I[n];
    return `<svg class="i" viewBox="0 0 24 24" aria-hidden="true">${s}</svg>`;
  };
  return `<section class="why" id="why" aria-label="Why IceStore"><div class="wrap">
  <ul class="wgrid">${pts.map(([n, m, tag, h, p], k) => `<li data-k="${k}"><span class="wic ${m}" style="--d:-${(k * .8).toFixed(1)}s">${art(n, m)}</span><span><small>${esc(tag)}</small><h3>${esc(h)}</h3><p>${esc(p)}</p></span></li>`).join('')}</ul>
</div></section>`;
}

function home() {
  const added = [...APPS].sort((a, b) => b.ad - a.ad).slice(0, 6);
  const upd = APPS.filter(a => a.ud > a.ad + DAY).sort((a, b) => b.ud - a.ud).slice(0, 6);
  const lrow = (a, t) => `<a class="lrow" href="#app-${a.s}">${icon(a)}<span><b>${esc(a.n)}</b><small>${esc(a.d)}</small></span><span class="meta">${when(t)}</span></a>`;
  const bShow = D.bundles.slice(0, 6);
  const top = c => APPS.filter(a => a.c === c).sort((a, b) => (b.st || 0) - (a.st || 0));
  view.innerHTML = `
<section class="hero home" id="top"><div class="peg" id="peg" aria-hidden="true"></div>${pzBtn()}<div class="wrap">
  <div data-quiet>
    <h1 class="hx hsw"><span class="sr">${APPS.length} apps for the server you run at home</span><span aria-hidden="true"><span class="ln">${APPS.length} apps for</span><span class="ln"><span class="swp" id="swp">${D.oses.map(([id, n], i) => `<span class="${i ? '' : 'on'}">${esc(n)}</span>`).join('')}</span> server</span><span class="ln">you run at home</span></span></h1>
    <p class="lead hx">A free, open source app store built by the community. Add one link to ZimaOS, CasaOS, ReCasaOS, Homeio or MOS and every app here shows up in your App Store, ready to install. Run Portainer, Cosmos Cloud, Dockge, Komodo or Yacht instead? They get their own ready-made store too.</p>
    <div class="acts hx"><a class="btn tp" href="#add">Add IceStore</a><a class="btn ghost" href="#apps">Browse all apps</a></div>
  </div>
  <div class="finder hx" id="hf" role="search">
    <div class="fin">${ic('search')}<input id="hq" type="search" placeholder="Search ${APPS.length} apps" autocomplete="off" spellcheck="false" aria-label="Search apps" aria-controls="hl"><kbd class="hk">/</kbd></div>
    <div class="fhead"><span class="meta" id="hfm">Picked by the maintainer</span></div>
    <ul class="flist" id="hl" role="listbox" aria-label="Apps"></ul>
    <div class="ffoot"><span class="meta">Spelling can be rough: try “jelyfin”</span><a href="#apps" id="hva">View apps ${ic('arrow-right')}</a></div>
  </div>
</div>${marquee()}<div class="reel" id="reel" aria-hidden="true">${D.oses.map(([id], i) => `<span style="--d:${i}"><img data-os="${id}" alt=""></span>`).join('')}</div></section>

${whyHTML()}

<section class="cband" id="cats"><div class="wrap">
  <div class="sh"><div><h2>Browse by category</h2><p>${CATS.length} shelves, from media servers to home automation.</p></div><a class="more" href="#apps">All ${APPS.length} apps ${ic('arrow-right')}</a></div>
  <div class="shelf">${[...CATS].sort((a, b) => (a[0] === 'Others') - (b[0] === 'Others') || b[1] - a[1]).map(([c, n], i) => {
    const v = CV[c] || CV.Others, own = v[2].split(' ').map(s => BY[s]).filter(a => a && a.i && a.c === c);
    const apps = [...own, ...top(c).filter(a => a.i && !own.includes(a))].slice(0, i ? 5 : 16);
    const ics = apps.map((a, j) => icon(a).replace('style="', `style="--k:${j};`));
    const row = i ? ics.join('') : [ics.slice(0, 8), ics.slice(8)].filter(l => l.length).map(l => `<span class="line">${l.join('')}</span>`).join('');
    return `<a class="drawer${i ? '' : ' big'}" href="#c-${slugC(c)}" data-c="${slugC(c)}">
    <span class="top"><span class="gl">${cg(c)}</span><span class="go" aria-hidden="true">${ic('arrow-up-right')}</span></span>
    <h3>${esc(c)}</h3><p>${esc(i ? v[1] : CL[c] || v[1])}</p>
    <span class="ft"><span class="row" aria-hidden="true">${row}</span><span class="n">${n} apps</span></span></a>`;
  }).join('')}</div>
</div></section>

<section class="band" id="new"><div class="wrap">
  <div class="sh"><div><h2>What changed lately</h2><p>From the store's own history. Updated means the app's image version moved.</p></div><a class="more" href="#whats-new">Every week ${ic('arrow-right')}</a></div>
  <div class="ledger">
    <div><h3>${ic('plus')}Just added<a class="more" href="#apps" data-sort="ad" aria-label="See all, newest first">See all ${ic('arrow-right')}</a></h3>${added.map(a => lrow(a, a.ad)).join('')}</div>
    <div><h3>${ic('refresh-cw')}Just updated<a class="more" href="#apps" data-sort="ud" aria-label="See all, recently updated first">See all ${ic('arrow-right')}</a></h3>${upd.map(a => lrow(a, a.ud)).join('')}</div>
  </div>
</div></section>

<section class="band" id="bundles"><div class="wrap">
  <div class="sh"><div><h2>Bundles</h2><p>Apps that work well together, grouped by what you want to run.</p></div></div>
  <div class="bgrid" id="bgrid">${bShow.map(bundleCard).join('')}</div>
  ${D.bundles.length > 6 ? `<div class="pager"><button class="btn sec" type="button" id="ball">Show all ${D.bundles.length} bundles</button></div>` : ''}
</div></section>
${addHTML()}`;
  const hq = $('#hq');
  /* View apps opens All apps filtered by what was typed, so every match is one click away */
  const hva = $('#hva');
  finder(hq, $('#hl'), { limit: 6, base: () => APPS.filter(a => a.f).slice(0, 6), label: $('#hfm'),
    onCount: (q, n) => hva.setAttribute('aria-label', q ? `View all ${n} apps that match “${q}”` : `View all ${n} apps`) });
  hva.addEventListener('click', e => { if (hq.value.trim()) { e.preventDefault(); showResults(hq.value); } });
  $('.hk').addEventListener('click', () => hq.focus());
  const ball = $('#ball');
  if (ball) ball.addEventListener('click', () => {
    const g = $('#bgrid');
    g.insertAdjacentHTML('beforeend', D.bundles.slice(6).map(bundleCard).join(''));
    ball.parentElement.remove();
    bindFans(g);
    if (motion()) G.from($$('.bcard', g).slice(6), { autoAlpha: 0, y: 8, duration: .4, stagger: .03, ease: 'power3.out' });
  });
  bindFans(view);
  bindOS(view);
  startField();
}

/* list (all apps, or one category) */
const SORTS = [['n', 'A to Z', 'arrow-down-a-z'], ['st', 'Most stars', 'star'], ['fk', 'Most forks', 'git-fork'], ['ad', 'Newest', 'plus'], ['ud', 'Updated', 'refresh-cw'], ['m', 'Least memory', 'memory-stick']];
/* with words in the filter box the list starts in Best match order (LS.qs); the saved sort comes back when the box is empty */
const BEST = ['r', 'Best match', 'sparkle'];
const SAY = { r: ', best match first', st: ', most GitHub stars first', fk: ', most GitHub forks first', ad: ', newest first', ud: ', most recently updated first', m: ', lowest memory limit first' };
const FLT = [['s10', '10k+ stars', 'star', a => a.st >= 1e4], ['arm', 'Runs on ARM', 'cpu', a => a.x], ['bun', 'In a bundle', 'layers', a => a.b.length]];
const LS = { q: '', sort: SORTS.some(x => x[0] === P.sort) ? P.sort : 'n', f: new Set(Array.isArray(P.flt) ? P.flt.filter(k => FLT.some(x => x[0] === k)) : []), shown: 60, temp: false, mem: 0, qs: 'r' };
const lsort = () => LS.q.trim() ? LS.qs : LS.sort;
/* memory filter: the most memory an app's compose file lets it use. An old saved "512 MB or less" chip becomes 512 MB */
const MEM = [[0, 'Any'], [536870912, '512 MB'], [1073741824, '1 GB'], [2147483648, '2 GB'], [4294967296, '4 GB']];
LS.mem = MEM.some(x => x[0] === P.mem) ? P.mem : Array.isArray(P.flt) && P.flt.includes('ram') ? 536870912 : 0;
function list(cat) {
  const title = cat ? cat[0] : 'All apps';
  const pool = cat ? APPS.filter(a => a.c === cat[0]) : APPS;
  if (list.key !== (cat ? cat[0] : '')) { LS.q = ''; LS.shown = 60; list.key = cat ? cat[0] : ''; }
  if (list.startQ) { LS.q = list.startQ; LS.qs = 'r'; LS.shown = 60; list.startQ = ''; }
  if (list.sortNext) { if (!LS.temp) LS.keep = [LS.sort, [...LS.f], LS.mem]; LS.sort = list.sortNext; LS.f = new Set(); LS.mem = 0; LS.temp = true; list.sortNext = null; } /* a "See all" link never overwrites the saved filter */
  else if (LS.temp && !route.back) { LS.sort = LS.keep[0]; LS.f = new Set(LS.keep[1]); LS.mem = LS.keep[2] || 0; LS.temp = false; }
  view.innerHTML = `<div class="page"><div class="wrap">
  <h1 id="lh" style="font-size:clamp(32px,4.4vw,48px);letter-spacing:-.025em;overflow-wrap:anywhere"></h1>
  <p class="lead" id="ll" style="margin-top:8px"></p>
  <nav class="tapes" aria-label="Categories"><a href="#apps" ${!cat ? 'aria-current="page"' : ''}>All <span>${APPS.length}</span></a>${CATS.map(([c, n]) => `<a href="#c-${slugC(c)}" ${cat && cat[0] === c ? 'aria-current="page"' : ''}>${cic(c)}${esc(c)} <span>${n}</span></a>`).join('')}</nav>
  <div class="tools">
    <label class="lsearch">${ic('search')}<span class="sr">Filter ${esc(title)}</span><input id="lq" type="search" placeholder="Filter ${cat ? esc(cat[0]).toLowerCase() : 'apps'}" autocomplete="off" spellcheck="false" value="${esc(LS.q)}"></label>
    <div class="sort" role="group" aria-label="Sort">${[BEST, ...SORTS].map(([k, l, i]) => `<button type="button" data-s="${k}" aria-pressed="${lsort() === k}"${k === 'r' && !LS.q.trim() ? ' hidden' : ''}>${ic(i)}${l}</button>`).join('')}</div>
  </div>
  <div class="flt" role="group" aria-label="Filters">${FLT.map(([k, l, i, f]) => `<button class="chip" type="button" data-f="${k}" aria-pressed="${LS.f.has(k)}">${ic(i)}${l} <span>${pool.filter(f).length}</span></button>`).join('')}<div class="memf" role="group" aria-labelledby="meml"><span class="ml" id="meml">${ic('memory-stick')}Memory up to</span><div class="sort">${MEM.map(([v, l]) => `<button type="button" data-mem="${v}" aria-pressed="${LS.mem === v}"${v ? ` aria-label="${l} or less, ${pool.filter(a => a.m <= v).length} apps"` : ` aria-label="Any memory limit"`}>${l}${v ? ` <span aria-hidden="true">${pool.filter(a => a.m <= v).length}</span>` : ''}</button>`).join('')}</div></div><span class="saved" id="saved" aria-live="polite"></span></div>
  <p class="count" id="cnt" aria-live="polite"></p>
  <ul class="rows two" id="rows"></ul>
  <div class="pager" id="pg"></div>
</div></div>`;
  const ul = $('#rows'), cnt = $('#cnt'), pg = $('#pg');
  /* with words in the filter box the heading is the search itself, not "All apps" */
  const head = n => {
    const q = LS.q.trim();
    $('#lh').textContent = q ? `“${q}”` : title;
    $('#ll').textContent = q ? `${n} ${n === 1 ? 'app matches' : 'apps match'} your search${cat ? ` in ${cat[0]}` : ''}.` : cat ? `${pool.length} apps in ${cat[0]}.` : `Every app in IceStore, ready to install from your system's App Store.`;
    document.title = (q ? `“${q}”` + (cat ? ` in ${cat[0]}` : '') + ' · IceStore' : pageTitle(curKey));
  };
  const draw = flip => {
    const on = FLT.filter(x => LS.f.has(x[0]));
    const so = lsort();
    let r = (LS.q.trim() ? find(LS.q, pool, pool.length) : [...pool]).filter(a => on.every(x => x[3](a)) && (!LS.mem || a.m <= LS.mem));
    if (so === 'ad') r.sort((a, b) => b.ad - a.ad);
    else if (so === 'ud') r.sort((a, b) => b.ud - a.ud);
    else if (so === 'st' || so === 'fk') r.sort((a, b) => (b[so] ?? -1) - (a[so] ?? -1));
    else if (so === 'm') r.sort((a, b) => (a.m || 1e15) - (b.m || 1e15) || a.n.localeCompare(b.n));
    else if (so === 'n') r.sort((a, b) => a.n.localeCompare(b.n, 'en', { sensitivity: 'base' }));
    const show = r.slice(0, LS.shown);
    const st = flip && motion() && FL && ul.children.length && ul.children.length <= 120 && show.length <= 120 ? FL.getState('#rows li') : null;
    head(r.length);
    cnt.textContent = LS.q.trim() ? `${r.length} ${r.length === 1 ? 'match' : 'matches'} for “${LS.q.trim()}”${so === 'r' ? '' : SAY[so] || ''}` : `${r.length} ${r.length === 1 ? 'app' : 'apps'}${SAY[so] || ''}`;
    savedNote();
    ul.innerHTML = r.length ? show.map(a => `<li data-flip-id="${a.s}"${hb()}><a href="#app-${a.s}">${icon(a)}<span><b>${esc(a.n)}</b>${!cat ? `<span class="in">${esc(a.c)}</span>` : ""}<small>${esc(a.d)}</small></span><span class="r">${so === 'ad' || so === 'ud' ? `<span class="meta">${when(a[so])}</span>` : so === 'm' ? (a.m ? `<span class="st">${ic('memory-stick')}${bytes(a.m)}</span>` : '') : so === 'fk' ? forks(a) : stars(a)}${!cat ? `<span class="tape cat">${esc(a.c)}</span>` : ''}${portOr(a)}</span></a>${bnAdd(a)}</li>`).join('')
      : LS.f.size || LS.mem ? `<li class="empty" style="border:0"><span>No app matches with these filters on.</span><button class="btn sm sec" type="button" data-reset>Reset filters</button></li>` : `<li class="empty" style="border:0">${emptyHTML(LS.q).replace(/^<li class="empty">|<\/li>$/g, '')}</li>`;
    pg.innerHTML = r.length > LS.shown ? `<button class="btn sec" type="button" id="moreb">Show ${Math.min(60, r.length - LS.shown)} more</button>` : '';
    if (st) FL.from(st, { targets: '#rows li', duration: .45, ease: 'power3.out', simple: true, onEnter: els => G.fromTo(els, { autoAlpha: 0 }, { autoAlpha: 1, duration: .3 }) });
  };
  const sortBtns = () => {
    $$('.sort button[data-s]').forEach(x => x.setAttribute('aria-pressed', x.dataset.s === lsort()));
    $('.sort button[data-s="r"]').hidden = !LS.q.trim();
  };
  $('#lq').addEventListener('input', e => {
    if (!LS.q.trim()) LS.qs = 'r'; /* a new search starts in Best match order */
    LS.q = e.target.value; LS.shown = 60; sortBtns(); draw(true);
  });
  $('.sort').addEventListener('click', e => {
    const b = e.target.closest('button[data-s]'); if (!b) return;
    const k = b.dataset.s;
    if (LS.q.trim()) LS.qs = k;
    if (k !== 'r') LS.sort = k;
    LS.shown = 60;
    keep();
  });
  const keep = () => {
    LS.temp = false;
    save({ sort: LS.sort, flt: [...LS.f], mem: LS.mem });
    sortBtns();
    $$('[data-mem]').forEach(x => x.setAttribute('aria-pressed', +x.dataset.mem === LS.mem));
    $$('.chip').forEach(x => x.setAttribute('aria-pressed', LS.f.has(x.dataset.f)));
    draw(true);
  };
  $('.page').addEventListener('click', e => {
    const c = e.target.closest('[data-f]');
    const mb = e.target.closest('[data-mem]');
    if (c) { const k = c.dataset.f; LS.f.has(k) ? LS.f.delete(k) : LS.f.add(k); LS.shown = 60; keep(); }
    else if (mb) { LS.mem = +mb.dataset.mem; LS.shown = 60; keep(); }
    else if (e.target.closest('[data-reset]')) { LS.sort = 'n'; LS.qs = 'r'; LS.f.clear(); LS.mem = 0; LS.shown = 60; keep(); }
    else if (e.target.closest('[data-ckopen]')) openCk();
  });
  pg.addEventListener('click', e => { if (e.target.closest('#moreb')) { LS.shown += 60; draw(false); } });
  draw(false);
}

/* one-app stores: .github/scripts/one_app_stores.py puts a store that holds only
   one app on the cdn branch (one/<app>/), so it can be added without the full store */
/* small stores on the CDN: one/<app>/ holds one app, bundles/<id>/ holds a bundle's apps */
const SMALL = 'https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn/';
function storeLinks(base) {
  const row = (u, os, what) => `<div class="url"><span class="osl" title="${os.map(o => OSN[o]).join(', ')}">${os.map(o => `<img data-os="${o}" alt="${OSN[o]}">`).join('')}</span><code>${esc(u)}</code><button class="btn sm sec sq" type="button" data-cu="${esc(u)}" data-cw="${what}" aria-label="Copy the ${what}">${ic('copy', 'cp')}${ic('check', 'ok')}</button></div>`;
  return `<div class="onel">${row(base + 'store.json', ['zimaos'], 'ZimaOS link')}${row(base + 'store.zip', ['casaos', 'recasaos', 'homeio'], 'CasaOS, ReCasaOS and Homeio link')}</div>`;
}
const OSN = { zimaos: 'ZimaOS', casaos: 'CasaOS', recasaos: 'ReCasaOS', homeio: 'Homeio' };
const copyIn = el => el.addEventListener('click', e => { const c = e.target.closest('[data-cu]'); if (c) copy(c.dataset.cu, c, c.dataset.cw + ' copied'); });
function onePanel(a) {
  return `<section class="onep" id="onep" aria-labelledby="oneh">
    <div class="oneh"><h2 id="oneh">Add only this app</h2><p class="meta">A store with just ${esc(a.n)}. Paste its link into your App Store.</p></div>
    ${storeLinks(SMALL + 'one/' + a.s + '/')}
  </section>`;
}
/* custom stores: cloudflare/src/index.js on icestore.app builds a store of any apps at
   custom/<a,b,c>/ (store.json for ZimaOS, store.zip for CasaOS); site.json custom_bundles turns it on */
const CUSTOM_MAX = 40;
const customBase = slugs => ICE.base + 'custom/' + [...new Set(slugs)].sort().join(',') + '/';
function customPanel(slugs, what) {
  const n = slugs.length;
  if (!ICE.custom || !n) return '';
  if (n > CUSTOM_MAX) return `<section class="onep" id="cusp"><div class="oneh"><h2>Add these as one store</h2><p class="meta">One store holds up to ${CUSTOM_MAX} apps, and ${what} has ${n}. Remove ${n - CUSTOM_MAX} to get a link.</p></div></section>`;
  return `<section class="onep" id="cusp" aria-labelledby="cush">
    <div class="oneh"><h2 id="cush">Add ${n === 1 ? 'this app' : `these ${n} apps`} as one store</h2><p class="meta">A store with just ${what}. Paste its link into your App Store.</p></div>
    ${storeLinks(customBase(slugs))}
  </section>`;
}
function customView() {
  const raw = (String(curKey).match(/^custom-(.*)$/) || [])[1] || '';
  const asked = [...new Set(decodeURIComponent(raw).split(/[,+\s]+/).map(x => x.trim().toLowerCase()).filter(Boolean))];
  const a = asked.map(s => BY[s]).filter(Boolean), miss = asked.filter(s => !BY[s]);
  view.innerHTML = `<div class="page"><div class="wrap"><a class="crumb" href="#my-bundle">${ic('arrow-left')}My bundle</a>
  <div class="bhead"><span class="fan">${a.slice(0, 6).map(x => icon(x)).join('')}</span>
  <h1 style="font-size:clamp(32px,4.4vw,48px);letter-spacing:-.025em;margin-top:24px">Custom bundle</h1><p class="lead" style="margin-top:8px;font-size:18px">${a.length ? `${a.length} ${a.length === 1 ? 'app' : 'apps'} in one store link.` : 'Add apps to your bundle, then add them as one store from My bundle.'}</p></div>
  ${customPanel(a.map(x => x.s), 'these apps')}
  ${miss.length ? `<p class="count">Not in IceStore: ${esc(miss.join(', '))}</p>` : ''}
  <ul class="rows">${a.map(x => `<li${hb()}><a href="#app-${x.s}">${icon(x)}<span><b>${esc(x.n)}</b><small>${esc(x.d)}</small></span><span class="r"><span class="tape cat">${esc(x.c)}</span>${portOr(x)}</span></a>${bnAdd(x)}</li>`).join('')}</ul>
  ${a.length ? `<div class="pager" style="justify-content:flex-start"><button class="btn sec" type="button" id="cusv">${ic('package-plus')}Add all to my bundle</button></div>` : ''}
  </div></div>`;
  fillLogos();
  bindFans(view);
  const cp = $('#cusp'); if (cp) copyIn(cp);
  const sv = $('#cusv');
  if (sv) sv.onclick = () => {
    const add = a.map(x => x.s).filter(s => !BN.includes(s));
    if (BN.length + add.length > CUSTOM_MAX) { toast('Remove some first.', `A bundle holds up to ${CUSTOM_MAX} apps.`); return; }
    bnSet([...add, ...BN]);
    toast(add.length ? `${add.length} ${add.length === 1 ? 'app' : 'apps'} added to My bundle.` : 'They were in your bundle already.');
  };
}
function bundlePanel(b, n) {
  return `<section class="onep" id="bunp" aria-labelledby="bunh">
    <div class="oneh"><h2 id="bunh">Add this bundle as a store</h2><p class="meta">A store with just these ${n} apps. Paste its link into your App Store.</p></div>
    ${storeLinks(SMALL + 'bundles/' + b.id + '/')}
  </section>`;
}

/* app page */
const chunk = a => IDX[a.s] % 16;
async function details(a) {
  const k = chunk(a);
  if (!DET[k]) DET[k] = fetch(at(`data/details-${k}.json`)).then(r => r.json());
  return (await DET[k])[a.s];
}
function yhl(src) {
  const val = s => {
    let c = '', m = s.match(/^(.*?)(\s#.*)$/);
    if (m && !/["']/.test(m[1].split('#')[0].slice(-1))) { s = m[1]; c = `<span class="hl-c">${esc(m[2])}</span>`; }
    const t = s.trim();
    let v;
    if (/^(["']).*\1$/.test(t)) v = s.replace(t, `\u0000${t}\u0001`);
    else if (/^-?\d+(\.\d+)?$|^(true|false|null|yes|no)$/i.test(t)) v = s.replace(t, `\u0002${t}\u0001`);
    else v = s;
    return esc(v).replace(/\u0000/g, '<span class="hl-s">').replace(/\u0002/g, '<span class="hl-n">').replace(/\u0001/g, '</span>') + c;
  };
  return src.split('\n').map(l => {
    if (/^\s*#/.test(l)) return `<span class="hl-c">${esc(l)}</span>`;
    const m = l.match(/^(\s*(?:-\s+)?)([\w.\-/]+)(:)(\s.*|)$/);
    return m ? esc(m[1]) + `<span class="hl-k">${esc(m[2])}</span>:` + val(m[4]) : val(l);
  }).join('\n');
}
function md(src) {
  const raw = window.marked ? marked.parse(src || '', { gfm: true, breaks: false }) : `<p>${esc(src)}</p>`;
  return window.DOMPurify ? DOMPurify.sanitize(raw, { FORBID_TAGS: ['img', 'style', 'iframe', 'form', 'input', 'video', 'picture', 'source'], FORBID_ATTR: ['style'] }) : esc(src);
}
const ARCH = { amd64: 'Intel/AMD 64-bit', arm64: 'ARM 64-bit', arm: 'ARM 32-bit', 'arm/v7': 'ARM 32-bit', 386: 'Intel/AMD 32-bit', riscv64: 'RISC-V 64-bit' };
const host = u => { try { return new URL(u).host.replace(/^www\./, ''); } catch (e) { return u; } };

async function appView(a) {
  const back = navs > 1 ? `<a class="crumb" href="#apps" data-back>${ic('arrow-left')}Back</a>` : `<a class="crumb" href="#c-${slugC(a.c)}">${ic('arrow-left')}${esc(a.c)}</a>`;
  view.innerHTML = `<div class="page"><div class="wrap">${back}<div class="ahead">${icon(a)}<div><h1>${esc(a.n)}</h1><p>${esc(a.d)}</p></div></div>${loader('Loading details').replace('class="loading"', 'class="loading" style="padding:80px 0"')}</div></div>`;
  let d = null;
  try { d = await details(a); } catch (e) { DET[chunk(a)] = null; }
  if (curKey !== 'app-' + a.s) return;
  if (!d) {
    $('.loading', view).outerHTML = `<div class="empty" role="alert" style="padding:64px 0;justify-items:start;text-align:left"><b style="font-weight:600;color:var(--ink)">These details didn't load.</b><span>Check your connection, then try again.</span><button class="btn sm sec" type="button" id="dretry">Try again</button></div>`;
    $('#dretry').onclick = () => appView(a);
    return;
  }
  const req = d.req || {};
  const reqs = [req.ml && `${ic('memory-stick')}Up to ${bytes(req.ml)} RAM`, req.mr && `${ic('memory-stick')}Reserves ${bytes(req.mr)}`, req.cl && `${ic('cpu')}Up to ${req.cl} CPU ${req.cl === 1 ? 'core' : 'cores'}`].filter(Boolean);
  const inB = D.bundles.filter(b => b.a.includes(a.s));
  const same = APPS.filter(x => x.c === a.c && x.s !== a.s);
  // 8 neighbours by name (two columns on desktop, the first 4 on phones)
  const at = same.findIndex(x => x.n.localeCompare(a.n) > 0), k0 = Math.min(Math.max(0, (at < 0 ? same.length : at) - 4), Math.max(0, same.length - 8));
  const near = same.slice(k0, k0 + 8);
  const links = [['Website', d.site, 'globe'], ['Source', d.src, 'github'], ['Demo', d.demo, 'play']].filter(x => x[1]);
  const lines = (d.yml || '').split('\n').length;
  const pm = (d.yml || '').match(/^\s+port_map:\s*"?(\d+)/m);
  if (pm) (d.svcs || []).forEach(s => { s[3] = s[3] || pm[1]; if (!/plain http/i.test(s[0]) && /^\s+scheme:\s*"?https\b/m.test(d.yml)) s[4] = 'https'; }); /* host-network apps name their port only in x-casaos */
  const nSet = (d.env || []).length + (d.more || []).length, groups = {};
  (d.more || []).forEach(e => (groups[e[0] || 'More settings'] ||= []).push([e[1], e[3], e[2]]));
  const envT = (l, g) => `<div class="grp">${g ? `<h3>${esc(g)}</h3>` : ''}<table class="envt"><thead><tr><th>Setting</th><th>What it does</th><th>Default</th></tr></thead><tbody>${l.map(e => `<tr><td>${esc(e[0])}</td><td>${esc(e[1])}</td><td>${e[2] === '' || e[2] == null ? '' : `<code>${esc(e[2])}</code>`}</td></tr>`).join('')}</tbody></table></div>`;
  const TB = [['about', 'About', 'file-text', 0], ['set', 'Settings', 'sliders-horizontal', nSet], ['yml', 'Docker Compose', 'file-code-2', 0]];
  view.innerHTML = `<div class="page"><div class="wrap">${back}
  <div class="ahead">${icon(a)}<div><h1>${esc(a.n)}</h1><p>${esc(a.d)}</p>
    <div class="tags"><a class="tape cat" href="#c-${slugC(a.c)}">${esc(a.c)}</a>${(d.ports || []).map(p => `<span class="tape" title="Port">:${esc(p)}</span>`).join('')}${stars(a)}${forks(a)}${reqs.map(r => `<span class="st" title="Requirement">${r}</span>`).join('')}</div></div></div>
  <div class="aacts">
    ${ICE.custom ? `<button class="btn pri bnb" type="button" id="bnb" aria-pressed="${inBundle(a.s)}">${ic('package-plus', 'off')}${ic('package-check', 'on')}<span class="off">Add to bundle</span><span class="on">In your bundle</span></button>`
      : `<button class="btn pri" type="button" id="cyml">${ic('copy', 'cp')}${ic('check', 'ok')}Copy compose file</button>`}
    ${links.map(([l, u, i]) => `<a class="btn sec" href="${esc(u)}" rel="noopener">${ic(i)}${l === 'Website' ? 'Visit project' : l}</a>`).join('')}
    <button class="btn sec sq svb" type="button" id="svb" aria-pressed="${isSaved(a.s)}" aria-label="Save ${esc(a.n)}" title="${isSaved(a.s) ? 'Saved' : 'Save'}">${ic('bookmark', 'off')}${ic('bookmark-check', 'on')}</button>
    <a class="btn sec sq" href="#badge-${a.s}" aria-label="Get a badge for ${esc(a.n)}" title="Badge">${ic('badge-check')}</a>
  </div>
  ${(d.shots || []).length ? `<div class="gal" id="gal" aria-roledescription="gallery" aria-label="Screenshots"><div class="gtrack" id="gt" tabindex="0">${d.shots.map((s, k) => `<figure><button class="shot" type="button" data-k="${k}" aria-label="Open screenshot ${k + 1}${s[3] ? ': ' + esc(s[3]) : ''}"></button>${s[3] ? `<figcaption>${esc(s[3])}</figcaption>` : ''}</figure>`).join('')}</div>
    ${d.shots.length > 1 ? `<div class="gnav"><div class="dots" aria-hidden="true">${d.shots.map((s, k) => `<i class="${k ? '' : 'on'}"></i>`).join('')}</div><div class="arrows"><button type="button" id="gp" aria-label="Previous screenshot">${ic('chevron-left')}</button><button type="button" id="gn" aria-label="Next screenshot">${ic('chevron-right')}</button></div></div>` : ''}</div>` : ''}
  ${onePanel(a)}
  <div class="tabs" role="tablist" aria-label="${esc(a.n)}" id="tabs">${TB.map(([k, l, i, n]) => `<button type="button" role="tab" id="t-${k}" data-t="${k}" aria-controls="p-${k}" aria-selected="${k === 'about'}" tabindex="${k === 'about' ? 0 : -1}">${ic(i)}${l}${n ? ` <span>${n}</span>` : ''}</button>`).join('')}<i class="ink" aria-hidden="true"></i></div>
  <div class="acols">
    <div>
      <section class="tp" role="tabpanel" id="p-about" aria-labelledby="t-about" tabindex="0"><div class="md">${md(d.md)}</div></section>
      <section class="tp" role="tabpanel" id="p-set" aria-labelledby="t-set" tabindex="0" hidden>${nSet ? `<h2>Settings you can change</h2><p class="lead">Set these in your system's app settings after you install.</p>
        ${(d.env || []).length ? envT(d.env.map(e => [e[0], e[2], e[1]]), '') : ''}${Object.entries(groups).map(([g, l]) => envT(l, g)).join('')}` : `<h2>Nothing to set</h2><p class="lead">${esc(a.n)} has no settings in its compose file. It runs as it is, and you change anything else inside the app.</p>`}</section>
      <section class="tp" role="tabpanel" id="p-yml" aria-labelledby="t-yml" tabindex="0" hidden><h2>Docker Compose</h2><p class="lead">Your system's App Store uses this file. You can also run it yourself on any Docker host.</p><div class="code${lines <= 60 ? ' open' : ''}" id="code"><div class="tt"><span class="meta">docker-compose.yml · ${lines} lines</span><button class="btn sm sec" type="button" id="cyml2">${ic('copy', 'cp')}${ic('check', 'ok')}Copy</button></div><pre data-lenis-prevent><code>${yhl(d.yml || '')}</code></pre></div></section>
    </div>
    <aside class="side">
      <div class="card"><h3>Details</h3><dl class="kv">
        ${d.av ? `<dt>Version</dt><dd class="mono">${esc(d.av)}</dd>` : ''}
        ${d.up ? `<dt>Updated</dt><dd>${esc(mdyY.format(new Date(d.up + 'T12:00:00')))}</dd>` : a.ud ? `<dt>Updated</dt><dd>${esc(when(a.ud))}</dd>` : ''}
        ${a.ad ? `<dt>Added</dt><dd>${esc(mdyY.format(new Date(a.ad * 1000)))}</dd>` : ''}
        <dt>Image</dt><dd class="mono" style="font-size:12px">${esc(d.img)}${d.ver ? ':' + esc(d.ver) : ''}</dd>
        ${(d.arch || []).length ? `<dt>Runs on</dt><dd>${d.arch.map(x => esc(ARCH[x] || x)).join(', ')}</dd>` : ''}
        ${a.st != null ? `<dt>GitHub</dt><dd>${a.st.toLocaleString('en')} stars, ${a.fk.toLocaleString('en')} forks</dd>` : ''}
        ${links.map(([l, u]) => `<dt>${l}</dt><dd><a href="${esc(u)}" rel="noopener">${esc(host(u))}</a></dd>`).join('')}
      </dl></div>
      ${(d.svcs || []).length ? `<div class="card" id="svcs"><h3>What opens in your browser</h3>
        <p class="hostn">Addresses use <b id="hosth">${esc(P.host || 'localhost')}</b>. <button type="button" class="txt" data-host>Change it</button></p>
        ${d.svcs.map((s, k) => `<div class="svc look" data-k="${k}"><a href="${esc(svcURL(s))}" rel="noopener"><b>${esc(s[0])}${ic('arrow-up-right')}</b><code>${esc(svcURL(s))}</code></a><button class="ib" type="button" data-cu="${k}" aria-label="Copy ${esc(s[0])} address">${ic('copy', 'cp')}${ic('check', 'ok')}</button></div>`).join('')}</div>` : ''}
      <div class="card"><h3>How to install</h3><p style="font-size:15px">Once IceStore is added to your system, open its App Store and search for ${esc(a.n)}. On MOS, find it in Docker, then MOS Hub.</p><a class="more" href="#add">Add IceStore first ${ic('arrow-right')}</a><button class="more txt" type="button" data-one style="margin-top:8px">Or add only ${esc(a.n)} ${ic('arrow-right')}</button>${platformsHTML(a, d)}</div>
      ${inB.length ? `<div class="card"><h3>In ${inB.length === 1 ? 'a bundle' : 'bundles'}</h3>${inB.map(b => `<a class="svc" href="#b-${b.id}"><span>${esc(b.n)}</span><span class="meta">${b.a.length} apps</span></a>`).join('')}</div>` : ''}
    </aside>
  </div>
  ${near.length ? `<section class="blk"><div class="sh" style="margin-bottom:8px"><h2>More in ${esc(a.c)}</h2><a class="more" href="#c-${slugC(a.c)}">See all ${ic('arrow-right')}</a></div><ul class="rows two">${near.map(x => `<li${hb()}><a href="#app-${x.s}">${icon(x)}<span><b>${esc(x.n)}</b><small>${esc(x.d)}</small></span><span class="r">${portOr(x)}</span></a>${bnAdd(x)}</li>`).join('')}</ul></section>` : ''}
</div></div>`;
  document.title = `${a.n} · IceStore`;
  fillLogos();
  bindHost(d.svcs || []);
  const side = $('.side'); if (side.offsetHeight > innerHeight - 100) side.style.position = 'static'; /* too tall to pin */
  if ($('#cyml')) $('#cyml').onclick = e => copy(d.yml, e.currentTarget, 'Compose file copied');
  if ($('#bnb')) $('#bnb').onclick = e => {
    const b = e.currentTarget, r = toggleBundle(a);
    if (r === null) return;
    b.setAttribute('aria-pressed', r);
    toast(r ? `${a.n} added to your bundle. Open My bundle for its store link.` : `${a.n} removed from your bundle.`);
    if (r && motion()) G.fromTo($('svg.on', b), { scale: .4, rotate: -12 }, { scale: 1, rotate: 0, duration: .45, ease: 'back.out(3)', transformOrigin: '50% 50%' });
  };
  $$('[data-pl]').forEach(l => l.addEventListener('click', () => { osSel = l.dataset.pl; save({ os: osSel }); }));
  const oneP = $('#onep');
  $('[data-one]').onclick = () => { goTo(oneP.getBoundingClientRect().top + scrollY - 96); $('h2', oneP).setAttribute('tabindex', '-1'); $('h2', oneP).focus({ preventScroll: true }); };
  copyIn(oneP);
  $('#cyml2').onclick = e => copy(d.yml, e.currentTarget, 'Compose file copied');
  $('#svb').onclick = e => {
    const b = e.currentTarget, r = toggleSave(a);
    if (r === null) return;
    b.setAttribute('aria-pressed', r); b.title = r ? 'Saved' : 'Save';
    toast(r ? (consent === 'yes' ? `${a.n} saved. Find it in Saved apps.` : `${a.n} saved until you leave. Allow cookies to keep it.`) : `${a.n} removed from saved apps`);
    if (r && motion()) G.fromTo($('.on', b), { scale: .4, rotate: -12 }, { scale: 1, rotate: 0, duration: .45, ease: 'back.out(3)', transformOrigin: '50% 50%' });
  };
  const cb = $('[data-back]');
  if (cb) cb.onclick = e => { e.preventDefault(); history.back(); };
  if (!$('#code').classList.contains('open')) {
    $('#code').insertAdjacentHTML('beforeend', `<div class="pager" style="margin:0;padding:8px;border-top:1px solid var(--line)"><button class="btn sm sec" type="button" id="cmore">Show all ${lines} lines</button></div>`);
    $('#cmore').onclick = e => { $('#code').classList.add('open'); e.currentTarget.parentElement.remove(); };
  }
  if (motion()) G.from('.aacts, .req, .gal, .tabs, .acols', { autoAlpha: 0, y: 8, duration: .45, stagger: .05, ease: 'power3.out', clearProps: 'all' });
  if ($('#gal')) gallery(a, d);
  bindTabs();
}
function bindTabs() {
  const t = $('#tabs'), bs = $$('button', t), ink = $('.ink', t);
  const place = () => { const b = $('[aria-selected=true]', t); if (!b) return; const cs = getComputedStyle(b), l = parseFloat(cs.paddingLeft), r = parseFloat(cs.paddingRight); ink.style.transform = `translateX(${b.offsetLeft + l}px) scaleX(${b.offsetWidth - l - r})`; };
  const pick = (b, focus) => {
    if (b.getAttribute('aria-selected') === 'true') return;
    const stuck = t.getBoundingClientRect().top <= 62;
    bs.forEach(x => { const on = x === b; x.setAttribute('aria-selected', on); x.tabIndex = on ? 0 : -1; $('#p-' + x.dataset.t).hidden = !on; });
    if (focus) b.focus({ preventScroll: true });
    b.scrollIntoView({ block: 'nearest', inline: 'nearest' });
    place();
    if (lenis) lenis.resize();
    if (stuck) goTo($('.acols').getBoundingClientRect().top + scrollY - 140, true); /* start the new tab at its top */
    if (motion()) G.fromTo('#p-' + b.dataset.t, { autoAlpha: 0, y: 8 }, { autoAlpha: 1, y: 0, duration: .3, ease: 'power3.out', clearProps: 'all' });
  };
  t.addEventListener('click', e => { const b = e.target.closest('button'); if (b) pick(b); });
  t.addEventListener('keydown', e => {
    const k = bs.findIndex(b => b.tabIndex === 0), to = { ArrowRight: k + 1, ArrowLeft: k - 1, Home: 0, End: bs.length - 1 }[e.key];
    if (to === undefined) return;
    e.preventDefault(); pick(bs[(to + bs.length) % bs.length], true);
  });
  place();
  document.fonts && document.fonts.ready.then(place);
  new ResizeObserver(place).observe(t);
}
async function gallery(a, d) {
  if (curKey !== 'app-' + a.s) return;
  const srcs = d.shots.map(s => 'shots/' + s[0]);
  $$('#gt .shot').forEach((b, k) => { b.innerHTML = `<img src="${srcs[k]}" alt="${esc(d.shots[k][3] || a.n + ' screenshot ' + (k + 1))}" width="${d.shots[k][1]}" height="${d.shots[k][2]}" decoding="async"${k > 1 ? ' loading="lazy"' : ''}>`; });
  const t = $('#gt'), figs = $$('figure', t), dots = $$('.dots i');
  const at = () => { let best = 0, bd = 1e9; figs.forEach((f, k) => { const dd = Math.abs(f.offsetLeft - t.scrollLeft); if (dd < bd) { bd = dd; best = k; } }); return best; };
  const go = k => { k = Math.max(0, Math.min(figs.length - 1, k)); t.scrollTo({ left: figs[k].offsetLeft, behavior: RM.matches ? 'auto' : 'smooth' }); };
  const sync = () => { const k = at(); dots.forEach((d2, j) => d2.classList.toggle('on', j === k)); if ($('#gp')) { $('#gp').disabled = k === 0; $('#gn').disabled = t.scrollLeft + t.clientWidth >= t.scrollWidth - 4; } };
  t.addEventListener('scroll', () => requestAnimationFrame(sync), { passive: true });
  if ($('#gp')) { $('#gp').onclick = () => go(at() - 1); $('#gn').onclick = () => go(at() + 1); }
  t.addEventListener('keydown', e => { if (e.key === 'ArrowRight') { e.preventDefault(); go(at() + 1); } if (e.key === 'ArrowLeft') { e.preventDefault(); go(at() - 1); } });
  sync();
  t.addEventListener('click', e => { const b = e.target.closest('.shot'); if (b && srcs[+b.dataset.k]) lightbox(srcs, d.shots.map(s => s[3]), +b.dataset.k, a.n); });
}
function lightbox(srcs, caps, k, name) {
  const lb = $('#lb'), img = $('#lbi'), cap = $('#lbc');
  const ok = srcs.map((s, j) => s ? j : -1).filter(j => j >= 0);
  let i = ok.indexOf(k);
  const show = () => { const j = ok[i]; img.src = srcs[j]; img.alt = caps[j] || `${name} screenshot ${j + 1}`; cap.textContent = `${name} · ${i + 1} of ${ok.length}${caps[j] ? ' · ' + caps[j] : ''}`; $('#lbp').disabled = i === 0; $('#lbn').disabled = i === ok.length - 1; };
  $('#lbp').onclick = () => { if (i > 0) { i--; show(); } };
  $('#lbn').onclick = () => { if (i < ok.length - 1) { i++; show(); } };
  $('#lbx').onclick = () => lb.close();
  lb.onkeydown = e => { if (e.key === 'ArrowRight') $('#lbn').click(); if (e.key === 'ArrowLeft') $('#lbp').click(); };
  lb.onclose = () => lenis && lenis.start();
  show();
  lb.showModal();
  lenis && lenis.stop();
  if (motion()) G.from(img, { autoAlpha: 0, scale: .98, duration: .3, ease: 'power3.out' });
}

function bundleView(b) {
  const a = b.a.map(s => BY[s]).filter(Boolean);
  view.innerHTML = `<div class="page"><div class="wrap"><a class="crumb" href="#bundles">${ic('arrow-left')}Bundles</a>
  <div class="bhead"><span class="fan">${a.slice(0, 6).map(x => icon(x)).join('')}</span>
  <h1 style="font-size:clamp(32px,4.4vw,48px);letter-spacing:-.025em;margin-top:24px">${esc(b.n)}</h1><p class="lead" style="margin-top:8px;font-size:18px">${esc(b.t)}</p></div>
  ${bundlePanel(b, a.length)}
  <p class="count">${a.length} apps. Install the ones you want; each one runs on its own.</p>
  <ul class="rows">${a.map(x => `<li${hb()}><a href="#app-${x.s}">${icon(x)}<span><b>${esc(x.n)}</b><small>${esc(x.d)}</small></span><span class="r"><span class="tape cat">${esc(x.c)}</span>${portOr(x)}</span></a>${bnAdd(x)}</li>`).join('')}</ul>
  <div class="sh" style="margin-top:64px"><h2>Other bundles</h2></div>
  <div class="bgrid">${D.bundles.filter(x => x.id !== b.id).slice(0, 3).map(bundleCard).join('')}</div>
  </div></div>`;
  document.title = `${b.n} · IceStore`;
  fillLogos();
  bindFans(view);
  copyIn($('#bunp'));
  if (motion()) { G.from('.bhead .fan', { autoAlpha: 0, duration: .35, ease: 'power2.out' }); G.from('.bhead .fan .ai', { x: i => -12 * (i + 1), duration: .5, stagger: .04, ease: 'power3.out' }); }
}
function notFound() {
  document.title = 'Page not found · IceStore';
  view.innerHTML = `<div class="page"><div class="wrap" style="max-width:640px"><h1 style="font-size:40px">There's nothing at this address</h1><p class="lead" style="margin-top:12px">The app may have been renamed. Search for it instead.</p><div class="pager" style="justify-content:flex-start"><button class="btn pri" type="button" id="nfs">${ic('search')}Search apps</button></div></div></div>`;
  $('#nfs').onclick = openPal;
}

const loader = label => `<div class="loading" role="status"><svg class="ld" viewBox="0 0 26 26" aria-hidden="true"><rect x="1.5" y="1.5" width="23" height="23" rx="6" fill="none" stroke="currentColor" stroke-width="1.8"/><circle class="g1" cx="9" cy="9" r="2" fill="currentColor"/><circle class="g2" cx="9" cy="9" r="2" fill="currentColor"/><circle class="g3" cx="9" cy="9" r="2" fill="currentColor"/><circle class="b" cx="9" cy="9" r="2.4"/></svg><span class="sr">${esc(label)}</span></div>`;

/* ---------- roadmap ---------- */
const RD = { tab: 'plan', cat: '', q: '', shown: 60 };
let roadP = null, roadAll = null;
async function roadmap() {
  view.innerHTML = loader('Loading the roadmap');
  if (!roadP) {
    roadP = fetch(at('data/roadmap-0.json')).then(r => r.json()).catch(e => { roadP = null; throw e; });
    roadAll = roadP.then(h => h.more ? fetch(at('data/roadmap-1.json')).then(r => r.json()).then(rest => h.a.concat(rest)) : h.a).catch(() => null);
    blob('img/plan-0.webp').then(u => { document.documentElement.style.setProperty('--pl0', `url("${u}")`); return blob('img/plan-1.webp'); })
      .then(u => document.documentElement.style.setProperty('--pl1', `url("${u}")`)).catch(() => {});
  }
  let head;
  try { head = await roadP; } catch (e) { if (curKey === 'roadmap') view.innerHTML = `<div class="page"><div class="wrap"><h1>The roadmap didn't load</h1><p class="lead" style="margin-top:12px">Reload the page to try again.</p></div></div>`; return; }
  let plan = head.a;
  const total = head.n;
  if (curKey !== 'roadmap') return;
  const months = {};
  APPS.forEach(a => { const d = new Date(a.ad * 1000), k = d.getFullYear() * 12 + d.getMonth(); months[k] = (months[k] || 0) + 1; });
  const ms = Object.entries(months).sort((a, b) => a[0] - b[0]).slice(-5), mx = Math.max(...ms.map(x => x[1]));
  view.innerHTML = `<section class="hero mini"><div class="peg" id="peg" aria-hidden="true"></div>${pzBtn()}<div class="wrap"><div class="rhead">
    <div data-quiet><h1>${total} apps on the way</h1><p class="lead">These are planned for IceStore. An app leaves the list when it lands in the store, and there is no fixed date for any of them.</p>
    <div class="acts"><a class="btn tp" href="${REPO}/issues/new?template=app-request.yml&amp;title=%5BApp+request%5D+">Request an app</a></div></div>
    <figure data-quiet><div class="bars">${ms.map(([k, n]) => `<div><span class="b"><b>${n}</b><i style="height:${n / mx * 100}%"></i></span>${new Intl.DateTimeFormat('en', { month: 'short' }).format(new Date(Math.floor(k / 12), k % 12, 1))}</div>`).join('')}</div><figcaption>Apps added to the store each month</figcaption></figure>
  </div></div></section>
  <div class="sub"><div class="wrap">
    <div class="tools" style="margin-top:0"><div class="sort" role="group" aria-label="Show">
      <button type="button" data-tab="plan">${ic('map')}On the way ${total}</button><button type="button" data-tab="live">${ic('check')}In the store ${APPS.length}</button></div>
      <label class="lsearch">${ic('search')}<span class="sr">Filter the roadmap</span><input id="rq" type="search" placeholder="Is your app on the list?" autocomplete="off" spellcheck="false" value="${esc(RD.q)}"></label></div>
    <div class="flt" id="rc" role="group" aria-label="Category"></div>
    <p class="count" id="rn" aria-live="polite"></p>
    <div class="tiles" id="rt"></div><div class="pager" id="rp"></div>
  </div></div>`;
  const live = [...APPS].sort((a, b) => b.ad - a.ad);
  const planT = p => `<a class="tile" href="${esc(p.u)}" rel="noopener">${p.i == null ? `<span class="ai no" aria-hidden="true">${esc(p.n[0])}</span>` : `<span class="ai pl" style="--x:${p.i % 324 % 18};--y:${Math.floor(p.i % 324 / 18)};background-image:var(--pl${Math.floor(p.i / 324)})" aria-hidden="true"></span>`}<b>${esc(p.n)}${ic('arrow-up-right')}</b><span class="meta">${esc(p.c)}${p.t ? `, planned ${mdy.format(new Date(p.t * 1000))}` : ''}</span><p>${esc(p.d)}</p></a>`;
  const liveT = a => `<a class="tile" href="#app-${a.s}">${icon(a)}<b>${esc(a.n)}</b><span class="meta">${esc(a.c)}, added ${mdy.format(new Date(a.ad * 1000))}</span><p>${esc(a.d)}</p></a>`;
  const draw = () => {
    const src = RD.tab === 'plan' ? plan : live, cats = {};
    src.forEach(x => { cats[x.c] = (cats[x.c] || 0) + 1; });
    if (RD.cat && !cats[RD.cat]) RD.cat = '';
    const q = RD.q.trim().toLowerCase();
    const r = src.filter(x => (!RD.cat || x.c === RD.cat) && (!q || (x.n + ' ' + x.d).toLowerCase().includes(q)));
    if (q) r.sort((a, b) => b.n.toLowerCase().includes(q) - a.n.toLowerCase().includes(q));
    $$('[data-tab]').forEach(b => b.setAttribute('aria-pressed', b.dataset.tab === RD.tab));
    $('#rc').innerHTML = `<button class="chip" type="button" data-c="" aria-pressed="${!RD.cat}">All</button>` + Object.entries(cats).sort((a, b) => b[1] - a[1]).map(([c, n]) => `<button class="chip" type="button" data-c="${esc(c)}" aria-pressed="${RD.cat === c}">${cic(c)}${esc(c)} <span>${n}</span></button>`).join('');
    const other = q && !r.length ? (RD.tab === 'plan' ? live : plan).filter(x => x.n.toLowerCase().includes(q)) : [];
    const part = RD.tab === 'plan' && plan.length < total;
    $('#rn').textContent = part && !q && !RD.cat ? `${total} apps` : r.length ? `${r.length} ${r.length === 1 ? 'app' : 'apps'}${part ? ' so far, still loading the rest' : RD.tab === 'plan' ? '' : ', newest first'}` : part ? 'Still loading the rest of the list' : '';
    $('#rt').innerHTML = r.length ? r.slice(0, RD.shown).map(RD.tab === 'plan' ? planT : liveT).join('')
      : `<div class="empty" style="grid-column:1/-1">${other.length ? `<span>${esc(other[0].n)} is ${RD.tab === 'plan' ? 'already in the store' : 'still on the way'}.</span><button class="btn sm sec" type="button" data-tab="${RD.tab === 'plan' ? 'live' : 'plan'}">Show it</button>` : `<span>No app matches “${esc(RD.q)}”.</span><a class="more" href="${REPO}/issues/new?template=app-request.yml&amp;title=%5BApp+request%5D+">Request it on GitHub ${ic('arrow-up-right')}</a>`}</div>`;
    $('#rp').innerHTML = r.length > RD.shown ? `<button class="btn sec" type="button" data-more>Show ${Math.min(60, r.length - RD.shown)} more</button>` : '';
    if (lenis) lenis.resize();
  };
  $('.sub').addEventListener('click', e => {
    const b = e.target.closest('button'); if (!b) return;
    if (b.dataset.tab) { RD.tab = b.dataset.tab; RD.cat = ''; RD.shown = 60; }
    else if (b.dataset.c !== undefined) { const c = b.dataset.c; RD.cat = c; RD.shown = 60; draw(); const n = $$('[data-c]').find(x => x.dataset.c === c); n && n.focus({ preventScroll: true }); return; }
    else if ('more' in b.dataset) RD.shown += 60;
    else return;
    draw();
  });
  $('#rq').addEventListener('input', e => { RD.q = e.target.value; RD.shown = 60; draw(); });
  draw();
  if (plan.length < total) roadAll.then(all => { if (all && curKey === 'roadmap' && document.body.contains($('#rt'))) { plan = all; draw(); } });
  document.title = 'Roadmap · IceStore';
  startField(); onScroll();
}

/* ---------- app badges ---------- */
let badgePick = () => {};
const bdg = (a, t) => `<span class="bdg ${t}">${icon(a)}<span><b>${esc(a.n)}</b><small>Get it on <em>IceStore</em></small></span></span>`;
const BNOTE = { dark: 'For READMEs and pages with a dark background.', light: 'For READMEs and pages with a white background.', auto: "Switches with the reader's theme. The Markdown works on GitHub; the HTML works anywhere." };
function badges(start) {
  let a = start || BY.immich || APPS.find(x => x.f) || APPS[0], th = BNOTE[P.bt] ? P.bt : 'dark', code = {};
  const pop = [...APPS].sort((x, y) => (y.st || 0) - (x.st || 0)).slice(0, 12);
  view.innerHTML = `<section class="hero mini"><div class="peg" id="peg" aria-hidden="true"></div>${pzBtn()}<div class="wrap"><div data-quiet style="max-width:660px"><h1>A badge for every app</h1><p class="lead">Make an app? Put its IceStore badge in your README or on your website. It links people straight to the app's page here.</p></div></div></section>
  <div class="sub"><div class="wrap"><div class="bmk">
    <div class="finder"><div class="fin">${ic('search')}<input id="bq" type="search" placeholder="Find your app" autocomplete="off" spellcheck="false" aria-label="Find your app" aria-controls="bl"></div><ul class="flist" id="bl" data-lenis-prevent></ul></div>
    <div><div class="brow"><h2 id="bn"></h2><div class="sort" id="bt" role="group" aria-label="Badge style">${[['dark', 'Dark'], ['light', 'Light'], ['auto', 'Both']].map(([k, l]) => `<button type="button" data-th="${k}">${l}</button>`).join('')}</div></div>
      <div id="bs"></div><p class="note" id="bo" style="margin-top:12px"></p><div class="cpy" id="bc"></div></div>
  </div>
  <section class="blk"><h2>Popular apps</h2><p class="lead" style="margin-bottom:20px">Pick one to get its code.</p><div class="bgal">${pop.map(x => `<a href="#badge-${x.s}" aria-label="${esc(x.n)} badge">${bdg(x, 'dark')}</a>`).join('')}</div></section>
  </div></div>`;
  const show = () => {
    const img = `${BASE}app-badge/${a.s}.svg`, lt = `${BASE}app-badge/light/${a.s}.svg`, page = `${BASE}app/${a.s}/`, alt = `${a.n} on IceStore`;
    const m = (u, x = '') => `[![${alt}](${u}${x})](${page})`, one = th === 'light' ? lt : img;
    code = {
      md: ['Markdown', th === 'auto' ? m(img, '#gh-dark-mode-only') + '\n' + m(lt, '#gh-light-mode-only') : m(one)],
      html: ['HTML', th === 'auto' ? `<a href="${page}"><picture><source media="(prefers-color-scheme: light)" srcset="${lt}"><img src="${img}" alt="${esc(alt)}" height="80"></picture></a>` : `<a href="${page}"><img src="${one}" alt="${esc(alt)}" height="80"></a>`],
      url: ['Image address', th === 'auto' ? img + '\n' + lt : one]
    };
    $('#bn').textContent = a.n;
    $('#bs').innerHTML = `<div class="stage ${th}">${th === 'auto' ? bdg(a, 'dark') + bdg(a, 'light') : bdg(a, th)}</div>`;
    $('#bo').innerHTML = ic('info') + BNOTE[th];
    $$('#bt button').forEach(b => b.setAttribute('aria-pressed', b.dataset.th === th));
    $('#bc').innerHTML = Object.entries(code).map(([k, [l, v]]) => `<div class="code"><div class="tt"><span class="meta">${l}</span><button class="btn sm sec" type="button" data-bc="${k}" aria-label="Copy ${l}">${ic('copy', 'cp')}${ic('check', 'ok')}Copy</button></div><pre><code>${esc(v)}</code></pre></div>`).join('');
    $$('#bl li').forEach(l => l.setAttribute('aria-selected', l.dataset.s === a.s));
    document.title = `${a.n} badge · IceStore`;
  };
  const rows = () => {
    const q = $('#bq').value, r = find(q, APPS, 40) || APPS;
    $('#bl').innerHTML = r.length ? r.map(x => `<li data-s="${x.s}" aria-selected="${x.s === a.s}"><a href="#badge-${x.s}">${icon(x)}<span class="t"><b>${esc(x.n)}</b><small>${esc(x.c)}</small></span></a></li>`).join('') : emptyHTML(q);
  };
  badgePick = x => { if (x) { a = x; show(); const t = $('#bs').getBoundingClientRect(); if (t.top < 70 || t.bottom > innerHeight) goTo($('#bn')); if (motion()) G.from('#bs .bdg', { scale: .94, autoAlpha: 0, duration: .35, ease: 'power3.out' }); } };
  $('#bq').addEventListener('input', rows);
  $('#bt').addEventListener('click', e => { const b = e.target.closest('button'); if (b) { th = b.dataset.th; save({ bt: th }); show(); } });
  $('#bc').addEventListener('click', e => { const b = e.target.closest('[data-bc]'); if (b) copy(code[b.dataset.bc][1], b, code[b.dataset.bc][0] + ' copied'); });
  rows(); show();
  const sel = $('#bl [aria-selected=true]'); if (sel) $('#bl').scrollTop = sel.offsetTop - $('#bl').offsetTop - 60;
  startField();
}

/* ---------- hero word swap: the platform name in the headline changes every few seconds,
   and the logo reel in the left margin rolls to the same platform ---------- */
let swapT = 0;
function stopSwap() { clearInterval(swapT); swapT = 0; }
function startSwap() {
  stopSwap();
  const sw = $('#swp'), reel = $('#reel');
  if (!sw) return;
  const words = $$('span', sw), tiles = reel ? $$('span', reel) : [], n = words.length;
  let cur = 0;
  const fit = () => { sw.style.width = words[cur].offsetWidth + 'px'; };
  const place = jump => tiles.forEach((t, i) => {
    let d = (i - cur + n) % n; if (d > n / 2) d -= n;
    const was = +t.dataset.d || 0;
    t.classList.toggle('jump', !!jump || Math.abs(d - was) > 1);
    t.dataset.d = d; t.style.setProperty('--o', d);
    t.classList.toggle('on', d === 0); t.classList.toggle('near', Math.abs(d) === 1);
  });
  /* the reel sits level with the swapped word */
  const level = () => { if (!reel) return; const h = sw.closest('.hero').getBoundingClientRect(), r = sw.getBoundingClientRect(); reel.style.top = (r.top - h.top + r.height / 2) + 'px'; };
  fit(); place(true); level();
  document.fonts && document.fonts.ready.then(() => { if (sw.isConnected) { fit(); level(); } });
  const ro = new ResizeObserver(() => { if (!sw.isConnected) return ro.disconnect(); fit(); level(); });
  ro.observe(sw.closest('.hero'));
  if (RM.matches) return;
  swapT = setInterval(() => {
    if (!sw.isConnected) { stopSwap(); ro.disconnect(); return; }
    if (!P.mo || document.hidden) return;
    const old = words[cur];
    cur = (cur + 1) % n;
    old.classList.remove('on'); old.classList.add('off');
    setTimeout(() => old.classList.remove('off'), 700);
    words[cur].classList.add('on');
    fit(); place(); level();
  }, 2400);
}

/* ---------- ice lattice: the hero background ----------
   A triangular lattice of dots on springs. It drifts on its own, parts around the pointer,
   freezes into lines near it, and cracks outward from a click. With no pointer, a slow
   wandering point does the same, so it never settles. */
let field = null;
const pzBtn = () => RM.matches ? '' : `<button class="pz" type="button" id="pz" aria-label="${P.mo ? 'Pause' : 'Play'} background motion">${ic(P.mo ? 'pause' : 'play')}</button>`;
function stopField() { if (field) { field.end(); field = null; } }
function startField() {
  const el = $('#peg'), hero = el && el.closest('.hero');
  stopField();
  if (!el || RM.matches) return;
  const cv = document.createElement('canvas'), x = cv.getContext('2d'), off = new AbortController(), on = { signal: off.signal, passive: true };
  if (!x) return;
  el.replaceChildren(cv); el.classList.add('live');
  const rgb = getComputedStyle(document.documentElement).getPropertyValue('--dot').trim() || '205,238,255';
  let W = 0, H = 0, D2 = [], cols = 0, rows = 0, raf = 0, last = 0, T = Math.random() * 50, vis = true, waves = [], sy = scrollY, lift = 0, ema = 16.7, seen = 0, lite = false;
  const m = { x: 0, y: 0, tx: 0, ty: 0, vx: 0, vy: 0, at: -1e9, pow: .5 };
  const build = () => {
    W = hero.clientWidth; H = hero.clientHeight;
    const dpr = Math.min(devicePixelRatio || 1, 2);
    cv.width = W * dpr; cv.height = H * dpr; cv.style.cssText = `width:${W}px;height:${H}px`;
    x.setTransform(dpr, 0, 0, dpr, 0, 0);
    const s = W < 700 ? 32 : 38, h = s * .866;
    cols = Math.ceil(W / s) + 3; rows = Math.ceil(H / h) + 3; D2 = [];
    const R = hero.getBoundingClientRect(), quiet = $$('[data-quiet]>*', hero).map(q => q.getBoundingClientRect()).map(q => [q.left - R.left - 14, q.top - R.top - 16, q.right - R.left + 14, q.bottom - R.top + 16]);
    for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) {
      const bx = (i - 1 + (j & 1) * .5) * s, by = (j - 1) * h;
      D2.push({ bx, by, o: 0, p: 0, u: 0, v: 0, g: 0, q: by < 58 ? .3 : quiet.some(q => bx > q[0] && bx < q[2] && by > q[1] && by < q[3]) ? .28 : 1 });
    }
  };
  const frame = now => {
    raf = requestAnimationFrame(frame);
    /* keep it at 24 frames a second or better: on a slow device drop the lines first, then fall back to the still lattice */
    if (now > last) { ema += (Math.min(now - last, 250) - ema) * .05; if (++seen > 90 && ema > 1000 / 24) { if (!lite) { lite = true; seen = 0; ema = 16.7; } else { field && field.end(); field = null; el.classList.remove('live'); el.replaceChildren(); return; } } }
    const dt = Math.min((now - last) / 16.67 || 1, 2.5); last = now; T += dt * .0167;
    const live = now - m.at < 2200;
    if (!live) { m.tx = W * (.5 + .42 * Math.sin(T * .31)); m.ty = H * (.5 + .38 * Math.sin(T * .47 + 1)); }
    const k = 1 - Math.pow(live ? .72 : .97, dt), ox = m.x, oy = m.y;
    m.x += (m.tx - m.x) * k; m.y += (m.ty - m.y) * k; m.vx = m.x - ox; m.vy = m.y - oy;
    m.pow += ((live ? 1 : .6) - m.pow) * .05 * dt;
    const R = W < 700 ? 130 : 190, damp = Math.pow(.88, dt);
    waves = waves.filter(w => (w.r += 7.5 * dt) < w.max);
    x.clearRect(0, 0, W, H);
    for (const d of D2) {
      const fx = 9 * Math.sin(d.by * .012 + T * .9 + 1.4 * Math.sin(d.bx * .005 + T * .35)), fy = 9 * Math.cos(d.bx * .009 - T * .75 + d.by * .004);
      const px = d.bx + d.o, py = d.by + d.p, ax = px - m.x, ay = py - m.y, r = Math.hypot(ax, ay) || 1;
      let g = 0;
      if (r < R) { const f = (1 - r / R) ** 2 * m.pow; g = f * 1.6; d.u += (ax / r * f * 2.6 + m.vx * f * .09) * dt; d.v += (ay / r * f * 2.6 + m.vy * f * .09) * dt; }
      for (const w of waves) { const wx = px - w.x, wy = py - w.y, l = Math.hypot(wx, wy) || 1, e = Math.abs(l - w.r); if (e < 46) { const f = (1 - e / 46) * (1 - w.r / w.max); g = Math.max(g, f * 1.3); d.u += wx / l * f * 2.4 * dt; d.v += wy / l * f * 2.4 * dt; } }
      d.u = (d.u + (fx - d.o) * .045 * dt) * damp; d.v = (d.v + (fy - d.p) * .045 * dt + lift * .05) * damp;
      d.o += d.u * dt; d.p += d.v * dt;
      d.g += (Math.min(g, 1) - d.g) * .16 * dt;
    }
    lift *= .8;
    x.lineWidth = 1;
    for (let j = 0, n = 0; j < rows; j++) for (let i = 0; i < cols; i++, n++) {
      const d = D2[n];
      if (d.g > .03 && !lite) for (const t of [i + 1 < cols ? n + 1 : -1, j + 1 < rows ? n + cols : -1, j + 1 < rows ? ((j & 1) ? (i + 1 < cols ? n + cols + 1 : -1) : (i ? n + cols - 1 : -1)) : -1]) {
        const b = D2[t]; if (!b) continue;
        const al = Math.min(d.g, b.g) * .75 * Math.min(d.q, b.q);
        if (al > .02) { x.strokeStyle = `rgba(${rgb},${al.toFixed(3)})`; x.beginPath(); x.moveTo(d.bx + d.o, d.by + d.p); x.lineTo(b.bx + b.o, b.by + b.p); x.stroke(); }
      }
      const sh = (Math.sin(d.bx * .008 + d.by * .012 - T * 1.2) + 1) / 2;
      x.fillStyle = `rgba(${rgb},${((.2 + sh * .4 + d.g * .5) * d.q).toFixed(3)})`;
      x.beginPath(); x.arc(d.bx + d.o, d.by + d.p, 1.1 + sh * .9 + d.g * 1.9, 0, 6.284); x.fill();
    }
  };
  const go = () => { const want = vis && P.mo && !document.hidden; if (want && !raf) { last = performance.now(); raf = requestAnimationFrame(frame); } else if (!want && raf) { cancelAnimationFrame(raf); raf = 0; } };
  const at = e => { const r = hero.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };
  hero.addEventListener('pointermove', e => { const p = at(e); m.tx = p[0]; m.ty = p[1]; m.at = performance.now(); }, on);
  hero.addEventListener('pointerdown', e => { const p = at(e); waves.push({ x: p[0], y: p[1], r: 0, max: Math.max(W, H) * .6 }); if (waves.length > 4) waves.shift(); m.tx = p[0]; m.ty = p[1]; m.at = performance.now(); }, on);
  addEventListener('scroll', () => { lift = Math.max(-30, Math.min(30, lift + (scrollY - sy) * .25)); sy = scrollY; }, on);
  document.addEventListener('visibilitychange', go, on);
  const ro = new ResizeObserver(() => { if (hero.clientWidth !== W || hero.clientHeight !== H) { build(); if (!raf) { last = performance.now(); frame(last); cancelAnimationFrame(raf); raf = 0; go(); } } });
  ro.observe(hero);
  const pz = $('#pz');
  if (pz) pz.onclick = () => { save({ mo: P.mo ? 0 : 1 }); const mq = $('#mq'); if (mq) mq.classList.toggle('off', !P.mo); pz.innerHTML = ic(P.mo ? 'pause' : 'play'); pz.setAttribute('aria-label', (P.mo ? 'Pause' : 'Play') + ' background motion'); go(); };
  field = { run(v) { if (v !== vis) { vis = v; go(); } }, end() { cancelAnimationFrame(raf); raf = 0; vis = false; off.abort(); ro.disconnect(); } };
  build();
  document.fonts && document.fonts.ready.then(() => { if (!off.signal.aborted) build(); });
  m.x = m.tx = W * .5; m.y = m.ty = H * .4;
  frame(performance.now()); cancelAnimationFrame(raf); raf = 0; go();
}

/* ---------- top bar + scroll ---------- */
const tcm = document.getElementById('tc');
function tint() {
  const c = bar.classList.contains('on-hero') ? getComputedStyle(document.documentElement).getPropertyValue('--hero-top').trim() : getComputedStyle(document.body).backgroundColor;
  if (tcm && c && tcm.content !== c) tcm.content = c;
}
/* quote marks that open a block hang in the margin, so the letters line up with the lines below */
const HANG = !(window.CSS && CSS.supports('hanging-punctuation', 'first'));
const hcv = document.createElement('canvas').getContext('2d');
const HQ = '“"‘\'«„';
function hang(root) {
  if (!HANG || !root || !hcv) return;
  $$('.md p, .md li, .md blockquote, .lead, .ahead p, .drawer p, .bcard p, .tile p', root).forEach(el => {
    const q = el.textContent.trimStart()[0];
    if (!q || !HQ.includes(q)) { if (el.dataset.hang) { el.style.textIndent = ''; delete el.dataset.hang; } return; }
    const cs = getComputedStyle(el);
    hcv.font = `${cs.fontStyle} ${cs.fontWeight} ${cs.fontSize} ${cs.fontFamily}`;
    el.style.textIndent = -hcv.measureText(q).width.toFixed(2) + 'px';
    el.dataset.hang = 1;
  });
}
new MutationObserver(() => hang(view)).observe(view, { childList: true, subtree: true });
/* links that leave the site (GitHub, project pages, the app's own address) open in a new tab */
const extLinks = root => {
  if (root.nodeType !== 1) return;
  for (const a of root.matches('a[href]') ? [root] : root.querySelectorAll('a[href]')) {
    if (!/^https?:$/.test(a.protocol) || a.host === location.host) continue;
    a.target = '_blank';
    if (!/\bnoopener\b/.test(a.rel)) a.rel = (a.rel + ' noopener').trim();
  }
};
extLinks(document.body);
new MutationObserver(ms => ms.forEach(m => m.type === 'attributes' ? extLinks(m.target) : m.addedNodes.forEach(extLinks)))
  .observe(document.body, { childList: true, subtree: true, attributes: true, attributeFilter: ['href'] });
let ticking = false;
function onScroll() {
  if (ticking) return;
  ticking = true;
  requestAnimationFrame(() => {
    ticking = false;
    const hero = $('.hero'), hf = $('#hf'), y = scrollY;
    if (hero) {
      const b = hero.getBoundingClientRect().bottom;
      bar.classList.toggle('on-hero', b > 64);
      bar.classList.toggle('sc', y > 24);
      if (field) field.run(b > 0);
      bar.classList.toggle('hide-s', !!hf && $('.fin', hf).getBoundingClientRect().top > 56);
    } else bar.classList.remove('on-hero', 'sc', 'hide-s');
    tint();
    travel(hf);
    if (!hero) $('meta[name=theme-color]').content = getComputedStyle(document.body).backgroundColor;
  });
}
/* the hero's search field and the bar's search button are one object: scroll moves it between the two */
const sb = $('#sbtn'), slot = $('#slot'), ease3 = t => 1 - (1 - t) ** 3;
function travel(hf) {
  if (innerWidth <= 1000) { hf && $('.fin', hf).classList.remove('away'); return; }
  const fin = hf && $('.fin', hf), sw = parseFloat(getComputedStyle(document.documentElement).getPropertyValue('--sw')) || 240;
  let p = 1, f = null;
  if (fin) {
    f = fin.getBoundingClientRect();
    const from = Math.min(f.top + scrollY - 4, 150), to = Math.max(from - 150, -24);
    p = Math.max(0, Math.min(1, (from - f.top) / (from - to)));
    if (RM.matches) p = p > .5 ? 1 : 0;
  }
  const e = ease3(Math.min(1, p * 1.5)); /* sideways first, so it is clear of the links before it reaches the bar */
  bar.style.setProperty('--p', e.toFixed(4));
  const end = slot.getBoundingClientRect().right, mix = (a, b) => a + (b - a) * e;
  const L = f ? mix(f.left, end - sw) : end - sw, T = f ? f.top + (12 - f.top) * p : 12, W = f ? mix(f.width, sw) : sw, H = f ? mix(f.height, 36) : 36;
  sb.style.cssText = `transform:translate(${L}px,${T}px);width:${W}px;height:${H}px;border-radius:${mix(f ? 18 : 9, 9)}px;font-size:${mix(f ? 17 : 14, 14)}px;visibility:${p > 0 ? 'visible' : 'hidden'}`;
  if (fin) {
    fin.classList.toggle('away', p > 0);
    if (p > .3 && document.activeElement === $('#hq')) $('#hq').blur();
    $('#sbt').textContent = $('#hq').value || (p < .6 ? $('#hq').placeholder : 'Search apps');
  } else $('#sbt').textContent = 'Search apps';
}
addEventListener('scroll', onScroll, { passive: true });
addEventListener('resize', onScroll, { passive: true });

/* ---------- palette ---------- */
const pal = $('#pal'), pq = $('#pq');
let palF = null;
function openPal() {
  if (pal.open) return;
  if (!palF) palF = finder(pq, $('#pl'), { limit: 8, more: true, base: () => [...APPS].sort((a, b) => b.ad - a.ad).slice(0, 6), onDone: () => closePal() });
  pq.value = $('#hq') ? $('#hq').value : ''; palF.draw();
  pal.showModal();
  pq.focus();
  lenis && lenis.stop();
  if (motion()) G.fromTo($('.finder', pal), { opacity: 0, y: -8, scale: .985 }, { opacity: 1, y: 0, scale: 1, duration: .22, ease: 'power3.out', onComplete: () => pq.focus() });
}
function closePal() {
  if (!pal.open) return;
  const done = () => { pal.close(); lenis && lenis.start(); };
  if (motion()) G.to($('.finder', pal), { opacity: 0, y: -6, duration: .14, ease: 'power2.in', onComplete: done }); else done();
}
pal.addEventListener('cancel', e => { e.preventDefault(); closePal(); });
pal.addEventListener('click', e => { if (e.target === pal) closePal(); });
$('#pclose').onclick = closePal;
$('#sbtn').onclick = openPal;
$('#sic').onclick = openPal;
const mb = $('#mb'), mm = $('#mm'), menu = on => { mm.classList.toggle('open', on); bar.classList.toggle('mo', on); mb.setAttribute('aria-expanded', on); };
mb.onclick = () => menu(!mm.classList.contains('open'));
mm.addEventListener('click', e => { if (e.target.closest('a')) menu(false); });
document.addEventListener('click', e => { if (!bar.contains(e.target)) menu(false); });
addEventListener('keydown', e => { if (e.key === 'Escape' && mm.classList.contains('open')) { menu(false); mb.focus(); } });
addEventListener('keydown', e => {
  const tag = (e.target.tagName || '').toLowerCase();
  const typing = tag === 'input' || tag === 'textarea' || e.target.isContentEditable;
  if ((e.key === 'k' || e.key === 'K') && (e.metaKey || e.ctrlKey)) { e.preventDefault(); pal.open ? closePal() : openPal(); return; }
  if (e.key === '/' && !typing && !e.metaKey && !e.ctrlKey && !e.altKey) {
    e.preventDefault();
    const hq = $('#hq');
    if (hq && hq.getBoundingClientRect().top > 60 && !hq.parentElement.classList.contains('away') && hq.getBoundingClientRect().bottom < innerHeight) hq.focus();
    else if ($('#lq')) $('#lq').focus();
    else openPal();
  }
});

/* ---------- appearance ---------- */
function setTheme(t, keep) {
  if (t) document.documentElement.setAttribute('data-theme', t); else document.documentElement.removeAttribute('data-theme');
  $$('.appear button').forEach(b => b.setAttribute('aria-pressed', b.dataset.th === t));
  if (keep) save({ th: t });
  requestAnimationFrame(onScroll);
}
$('.appear').addEventListener('click', e => { const b = e.target.closest('button'); if (b) setTheme(b.dataset.th, true); });
setTheme(['light', 'dark'].includes(P.th) ? P.th : '');
matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => setTheme(document.documentElement.getAttribute('data-theme') || ''));

/* ---------- help pages: questions, privacy, terms ----------
   Everything here is written from what the site and the store actually do (checked Dec 17, 2026). */
const HELP_DATE = '17 December 2026';
const MIRROR = 'https://cdn.jsdelivr.net/gh/HSinghHira/IceStore@cdn/';
const ISSUE = t => `${REPO}/issues/new?template=${t}.yml`;
const HP = [['faq', 'Questions', 'circle-help'], ['privacy', 'Privacy', 'shield-check'], ['terms', 'Terms of use', 'scale']];
const urlRow = (u, what) => `<div class="url"><code>${esc(u)}</code><button class="btn sm sec" type="button" data-cu="${esc(u)}" data-cw="${esc(what)}">${ic('copy', 'cp')}${ic('check', 'ok')}Copy</button></div>`;

const FAQ = [
  ['Getting started', 'sparkle', [
    ['what', 'What is IceStore?', `<p>A free community app store for ZimaOS, CasaOS, ReCasaOS, Homeio and MOS. You add it to your system once, and its apps show up in your system's App Store, ready to install.</p>`],
    ['official', 'Is IceStore an official store?', `<p>No. It's a third-party store run by Harman Singh Hira. It isn't made by, or connected to, the teams behind these systems or the apps it lists.</p>`],
    ['cost', 'Does it cost anything?', `<p>No. There's no account to make, no ads and nothing to pay.</p>`],
    ['add', 'How do I add IceStore to my system?', `<p>Go to <a href="#add">Add IceStore</a>, pick your system, copy the link and paste it into your App Store's sources. You only do this once. The link stays the same as new apps arrive.</p>`],
    ['rejected', "My system won't accept the store link", `<p>The website sits behind Cloudflare, and Cloudflare can sometimes answer a system's request with a browser check that the system can't pass. A mirror on jsDelivr serves the same store without that check. Use it in place of the usual link.</p>
      <p>For ZimaOS:</p>${urlRow(MIRROR + 'store.json', 'ZimaOS link')}
      <p>For CasaOS, ReCasaOS and Homeio:</p>${urlRow(MIRROR + 'store.zip', 'Zip link')}
      <p>For Portainer:</p>${urlRow(MIRROR + 'portainer.json', 'Portainer link')}
      <p>For Cosmos Cloud:</p>${urlRow(MIRROR + 'cosmos.json', 'Cosmos Cloud link')}
      <p>For Yacht:</p>${urlRow(MIRROR + 'yacht.json', 'Yacht link')}
      <p>If jsDelivr is down too, the same files are on GitHub: ${[['Portainer', 'portainer/templates.json'], ['Cosmos Cloud', 'cosmos/index.json'], ['Yacht', 'yacht/templates.json']].map(([n, f]) => `<a href="${RAW + f}" rel="noopener">${n}</a>`).join(', ')}.</p>`],
    ['search', 'What can the search box find?', `<p>Apps by name, description or category, and by what they do or replace, so “note taker” or “Google Photos” finds the right apps, even with rough spelling. The search box in the top bar also finds pages, categories and answers from these questions. On a computer, press <kbd>/</kbd> to open it from anywhere.</p>`],
    ['systems', 'Which systems does it work with?', `<p>ZimaOS, CasaOS, ReCasaOS, Homeio and MOS. CasaOS, ReCasaOS and Homeio share one zip file, so a single link serves all three. MOS adds IceStore as a MOS Hub repository.</p><p>The same apps are also made for Portainer and Yacht (app templates), Cosmos Cloud (a Market source), Dockge (ready-made stack folders) and Komodo (Resource Sync files). Pick yours under <a href="#add">Add IceStore</a>.</p>`]
  ]],
  ['Installing apps', 'package', [
    ['install', 'How do I install an app?', `<p>Once IceStore is added, open your system's App Store, find the app and install it. Every app's page here shows its settings and its full Docker Compose file, so you can check them first.</p>`],
    ['address', 'How do I open an app after installing it?', `<p>On any app's page, type your server's IP address or name in the server box. Every link on every app page then points at your server. It's remembered for next time only if you allow cookies.</p>`],
    ['settings', "Where are an app's settings and logins?", `<p>Open the app's page. The Settings tab lists every setting in its Compose file, and the Docker Compose tab shows the whole file. If an app sets a password there, change it after you install.</p>`],
    ['memory', "How do I find apps that fit my server's memory?", `<p>On <a href="#apps">All apps</a>, pick a limit under Memory up to. You'll see only apps whose compose file caps their memory at that amount or less. The cap is the most an app may use, not what it usually uses. You can also sort by Least memory.</p>`],
    ['bundles', 'What is a bundle?', `<p>A group of apps that work well together, sorted by what you want to run. See <a href="#bundles">Bundles</a>.</p>`],
    ['aio', 'What is an all-in-one app?', `<p>Some apps need several services to run, such as a database, a cache and a web server. For some of them, IceStore builds those services into one container, so they install like any other app. They're built automatically on GitHub from each maker's own images.</p>`]
  ]],
  ['Updates and safety', 'refresh-cw', [
    ['updates', 'How often are apps updated?', `<p>Once a day, IceStore looks for newer versions of the images its apps use and updates the store. Every app is checked automatically before the store is published, so a broken file doesn't reach you.</p>`],
    ['safe', 'Are the apps safe?', `<p>The automatic checks cover the store's own files, not each app's code. Apps run images published by their makers, mostly on GitHub Container Registry and Docker Hub. Install apps you trust, keep backups, and only open an app to the internet when you mean to.</p>`],
    ['see', 'Can IceStore see what I install?', `<p>No. IceStore has no accounts and doesn't track installs. Your system downloads each app's image straight from where its maker publishes it. The <a href="#privacy">privacy page</a> has the details.</p>`]
  ]],
  ['Requests and help', 'circle-help', [
    ['request', 'How do I ask for a new app?', `<p><a href="${ISSUE('app-request')}">Open an app request on GitHub</a>. You'll need a GitHub account, and the request is public.</p>`],
    ['broken', "An app won't start or doesn't work", `<p><a href="${ISSUE('app-problem')}">Report the problem on GitHub</a>. Say which system you use and include the app's log, so it can be fixed faster.</p>`],
    ['roadmap', 'Is the app I want coming?', `<p>Check the <a href="#roadmap">roadmap</a>. It lists the apps planned for IceStore. An app leaves the list when it lands in the store, and there's no fixed date for any of them.</p>`],
    ['badge', "Can I put an IceStore badge in my app's README?", `<p>Yes. Find your app on <a href="#badge">App badges</a> and copy the code. The badge links people to your app's page here.</p>`],
    ['news', 'How do I hear about new apps?', `<p>See <a href="#whats-new">What's new</a> for every app added or updated, week by week, or follow the <a href="feed.xml">new apps feed</a> in any RSS reader.</p>`],
    ['save', 'Can I keep a list of apps for later?', `<p>Yes. Press Save on an app's page and it goes to <a href="#saved">Saved apps</a>. If you allow cookies, the list stays on this device. If you don't, it lasts until you leave or reload the page. It's never sent anywhere.</p>`]
  ]]
];

const PRIV = [
  ['short', 'The short version', `<p>IceStore has no accounts and no ads. It saves your choices and your saved apps on your device, only if you allow cookies. Google Analytics counts visits, and keeps its ID cookie only if you allow cookies too. The services that deliver the site see the usual details any website request carries, such as your IP address.</p>`],
  ['collect', 'What IceStore collects', `<p>Nothing that names you. There's no sign-in and no forms. What you type or pick here, such as a search, your server's address or your saved apps, stays in your browser and is never sent to IceStore.</p>
    <p>Every page loads Google Tag Manager. It runs Google Analytics, which counts visits, the pages seen, the rough location and the kind of device and browser, so we can tell which pages help. If you accept cookies, Google Analytics keeps a random ID that ties your visits together. Until then, or if you choose Only essential, it sets no cookies and sends only a page count with no ID. Google's own <a href="https://policies.google.com/privacy">privacy policy</a> applies to what it receives.</p>`],
  ['cookies', 'Cookies on this site', `<p>IceStore asks before it saves anything. It uses these cookies, all on this site only:</p>
    <table><thead><tr><th>Name</th><th>What it holds</th><th>Kept for</th></tr></thead><tbody>
    <tr><td><code>ice_consent</code></td><td>Your answer to the cookie question</td><td>180 days</td></tr>
    <tr><td><code>ice_prefs</code></td><td>Sort, filters, memory limit, saved apps, the apps in your bundle, system, server address, theme, badge style and whether the background moves. Only if you accept.</td><td>180 days</td></tr>
    <tr><td><code>_ga</code>, <code>_ga_*</code></td><td>Google Analytics, loaded by Google Tag Manager: a random ID that tells one visit from the next. Only if you accept.</td><td>Up to 2 years</td></tr>
    </tbody></table>
    <p>If your browser blocks cookies in a frame, the same values go in its local storage instead. Without cookies, your choices and saved apps last until you leave or reload the page. Choosing Only essential later, or clearing your browser's data, removes them for good, Google Analytics cookies included, and IceStore has no copy to restore. You can change your answer at any time.</p>
    <p><button class="btn sm sec" type="button" data-ckopen>Change cookie settings</button></p>`],
  ['services', 'Services that deliver the site', `<p>Four services carry the site to your browser. Each one receives your IP address and browser details when your browser asks it for a file, as with any website, and each has its own privacy policy:</p>
    <ul><li><b>Cloudflare</b> sits in front of the website.</li><li><b>GitHub Pages</b> hosts the website's files.</li><li><b>jsDelivr</b> serves the fonts and scripts, and the store mirror.</li><li><b>Google Tag Manager</b> loads on every page and runs Google Analytics, which sets its cookies only if you accept.</li></ul>`],
  ['store', 'Your App Store and your apps', `<p>When you add IceStore, your system downloads the store file from this website or from the jsDelivr mirror. When you install an app, your system downloads its image from where its maker publishes it, mostly GitHub Container Registry and Docker Hub.</p>
    <p>Apps run on your own server. IceStore receives nothing from them. Each app handles your data in its own way, so check its maker's own privacy terms.</p>`],
  ['github', 'Requests and reports on GitHub', `<p>App requests and problem reports happen on GitHub, under your GitHub account, and they're public. GitHub's own terms and privacy policy apply there.</p>`],
  ['badges', 'App badges', `<p>When a page shows an IceStore badge, the reader's browser loads the badge image from this website, through Cloudflare and GitHub Pages.</p>`],
  ['changes', 'Changes and questions', `<p>If this page changes, the date at the top changes with it. For a question, <a href="${REPO}/issues">open an issue on GitHub</a>. Issues are public, so leave out anything private.</p>`]
];

const TERMS = [
  ['about', 'What IceStore is', `<p>IceStore is a free, community-run catalogue of apps for ZimaOS, CasaOS, ReCasaOS, Homeio and MOS. It's a third-party store. It isn't made by, endorsed by or connected to the makers of those systems or of the apps it lists. Their names and logos belong to their owners.</p>`],
  ['apps', 'The apps are made by others', `<p>Each app is its maker's work and comes under its maker's license. All-in-one apps that IceStore builds from a maker's images keep that maker's license. Check an app's license before you use it for business.</p>`],
  ['info', 'App details can be out of date', `<p>App details, memory limits, ports and dates on this site come from each app's compose file and the store's own history. They're checked automatically, but they can still be wrong or behind the app's own release, so check before you rely on them.</p>
    <p>Saved apps live only in your browser. Clearing it removes them, and IceStore can't bring them back.</p>`],
  ['warranty', 'No warranty', `<p>IceStore and the apps in it are provided as they are, without any warranty. Apps can change, stop working or lose data. Keep backups. You're responsible for your server, how secure it is, and what you install on it.</p>
    <p>As far as the law allows, the maintainer isn't liable for any loss or damage that comes from using IceStore or the apps in it.</p>`],
  ['law', 'Use apps lawfully', `<p>Some apps download media or connect to other services. Follow the law where you live and the terms of the services you connect to.</p>`],
  ['badges', 'Badges and links', `<p>You're welcome to link to any page here and to use IceStore badges for apps in the store. Don't use them in a way that suggests IceStore made or endorses something it didn't.</p>`],
  ['makers', 'If you make an app listed here', `<p>To change or remove your app's listing, <a href="${REPO}/issues">open an issue on GitHub</a>.</p>`],
  ['source', 'Source', `<p>The store's files and this website's source are public on <a href="${REPO}">GitHub</a>.</p>`],
  ['changes', 'Changes to these terms', `<p>These terms may change. The date at the top shows the latest version, and using the site after a change means the new terms apply.</p>`]
];

function helpShell(k, h1, lead, body) {
  return `<section class="hero mini"><div class="peg" id="peg" aria-hidden="true"></div>${pzBtn()}<div class="wrap"><div data-quiet style="max-width:660px"><h1>${h1}</h1><p class="lead">${lead}</p></div></div></section>
  <div class="sub hp"><div class="wrap"><nav class="htabs" aria-label="Help pages">${HP.map(([id, n, i]) => `<a href="#${id}"${id === k ? ' aria-current="page"' : ''}>${ic(i)}${n}</a>`).join('')}</nav>${body}</div></div>`;
}
function bindHelp() {
  if (!bindHelp.on) { view.addEventListener('click', helpClick); bindHelp.on = true; }
  startField();
}
function helpClick(e) {
  if (!curKey || !HP.some(([id]) => id === curKey.replace(/^faq-.*/, 'faq'))) return;
  const c = e.target.closest('[data-cu]');
  if (c) { copy(c.dataset.cu, c, c.dataset.cw + ' copied'); return; }
  if (e.target.closest('[data-ckopen]')) { openCk(); $('button', ck).focus(); return; }
  const t = e.target.closest('[data-to]');
  if (t) { e.preventDefault(); spy.pick = t.dataset.to; goTo('#' + t.dataset.to); const h = $('#' + t.dataset.to); h && h.focus({ preventScroll: true }); }
}

/* privacy and terms share one layout: the text, with a list of its sections beside it on wide screens */
function legal(k, h1, lead, secs) {
  const toc = `<nav class="toc" aria-label="On this page"><h2>On this page</h2><ol>${secs.map(([id, t]) => `<li><a href="#${k}" data-to="${k}-${id}">${t}</a></li>`).join('')}</ol></nav>`;
  view.innerHTML = helpShell(k, h1, lead, `<div class="legal">${toc}<article class="md doc"><p class="upd">Last updated ${HELP_DATE}</p>${secs.map(([id, t, h]) => `<section><h2 id="${k}-${id}" tabindex="-1">${t}</h2>${h}</section>`).join('')}</article></div>`);
  spy.pick = ''; spy();
  bindHelp();
}
/* mark the section being read in the list beside the text: the last heading above the top third */
let spyF = 0;
function spy() {
  const links = $$('.toc a', view); if (!links.length) return;
  const hs = $$('.doc h2', view), line = Math.min(160, innerHeight / 3);
  let cur = hs[0];
  hs.forEach(h => { if (h.getBoundingClientRect().top <= line) cur = h; });
  if (innerHeight + scrollY >= document.documentElement.scrollHeight - 2 && spy.pick) cur = $('#' + spy.pick) || cur;
  links.forEach(a => a.dataset.to === cur.id ? a.setAttribute('aria-current', 'location') : a.removeAttribute('aria-current'));
}
addEventListener('scroll', () => { if (!spyF) spyF = requestAnimationFrame(() => { spyF = 0; if (curKey === 'privacy' || curKey === 'terms') spy(); }); }, { passive: true });
const privacy = () => legal('privacy', 'Privacy', 'What IceStore keeps, what it doesn\u2019t, and who else sees your visit.', PRIV);
const terms = () => legal('terms', 'Terms of use', 'The plain rules for using IceStore and the apps it lists.', TERMS);

/* questions: filter by topic or by words, answers open in place */
const FQ = { t: '', q: '' };
const plain = h => h.replace(/<[^>]+>/g, ' ').replace(/&[a-z#0-9]+;/gi, ' ').replace(/\s+/g, ' ').toLowerCase();
function hlq(s, q) {
  if (!q) return esc(s);
  const lo = s.toLowerCase(), out = []; let i = 0, j;
  while ((j = lo.indexOf(q, i)) > -1) { out.push(esc(s.slice(i, j)), `<mark>${esc(s.slice(j, j + q.length))}</mark>`); i = j + q.length; }
  return out.join('') + esc(s.slice(i));
}
function faq(open) {
  const total = FAQ.reduce((n, g) => n + g[2].length, 0);
  view.innerHTML = helpShell('faq', 'Questions and answers', 'How IceStore works, how to add it, and what to do when an app misbehaves.', `
    <div class="tools"><label class="lsearch">${ic('search')}<span class="sr">Search the questions</span><input id="fq" type="search" placeholder="Search ${total} questions" autocomplete="off" spellcheck="false" value="${esc(FQ.q)}"></label></div>
    <div class="flt" id="ft" role="group" aria-label="Topic"><button class="chip" type="button" data-t="">All <span>${total}</span></button>${FAQ.map(([t, i, qs]) => `<button class="chip" type="button" data-t="${esc(t)}">${ic(i)}${esc(t)} <span>${qs.length}</span></button>`).join('')}</div>
    <div class="faq" id="fl">${FAQ.map(([t, , qs]) => `<section class="fg" data-g="${esc(t)}"><h2>${esc(t)}</h2>${qs.map(([id, q, a]) => `<details class="qa" id="q-${id}" data-q="${esc(q)}" data-p="${esc(plain(q + ' ' + a))}"><summary><span class="qt">${esc(q)}</span>${ic('chevron-down')}</summary><div class="ans"><div class="md">${a}</div></div></details>`).join('')}</section>`).join('')}
      <div class="empty fe" id="fe" hidden><b style="font-weight:600;color:var(--ink)">No answers match that.</b><span>Try other words, or ask on GitHub.</span><a class="btn sec" href="${REPO}/issues">${ic('github')}Ask on GitHub</a></div></div>
    <p class="fnote">Still stuck? <a href="${REPO}/issues">Ask on GitHub</a>.</p>`);
  const fl = $('#fl');
  const draw = () => {
    const q = FQ.q.trim().toLowerCase(); let shown = 0;
    $$('#ft .chip').forEach(c => c.setAttribute('aria-pressed', c.dataset.t === FQ.t));
    $$('.fg', fl).forEach(g => {
      let n = 0;
      $$('.qa', g).forEach(d => {
        const ok = (!FQ.t || g.dataset.g === FQ.t) && (!q || d.dataset.p.includes(q));
        d.hidden = !ok; if (ok) n++;
        $('.qt', d).innerHTML = hlq(d.dataset.q, q);
      });
      g.hidden = !n; shown += n;
    });
    $('#fe').hidden = !!shown;
    /* a narrow search opens its answers */
    if (q && shown && shown <= 2) $$('.qa:not([hidden])', fl).forEach(d => { if (!d.open) { d.open = true; d.classList.add('on'); } });
  };
  $('#fq').addEventListener('input', e => { FQ.q = e.target.value; draw(); });
  $('#ft').addEventListener('click', e => { const c = e.target.closest('[data-t]'); if (!c) return; FQ.t = FQ.t === c.dataset.t ? '' : c.dataset.t; draw(); if (motion()) G.from('#fl .fg:not([hidden])', { autoAlpha: 0, y: 8, duration: .3, ease: 'power3.out', stagger: .04, clearProps: 'opacity,visibility,transform' }); });
  fl.addEventListener('toggle', e => { if (e.target.classList.contains('qa')) e.target.classList.toggle('on', e.target.open); }, true);
  fl.addEventListener('click', e => {
    const s = e.target.closest('.qa > summary'); if (!s || !motion()) return;
    const d = s.parentElement, a = $('.ans', d);
    e.preventDefault();
    G.killTweensOf(a);
    if (d.classList.contains('on')) {
      d.classList.remove('on');
      G.to(a, { height: 0, autoAlpha: 0, duration: .24, ease: 'power2.in', onComplete: () => { d.open = false; G.set(a, { clearProps: 'height,opacity,visibility' }); } });
    } else {
      d.open = true; d.classList.add('on');
      G.fromTo(a, { height: 0, autoAlpha: 0 }, { height: 'auto', autoAlpha: 1, duration: .36, ease: 'power3.out', clearProps: 'height,opacity,visibility' });
    }
  });
  if (open && $('#q-' + open)) { FQ.q = ''; FQ.t = ''; $('#fq').value = ''; }
  draw();
  bindHelp();
  const qd = open && $('#q-' + open);
  if (qd) { qd.open = true; qd.classList.add('on'); requestAnimationFrame(() => { goTo(qd, true); $('summary', qd).focus({ preventScroll: true }); }); }
}

/* ---------- saved apps: kept in ice_prefs when cookies are allowed, otherwise until the page is left ---------- */
const SV_MAX = 250; /* keeps the one cookie well under the browser's 4 KB limit */
const SV = [];
const isSaved = s => SV.includes(s);
function svSet(list) { SV.splice(0, SV.length, ...list); save({ saved: SV.join('~') }); svBadge(); }
function toggleSave(a) {
  if (isSaved(a.s)) { svSet(SV.filter(s => s !== a.s)); return false; }
  if (SV.length >= SV_MAX) { toast(`Remove one first.`, `You can save up to ${SV_MAX} apps.`); return null; }
  svSet([a.s, ...SV]);
  return true;
}
function svBadge() {
  const n = SV.length, l = $('#svl');
  $$('[data-svn]').forEach(el => { el.textContent = n ? String(n) : ''; });
  if (l) {
    const was = l.hidden;
    l.hidden = !n; l.setAttribute('aria-label', `Saved apps, ${n}`);
    if (was !== l.hidden) onScroll(); /* the icon moves the search slot, so place the search button again */
  }
}
/* ---------- my bundle: apps to add as one store (custom/<a,b>/ on the Worker), kept like saved apps ---------- */
const BN = [];
const inBundle = s => BN.includes(s);
function bnSet(list) { BN.splice(0, BN.length, ...list); save({ bundle: BN.join('~') }); bnBadge(); }
function toggleBundle(a) {
  if (inBundle(a.s)) { bnSet(BN.filter(s => s !== a.s)); return false; }
  if (BN.length >= CUSTOM_MAX) { toast('Remove one first.', `A bundle holds up to ${CUSTOM_MAX} apps.`); return null; }
  bnSet([a.s, ...BN]);
  return true;
}
function bnBadge() {
  const n = BN.length, l = $('#bnl');
  $$('[data-bnn]').forEach(el => { el.textContent = n ? String(n) : ''; });
  $$('[data-bnm]').forEach(el => { el.hidden = !ICE.custom; });
  if (l) {
    const was = l.hidden;
    l.hidden = !ICE.custom || !n; l.setAttribute('aria-label', `My bundle, ${n}`);
    if (was !== l.hidden) onScroll();
  }
}
function bundleMine() {
  if (!ICE.custom) { notFound(); return; }
  view.innerHTML = `<section class="hero mini"><div class="peg" id="peg" aria-hidden="true"></div>${pzBtn()}<div class="wrap"><div data-quiet style="max-width:660px"><h1>My bundle</h1><p class="lead">Pick the apps you want, then add them to your App Store as one store. Press Add to bundle on any app's page.</p></div></div></section>
  <div class="sub"><div class="wrap">
    <div class="svh"><p class="count" id="bnc" aria-live="polite"></p><span class="saved" id="bnnote"></span></div>
    <div id="bncu"></div>
    <ul class="rows two svr" id="bnr"></ul>
  </div></div>`;
  const ul = $('#bnr');
  const row = a => `<li data-s="${a.s}"><a href="#app-${a.s}">${icon(a)}<span><b>${esc(a.n)}</b><span class="in">${esc(a.c)}</span><small>${esc(a.d)}</small></span><span class="r"><span class="tape cat">${esc(a.c)}</span>${portOr(a)}</span></a><button class="ib rm" type="button" data-rm="${a.s}" aria-label="Remove ${esc(a.n)} from your bundle">${ic('x')}</button></li>`;
  const head = () => {
    const n = BN.length;
    $('#bnc').textContent = n ? `${n} ${n === 1 ? 'app' : 'apps'} in your bundle` : '';
    $('#bnnote').innerHTML = n ? svNote() : '';
    $('#bncu').innerHTML = customPanel(BN.filter(s => BY[s]), 'the apps in your bundle');
    fillLogos();
  };
  const draw = () => {
    const list = BN.map(s => BY[s]).filter(Boolean);
    ul.innerHTML = list.length ? list.map(row).join('') : `<li class="empty svempty">${ic('package')}<b>Your bundle is empty</b><span>Open an app and press Add to bundle. Then add them all as one store.</span><a class="btn pri" href="#apps">${ic('search')}Browse all apps</a></li>`;
    head();
  };
  ul.addEventListener('click', e => {
    const r = e.target.closest('[data-rm]');
    if (!r) return;
    bnSet(BN.filter(x => x !== r.dataset.rm));
    draw();
  });
  copyIn($('#bncu'));
  $('#bnnote').addEventListener('click', e => { if (e.target.closest('[data-ckopen]')) { openCk(); $('button', ck).focus(); } });
  draw();
  startField();
}
const svNote = () => consent === 'yes' ? 'Kept on this device.' : 'Kept until you leave. <button type="button" class="txt" data-ckopen>Allow cookies to keep them</button>';
function savedView() {
  const gone = new Map(); /* removed on this visit, so Undo can put each back where it was */
  view.innerHTML = `<section class="hero mini"><div class="peg" id="peg" aria-hidden="true"></div>${pzBtn()}<div class="wrap"><div data-quiet style="max-width:660px"><h1>Saved apps</h1><p class="lead">Apps you want to come back to. Press Save on any app's page to add it here.</p></div></div></section>
  <div class="sub"><div class="wrap">
    <div class="svh"><p class="count" id="svc" aria-live="polite"></p><span class="saved" id="svnote"></span></div>
    <ul class="rows two svr" id="svr"></ul>
  </div></div>`;
  const ul = $('#svr');
  const row = a => `<li data-s="${a.s}"><a href="#app-${a.s}">${icon(a)}<span><b>${esc(a.n)}</b><span class="in">${esc(a.c)}</span><small>${esc(a.d)}</small></span><span class="r"><span class="tape cat">${esc(a.c)}</span>${portOr(a)}</span></a>${bnAdd(a)}<button class="ib rm" type="button" data-rm="${a.s}" aria-label="Remove ${esc(a.n)} from saved apps">${ic('x')}</button></li>`;
  const head = () => {
    const n = SV.length;
    $('#svc').textContent = n ? `${n} saved ${n === 1 ? 'app' : 'apps'}` : '';
    $('#svnote').innerHTML = n ? svNote() : '';
  };
  const draw = () => {
    const list = SV.map(s => BY[s]).filter(Boolean);
    ul.innerHTML = list.length ? list.map(row).join('') : `<li class="empty svempty">${ic('bookmark')}<b>Nothing saved yet</b><span>Open an app and press Save. It shows up here, ready for later.</span><a class="btn pri" href="#apps">${ic('search')}Browse all apps</a></li>`;
    head();
  };
  ul.addEventListener('click', e => {
    const r = e.target.closest('[data-rm]'), u = e.target.closest('[data-undo]');
    if (r) {
      const s = r.dataset.rm, a = BY[s], li = r.closest('li');
      gone.set(s, SV.indexOf(s));
      svSet(SV.filter(x => x !== s));
      li.className = 'gone';
      li.innerHTML = `<span><b>${esc(a.n)}</b> removed</span><button type="button" class="txt" data-undo="${s}">Undo</button>`;
      $('[data-undo]', li).focus();
      if (motion()) G.from(li, { opacity: 0, duration: .25, ease: 'power2.out' });
      head();
    } else if (u) {
      const s = u.dataset.undo, li = u.closest('li'), at = Math.min(gone.get(s) ?? 0, SV.length);
      if (SV.length >= SV_MAX) { toast('Remove one first.', `You can save up to ${SV_MAX} apps.`); return; }
      svSet([...SV.slice(0, at), s, ...SV.slice(at)]);
      gone.delete(s);
      li.outerHTML = row(BY[s]);
      const back = $(`li[data-s="${s}"] a`, ul); back && back.focus();
      head();
    }
  });
  $('#svnote').addEventListener('click', e => { if (e.target.closest('[data-ckopen]')) { openCk(); $('button', ck).focus(); } });
  draw();
  startField();
}

/* ---------- what's new: every app added or updated, week by week (weeks start on Monday) ---------- */
const WN = { m: 'ad', wk: 8, open: new Set() };
const wkStart = t => { const d = new Date(t * 1000); return new Date(d.getFullYear(), d.getMonth(), d.getDate() - (d.getDay() + 6) % 7).getTime(); };
const wkShift = (k, n) => { const d = new Date(k); return new Date(d.getFullYear(), d.getMonth(), d.getDate() + n * 7).getTime(); };
const dShort = d => (d.getFullYear() === new Date().getFullYear() ? mdy : mdyY).format(d);
function wkName(k) {
  const now = wkStart(Date.now() / 1000);
  if (k === now) return 'This week';
  if (k === wkShift(now, -1)) return 'Last week';
  return `Week of ${dShort(new Date(k))}`;
}
function wkRange(k) {
  const a = new Date(k), b = new Date(a.getFullYear(), a.getMonth(), a.getDate() + 6);
  return `${mdy.format(a)} to ${a.getMonth() === b.getMonth() ? b.getDate() : mdy.format(b)}`;
}
const updated = () => APPS.filter(a => a.ud > a.ad + DAY);
function wkGroups(m) {
  const g = new Map();
  (m === 'ad' ? [...APPS] : updated()).sort((a, b) => b[m] - a[m]).forEach(a => { const k = wkStart(a[m]); if (!g.has(k)) g.set(k, []); g.get(k).push(a); });
  return [...g.entries()];
}
function whatsNew() {
  const now = Date.now() / 1000, cut = now - 30 * DAY;
  const n30 = APPS.filter(a => a.ad >= cut).length, u30 = updated().filter(a => a.ud >= cut).length;
  const lead = n30 || u30 ? `In the last 30 days, ${n30} ${n30 === 1 ? 'app was' : 'apps were'} added and ${u30} ${u30 === 1 ? 'was' : 'were'} updated. Updated means the app's image version moved.` : 'Every app added or updated, week by week. Updated means the app\u2019s image version moved.';
  view.innerHTML = `<section class="hero mini"><div class="peg" id="peg" aria-hidden="true"></div>${pzBtn()}<div class="wrap"><div class="rhead wnh">
    <div data-quiet><h1>What's new</h1><p class="lead">${lead}</p>
    <div class="acts"><a class="btn tp" href="feed.xml">${ic('rss')}Follow the RSS feed</a></div></div>
    <figure data-quiet id="wnf"></figure>
  </div></div></section>
  <div class="sub"><div class="wrap">
    <div class="tools" style="margin-top:0"><div class="sort" role="group" aria-label="Show">
      <button type="button" data-m="ad">${ic('plus')}Added <span>${APPS.length}</span></button><button type="button" data-m="ud">${ic('refresh-cw')}Updated <span>${updated().length}</span></button></div>
      <p class="meta wnm" id="wnm"></p></div>
    <div id="wnl"></div>
    <div class="pager" id="wnp"></div>
  </div></div>`;
  const wnl = $('#wnl'), wnp = $('#wnp');
  const row = a => `<li><a href="#app-${a.s}">${icon(a)}<span><b>${esc(a.n)}</b><span class="in">${esc(a.c)}</span><small>${esc(a.d)}</small></span><span class="r"><span class="meta">${when(a[WN.m])}</span><span class="tape cat">${esc(a.c)}</span></span></a></li>`;
  const sec = ([k, l]) => {
    const all = WN.open.has(k), word = WN.m === 'ad' ? 'added' : 'updated';
    return `<section class="wk" id="wk-${k}" data-k="${k}"><div class="wkh"><h2 tabindex="-1">${wkName(k)}</h2><p class="meta">${wkRange(k)}</p><p class="wkn"><b>${l.length}</b> ${l.length === 1 ? 'app' : 'apps'} ${word}</p></div>
      <div class="wkb"><ul class="rows two">${(all ? l : l.slice(0, 8)).map(row).join('')}</ul>${l.length > 8 && !all ? `<button class="btn sm sec" type="button" data-all="${k}">Show all ${l.length}</button>` : ''}</div></section>`;
  };
  const draw = fade => {
    const gs = wkGroups(WN.m), shown = gs.slice(0, WN.wk);
    $$('[data-m]').forEach(b => b.setAttribute('aria-pressed', b.dataset.m === WN.m));
    $('#wnm').textContent = WN.m === 'ad' ? 'Each app once, in the week it arrived.' : 'Each app once, at its latest update.';
    /* the strip in the header: the last 8 calendar weeks, empty ones included, newest on the right */
    const nowK = wkStart(now), by = new Map(gs), ks = Array.from({ length: 8 }, (_, j) => wkShift(nowK, j - 7));
    const mx = Math.max(1, ...ks.map(k => (by.get(k) || []).length)), word = WN.m === 'ad' ? 'added' : 'updated';
    $('#wnf').innerHTML = `<div class="bars wkbars">${ks.map(k => { const n = (by.get(k) || []).length; return `<button type="button" data-go="${k}" ${n ? '' : 'disabled'} aria-label="${wkName(k)}: ${n} ${n === 1 ? 'app' : 'apps'} ${word}"><span class="b"><b>${n}</b><i style="height:${n / mx * 100}%"></i></span><span class="wd">${new Intl.DateTimeFormat('en', { month: 'short' }).format(new Date(k))} <span>${new Date(k).getDate()}</span></span></button>`; }).join('')}</div><figcaption>Apps ${word} each week. Pick a week to jump to it.</figcaption>`;
    wnl.innerHTML = shown.length ? shown.map(sec).join('') : `<div class="empty"><b style="font-weight:600;color:var(--ink)">Nothing ${word} yet.</b></div>`;
    wnp.innerHTML = gs.length > WN.wk ? `<button class="btn sec" type="button" id="wnmore">Show earlier weeks</button>` : '';
    if (fade && motion()) G.from('#wnl .wk', { opacity: 0, y: 8, duration: .35, stagger: .04, ease: 'power3.out', clearProps: 'opacity,transform' });
  };
  WN.ctx = e => {
    const m = e.target.closest('[data-m]'), all = e.target.closest('[data-all]'), go = e.target.closest('[data-go]');
    if (m && m.dataset.m !== WN.m) { WN.m = m.dataset.m; WN.wk = 8; WN.open.clear(); draw(true); }
    else if (all) {
      const k = +all.dataset.all, l = new Map(wkGroups(WN.m)).get(k);
      WN.open.add(k);
      const ul = $('ul', all.parentElement);
      ul.insertAdjacentHTML('beforeend', l.slice(8).map(row).join(''));
      const first = ul.children[8];
      all.remove();
      if (first) $('a', first).focus({ preventScroll: true });
      if (motion()) G.from([...ul.children].slice(8), { opacity: 0, y: 6, duration: .3, stagger: { amount: .25 }, ease: 'power3.out', clearProps: 'opacity,transform' });
      if (lenis) lenis.resize();
    } else if (e.target.closest('#wnmore')) {
      const before = WN.wk; WN.wk += 8; draw(false);
      const h = $$('#wnl .wk h2')[before]; h && h.focus({ preventScroll: true });
      if (lenis) lenis.resize();
    } else if (go) {
      const k = +go.dataset.go, i = wkGroups(WN.m).findIndex(g => g[0] === k);
      if (i >= WN.wk) { WN.wk = Math.ceil((i + 1) / 8) * 8; draw(false); if (lenis) lenis.resize(); }
      const s = $('#wk-' + k);
      if (s) { goTo(s); $('h2', s).focus({ preventScroll: true }); }
    }
  };
  if (!WN.on) { view.addEventListener('click', e => { if (curKey === 'whats-new' && WN.ctx) WN.ctx(e); }); WN.on = true; }
  draw(false);
  startField();
}

/* ---------- search that also finds pages and answers (used by the search box in the bar) ---------- */
let EXT = null;
function extras() {
  if (EXT) return EXT;
  const pages = [
    ["What's new", 'Apps added and updated, week by week', '#whats-new', 'sparkles', 'new latest recent added updated updates changes changelog rss feed'],
    ['Saved apps', 'The apps you saved on this device', '#saved', 'bookmark', 'saved save favourites favorites bookmarks list later'],
    ...(ICE.custom ? [['My bundle', 'Your picked apps as one store link', '#my-bundle', 'package', 'my bundle custom store pick choose basket cart collection']] : []),
    ['Add IceStore', 'The store link for ZimaOS, CasaOS, ReCasaOS, Homeio and MOS', '#add', 'plus', 'add install setup link url source zimaos casaos recasaos homeio mos portainer cosmos dockge komodo yacht store'],
    ['Bundles', 'Apps that work well together', '#bundles', 'layers', 'bundles stack collection group'],
    ['Roadmap', 'Apps on the way to the store', '#roadmap', 'map', 'roadmap planned coming soon request'],
    ['App badges', 'A Get it on IceStore badge for your README', '#badge', 'badge-check', 'badge badges readme button embed'],
    ['Questions and answers', 'How IceStore works and what to do when something breaks', '#faq', 'circle-help', 'faq help questions answers support'],
    ['Privacy', 'What IceStore keeps and who sees your visit', '#privacy', 'shield-check', 'privacy cookies data tracking'],
    ['Terms of use', 'The rules for using IceStore', '#terms', 'scale', 'terms rules licence license legal']
  ].map(([t, d, h, i, k]) => ({ t, d, h, i, k: (t + ' ' + k).toLowerCase(), b: '' }));
  const cats = CATS.map(([c, n]) => ({ t: c, d: `${n} apps. ${(CV[c] || CV.Others)[1]}`, h: '#c-' + slugC(c), i: CI[c] || 'shapes', k: (c + ' category ' + (CV[c] || CV.Others)[1]).toLowerCase(), b: '', cat: 1 }));
  const qs = FAQ.flatMap(([, , l]) => l.map(([id, q, a]) => {
    const tx = document.createElement('div'); tx.innerHTML = a;
    const p = tx.textContent.replace(/\s+/g, ' ').trim(), one = (p.match(/^.*?[.?!](?=\s|$)/) || [p])[0];
    return { t: q, d: one, h: '#faq-' + id, i: 'circle-help', k: q.toLowerCase(), b: p.toLowerCase(), q: 1 };
  }));
  return (EXT = [...pages, ...cats, ...qs]);
}
/* plain word matching, no fuzziness: a title hit ranks above a hit in an answer's text */
function findExtra(q, n = 3) {
  const ws = q.toLowerCase().split(/[^a-z0-9]+/).filter(w => w.length > 1);
  if (!ws.length) return [];
  const hit = (s, w) => s.includes(w) || (w.length > 3 && s.includes(w.slice(0, -1)));
  return extras().map(x => ({ x, s: ws.every(w => hit(x.k, w)) ? (x.q ? 2 : 3) : x.q && ws.every(w => hit(x.b, w)) ? 1 : 0 }))
    .filter(r => r.s).sort((a, b) => b.s - a.s).slice(0, n).map(r => r.x);
}
const xrow = (x, k, cur) => `<li role="option" aria-selected="${k === cur}"><a href="${x.h}" class="xr${k === cur ? ' cur' : ''}" data-k="${k}"><span class="xi" aria-hidden="true">${ic(x.i)}</span><span class="t"><b>${esc(x.t)}</b><small>${esc(x.d)}</small></span><span class="tape">${x.q ? 'Answer' : x.cat ? 'Category' : 'Page'}</span></a></li>`;

/* ---------- router ---------- */
const PAGE_T = { apps: 'All apps', roadmap: 'Roadmap', faq: 'Questions and answers', 'whats-new': "What's new", saved: 'Saved apps', 'my-bundle': 'My bundle', custom: 'Custom bundle', privacy: 'Privacy', terms: 'Terms of use', badge: 'App badges' };
function pageTitle(k) {
  if (k === 'home') return ICE.title || 'IceStore';
  const c = k.startsWith('c-') && catBy(k.slice(2));
  const t = c ? c[0] + ' apps' : k.startsWith('faq-') ? PAGE_T.faq : k.startsWith('custom-') ? PAGE_T.custom : PAGE_T[k];
  return t ? t + ' · IceStore' : 'IceStore';
}
/* ---------- addresses ----------
   Every view has a real address under the site's base: app/<slug>/, apps/, bundles/<id>/, roadmap/ ...
   (the same pages build.py writes and sitemap.xml lists), so the address a search engine opens is the
   address the visitor stays on. Links in the code are still written as #views (#app-<slug>, #apps ...):
   fixLinks() turns them into those addresses and clicks on them move with history.pushState. Old
   links (/#app-<slug>, apps/?q=&cat=&sort=, app-badge/?=<slug>) still open their view. */
const isBadge = k => k === 'badge' || k.startsWith('badge-');
const HOME_ANCHORS = ['add', 'bundles', 'new', 'cats', 'top'];
function key(h) { return !h || HOME_ANCHORS.includes(h) ? 'home' : h; }
const ROOT = ICE.path || '/';
const PAGE_PATH = { apps: 'apps/', roadmap: 'roadmap/', faq: 'faq/', 'whats-new': 'whats-new/', saved: 'saved/', 'my-bundle': 'my-bundle/', custom: 'custom/', privacy: 'privacy/', terms: 'terms/', badge: 'app-badge/', bundles: 'bundles/' };
const PATH_KEY = Object.fromEntries(Object.entries(PAGE_PATH).map(([k, v]) => [v, k]));
const isView = h => !h || HOME_ANCHORS.includes(h) || h in PAGE_PATH || h === '404' || /^(app|b|c|faq|badge|custom)-./.test(h);
/* a view's address, relative to the base */
function pathOf(k) {
  if (!k || k === 'home' || k === 'top') return './';
  if (PAGE_PATH[k]) return PAGE_PATH[k];
  if (HOME_ANCHORS.includes(k)) return './#' + k;
  const i = k.indexOf('-'), p = k.slice(0, i), r = k.slice(i + 1), u = encodeURIComponent(r);
  if (p === 'app') return `app/${u}/`;
  if (p === 'b') return `bundles/${u}/`;
  if (p === 'c') return `apps/?cat=${u}`;
  if (p === 'faq') return `faq/#${u}`;
  if (p === 'badge') return `app-badge/?=${u}`;
  if (p === 'custom') return `custom/?apps=${encodeURIComponent(r).replace(/%2C/g, ',')}`;
  return './#' + k;
}
const urlOf = k => new URL(pathOf(k), document.baseURI);
/* the view at an address (a URL or location), or null when it is not one of the site's pages */
function keyAt(u) {
  if (!u.pathname.startsWith(ROOT)) return null;
  const rel = decodeURIComponent(u.pathname.slice(ROOT.length)).replace(/^\/+/, '').replace(/index\.html$/, '');
  const h = decodeURIComponent(u.hash.slice(1)), qs = new URLSearchParams(u.search);
  if (!rel) return isView(h) ? h : '';   /* the homepage, or an old /#view link */
  let m;
  if ((m = rel.match(/^app\/([^/]+)\/?$/))) return 'app-' + m[1];
  if ((m = rel.match(/^bundles\/([^/]+)\/?$/))) return 'b-' + m[1];
  const k = PATH_KEY[rel.replace(/\/?$/, '/')];
  if (!k) return null;
  if (k === 'apps' && qs.get('cat')) {
    const v = qs.get('cat').toLowerCase(), c = CATS.find(x => x[0].toLowerCase() === v || slugC(x[0]) === v);
    if (c) return 'c-' + slugC(c[0]);
  }
  if (k === 'faq' && h) return 'faq-' + h.replace(/^q-/, '');
  if (k === 'badge' && qs.get('')) return 'badge-' + qs.get('');
  if (k === 'custom' && qs.get('apps')) return 'custom-' + qs.get('apps');
  return k;
}
/* open a view: a new history entry at its address */
function go(k) {
  const u = urlOf(k);
  if (u.href === location.href) return;
  history.pushState(null, '', u);
  route(curKey);
}
/* #view links become the view's real address, so they work when opened in a new tab and crawlers follow them */
function fixLinks(root) {
  if (!root.querySelectorAll) return;
  const as = root.matches && root.matches('a[href^="#"]') ? [root] : [];
  as.push(...root.querySelectorAll('a[href^="#"]'));
  as.forEach(a => { const h = decodeURIComponent(a.getAttribute('href').slice(1)); if (h && isView(h) && !a.dataset.to) a.setAttribute('href', pathOf(h)); });
}
new MutationObserver(ms => ms.forEach(m => m.addedNodes.forEach(n => n.nodeType === 1 && fixLinks(n)))).observe(document.body, { childList: true, subtree: true });
fixLinks(document.body);
document.addEventListener('click', e => {
  if (e.defaultPrevented || e.button || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
  const a = e.target.closest('a[href]');
  if (!a || (a.target && a.target !== '_self') || a.hasAttribute('download')) return;
  const raw = a.getAttribute('href');
  if (raw.startsWith('#') && raw.length > 1 && !isView(decodeURIComponent(raw.slice(1)))) {
    /* a heading on this page: the base would send it to the homepage */
    const el = document.getElementById(decodeURIComponent(raw.slice(1)));
    if (el) { e.preventDefault(); goTo(el); }
    return;
  }
  const u = new URL(a.href);
  if (u.origin !== location.origin) return;
  const k = keyAt(u);
  if (k === null) return;   /* a file: docker-compose.yml, an icon, store.json ... */
  e.preventDefault();
  if (u.href === location.href) return;
  if (a.dataset.sort) list.sortNext = a.dataset.sort;
  history.pushState(null, '', u);
  route(curKey);
});
let firstKey = null;
/* An old link (/#app-<slug>, apps/?q=&sort=) moves to its view's real address. 404.html keeps the
   missing address. */
function startRoute() {
  const r = ICE.route, qs = new URLSearchParams(location.search);
  let k = keyAt(location);
  if (r === '404' && (k === null || !k)) { firstKey = '404'; return; }
  if (k === null) return;
  if (k === 'apps') {
    if (qs.get('q')) list.startQ = qs.get('q');
    const s = { name: 'n', stars: 'st', forks: 'fk', added: 'ad', updated: 'ud' }[qs.get('sort')];
    if (s) LS.sort = s;
  }
  if (k && !HOME_ANCHORS.includes(k) && k !== 'top') {
    const u = urlOf(k);
    if (u.href !== location.href) history.replaceState(history.state, '', u);
  }
}
function route(prev) {
  const h = firstKey ?? keyAt(location) ?? '404';
  firstKey = null;
  const k = key(h);
  if (prev !== undefined) pos[prev] = scrollY;
  navs++;
  if (k === 'home' && curKey === 'home') { if (h) goTo('#' + h); else goTo(0); setNav(h === 'add' || h === 'bundles' ? h : ''); return; }
  if (isBadge(k) && curKey && isBadge(curKey)) { curKey = k; badgePick(BY[k.slice(6)] || null); return; }
  stopField(); stopSwap();
  curKey = k;
  document.title = pageTitle(k);
  if (k === 'home') home();
  else if (k === 'apps') list(null);
  else if (k === 'roadmap') roadmap();
  else if (k === 'faq') faq();
  else if (k.startsWith('faq-')) faq(k.slice(4));
  else if (k === 'whats-new') whatsNew();
  else if (k === 'saved') savedView();
  else if (k === 'my-bundle') bundleMine();
  else if (k === 'custom' || k.startsWith('custom-')) customView();
  else if (k === 'privacy') privacy();
  else if (k === 'terms') terms();
  else if (isBadge(k) && (k === 'badge' || BY[k.slice(6)])) badges(BY[k.slice(6)]);
  else if (k.startsWith('c-') && catBy(k.slice(2))) list(catBy(k.slice(2)));
  else if (k.startsWith('app-') && BY[k.slice(4)]) appView(BY[k.slice(4)]);
  else if (k.startsWith('b-') && BUN[k.slice(2)]) bundleView(BUN[k.slice(2)]);
  else notFound();
  setNav(k === 'apps' || k.startsWith('c-') ? 'apps' : k.startsWith('b-') ? 'bundles' : k === 'roadmap' ? 'roadmap' : isBadge(k) ? 'badge' : h === 'add' || h === 'bundles' ? h : h === 'add' ? 'add' : '');
  fillLogos();
  if (k === 'home') startSwap();
  const y = pos[k];
  if (k === 'home' && h && h !== 'top') requestAnimationFrame(() => goTo('#' + h, true));
  else if (k.startsWith('faq-') && $('#q-' + k.slice(4)) && !route.back) {}
  else goTo(y && navs > 1 && route.back ? y : 0, true);
  route.back = false;
  onScroll();
  if (lenis) lenis.resize();
}
/* back, forward, or a new #anchor typed in the address bar */
addEventListener('popstate', () => { route.back = true; route(curKey); });
document.addEventListener('click', e => {
  const a = e.target.closest('a[data-sort]');
  if (a) list.sortNext = a.dataset.sort;
  const b = e.target.closest('[data-bn]');
  if (b && BY[b.dataset.bn]) {
    const x = BY[b.dataset.bn], r = toggleBundle(x);
    if (r === null) return;
    $$(`[data-bn="${x.s}"]`).forEach(el => { el.setAttribute('aria-pressed', r); el.title = r ? 'In your bundle' : 'Add to bundle'; });
    toast(r ? `${x.n} added to your bundle. Open My bundle for its store link.` : `${x.n} removed from your bundle.`);
    if (r && motion()) G.fromTo($('svg.on', b), { scale: .4, rotate: -12 }, { scale: 1, rotate: 0, duration: .45, ease: 'back.out(3)', transformOrigin: '50% 50%' });
  }
});
function fillLogos() { $$('img[data-os]').forEach(i => { if (OSI[i.dataset.os]) i.src = OSI[i.dataset.os]; }); }

/* ---------- boot ---------- */
async function boot() {
  const dataP = fetch('data/apps.json', { cache: 'no-cache' }).then(r => r.json());
  D = await dataP;
  APPS = D.apps;
  APPS.forEach((a, k) => { BY[a.s] = a; IDX[a.s] = k; });
  D.bundles.forEach(b => BUN[b.id] = b);
  CATS = Object.entries(D.cats);
  SV.push(...new Set(String(P.saved || '').split('~').filter(s => BY[s]))); svBadge();
  BN.push(...[...new Set(String(P.bundle || '').split('~').filter(s => BY[s]))].slice(0, CUSTOM_MAX)); bnBadge();
  searchSetup();
  fuse = window.Fuse ? new Fuse(APPS, { keys: [{ name: 'n', weight: 3 }, { name: 'kw', weight: 1 }], threshold: .3, ignoreLocation: true, minMatchCharLength: 2 }) : { search: q => APPS.filter(a => (a.n + ' ' + a.d).toLowerCase().includes(q.toLowerCase())).map(item => ({ item })), options: {} };
  if (!window.Fuse) window.Fuse = function (list) { this.search = q => list.filter(a => (a.n + ' ' + a.d).toLowerCase().includes(q.toLowerCase())).map(item => ({ item })); };
  pq.placeholder = 'Search apps, pages and answers';
  const sheets = [...new Set(APPS.filter(a => a.i).map(a => a.i[0]))];
  await Promise.all([
    ...sheets.map(n => blob(`img/icons-${n}.webp`).then(u => document.documentElement.style.setProperty(`--s${n}`, `url("${u}")`)).catch(() => {})),
    ...D.oses.map(([id, , f]) => blob(f).then(u => { OSI[id] = u; }).catch(() => {}))
  ]);
  if (!RM.matches && matchMedia('(pointer:fine)').matches) try {
    const { default: Lenis } = await import('https://cdn.jsdelivr.net/npm/lenis@1.3.4/dist/lenis.mjs');
    lenis = new Lenis({ lerp: .12, smoothWheel: true });
    if (G) { G.ticker.add(t => lenis.raf(t * 1000)); G.ticker.lagSmoothing(0); }
    else { const raf = t => { lenis.raf(t); requestAnimationFrame(raf); }; requestAnimationFrame(raf); }
  } catch (e) { lenis = null; }
  startRoute();
  route();
  if (!consent) setTimeout(openCk, 1400);
  if (motion() && curKey === 'home') {
    G.from('.hero .hx', { autoAlpha: 0, y: 14, duration: .7, stagger: .07, ease: 'power3.out', delay: .05 });
  }
}
boot().catch(e => { view.innerHTML = `<div class="page"><div class="wrap"><h1 style="font-size:32px">The store didn't load</h1><p class="lead" style="margin-top:12px">Reload the page to try again.</p></div></div>`; console.error(e); });
}
