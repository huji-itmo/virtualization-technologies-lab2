#!/usr/bin/env python3
"""Relay the host HTTP proxy onto Ubuntu's private libvirt bridge."""
import select
import socket
import socketserver


class Relay(socketserver.BaseRequestHandler):
    def handle(self):
        try:
            with socket.create_connection(('10.0.2.2', 12334), timeout=15) as upstream:
                upstream.settimeout(None)
                peers = [self.request, upstream]
                while True:
                    ready, _, _ = select.select(peers, [], [], 120)
                    if not ready:
                        return
                    for source in ready:
                        data = source.recv(65536)
                        if not data:
                            return
                        (upstream if source is self.request else self.request).sendall(data)
        except OSError:
            return


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == '__main__':
    with Server(('192.168.122.1', 12334), Relay) as server:
        server.serve_forever()
