#!/usr/bin/env python3
"""检查维基型号列表页是否出现 data/iphones.json 里没有的新 iPhone 型号。"""
import json, re, sys, urllib.request
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
data = json.loads((ROOT / "data/iphones.json").read_text(encoding="utf-8"))
known = {re.sub(r"（.*?）", "", m["name"]).strip().lower() for m in data["models"]}
known |= {"iphone se", "iphone"}
url = "https://en.wikipedia.org/wiki/List_of_iPhone_models"
req = urllib.request.Request(url, headers={"User-Agent": "iphone-history-check/1.0"})
html = urllib.request.urlopen(req, timeout=30).read().decode("utf-8", "ignore")
text = re.sub(r"<[^>]+>", " ", html)
found = set()
for m in re.finditer(r"iPhone\s+(?:\d{1,2}(?:\s?(?:Pro Max|Pro|Plus|mini|e))?(?![A-Za-z])|XS Max|XS|XR|X|Air|Duo|SE)", text):
    found.add(re.sub(r"\s+", " ", m.group(0)).strip())
new = sorted(f for f in found if f.lower() not in known)
print(f"已知型号 {len(data['models'])} 款；页面检出 {len(found)} 个型号名；疑似新机型：{new or '无'}")
if new:
    print("NEW_MODELS=" + ",".join(new))
    sys.exit(2)
