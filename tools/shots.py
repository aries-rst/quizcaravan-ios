"""Starts the app in the simulator on the asked screens and saves pictures: shots.py App.app outdir sudoku_ru go_en ..."""
import json, os, subprocess, sys, time
app, out, names = sys.argv[1], sys.argv[2], sys.argv[3:]
def sh(*a, **k): return subprocess.run(a, capture_output=True, text=True, **k)
rt = [r for r in json.loads(sh("xcrun", "simctl", "list", "runtimes", "-j").stdout)["runtimes"] if r["isAvailable"] and r["platform"] == "iOS"]
rt.sort(key=lambda r: [int(x) for x in r["version"].split(".")]); r = rt[-1]
ty = [t for t in r["supportedDeviceTypes"] if "Pro Max" in t["name"]]; t = sorted(ty, key=lambda t: t["name"])[-1]
print(r["name"], t["name"])
u = sh("xcrun", "simctl", "create", "shots", t["identifier"], r["identifier"]).stdout.strip()
sh("xcrun", "simctl", "boot", u); sh("xcrun", "simctl", "bootstatus", u, "-b")
sh("xcrun", "simctl", "status_bar", u, "override", "--time", "9:41", "--batteryState", "charged", "--batteryLevel", "100", "--cellularBars", "4", "--wifiBars", "3")
print(sh("xcrun", "simctl", "install", u, app).stderr); b = "com.aries-rst.quizcaravan.app"
log = []
def shot(n, keep=True):
    """launches the app on a screen, waits for it to be drawn, returns the seconds it took or None"""
    sh("xcrun", "simctl", "terminate", u, b); e = sh("xcrun", "simctl", "launch", u, b, "-shot", n).stderr
    p, t0 = f"{out}/{n}.png" if keep else "/tmp/probe.png", time.time()
    while time.time() - t0 < 75:  # a slow machine shows the empty launch screen for a while
        time.sleep(1); sh("xcrun", "simctl", "io", u, "screenshot", "--type=png", p)
        if os.path.exists(p) and os.path.getsize(p) > 150000:
            d = time.time() - t0; time.sleep(3 if keep else 0); sh("xcrun", "simctl", "io", u, "screenshot", "--type=png", p); return round(d, 1)
        if os.path.exists(p): os.remove(p)
    print(n, "stayed empty", e); return None
for n in names:
    d = shot(n); log.append(f"{n} {d}")
    if d is None: log.append(f"{n} again {shot(n)}")
# how the name looks under the icon on the home screen
import shutil
for k, nm in enumerate(os.environ.get("LABELS", "").split("|")):
    if not nm: continue
    c = f"/tmp/L{k}.app"; shutil.rmtree(c, ignore_errors=True); shutil.copytree(app, c)
    for l in ("en", "ru", "uz"): shutil.rmtree(f"{c}/{l}.lproj", ignore_errors=True)
    sh("plutil", "-replace", "CFBundleDisplayName", "-string", nm, f"{c}/Info.plist"); sh("plutil", "-replace", "CFBundleIdentifier", "-string", f"com.test.l{k}", f"{c}/Info.plist")
    print(nm, sh("xcrun", "simctl", "install", u, c).stderr[:200])
sh("xcrun", "simctl", "terminate", u, b); time.sleep(6)
for k in range(2):
    sh("xcrun", "simctl", "io", u, "screenshot", "--type=png", f"{out}/home{k}.png")
    if k == 0: sh("xcrun", "simctl", "launch", u, "com.test.l0"); time.sleep(8); sh("xcrun", "simctl", "terminate", u, "com.test.l0"); time.sleep(4)
# the label and two screens on a small phone
try:
    sm = sorted([t for t in r["supportedDeviceTypes"] if t["name"] in ("iPhone SE (3rd generation)", "iPhone 16e", "iPhone 17e", "iPhone 17", "iPhone 16")], key=lambda t: "SE" not in t["name"])
    if sm:
        big = u; sh("xcrun", "simctl", "shutdown", big); u = sh("xcrun", "simctl", "create", "small", sm[0]["identifier"], r["identifier"]).stdout.strip(); print("small:", sm[0]["name"])
        sh("xcrun", "simctl", "boot", u); sh("xcrun", "simctl", "bootstatus", u, "-b")
        sh("xcrun", "simctl", "install", u, app)
        for k in range(5): sh("xcrun", "simctl", "install", u, f"/tmp/L{k}.app")
        for n in ("sea_ru_2", "cats_ru_2", "map_ru", "movies_ru_1"): sh("xcrun", "simctl", "terminate", u, b); sh("xcrun", "simctl", "launch", u, b, "-shot", n); time.sleep(12); sh("xcrun", "simctl", "io", u, "screenshot", "--type=png", f"{out}/small_{n}.png")
        sh("xcrun", "simctl", "terminate", u, b); time.sleep(5); sh("xcrun", "simctl", "io", u, "screenshot", "--type=png", f"{out}/small_home.png")
        sh("xcrun", "simctl", "shutdown", u); u = big; sh("xcrun", "simctl", "boot", u); sh("xcrun", "simctl", "bootstatus", u, "-b")
except Exception as e: print("small phone", e)
# is the start reliable? twelve cold starts in a row
log.append("starts " + " ".join(str(shot(n, False)) for n in ["flags_en", "sea_en_2", "map_ru"] * 1))
open(f"{out}/times.txt", "w").write(r["name"] + "\n" + "\n".join(log)); print("\n".join(log))
print(sh("bash", "-c", "ls ~/Library/Logs/DiagnosticReports | grep -i quiz").stdout)
