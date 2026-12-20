# A small web app that counts its visitors in Redis. It uses only Python's
# standard library, and speaks Redis's simple text protocol itself.
#
#   /         says hello, and how many visits there have been
#   /healthz  200 while the app runs (for the liveness probe)
#   /ready    200 only while Redis answers (for the readiness probe)
import os
import signal
import socket
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

REDIS_HOST = os.environ.get("REDIS_HOST", "redis")
GREETING = os.environ.get("GREETING", "Hello")


def redis(*words):
    """Sends one command to Redis and returns its one-line reply."""
    command = f"*{len(words)}\r\n" + "".join(f"${len(w)}\r\n{w}\r\n" for w in words)
    with socket.create_connection((REDIS_HOST, 6379), timeout=2) as connection:
        connection.sendall(command.encode())
        return connection.makefile("rb").readline().decode().strip()


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/healthz":
            self.reply(200, "ok\n")
        elif self.path == "/ready":
            try:
                ready = redis("PING") == "+PONG"
            except OSError:
                ready = False
            self.reply(200 if ready else 503, "ready\n" if ready else "no redis\n")
        elif self.path == "/":
            visits = redis("INCR", "visits")[1:]  # the reply looks like :42
            self.reply(200, f"{GREETING} from {socket.gethostname()}! Visits: {visits}\n")
        else:
            self.reply(404, "not found\n")

    def reply(self, status, text):
        body = text.encode()
        self.send_response(status)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


# Kubernetes stops a pod with SIGTERM. As process 1, Python would ignore it,
# so exit straight away instead of waiting to be killed.
signal.signal(signal.SIGTERM, lambda signum, frame: sys.exit(0))

print(f"listening on port 8000, using Redis at {REDIS_HOST}", flush=True)
ThreadingHTTPServer(("", 8000), Handler).serve_forever()
