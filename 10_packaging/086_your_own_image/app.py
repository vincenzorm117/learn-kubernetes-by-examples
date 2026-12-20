# A tiny web server, using only Python's standard library.
import signal
import socket
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer


class Hello(BaseHTTPRequestHandler):
    def do_GET(self):
        body = f"hello from {socket.gethostname()}\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


# As process 1, Python would ignore the SIGTERM that Kubernetes sends to
# stop the pod, so stop on it explicitly.
signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))

HTTPServer(("", 8000), Hello).serve_forever()
