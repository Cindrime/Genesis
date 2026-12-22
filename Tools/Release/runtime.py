"""Select one installed iOS Simulator version for app and UI checks."""
import json
import os
import sys


def version(runtime):
    return tuple(map(int, runtime["version"].split(".")))


available = sorted(
    (r for r in json.load(sys.stdin)["runtimes"]
     if r["isAvailable"] and "iOS-" in r["identifier"] and version(r)[0] >= 18),
    key=version,
)
if not available:
    sys.exit("No installed iOS runtime >= 18")

print("Installed iOS runtimes:", [r["version"] for r in available], file=sys.stderr)
requested = os.getenv("GENESIS_RUNTIME") or "latest"
if requested in ("earliest", "latest"):
    chosen = available[0 if requested == "earliest" else -1]
else:
    chosen = next((r for r in available if r["version"] == requested), None)
    if not chosen:
        sys.exit("Unavailable iOS runtime " + requested)
print(chosen["identifier"])
