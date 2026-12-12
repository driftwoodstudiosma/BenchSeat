"""Render one canvas board (.dc.html) to a 2x PNG, the same way the golden screens were made.

Usage: python3 render_board.py <board.dc.html> <out.png> [width] [height]
Default size 390 x 844 (an iPhone screen). Use 1180 x 820 for the iPad board, 1600 x 880 for the Feel board,
390 x 1560 for 35 Settings (full scroll). The PNG is width*2 by height*2.
Needs: python3, node (for the board's renderVals), and Playwright with Chromium
(pip install playwright && playwright install chromium).
"""
import os, subprocess, sys, tempfile
from playwright.sync_api import sync_playwright

board, out = sys.argv[1], sys.argv[2]
w = int(sys.argv[3]) if len(sys.argv) > 3 else 390
h = int(sys.argv[4]) if len(sys.argv) > 4 else 844
here = os.path.dirname(os.path.abspath(__file__))
tmp = os.path.join(tempfile.gettempdir(), "board_expanded.html")
subprocess.run([sys.executable, os.path.join(here, "expand.py"), board, tmp], check=True)
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": w, "height": h}, device_scale_factor=2)
    pg.goto("file://" + tmp)
    pg.wait_for_timeout(200)
    pg.screenshot(path=out)
    b.close()
