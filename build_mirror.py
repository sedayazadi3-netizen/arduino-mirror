import json, hashlib, os, sys, urllib.request

SRC = "https://downloads.arduino.cc/packages/package_index.json"
REPO = os.environ["GITHUB_REPOSITORY"]
TAG = "arduino-mirror"
BASE = f"https://github.com/{REPO}/releases/download/{TAG}/"
ARCHS = ["avr", "sam", "samd", "mbed", "renesas"]
os.makedirs("files", exist_ok=True)


def matches(arch):
    return any(arch == a or arch.startswith(a + "_") for a in ARCHS)


def vkey(v):
    return [int(x) if x.isdigit() else 0 for x in v.replace("-", ".").split(".")]


def http_get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "arduino-cli/1.0"})
    return urllib.request.urlopen(req, timeout=300)


def download(url, dest, checksum):
    algo, want = checksum.split(":")
    if algo != "SHA-256":
        sys.exit(f"unsupported checksum {algo}")
    h = hashlib.sha256()
    with http_get(url) as r, open(dest, "wb") as f:
        while True:
            chunk = r.read(1 << 20)
            if not chunk:
                break
            h.update(chunk)
            f.write(chunk)
    if h.hexdigest() != want.lower():
        sys.exit(f"checksum mismatch: {dest}")
    print("ok", dest, os.path.getsize(dest) // 1024, "KB", flush=True)


idx = json.loads(http_get(SRC).read())
pkg = next(p for p in idx["packages"] if p["name"] == "arduino")

all_archs = sorted({p["architecture"] for p in pkg["platforms"]})
print("architectures in index:", all_archs)

# latest stable version of each wanted architecture
by_arch = {}
for p in pkg["platforms"]:
    if matches(p["architecture"]):
        by_arch.setdefault(p["architecture"], []).append(p)

plats = []
for arch, items in sorted(by_arch.items()):
    stable = [p for p in items if "-" not in p["version"]] or items
    best = max(stable, key=lambda p: vkey(p["version"]))
    plats.append(best)
    print("selected", arch, best["version"])

if not plats:
    sys.exit("no matching architectures")

# tool dependencies
need, missing = set(), []
for p in plats:
    for d in p.get("toolsDependencies", []):
        if d["packager"] != pkg["name"]:
            missing.append(d)
        else:
            need.add((d["name"], d["version"]))
if missing:
    print("WARNING: dependencies from other packagers (not mirrored):", missing)

tools = [t for t in pkg["tools"] if (t["name"], t["version"]) in need]
found = {(t["name"], t["version"]) for t in tools}
if need - found:
    sys.exit(f"tools missing in index: {need - found}")

seen = {}


def mirror(obj):
    name = obj["archiveFileName"]
    if name in seen:
        if seen[name] != obj["url"]:
            sys.exit(f"name collision: {name}")
    else:
        seen[name] = obj["url"]
        download(obj["url"], os.path.join("files", name), obj["checksum"])
    obj["url"] = BASE + name


for p in plats:
    mirror(p)
for t in tools:
    for s in t["systems"]:
        mirror(s)

pkg["platforms"] = plats
pkg["tools"] = tools
json.dump({"packages": [pkg]}, open("package_index.json", "w"), indent=2)
print("index written:", len(plats), "platforms,", len(tools), "tools")
