import socket, time, os, base64, struct, sys, threading
HOST, PORT = '127.0.0.1', int(sys.argv[1]) if len(sys.argv) > 1 else 8920

def wait_close(s, limit=60):
    t0 = time.time(); s.settimeout(limit)
    try:
        while True:
            d = s.recv(4096)
            if not d: return time.time() - t0, 'closed'
    except socket.timeout: return time.time() - t0, 'still open'
    except OSError as e: return time.time() - t0, 'reset (%s)' % e.__class__.__name__

def handshake(name):
    s = socket.create_connection((HOST, PORT))
    key = base64.b64encode(os.urandom(16)).decode()
    s.sendall(('GET / HTTP/1.1\r\nHost: localhost\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n'
               'Sec-WebSocket-Key: %s\r\nSec-WebSocket-Version: 13\r\nSec-WebSocket-Protocol: chat-%s\r\n\r\n' % (key, name)).encode())
    s.settimeout(5); r = s.recv(4096).decode(errors='replace')
    return s, r.split('\r\n')[0]

def frame(payload, declared=None):
    n = len(payload) if declared is None else declared
    mask = os.urandom(4)
    if n < 126: hdr = struct.pack('!BB', 0x81, 0x80 | n)
    elif n < 65536: hdr = struct.pack('!BBH', 0x81, 0x80 | 126, n)
    else: hdr = struct.pack('!BBQ', 0x81, 0x80 | 127, n)
    return hdr + mask + bytes(b ^ mask[i % 4] for i, b in enumerate(payload))

res = {}
def idle_tcp():
    s = socket.create_connection((HOST, PORT))
    res['1 idle TCP socket, no handshake'] = '%s after %.1f s' % wait_close(s)[::-1]
def idle_ws():
    s, st = handshake('Tony')
    res['3 handshaken client, silent 40 s'] = '%s after %.1f s' % wait_close(s, 40)[::-1]
ths = [threading.Thread(target=idle_tcp), threading.Thread(target=idle_ws)]
for t in ths: t.start()

s, st = handshake('Bruce'); print('handshake:', st)
s.sendall(frame(b'hello')); time.sleep(0.5); print('small frame -> reply bytes:', len(s.recv(4096)))
s.sendall(frame(b'', declared=100 * 1024))
d, how = wait_close(s, 10)
res['2 frame header declaring 100 KB'] = '%s after %.1f s' % (how, d)
for t in ths: t.join()
for k in sorted(res): print(k, '->', res[k])
