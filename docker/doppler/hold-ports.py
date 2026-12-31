"""Keeps the dashboard's and the broker's ports for them.

Upstream's parts each have a container, so plugin code (in the bot's) can never
answer in the place of the dashboard or the broker. Here they share one
network: while either restarts, a plugin could take its port and collect
logins or the broker's token. A socket that is bound but does not listen gets
no connections, yet only root can then share the port (SO_REUSEPORT works
within one user), and the bot is not root.

Returns once both ports are held; a child process keeps holding them.
"""
import os
import signal
import socket

held = []
for address in (("0.0.0.0", 8000), ("127.0.0.1", 8002)):
    s = socket.socket()
    s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEPORT, 1)
    s.bind(address)
    held.append(s)

if os.fork() == 0:
    os.setsid()
    while True:
        signal.pause()
