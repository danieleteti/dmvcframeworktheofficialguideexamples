"""Talks to Ch30MCPServer over stdio, the way an MCP client does.

Starts bin/Ch30MCPServer.exe with no arguments (stdio is the default of the
"MCP Server" preset), from another working directory, writes one JSON-RPC
message per line on its stdin and reads one answer per line from its stdout.

    python stdio_client.py
"""
import json
import os
import subprocess
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
EXE = os.path.join(HERE, "bin", "Ch30MCPServer.exe")

proc = subprocess.Popen([EXE], cwd=tempfile.gettempdir(),
                        stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
next_id = 0

def send(method, params=None, notify=False):
    global next_id
    msg = {"jsonrpc": "2.0", "method": method}
    if not notify:
        next_id += 1
        msg["id"] = next_id
    if params is not None:
        msg["params"] = params
    line = json.dumps(msg, ensure_ascii=False)
    print(">>", line)
    proc.stdin.write((line + "\n").encode("utf-8"))
    proc.stdin.flush()
    if notify:
        return None
    answer = proc.stdout.readline().decode("utf-8").rstrip("\n")
    print("<<", answer)
    return json.loads(answer)

try:
    send("initialize", {"protocolVersion": "2025-03-26", "capabilities": {},
                        "clientInfo": {"name": "stdio_client.py", "version": "1"}})
    send("notifications/initialized", notify=True)
    tools = send("tools/list")["result"]["tools"]
    assert [t["name"] for t in tools] == ["hello", "search_books", "whoami"], tools
    found = send("tools/call", {"name": "search_books", "arguments": {"text": "Twain"}})
    assert "Huckleberry Finn" in found["result"]["content"][0]["text"], found
    who = send("tools/call", {"name": "whoami", "arguments": {}})
    assert who["result"]["content"][0]["text"].startswith("stdio"), who
finally:
    proc.stdin.close()
    try:
        code = proc.wait(timeout=15)
    except subprocess.TimeoutExpired:
        proc.kill()
        code = proc.wait()
    rest = proc.stdout.read()
    err = proc.stderr.read().decode("utf-8", "replace")
    print("exit code:", code)
    print("stdout after the last answer:", repr(rest))
    print("stderr:", err.strip())
assert code == 0 and rest == b""
