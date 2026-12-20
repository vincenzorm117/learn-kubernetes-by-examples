# A web app that counts its visits in Redis, using only Python's standard
# library. It speaks Redis's protocol, RESP, over a plain socket: a command
# is sent as an array of strings, and INCR answers with ":<number>\r\n".
import os
import signal
import socket
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

REDIS_HOST = os.environ.get("REDIS_HOST", "redis")
# Not read from REDIS_PORT: for a Service named redis, Kubernetes itself
# sets REDIS_PORT in every pod, to something like tcp://10.96.0.12:6379.
REDIS_PORT = 6379
HOSTNAME = socket.gethostname()


def redis_command(*words):
    request = f"*{len(words)}\r\n".encode()
    for word in words:
        data = word.encode()
        request += b"$%d\r\n%s\r\n" % (len(data), data)
    with socket.create_connection((REDIS_HOST, REDIS_PORT), timeout=2) as conn:
        conn.sendall(request)
        reply = conn.makefile("rb").readline().decode().rstrip("\r\n")
    if reply.startswith("-"):
        raise RuntimeError(reply[1:])
    return reply[1:]


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/healthz":
            body, status = "ok\n", 200
        else:
            try:
                count = redis_command("INCR", "visits")
                body, status = f"visit {count}, served by {HOSTNAME}\n", 200
            except (OSError, RuntimeError) as error:
                body, status = f"redis is not reachable: {error}\n", 503
        self.send_response(status)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(body.encode())

    def log_message(self, format, *args):
        pass


# As process 1 in its container, Python would ignore SIGTERM, and every
# stop would take the full grace period. Exit straight away instead.
signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))

ThreadingHTTPServer(("", 8000), Handler).serve_forever()
