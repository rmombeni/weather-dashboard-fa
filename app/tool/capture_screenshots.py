#!/usr/bin/env python3
"""Capture real store screenshots from the Flutter web build.

The script expects `flutter build web` to be served at http://127.0.0.1:8080
and Playwright Chromium to be installed. It writes 1080x2400 PNGs into
`store/screenshots/`.
"""

from __future__ import annotations

import os
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "store" / "screenshots"
URL = os.environ.get("SCREENSHOT_URL", "http://127.0.0.1:8080/")
VIEWPORT = {"width": 360, "height": 800}
NAV_Y = 760
HOME_X, FORECAST_X, CITIES_X = 290, 180, 70
SETTINGS = (33, 33)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    with sync_playwright() as p:
        browser = p.chromium.launch(args=["--no-sandbox"])
        context = browser.new_context(
            viewport=VIEWPORT,
            device_scale_factor=3,
            color_scheme="dark",
            locale="fa-IR",
            timezone_id="Asia/Tehran",
        )
        page = context.new_page()
        page.goto(URL, wait_until="domcontentloaded", timeout=60_000)
        page.wait_for_timeout(20_000)
        print(page.evaluate("({innerWidth, innerHeight, dpr: devicePixelRatio, vv: visualViewport && visualViewport.height, body: document.body.getBoundingClientRect().toJSON()})"))
        page.screenshot(path=str(OUT / "01-home.png"))

        page.mouse.click(FORECAST_X, NAV_Y)
        page.wait_for_timeout(1_500)
        page.screenshot(path=str(OUT / "02-forecast.png"))

        page.mouse.move(180, 420)
        page.mouse.wheel(0, 900)
        page.wait_for_timeout(1_200)
        page.screenshot(path=str(OUT / "03-daily.png"))

        page.mouse.click(CITIES_X, NAV_Y)
        page.wait_for_timeout(1_500)
        page.screenshot(path=str(OUT / "04-cities.png"))

        page.mouse.click(HOME_X, NAV_Y)
        page.wait_for_timeout(1_200)
        page.mouse.click(*SETTINGS)
        page.wait_for_timeout(1_200)
        page.screenshot(path=str(OUT / "05-settings.png"))

        browser.close()

    for shot in sorted(OUT.glob("*.png")):
        print(f"{shot.relative_to(ROOT)} {shot.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
