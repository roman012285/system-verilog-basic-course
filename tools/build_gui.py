#!/usr/bin/env python
"""
build_gui.py - graphical front end for build.tcl

Everything the GUI knows about build.tcl is read from build.tcl itself every
time the GUI starts (or when "Rescan" is pressed):

  * flags            - from the `switch -- $arg { ... }` block
                       (a body with `incr i` means the flag takes a value)
  * value defaults   - from the top-level `set <var> "<default>"` lines
  * explanations     - from the header comment block: the flag's own
                       description plus every usage example that uses it
  * required flags   - from the "Missing -<flag>" checks
  * dependencies     - from the `die "-a requires -b"` checks
  * Tcl interpreter  - from the #! line, looked up in the Vivado bin folder

The flags found are compared with the ones seen the last time the GUI opened
(cached in build/.build_gui_cache.json) and the differences are reported.

Usage:  python Tools/build_gui.py   (from anywhere; finds verilog_workspace
        by itself, or set VERILOG_WORKSPACE to point at it)
"""

import json
import os
import queue
import re
import shutil
import subprocess
import sys
import threading
import tkinter as tk
from tkinter import messagebox, ttk

WORKSPACE_NAME = "verilog_workspace"
DEFAULT_WORKSPACE = r"C:\verilog_workspace"


def _is_workspace(d):
    return (os.path.isfile(os.path.join(d, "build.tcl"))
            and os.path.isdir(os.path.join(d, "source")))


def find_workspace():
    """Locate verilog_workspace (build.tcl + source/) wherever this file is.

    Order: $VERILOG_WORKSPACE, then a folder named verilog_workspace above
    this script or the current directory, then any folder above them holding
    build.tcl + source/, then C:\\verilog_workspace.
    """
    env = os.environ.get("VERILOG_WORKSPACE")
    if env and _is_workspace(env):
        return os.path.abspath(env)
    starts = [os.path.dirname(os.path.abspath(__file__)), os.getcwd()]
    chains = []
    for s in starts:
        chain, d = [], s
        while True:
            chain.append(d)
            parent = os.path.dirname(d)
            if parent == d:
                break
            d = parent
        chains.append(chain)
    for chain in chains:              # prefer a folder named verilog_workspace
        for d in chain:
            if os.path.basename(d).lower() == WORKSPACE_NAME and _is_workspace(d):
                return d
    for chain in chains:
        for d in chain:
            if _is_workspace(d):
                return d
    if _is_workspace(DEFAULT_WORKSPACE):
        return DEFAULT_WORKSPACE
    return None


ROOT = find_workspace()
if ROOT is None:
    _r = tk.Tk()
    _r.withdraw()
    messagebox.showerror(
        "build.tcl GUI",
        "Cannot find verilog_workspace (a folder with build.tcl and source/).\n"
        "Put the GUI inside it, or set the VERILOG_WORKSPACE environment "
        "variable.")
    sys.exit(1)
BUILD_TCL = os.path.join(ROOT, "build.tcl")
SOURCE_DIR = os.path.join(ROOT, "source")
VERIF_DIR = os.path.join(ROOT, "verif")
CACHE_FILE = os.path.join(ROOT, "build", ".build_gui_cache.json")
IS_WINDOWS = sys.platform.startswith("win")


# ===========================================================================
# build.tcl parser
# ===========================================================================
class Flag:
    def __init__(self, name):
        self.name = name          # "-part"
        self.aliases = []         # other names on the same switch branch
        self.var = None           # Tcl variable it sets ("part", "do_sim")
        self.takes_value = False
        self.value_hint = ""      # "<part>" from the header comment
        self.default = ""         # default value for value flags
        self.doc = ""             # its own description in the header
        self.examples = []        # [(command, description)]
        self.required = False
        self.requires = []        # flags this one depends on

    def explanation(self):
        parts = []
        head = self.name + (" " + self.value_hint if self.value_hint else "")
        if self.aliases:
            head += "   (alias: " + ", ".join(self.aliases) + ")"
        parts.append(head)
        rules = []
        if self.required:
            rules.append("Required - build.tcl refuses to run without it.")
        for r in self.requires:
            rules.append(f"Requires {r} (selected automatically).")
        if self.takes_value:
            d = f" Default: {self.default}" if self.default else ""
            rules.append(f"Takes a value.{d}")
        if rules:
            parts.append("\n".join(rules))
        if self.doc:
            parts.append(self.doc)
        if self.examples:
            w = max(len(c) for c, _ in self.examples)
            lines = [f"  build.tcl {c.ljust(w)}   {d}".rstrip()
                     for c, d in self.examples]
            parts.append("Examples:\n" + "\n".join(lines))
        if len(parts) == 1:
            parts.append("build.tcl has no description for this flag.")
        return "\n\n".join(parts)


