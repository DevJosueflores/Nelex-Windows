# -*- coding: utf-8 -*-
"""
Nelex Windows — instalador com interface gráfica.

O que este programa faz (sem comando digitado):
  1. Você escolhe a ISO OFICIAL do Windows 11 (baixada em
     microsoft.com/software-download/windows11).
  2. Escolhe o nível de limpeza (Safe / Optional / Aggressive).
  3. Clica em "Criar ISO do Nelex Windows".
  4. O programa executa o script Build-NelexWindows.ps1 (que acompanha o
     instalador) como administrador e gera NelexWindows.iso.

Depois, na mesma janela, há botões para as etapas pós-instalação:
  - "Limpar o Windows atual" (Debloat-Nelex.ps1, no PC já instalado)
  - "Instalar suporte a Android" (Install-Android.ps1, BlueStacks)
  - "Verificar o sistema" (Test-Nelex.ps1)

Requisitos no PC com Windows 10/11:
  - Executar como ADMINISTRADOR (o .exe já pede elevação sozinho).
  - Windows ADK instalado (para o oscdimg.exe, que gera a ISO final).
    Sem ele, o script deixa os arquivos prontos e avisa.
  - A ISO oficial do Windows 11 26H2 e a sua chave do Windows Pro.

O programa NÃO baixa, NÃO distribui e NÃO inclui nenhuma cópia do Windows.
A ativação é feita com a chave do próprio usuário, depois da instalação.
"""
import os
import queue
import subprocess
import sys
import threading
import tkinter as tk
from tkinter import filedialog, messagebox, scrolledtext, ttk

APP_NAME = "Nelex Windows"
APP_VERSION = "1.0.0"

# Cores do tema Orion (escuro, destaque azul-violeta)
BG = "#0B1020"
PANEL = "#141B33"
PANEL2 = "#1B2440"
FG = "#E8ECF5"
MUTED = "#9AA5C0"
ACCENT = "#5B5BD6"
ACCENT_HOVER = "#6E6EE0"
GREEN = "#2ECC71"
AMBER = "#F5A623"
RED = "#E5484D"
BORDER = "#2A3555"

TIER_INFO = {
    "Safe": (
        "Recomendado. Remove só o bloat (Cortana, apps de notícias, jogos, "
        "apps pré-instalados). Mantém Windows Update, Defender e Store."
    ),
    "Optional": (
        "Remove mais apps e recursos opcionais. Ainda mantém Update e "
        "Defender. Use se souber o que está removendo."
    ),
    "Aggressive": (
        "ATENÇÃO: remove Microsoft Store, Edge, Defender e Windows Update. "
        "O PC fica sem antivírus e sem atualizações. SOMENTE numa máquina "
        "virtual de laboratório, nunca no PC principal."
    ),
}


def resource_path(relative):
    """Caminho de um arquivo empacotado (PyInstaller) ou em desenvolvimento."""
    base = getattr(sys, "_MEIPASS", os.path.dirname(os.path.abspath(__file__)))
    return os.path.join(base, relative)


def scripts_dir():
    """Pasta com os scripts .ps1 (empacotados ou ao lado do .py)."""
    bundled = resource_path("scripts")
    if os.path.isdir(bundled):
        return bundled
    here = os.path.dirname(os.path.abspath(__file__))
    parent = os.path.join(here, "..", "scripts")
    if os.path.isdir(parent):
        return os.path.normpath(parent)
    return bundled


def is_admin():
    """True se o processo está rodando como administrador (Windows)."""
    try:
        import ctypes
        return bool(ctypes.windll.shell32.IsUserAnAdmin())
    except Exception:
        return False


