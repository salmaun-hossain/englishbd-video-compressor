"""Capture the Android debug prototype into the design review folders."""

import argparse
import os
from pathlib import Path
import subprocess
import time

ROOT = Path(__file__).resolve().parents[1]
ADB = os.environ.get("ADB", "adb")
PACKAGE = "com.englishbd.videocompressor"
SCREENS = (
    ("home", "01-home-light"),
    ("dark", "02-home-dark"),
    ("selection", "03-video-selection"),
    ("compression", "04-compression-settings"),
    ("advanced", "05-advanced-settings"),
    ("trim", "06-video-trimming"),
    ("batch", "07-batch-compression"),
    ("processing", "08-processing"),
    ("result", "09-compression-result"),
    ("compare", "10-before-after"),
    ("history", "11-history"),
    ("premium", "12-premium-paywall"),
    ("settings", "13-settings"),
    ("error", "14-error-state"),
    ("empty", "15-empty-state"),
)
CONCEPT_SCREENS = {0, 2, 3, 7, 8, 11}


def capture(concept, screen, path):
    subprocess.run(
        [
            ADB, "shell", "am", "start", "-W", "-S", "-n", f"{PACKAGE}/.MainActivity",
            "--es", "preview_route", f"/{concept}/{screen}",
        ],
        check=True,
        capture_output=True,
        timeout=25,
    )
    time.sleep(1.45)
    png = subprocess.check_output([ADB, "exec-out", "screencap", "-p"], timeout=15)
    if not png.startswith(b"\x89PNG\r\n\x1a\n"):
        raise RuntimeError(f"Android did not return a PNG for {screen}")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(png)
    print(path.relative_to(ROOT), flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", type=int, default=1)
    parser.add_argument("--review-only", action="store_true")
    args = parser.parse_args()
    for index, (screen, name) in enumerate(SCREENS):
        path = ROOT / "design" / "review" / f"v{args.version}" / f"{name}.png"
        capture("a", screen, path)
        if not args.review_only and index in CONCEPT_SCREENS:
            copy = ROOT / "design" / "concepts" / "concept-a" / f"{name.replace('-home-light', '-home')}.png"
            copy.parent.mkdir(parents=True, exist_ok=True)
            copy.write_bytes(path.read_bytes())
    if args.review_only:
        return
    for concept in ("b", "c"):
        for index, (screen, name) in enumerate(SCREENS):
            if index in CONCEPT_SCREENS:
                capture(concept, screen, ROOT / "design" / "concepts" / f"concept-{concept}" / f"{name.replace('-home-light', '-home')}.png")


if __name__ == "__main__":
    main()
