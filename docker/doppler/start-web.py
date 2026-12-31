"""Opens the dashboard's port as root (see hold-ports.py), then becomes the
command it is given, with the socket's number in place of {fd}."""
import os
import socket
import sys

s = socket.socket()
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEPORT, 1)
s.bind(("0.0.0.0", 8000))
s.set_inheritable(True)
command = [a.replace("{fd}", str(s.fileno())) for a in sys.argv[1:]]
os.execvp(command[0], command)