class NelexApp(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title(f"{APP_NAME} {APP_VERSION} — Criador de ISO")
        self.geometry("860x680")
        self.minsize(760, 600)
        self.configure(bg=BG)
        try:
            self.iconbitmap(resource_path("icon.ico"))
        except Exception:
            pass

        self.iso_path = tk.StringVar()
        self.output_iso = tk.StringVar(
            value=os.path.join(os.path.expanduser("~"), "NelexBuild",
                               "NelexWindows.iso"))
        self.tier = tk.StringVar(value="Safe")
        self.edition = tk.StringVar(value="Pro")
        self.android_method = tk.StringVar(value="BlueStacks")
        self.running = False
        self.log_queue = queue.Queue()
        self.proc = None

        self._build_style()
        self._build_ui()
        self.after(100, self._drain_log)

        if os.name == "nt" and not is_admin():
            self.log("AVISO: este programa NÃO está rodando como administrador.\n"
                     "Os scripts exigem elevação. Feche e execute o .exe como\n"
                     "administrador (botão direito > Executar como administrador),\n"
                     "ou aceite o pedido de elevação ao abrir o instalador.\n",
                     "warn")

    # ------------------------------------------------------------------ UI
    def _build_style(self):
        style = ttk.Style(self)
        style.theme_use("clam")
        style.configure("TFrame", background=BG)
        style.configure("TLabel", background=BG, foreground=FG,
                        font=("Segoe UI", 10))
        style.configure("Muted.TLabel", background=BG, foreground=MUTED,
                        font=("Segoe UI", 9))
        style.configure("Title.TLabel", background=BG, foreground=FG,
                        font=("Segoe UI", 18, "bold"))
        style.configure("Section.TLabel", background=BG, foreground=ACCENT,
                        font=("Segoe UI", 11, "bold"))
        style.configure("TEntry", fieldbackground=PANEL2, foreground=FG,
                        bordercolor=BORDER, insertcolor=FG)
        style.configure("TCombobox", fieldbackground=PANEL2, foreground=FG,
                        bordercolor=BORDER)
        style.configure("TRadiobutton", background=BG, foreground=FG,
                        font=("Segoe UI", 10))
        style.map("TRadiobutton", background=[("active", BG)])
        style.configure("Accent.TButton", background=ACCENT, foreground="white",
                        font=("Segoe UI", 11, "bold"), borderwidth=0,
                        padding=10)
        style.map("Accent.TButton",
                  background=[("active", ACCENT_HOVER), ("disabled", "#3A3F66")])
        style.configure("Ghost.TButton", background=PANEL2, foreground=FG,
                        font=("Segoe UI", 10), borderwidth=1, padding=8)
        style.map("Ghost.TButton", background=[("active", "#252F52")])
        style.configure("Horizontal.TProgressbar", background=ACCENT,
                        troughcolor=PANEL2, borderwidth=0)

    def _build_ui(self):
        root = ttk.Frame(self, padding=18)
        root.pack(fill="both", expand=True)

        header = ttk.Frame(root)
        header.pack(fill="x")
        ttk.Label(header, text="Nelex Windows", style="Title.TLabel").pack(
            side="left")
        ttk.Label(header, text="  v" + APP_VERSION,
                  style="Muted.TLabel").pack(side="left", pady=(10, 0))
        ttk.Label(
            root,
            text="Crie sua ISO otimizada do Windows 11 Pro (tema Orion) a partir "
                 "da ISO oficial da Microsoft. Sem comando digitado: escolha a "
                 "ISO, o nível de limpeza e clique em criar.",
            style="Muted.TLabel", wraplength=800).pack(fill="x", pady=(4, 12))

        # ---- Passo 1: ISO -------------------------------------------------
        ttk.Label(root, text="1 — ISO oficial do Windows 11",
                  style="Section.TLabel").pack(anchor="w")
        row = ttk.Frame(root)
        row.pack(fill="x", pady=6)
        ttk.Entry(row, textvariable=self.iso_path).pack(
            side="left", fill="x", expand=True)
        ttk.Button(row, text="Procurar ISO…", style="Ghost.TButton",
                   command=self._pick_iso).pack(side="left", padx=(8, 0))
        ttk.Label(
            root,
            text="Baixe a ISO oficial em microsoft.com/software-download/windows11 "
                 "(Windows 11 26H2, pt-BR, x64, ~6,9 GB). O programa não baixa "
                 "nem distribui Windows.",
            style="Muted.TLabel", wraplength=800).pack(anchor="w")

        # ---- Passo 2: opções ----------------------------------------------
        ttk.Label(root, text="2 — Nível de limpeza",
                  style="Section.TLabel").pack(anchor="w", pady=(12, 4))
        tiers = ttk.Frame(root)
        tiers.pack(fill="x")
        for name in ("Safe", "Optional", "Aggressive"):
            ttk.Radiobutton(tiers, text=name, variable=self.tier, value=name,
                            command=self._tier_changed).pack(side="left",
                                                            padx=(0, 18))
        self.tier_desc = ttk.Label(root, text=TIER_INFO["Safe"],
                                   style="Muted.TLabel", wraplength=800)
        self.tier_desc.pack(anchor="w", pady=(4, 0))
        self.aggressive_box = ttk.Frame(root)
        ttk.Label(self.aggressive_box,
                  text="Para o nível Aggressive, digite EXATAMENTE "
                       "EU ENTENDO O RISCO para confirmar:",
                  foreground=RED, background=BG,
                  font=("Segoe UI", 10, "bold")).pack(anchor="w")
        self.aggressive_confirm = tk.StringVar()
        ttk.Entry(self.aggressive_box,
                  textvariable=self.aggressive_confirm).pack(fill="x", pady=4)

        opts = ttk.Frame(root)
        opts.pack(fill="x", pady=(10, 0))
        ttk.Label(opts, text="Edição:").pack(side="left")
        ttk.Entry(opts, textvariable=self.edition, width=12).pack(
            side="left", padx=(6, 24))
        ttk.Label(opts, text="Salvar ISO criada em:").pack(side="left")
        ttk.Entry(opts, textvariable=self.output_iso).pack(
            side="left", fill="x", expand=True, padx=(6, 0))
        ttk.Button(opts, text="…", style="Ghost.TButton",
                   command=self._pick_output).pack(side="left", padx=(6, 0))

        # ---- Passo 3: criar ------------------------------------------------
        self.build_btn = ttk.Button(
            root, text="▶  Criar ISO do Nelex Windows",
            style="Accent.TButton", command=self._start_build)
        self.build_btn.pack(fill="x", pady=(14, 6))
        self.progress = ttk.Progressbar(root, mode="indeterminate")
        self.progress.pack(fill="x")
        self.status = ttk.Label(root, text="Pronto.", style="Muted.TLabel")
        self.status.pack(anchor="w", pady=(4, 0))

        # ---- Pós-instalação ------------------------------------------------
        ttk.Label(root, text="Depois de instalar o Nelex Windows",
                  style="Section.TLabel").pack(anchor="w", pady=(14, 6))
        post = ttk.Frame(root)
        post.pack(fill="x")
        ttk.Button(post, text="Limpar o Windows atual",
                   style="Ghost.TButton",
                   command=self._start_debloat).pack(side="left", padx=(0, 8))
        ttk.Button(post, text="Instalar suporte a Android (BlueStacks)",
                   style="Ghost.TButton",
                   command=self._start_android).pack(side="left", padx=(0, 8))
        ttk.Button(post, text="Verificar o sistema", style="Ghost.TButton",
                   command=self._start_test).pack(side="left")
        ttk.Label(
            root,
            text="Esses botões rodam no Windows já instalado (como "
                 "administrador). O suporte a APK usa o BlueStacks por padrão; "
                 "o WSA foi encerrado pela Microsoft em 2025.",
            style="Muted.TLabel", wraplength=800).pack(anchor="w", pady=(6, 0))

        # ---- Log ------------------------------------------------------------
        ttk.Label(root, text="Registro (log)", style="Section.TLabel").pack(
            anchor="w", pady=(10, 4))
        self.log_box = scrolledtext.ScrolledText(
            root, height=11, bg=PANEL, fg=FG, insertbackground=FG,
            font=("Consolas", 9), relief="flat", state="disabled")
        self.log_box.pack(fill="both", expand=True)
        self.log_box.tag_config("warn", foreground=AMBER)
        self.log_box.tag_config("err", foreground=RED)
        self.log_box.tag_config("ok", foreground=GREEN)

    # ------------------------------------------------------------------ log
    def log(self, text, tag=None):
        self.log_queue.put((text, tag))

    def _drain_log(self):
        try:
            while True:
                text, tag = self.log_queue.get_nowait()
                self.log_box.configure(state="normal")
                self.log_box.insert("end", text, tag)
                self.log_box.see("end")
                self.log_box.configure(state="disabled")
        except queue.Empty:
            pass
        self.after(100, self._drain_log)

    def _set_status(self, text):
        self.status.configure(text=text)

    # ------------------------------------------------------------- handlers
    def _pick_iso(self):
        path = filedialog.askopenfilename(
            title="Escolha a ISO oficial do Windows 11",
            filetypes=[("Imagem ISO", "*.iso"), ("Todos os arquivos", "*.*")])
        if path:
            self.iso_path.set(path)

    def _pick_output(self):
        path = filedialog.asksaveasfilename(
            title="Salvar a ISO do Nelex Windows como",
            defaultextension=".iso",
            initialfile="NelexWindows.iso",
            filetypes=[("Imagem ISO", "*.iso")])
        if path:
            self.output_iso.set(path)

    def _tier_changed(self):
        tier = self.tier.get()
        self.tier_desc.configure(text=TIER_INFO[tier])
        if tier == "Aggressive":
            self.aggressive_box.pack(fill="x", pady=(6, 0))
        else:
            self.aggressive_box.pack_forget()

    def _run_powershell(self, script_name, args, stdin_text=None):
        """Roda um .ps1 empacotado e joga a saída no log, em thread."""
        script = os.path.join(scripts_dir(), script_name)
        if not os.path.isfile(script):
            self.log(f"ERRO: script não encontrado: {script}\n", "err")
            self._finish(False)
            return
        cmd = ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass",
               "-File", script] + args
        self.log(f"$ {' '.join(cmd)}\n")
        try:
            self.proc = subprocess.Popen(
                cmd, stdin=subprocess.PIPE if stdin_text else None,
                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                text=True, encoding="utf-8", errors="replace",
                creationflags=subprocess.CREATE_NO_WINDOW
                if os.name == "nt" else 0)
        except FileNotFoundError:
            self.log("ERRO: powershell.exe não encontrado. Este programa só "
                     "roda no Windows.\n", "err")
            self._finish(False)
            return
        if stdin_text:
            try:
                self.proc.stdin.write(stdin_text + "\n")
                self.proc.stdin.close()
            except Exception:
                pass
        for line in self.proc.stdout:
            self.log(line)
        self.proc.wait()
        code = self.proc.returncode
        if code == 0:
            self.log("Concluído com sucesso.\n", "ok")
        else:
            self.log(f"Terminou com código de erro {code}. Leia o log acima.\n",
                     "err")
        self._finish(code == 0)

    def _finish(self, ok):
        self.running = False
        self.progress.stop()
        self.build_btn.configure(state="normal")
        self._set_status("Pronto." if ok else
                         "Falhou — veja o log acima.")

    def _start_build(self):
        if self.running:
            return
        iso = self.iso_path.get().strip()
        out = self.output_iso.get().strip()
        tier = self.tier.get()
        if not iso:
            messagebox.showwarning(APP_NAME,
                                   "Escolha primeiro a ISO oficial do "
                                   "Windows 11 (botão Procurar ISO).")
            return
        if not os.path.isfile(iso):
            messagebox.showerror(APP_NAME,
                                 f"ISO não encontrada:\n{iso}")
            return
        if tier == "Aggressive":
            if self.aggressive_confirm.get().strip() != "EU ENTENDO O RISCO":
                messagebox.showerror(
                    APP_NAME,
                    "O nível Aggressive remove Store, Edge, Defender e "
                    "Windows Update.\n\nPara confirmar, digite EXATAMENTE "
                    "'EU ENTENDO O RISCO' no campo de confirmação.")
                return
        if os.name == "nt" and not is_admin():
            if not messagebox.askyesno(
                    APP_NAME,
                    "O programa não está rodando como administrador.\n"
                    "A criação da ISO exige elevação.\n\n"
                    "Continuar mesmo assim? (provavelmente vai falhar)"):
                return
        confirm = messagebox.askyesno(
            APP_NAME,
            f"Criar a ISO do Nelex Windows?\n\n"
            f"ISO oficial: {iso}\nNível: {tier}\nEdição: "
            f"{self.edition.get()}\nSaída: {out}\n\n"
            f"Isso pode levar de 20 a 40 minutos.")
        if not confirm:
            return
        self.running = True
        self.build_btn.configure(state="disabled")
        self.progress.start(15)
        self._set_status("Criando a ISO do Nelex Windows… (pode levar "
                         "20–40 min, não feche o programa)")
        self.log(f"\n=== Criando ISO — nível {tier}, edição "
                 f"{self.edition.get()} ===\n")
        args = ["-IsoPath", iso, "-Tier", tier,
                "-Edition", self.edition.get(),
                "-OutputIso", out]
        stdin = "EU ENTENDO O RISCO" if tier == "Aggressive" else None
        threading.Thread(target=self._run_powershell,
                         args=("Build-NelexWindows.ps1", args, stdin),
                         daemon=True).start()

    def _start_debloat(self):
        if self.running:
            return
        tier = self.tier.get()
        if tier == "Aggressive":
            if self.aggressive_confirm.get().strip() != "EU ENTENDO O RISCO":
                messagebox.showerror(
                    APP_NAME,
                    "Para o nível Aggressive, digite EXATAMENTE "
                    "'EU ENTENDO O RISCO' no campo de confirmação.")
                return
        if not messagebox.askyesno(
                APP_NAME,
                f"Limpar o Windows ATUAL (nível {tier})?\n\n"
                f"Isso remove apps e recursos do Windows instalado agora. "
                f"Recomendado testar primeiro numa máquina virtual."):
            return
        self.running = True
        self.progress.start(15)
        self._set_status("Limpando o Windows atual…")
        self.log(f"\n=== Debloat no Windows atual — nível {tier} ===\n")
        stdin = "EU ENTENDO O RISCO" if tier == "Aggressive" else None
        threading.Thread(target=self._run_powershell,
                         args=("Debloat-Nelex.ps1",
                               ["-Tier", tier], stdin),
                         daemon=True).start()

    def _start_android(self):
        if self.running:
            return
        if not messagebox.askyesno(
                APP_NAME,
                "Instalar o suporte a Android (BlueStacks)?\n\n"
                "Baixa e instala o BlueStacks, o ADB e o atalho "
                "'Instalar APK (Nelex)'. É preciso internet."):
            return
        self.running = True
        self.progress.start(15)
        self._set_status("Instalando suporte a Android…")
        self.log("\n=== Instalando suporte a Android (BlueStacks) ===\n")
        threading.Thread(target=self._run_powershell,
                         args=("Install-Android.ps1",
                               ["-Method", self.android_method.get()], None),
                         daemon=True).start()

    def _start_test(self):
        if self.running:
            return
        self.running = True
        self.progress.start(15)
        self._set_status("Verificando o sistema…")
        self.log("\n=== Verificação do sistema ===\n")
        threading.Thread(target=self._run_powershell,
                         args=("Test-Nelex.ps1", [], None),
                         daemon=True).start()


def main():
    app = NelexApp()
    app.mainloop()


if __name__ == "__main__":
    main()
