-- transcript.lua ----------------------------------------------------------
-- Transcript boxes: several commands that belong together, each followed by
-- its own output, in one box that looks like the terminal (STYLE-GUIDE §6,
-- "Commands and their output"). Written as
--
--   ```{.bash .transcript filename="Terminal (laptop)"}
--   $ command one
--   output of one
--   $ command two
--   ```
--
-- This filter only loads transcript.js on pages that have such a box. The
-- script does the rest in the browser: commands keep their colors, each
-- run of output goes in an output box, and the copy buttons copy commands
-- only (no prompts, no output). Without JavaScript the box still reads as a
-- plain terminal session.

local added = false

function CodeBlock(el)
  if not added and el.classes:includes("transcript") and quarto.doc.is_format("html") then
    quarto.doc.add_html_dependency({
      name = "bioinf-transcript",
      version = "0.1.0",
      scripts = { "transcript.js" },
    })
    added = true
  end
end
