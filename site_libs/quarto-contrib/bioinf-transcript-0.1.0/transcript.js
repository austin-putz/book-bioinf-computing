// transcript.js: turns ```{.bash .transcript} blocks into command + output
// pairs (STYLE-GUIDE §6, "Commands and their output"). Loaded by
// transcript.lua. Styles are in bioinf-rules.scss (.bioinf-transcript).
//
// In the source, every line of a command starts with a prompt and a space:
//   bash    "$ " first line, "> " continuation lines
//   R       "> " first line, "+ " continuation lines
//   Python  ">>> " first line, "... " continuation lines
// Every other line is output, shown as printed. A `prompt=` attribute
// overrides the first-line prompt.
//
// A prompt line holding only a comment ("$ # -n: names only") is an
// explanation row: shown without its prompt and without a copy button,
// right above the command it explains. Copy all keeps it (it is a
// comment in bash, R and Python), so a pasted script keeps its notes.
(function () {
  "use strict";

  const PROMPTS = {
    bash: ["$", ">"], sh: ["$", ">"], shell: ["$", ">"],
    r: [">", "+"],
    python: [">>>", "..."],
  };

  // Remove the first n characters of an element's text, across the
  // highlighter's token spans, keeping the spans (and so the colors).
  function stripStart(el, n) {
    const walk = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    let node;
    while (n > 0 && (node = walk.nextNode())) {
      const k = Math.min(n, node.data.length);
      node.data = node.data.slice(k);
      n -= k;
    }
  }

  function copy(text, btn) {
    const done = () => {
      const icon = btn.querySelector("i");
      icon.className = "bi bi-check2";
      btn.classList.add("bioinf-copied");
      setTimeout(() => {
        icon.className = "bi bi-clipboard";
        btn.classList.remove("bioinf-copied");
      }, 1200);
    };
    if (navigator.clipboard && window.isSecureContext) {
      navigator.clipboard.writeText(text).then(done);
    } else {
      const ta = document.createElement("textarea");
      ta.value = text;
      document.body.appendChild(ta);
      ta.select();
      document.execCommand("copy");
      ta.remove();
      done();
    }
  }

  function button(cls, title, label) {
    const b = document.createElement("button");
    b.type = "button";
    b.className = cls;
    b.title = title;
    b.setAttribute("aria-label", title);
    b.innerHTML = '<i class="bi bi-clipboard"></i>' + (label ? " " + label : "");
    return b;
  }

  function promptsFor(pre) {
    const lang = Object.keys(PROMPTS).find((l) => pre.classList.contains(l)) || "bash";
    const [first, cont] = PROMPTS[lang];
    const holder = pre.closest("[data-prompt]");
    return [(holder && holder.dataset.prompt) || first, cont];
  }

  function build(pre) {
    const code = pre.querySelector("code");
    if (!code) return;
    const [first, cont] = promptsFor(pre);
    // Highlighted blocks have one span per line; plain ones only text.
    let lines = [...code.children].filter((c) => c.tagName === "SPAN");
    if (!lines.length) {
      lines = code.textContent.replace(/\n$/, "").split("\n").map((t) => {
        const s = document.createElement("span");
        s.textContent = t;
        return s;
      });
    }

    const commands = [];
    let cmd = null; // the command being built: {row, text}
    let out = null; // the current output box
    code.textContent = "";

    const startsWith = (text, p) => text === p || text.startsWith(p + " ");

    lines.forEach((line) => {
      const text = line.textContent;
      let prompt = null;
      if (startsWith(text, first)) prompt = first;
      else if (cmd && !out && startsWith(text, cont)) prompt = cont;

      if (prompt) {
        const body = text.slice(prompt.length + 1);
        stripStart(line, Math.min(text.length, prompt.length + 1));
        const p = document.createElement("span");
        p.className = "bioinf-prompt";
        p.textContent = prompt + " ";
        // One block per source line, with a hanging indent, so a command
        // that wraps on a narrow screen continues under the command, not
        // under the prompt.
        const ln = document.createElement("span");
        ln.className = "bioinf-line";
        const w = prompt.length + 1;
        ln.style.paddingLeft = w + "ch";
        ln.style.textIndent = -w + "ch";
        ln.append(p, line);
        if (prompt === first && body.trim().startsWith("#")) {
          out = null;
          cmd = null;
          const row = document.createElement("span");
          row.className = "bioinf-cmd bioinf-comment";
          row.append(ln);
          commands.push({ text: body });
          code.append(row);
        } else if (prompt === first) {
          out = null;
          cmd = { row: document.createElement("span"), text: body };
          cmd.row.className = "bioinf-cmd";
          commands.push(cmd);
          const b = button("bioinf-copy-line", "Copy this command");
          const mine = cmd;
          b.addEventListener("click", () => copy(mine.text + "\n", b));
          cmd.row.append(ln, b);
          code.append(cmd.row);
        } else {
          cmd.text += "\n" + body;
          cmd.row.insertBefore(ln, cmd.row.lastChild);
        }
      } else {
        if (!out) {
          out = document.createElement("span");
          out.className = "bioinf-out";
          code.append(out);
        } else {
          out.append("\n");
        }
        out.append(text);
      }
    });

    // Replace Quarto's copy button (it would copy prompts and output).
    const scaffold = pre.closest(".code-copy-outer-scaffold");
    if (scaffold) scaffold.querySelectorAll(".code-copy-button").forEach((b) => b.remove());

    // Copy all: in the title bar, so it never covers a line's own button.
    const all = button("bioinf-copy-all", "Copy all commands (no prompts, no output)", "Copy all");
    all.addEventListener("click", () => copy(commands.map((c) => c.text).join("\n") + "\n", all));
    const bar = pre.closest(".code-with-filename");
    const title = bar && bar.querySelector(".code-with-filename-file");
    if (title) {
      title.classList.add("bioinf-transcript-bar");
      title.append(all);
    } else {
      pre.classList.add("bioinf-transcript-untitled");
      pre.append(all);
    }
    pre.classList.add("bioinf-transcript");
  }

  function init() {
    document.querySelectorAll("pre.transcript").forEach(build);
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init);
  else init();
})();
