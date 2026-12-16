"""Run the eval questions against your chat workflow's webhook and print the pass rate.

    python3 eval/run_eval.py https://YOUR_N8N/webhook/CHAT_WEBHOOK_ID/chat [runs]

Get the URL from the Chat Trigger node (make the chat public first). Each case passes when the reply
contains every must_contain string (case insensitive) and none of the must_not_contain strings."""
import json, sys, time, statistics, urllib.request
from pathlib import Path
CASES = json.loads((Path(__file__).parent / "questions.json").read_text())
url = sys.argv[1]; runs = int(sys.argv[2]) if len(sys.argv) > 2 else 1
res, times, fails = [], [], []
for r in range(runs):
    for c in CASES:
        body = json.dumps({"action": "sendMessage", "sessionId": f"eval-{r}-{c['session']}", "chatInput": c["question"]}).encode()
        t = time.time()
        out = json.loads(urllib.request.urlopen(urllib.request.Request(url, data=body, headers={"Content-Type": "application/json"}), timeout=120).read()).get("output", "")
        times.append(time.time() - t)
        ok = all(m.lower() in out.lower() for m in c["must_contain"]) and not any(m in out for m in c["must_not_contain"])
        res.append(ok)
        if not ok: fails.append((r, c["question"], out[:160]))
print(f"PASS {sum(res)}/{len(res)}  median {statistics.median(times):.1f}s  max {max(times):.1f}s")
for f in fails: print("FAIL", f)