def _brace_block(text, start):
    """Return the contents of the {...} block whose '{' is at text[start]."""
    depth = 0
    for i in range(start, len(text)):
        c = text[i]
        if c == "\\":
            continue
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return text[start + 1:i]
    return text[start + 1:]


def _parse_header(text):
    """Parse the leading comment block into flag docs and usage examples."""
    docs = {}          # flag -> {"hint": str, "text": [lines]}
    usages = []        # [{"cmd": str, "desc": [lines]}]
    last, last_indent = None, 0
    for raw in text.splitlines():
        if not raw.startswith("#"):
            if raw.strip():
                break          # end of the header comment
            continue
        if raw.startswith("#!"):
            continue
        body = raw[1:].rstrip()
        stripped = body.strip()
        indent = len(body) - len(body.lstrip())
        if not stripped or set(stripped) <= set("-="):
            last = None
            continue
        m = re.match(r"build\.tcl\s+(\S.*?)(?:\s{2,}(\S.*))?$", stripped)
        if m:
            last = {"cmd": m.group(1), "desc": [m.group(2) or ""]}
            usages.append(last)
            last_indent = indent
            continue
        m = re.match(r"(-[A-Za-z_]\w*)((?:\s+<[^>]+>)?)(?:\s+(\S.*))?$",
                     stripped)
        if m and indent <= 6:
            last = {"flag": m.group(1), "hint": m.group(2).strip(),
                    "text": [m.group(3) or ""]}
            docs[m.group(1)] = last
            last_indent = indent
            continue
        if last is not None and indent > last_indent:
            (last["text"] if "flag" in last else last["desc"]).append(stripped)
            continue
        last = None
    return docs, usages


def parse_build_tcl(path):
    with open(path, encoding="utf-8", errors="replace") as fh:
        text = fh.read()

    # ---- flags: the switch block ------------------------------------------
    flags = {}
    m = re.search(r"switch\s+--\s+\$\w+\s*\{", text)
    if not m:
        raise ValueError("no `switch -- $arg { ... }` block found")
    block = _brace_block(text, m.end() - 1)
    for line in block.splitlines():
        lm = re.match(r"\s*(-[\w-]*(?:\s+-\s+-[\w-]+)*)\s*\{(.*)\}\s*$", line)
        if not lm:
            continue
        names = [n for n in re.split(r"\s+-\s+", lm.group(1).strip()) if n]
        body = lm.group(2)
        if re.search(r"\busage\b", body) and "set " not in body:
            continue                               # -h / -help
        f = Flag(names[0])
        f.aliases = names[1:]
        f.takes_value = bool(re.search(r"\bincr\s+i\b", body))
        vm = re.search(r"\bset\s+(\w+)", body)
        f.var = vm.group(1) if vm else None
        if f.takes_value and f.var:
            dm = re.search(r'^set\s+%s\s+"?([^"\n]*?)"?\s*$' % re.escape(f.var),
                           text, re.M)
            if dm:
                f.default = dm.group(1)
        flags[f.name] = f

    # ---- explanations: the header comment ---------------------------------
    docs, usages = _parse_header(text)
    for name, f in flags.items():
        d = docs.get(name)
        if d:
            f.value_hint = d["hint"]
            f.doc = " ".join(t for t in d["text"] if t)
        for u in usages:
            if name in u["cmd"].split():
                f.examples.append((u["cmd"], " ".join(t for t in u["desc"] if t)))
        if f.takes_value and not f.value_hint:
            f.value_hint = "<%s>" % (f.var or "value")

    # ---- rules -------------------------------------------------------------
    for name in re.findall(r"Missing\s+(-\w+)", text):
        if name in flags:
            flags[name].required = True
    for a, b in re.findall(r'"(-\w+)\s+requires\s+(-\w+)"', text):
        if a in flags and b in flags and b not in flags[a].requires:
            flags[a].requires.append(b)

    # ---- interpreter / Vivado bin -----------------------------------------
    shebang = text.splitlines()[0] if text.startswith("#!") else ""
    interp = shebang.split()[-1] if shebang else "tclsh"
    vb = re.search(r'set\s+vivado_bin\s+"([^"]+)"', text)
    vivado_bin = vb.group(1) if vb else ""

    return {"flags": list(flags.values()), "interp": interp,
            "vivado_bin": vivado_bin}


