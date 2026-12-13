# Canvas tools

Scripts for turning a design canvas board into a golden PNG. These are the scripts used in the December 12, 2026 session.

- `expand.py <board.dc.html> <out.html>` runs the board's `renderVals()` with node and expands its `{{...}}` values and `<sc-for>` loops into plain HTML.
- `render_board.py <board.dc.html> <out.png> [width] [height]` expands the board and screenshots it at 2x with Playwright. The default size is 390 x 844.

## Workflow for changing a screen

1. Read the board from the canvas artifact with `read_file`, passing `paths` so the files are saved to disk. Always read it fresh, because the owner sometimes edits the canvas by hand.
2. Render the board as it is and compare it pixel by pixel with its golden PNG. They should be identical; stop and investigate if they are not.
3. Edit a copy of the board, render it again, and look at the result.
4. Publish with `publish_files` in `patch` mode, with `base_version` set to the version you read.
5. Write the PNG over the golden file of the same name in `Golden Screens/` (iPhone, iPad and iPhone Duo, each with Light mode and Dark mode; see its README).

Sizes: most boards are 390 x 844. Exceptions are 35 Settings (390 x 1560), 46 iPad (1180 x 820) and the Feel board (1600 x 880).
