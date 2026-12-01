"""Captures the evidence screenshots. Usage: python3 -I tools/capture_screenshots.py <dir-with-base/ and final/> <outdir>"""
import sys, pathlib
from playwright.sync_api import sync_playwright
ws, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]); out.mkdir(parents=True, exist_ok=True)
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"; R = "https://github.com/deadcell111/smart-campus-team-workflow"
with sync_playwright() as p:
    b = p.chromium.launch(executable_path=CHROME, headless=True)
    for v in ("base", "final"):
        pg = b.new_page(viewport={"width": 700, "height": 900}); pg.goto((ws / v / "code-based/index.html").as_uri())
        pg.fill("#start", "11:00"); pg.fill("#duration", "121"); pg.click("button[type=submit]")
        print(v, "->", pg.inner_text("#result").replace("\n", " | ")); pg.screenshot(path=str(out / f"{'before' if v=='base' else 'after'}_121_minutes_message.png"), full_page=True)
    ctx = b.new_context(viewport={"width": 1280, "height": 1000})
    for name, url in [("issues_list_all", R + "/issues?q=is%3Aissue"), ("pr_list_all", R + "/pulls?q=is%3Apr"), ("pr7_conversation", R + "/pull/7"), ("pr12_conversation", R + "/pull/12"), ("pr9_conversation", R + "/pull/9"), ("pr8_conversation", R + "/pull/8"), ("commit_history_main", R + "/commits/main")]:
        pg = ctx.new_page(); pg.goto(url, wait_until="domcontentloaded"); pg.wait_for_timeout(3500); pg.screenshot(path=str(out / f"{name}.png"), full_page=True); print("saved", name, "|", pg.title()[:70]); pg.close()
    b.close()