def find_interpreter(info):
    name = info["interp"]
    dirs = []
    if os.environ.get("XILINX_VIVADO"):
        dirs.append(os.path.join(os.environ["XILINX_VIVADO"], "bin"))
    if info["vivado_bin"]:
        dirs.append(info["vivado_bin"])
    for d in dirs:
        p = os.path.join(d, name)
        if os.path.isfile(p):
            return os.path.normpath(p)
    return shutil.which(name) or shutil.which("tclsh") or name


# ===========================================================================
# cache (flags seen last time + last selections)
# ===========================================================================
def load_cache():
    try:
        with open(CACHE_FILE, encoding="utf-8") as fh:
            return json.load(fh)
    except (OSError, ValueError):
        return {}


def save_cache(data):
    try:
        os.makedirs(os.path.dirname(CACHE_FILE), exist_ok=True)
        with open(CACHE_FILE, "w", encoding="utf-8") as fh:
            json.dump(data, fh, indent=2)
    except OSError:
        pass


# ===========================================================================
# GUI
# ===========================================================================
ANSI_RE = re.compile(r"\x1b\[([\d;]*)m")
ANSI_TAGS = {"31": "red", "33": "yellow", "32": "green"}


class BuildGui(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("build.tcl GUI")
        self.geometry("1100x760")
        self.minsize(850, 560)

        self.cache = load_cache()
        self.flags = []
        self.flag_vars = {}       # name -> BooleanVar
        self.value_vars = {}      # name -> StringVar
        self.flag_widgets = {}    # name -> checkbutton
        self.dut_flag = None      # the flag that receives the source name
        self.proc = None
        self.out_q = queue.Queue()

        self._build_layout()
        self.rescan(startup=True)
        self.protocol("WM_DELETE_WINDOW", self.on_close)
        self.after(50, self._drain_output)

    # ---- layout -----------------------------------------------------------
    def _build_layout(self):
        top = ttk.PanedWindow(self, orient="horizontal")
        top.pack(fill="both", expand=False, padx=6, pady=(6, 0))

        # source list
        src = ttk.LabelFrame(top, text="Source (source/*.sv)   ✔ = testbench")
        top.add(src, weight=1)
        self.src_list = tk.Listbox(
            src, exportselection=False, height=14,
            font=("Cascadia Mono", 10), activestyle="none",
            background="#ffffff", foreground="#1f2937",
            selectbackground="#2563eb", selectforeground="#ffffff",
            relief="flat", borderwidth=0, highlightthickness=1,
            highlightbackground="#d1d5db", highlightcolor="#2563eb")
        sb = ttk.Scrollbar(src, command=self.src_list.yview)
        self.src_list.config(yscrollcommand=sb.set)
        self.src_list.pack(side="left", fill="both", expand=True, padx=(4, 0),
                           pady=4)
        sb.pack(side="left", fill="y", pady=4)
        self.src_list.bind("<<ListboxSelect>>", lambda e: self.update_cmd())

        # flags
        self.flag_frame = ttk.LabelFrame(top, text="Flags (from build.tcl)")
        top.add(self.flag_frame, weight=1)

        # explanation
        exp = ttk.LabelFrame(top, text="Explanation")
        top.add(exp, weight=2)
        self.exp_text = tk.Text(exp, wrap="word", height=14, width=48,
                                font=("Consolas", 9), relief="flat",
                                background=self.cget("background"))
        self.exp_text.pack(fill="both", expand=True, padx=4, pady=4)
        self.exp_text.tag_config("head", font=("Consolas", 10, "bold"))
        self._show_explanation(None)

        # command line + buttons
        mid = ttk.Frame(self)
        mid.pack(fill="x", padx=6, pady=6)
        self.cmd_var = tk.StringVar()
        ttk.Entry(mid, textvariable=self.cmd_var, state="readonly",
                  font=("Consolas", 10)).pack(side="left", fill="x",
                                              expand=True)
        self.run_btn = ttk.Button(mid, text="Run", command=self.run)
        self.run_btn.pack(side="left", padx=(6, 0))
        self.stop_btn = ttk.Button(mid, text="Stop", command=self.stop,
                                   state="disabled")
        self.stop_btn.pack(side="left", padx=(4, 0))
        ttk.Button(mid, text="Clear", command=self.clear_output).pack(
            side="left", padx=(4, 0))
        ttk.Button(mid, text="Rescan", command=self.rescan).pack(
            side="left", padx=(4, 0))

        # output
        outf = ttk.LabelFrame(self, text="Output")
        outf.pack(fill="both", expand=True, padx=6)
        self.out = tk.Text(outf, wrap="none", font=("Consolas", 9),
                           background="#1e1e1e", foreground="#d4d4d4",
                           insertbackground="#d4d4d4", state="disabled")
        ys = ttk.Scrollbar(outf, command=self.out.yview)
        xs = ttk.Scrollbar(outf, orient="horizontal", command=self.out.xview)
        self.out.config(yscrollcommand=ys.set, xscrollcommand=xs.set)
        ys.pack(side="right", fill="y")
        xs.pack(side="bottom", fill="x")
        self.out.pack(fill="both", expand=True)
        self.out.tag_config("red", foreground="#f44747")
        self.out.tag_config("yellow", foreground="#e5c07b")
        self.out.tag_config("green", foreground="#6a9955")
        self.out.tag_config("info", foreground="#569cd6")

        self.status = tk.StringVar()
        ttk.Label(self, textvariable=self.status, anchor="w",
                  relief="sunken").pack(fill="x", side="bottom")

    # ---- scanning ---------------------------------------------------------
    def rescan(self, startup=False):
        if self.flags and not startup:
            self._remember_selection()
        try:
            info = parse_build_tcl(BUILD_TCL)
        except (OSError, ValueError) as e:
            messagebox.showerror("build.tcl", f"Cannot read {BUILD_TCL}:\n{e}")
            return
        self.info = info
        self.interp = find_interpreter(info)
        self.flags = info["flags"]
        self.dut_flag = next((f for f in self.flags if f.var == "dut"), None)

        # what changed since the last time the GUI saw build.tcl?
        names = [f.name for f in self.flags]
        old = self.cache.get("flags")
        if old is None:
            change = f"first scan: {len(names)} flags"
        else:
            added = [n for n in names if n not in old]
            removed = [n for n in old if n not in names]
            bits = []
            if added:
                bits.append("new: " + " ".join(added))
            if removed:
                bits.append("removed: " + " ".join(removed))
            change = "; ".join(bits) if bits else "no flag changes"
            if bits and startup:
                self.after(200, lambda: messagebox.showinfo(
                    "build.tcl updated",
                    "build.tcl changed since the last time:\n\n"
                    + "\n".join(bits)))
        self.cache["flags"] = names
        save_cache(self.cache)

        self._fill_sources()
        self._fill_flags()
        self.status.set(f"build.tcl scanned - {len(names)} flags ({change})."
                        f"   Interpreter: {self.interp}")
        self.update_cmd()

    def _fill_sources(self):
        cur = self._selected_dut() or self.cache.get("dut")
        self.src_list.delete(0, "end")
        self.sources = []
        if os.path.isdir(SOURCE_DIR):
            for fn in os.listdir(SOURCE_DIR):
                path = os.path.join(SOURCE_DIR, fn)
                if os.path.isfile(path) and fn.lower().endswith(".sv"):
                    self.sources.append(fn[:-3])
                elif os.path.isdir(path):
                    # DUTs in a sub-folder: source/<dir>/<dut>.sv
                    for sub in os.listdir(path):
                        if sub.lower().endswith(".sv"):
                            self.sources.append(sub[:-3])
            self.sources = sorted(set(self.sources), key=str.lower)
        tb_names = set()
        if os.path.isdir(VERIF_DIR):
            for fn in os.listdir(VERIF_DIR):
                path = os.path.join(VERIF_DIR, fn)
                names = os.listdir(path) if os.path.isdir(path) else [fn]
                tb_names.update(n for n in names if n.endswith("_tb.sv"))
        for i, name in enumerate(self.sources):
            has_tb = name + "_tb.sv" in tb_names
            self.src_list.insert("end",
                                 f" {name:<20} {'✔' if has_tb else ' '}")
            self.src_list.itemconfig(
                i, background="#ffffff" if i % 2 == 0 else "#f3f4f6")
        if cur in self.sources:
            i = self.sources.index(cur)
            self.src_list.selection_set(i)
            self.src_list.see(i)

    def _fill_flags(self):
        for w in self.flag_frame.winfo_children():
            w.destroy()
        saved = self.cache.get("checked", {})
        saved_vals = self.cache.get("values", {})
        self.flag_vars, self.value_vars, self.flag_widgets = {}, {}, {}
        for r, f in enumerate(self.flags, start=1):
            v = tk.BooleanVar(value=f.required or saved.get(f.name, False))
            self.flag_vars[f.name] = v
            if f is self.dut_flag:
                v.set(True)
                cb = ttk.Checkbutton(self.flag_frame, text=f.name, variable=v,
                                     state="disabled")
                ttk.Label(self.flag_frame, text="= selected source",
                          foreground="#666666").grid(row=r, column=1,
                                                     sticky="w")
            else:
                cb = ttk.Checkbutton(self.flag_frame, text=f.name, variable=v,
                                     command=lambda n=f.name: self._toggled(n))
                if f.required:
                    cb.state(["disabled"])
                if f.takes_value:
                    sv = tk.StringVar(value=saved_vals.get(f.name, f.default))
                    sv.trace_add("write", lambda *a: self.update_cmd())
                    self.value_vars[f.name] = sv
                    ttk.Entry(self.flag_frame, textvariable=sv, width=18).grid(
                        row=r, column=1, sticky="w")
            cb.grid(row=r, column=0, sticky="w", padx=4, pady=1)
            self.flag_widgets[f.name] = cb
            ttk.Button(self.flag_frame, text="?", width=2,
                       command=lambda fl=f: self._show_explanation(fl)).grid(
                row=r, column=2, sticky="w", padx=4)
        # make dependencies consistent with what was restored
        for f in self.flags:
            if self.flag_vars[f.name].get():
                self._toggled(f.name, update=False)

    # ---- flags ------------------------------------------------------------
    def _toggled(self, name, update=True):
        by = {f.name: f for f in self.flags}
        if self.flag_vars[name].get():
            for dep in by[name].requires:          # turn on what it needs
                if not self.flag_vars[dep].get():
                    self.flag_vars[dep].set(True)
                    self._toggled(dep, update=False)
        else:
            for f in self.flags:                   # turn off what needs it
                if name in f.requires and self.flag_vars[f.name].get():
                    self.flag_vars[f.name].set(False)
                    self._toggled(f.name, update=False)
        if update:
            self.update_cmd()

    def _show_explanation(self, flag):
        t = self.exp_text
        t.config(state="normal")
        t.delete("1.0", "end")
        if flag is None:
            t.insert("end", "Click a  ?  button next to a flag to see "
                            "its explanation.")
        else:
            text = flag.explanation()
            head, _, rest = text.partition("\n\n")
            t.insert("end", head + "\n\n", "head")
            t.insert("end", rest)
        t.config(state="disabled")

    # ---- command ----------------------------------------------------------
    def _selected_dut(self):
        sel = self.src_list.curselection() if hasattr(self, "src_list") else ()
        return self.sources[sel[0]] if sel else None

    def build_args(self):
        dut = self._selected_dut()
        args = []
        for f in self.flags:
            if not self.flag_vars[f.name].get():
                continue
            if f is self.dut_flag:
                args += [f.name, dut or "<select a source>"]
            elif f.takes_value:
                val = self.value_vars[f.name].get().strip()
                if val:
                    args += [f.name, val]
            else:
                args.append(f.name)
        return args

    def update_cmd(self):
        args = self.build_args()
        self.cmd_var.set(subprocess.list2cmdline(
            [os.path.basename(self.interp), "build.tcl"] + args))

    def _remember_selection(self):
        self.cache["dut"] = self._selected_dut()
        self.cache["checked"] = {n: v.get() for n, v in self.flag_vars.items()}
        self.cache["values"] = {n: v.get() for n, v in self.value_vars.items()}

    # ---- running ----------------------------------------------------------
    def run(self):
        if self.proc:
            return
        if self.dut_flag and not self._selected_dut():
            messagebox.showwarning("Run", "Select a source file first.")
            return
        for f in self.flags:
            if f.takes_value and self.flag_vars[f.name].get() \
                    and f is not self.dut_flag \
                    and not self.value_vars[f.name].get().strip():
                messagebox.showwarning("Run", f"{f.name} needs a value.")
                return
        self._remember_selection()
        save_cache(self.cache)
        cmd = [self.interp, BUILD_TCL] + self.build_args()
        self._write(f"\n$ {self.cmd_var.get()}\n", "info")
        kw = {}
        if IS_WINDOWS:
            kw["creationflags"] = subprocess.CREATE_NO_WINDOW
        try:
            self.proc = subprocess.Popen(
                cmd, cwd=ROOT, stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, **kw)
        except OSError as e:
            self._write(f"Cannot start {self.interp}: {e}\n", "red")
            self.proc = None
            return
        self.run_btn.config(state="disabled")
        self.stop_btn.config(state="normal")
        threading.Thread(target=self._reader, args=(self.proc,),
                         daemon=True).start()

    def _reader(self, proc):
        for raw in iter(proc.stdout.readline, b""):
            self.out_q.put(raw.decode("utf-8", errors="replace")
                           .replace("\r\n", "\n"))
        proc.wait()
        self.out_q.put(("done", proc.returncode))

    def stop(self):
        if not self.proc:
            return
        if IS_WINDOWS:   # kill the whole tree (cmd /c -> vivado tools)
            subprocess.call(["taskkill", "/PID", str(self.proc.pid), "/T",
                             "/F"], stdout=subprocess.DEVNULL,
                            stderr=subprocess.DEVNULL,
                            creationflags=subprocess.CREATE_NO_WINDOW)
        else:
            self.proc.terminate()
        self._write("\n[stopped by user]\n", "yellow")

    def _drain_output(self):
        try:
            while True:
                item = self.out_q.get_nowait()
                if isinstance(item, tuple):
                    rc = item[1]
                    self._write(f"[exit code {rc}]\n",
                                "green" if rc == 0 else "red")
                    self.proc = None
                    self.run_btn.config(state="normal")
                    self.stop_btn.config(state="disabled")
                else:
                    self._write_ansi(item)
        except queue.Empty:
            pass
        self.after(50, self._drain_output)

    # ---- output -----------------------------------------------------------
    def _write(self, text, tag=None):
        self.out.config(state="normal")
        self.out.insert("end", text, tag)
        self.out.see("end")
        self.out.config(state="disabled")

    def _write_ansi(self, line):
        tag, pos = None, 0
        for m in ANSI_RE.finditer(line):
            if m.start() > pos:
                self._write(line[pos:m.start()], tag)
            codes = m.group(1).split(";")
            tag = next((ANSI_TAGS[c] for c in codes if c in ANSI_TAGS), None)
            pos = m.end()
        if pos < len(line):
            self._write(line[pos:], tag)

    def clear_output(self):
        self.out.config(state="normal")
        self.out.delete("1.0", "end")
        self.out.config(state="disabled")

    def on_close(self):
        if self.proc and not messagebox.askyesno(
                "Quit", "A build is still running. Stop it and quit?"):
            return
        self.stop()
        self._remember_selection()
        save_cache(self.cache)
        self.destroy()


if __name__ == "__main__":
    BuildGui().mainloop()
