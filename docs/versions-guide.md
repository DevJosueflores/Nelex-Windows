# Guia por versão — Nelex Windows (XP → 11)

> **Antes de tudo, leia [docs/compatibility.md](compatibility.md).**
> Debloat não cria APIs: nenhum script faz programa 64 bits rodar em Windows
> 32 bits, nem traz atualização de segurança para versões sem suporte.
> XP/7/8.1: use offline ou em VM isolada. **Faça backup antes.**

## Mapa rápido

| Versão | Ferramenta de build | Script pós-instalação | Onde está |
|---|---|---|---|
| Windows XP SP3 / x64 SP2 | **nLite 1.4.9.1** (ISO) + `WINNT.SIF` | `versions/xp/Optimize-NelexXP.cmd` | `versions/xp/` |
| Windows 7 SP1 | DISM (install.wim) | `versions/win7/Optimize-NelexWin7.ps1` | `versions/win7/` |
| Windows 8 / 8.1 | DISM (install.wim) | `versions/win8/Optimize-NelexWin8.ps1` | `versions/win8/` |
| Windows 10 (22H2) | DISM — mesmo fluxo do 11 | `versions/win10/Optimize-NelexWin10.ps1` | `versions/win10/` |
| Windows 11 (26H2) | `scripts/Build-NelexWindows.ps1` | `scripts/Debloat-Nelex.ps1` | `scripts/` (raiz) |

Em todas as versões: **use a sua própria ISO oficial e a sua própria chave**.
O kit não distribui Windows.

---

## Windows XP (SP3 / x64 SP2)

**Requisitos:** ISO oficial do XP SP3 (ou XP x64 SP2), chave do XP, PC com
Windows 7/10/11 ou VM para rodar o nLite, .NET Framework 2.0 (para o nLite),
pendrive ou CD.

**Passo 1 — Construir a ISO com o nLite (no PC moderno, não no XP):**

1. Copie o conteúdo do CD/ISO do XP para `C:\NelexBuild\XP`.
2. Abra o **nLite 1.4.9.1**, aponte para `C:\NelexBuild\XP`.
3. Marque as tarefas: **Integrar** (SP3, se a ISO não tiver; drivers SATA/AHCI
   — sem eles o XP não enxerga HD SATA), **Remover componentes** (só os
   verdes; vermelho quebra a instalação), **Tweaks** e **Unattended**.
4. Em **Unattended**, preencha: chave do produto, idioma pt-BR, teclado ABNT2,
   usuário `Josue`. O nLite gera o `WINNT.SIF` (veja o modelo em
   `versions/xp/WINNT.SIF` — **troque a chave pela sua**).
5. Gere a ISO: `C:\NelexBuild\NelexWindowsXP.iso`. Grave com Rufus (MBR/BIOS)
   ou em CD.

**Passo 2 — Instalar e otimizar (dentro do XP, como Administrador):**

```cmd
Optimize-NelexXP.cmd
```

O script desliga serviços que não fazem falta, aplica o visual Orion
(papel de parede + cores), desliga telemetria/relatório de erros e limpa
temporários. Ele **não** instala o One-Core-API sozinho — veja o passo 3.

**Passo 3 — Compatibilidade (opcional, em VM primeiro):**

```cmd
Optimize-NelexXP-Compat.cmd
```

1. Instale os runtimes: Visual C++ 2005–2015-2022 (o que o XP aceitar),
   .NET Framework 4.0 (último do XP), DirectX 9.0c.
2. **One-Core-API** (opcional, com risco): baixe os pacotes do projeto
   (https://github.com/Skulltrail192/One-Core-API) e instale **nesta ordem**:
   Base → Additional Dlls → Branding → D3d → Driver Update → App Compat.
   Ignore o aviso do Windows File Protection (Cancelar). Depois, no programa
   que não abre, botão direito → Propriedades → Compatibilidade → escolha
   Vista/7/8/10.
3. Teste **um programa por vez**. Se o sistema ficar instável, restaure o
   backup — o próprio projeto avisa que pode corromper o sistema.

**Resultado esperado (medir, não é promessa):** ISO ~170–300 MB, instalação
~550 MB, ~100 MB de RAM em idle, 17–18 processos (números clássicos do nLite).
Programas da época rodam; alguns apps Vista/7 voltam com o One-Core-API;
programas 64 bits, Office 2013+, Chrome/Edge atuais e jogos com DirectX 12
**não rodam** — veja [compatibility.md](compatibility.md).

---

## Windows 7 (SP1)

**Requisitos:** ISO oficial do Win7 SP1, chave do Win7, PC com Windows 10/11
para o DISM (ou instale e rode só o pós-instalação).

**Passo 1 — Construir a ISO (opcional, DISM):** monte o `install.wim` da ISO
com o DISM e desabilite recursos (`DISM /Disable-Feature /FeatureName:
MediaCenter /FeatureName:Games /FeatureName:XPS-Viewer` etc.). O script de
pós-instalação cobre o grosso — a ISO customizada é opcional no 7.

**Passo 2 — Instalar e otimizar (dentro do Win7, PowerShell como Admin):**

```powershell
.\versions\win7\Optimize-NelexWin7.ps1 -Tier Safe
```

Remove jogos/recursos, desliga serviços e telemetria, aplica o visual Orion
(no 7 não existe modo escuro nativo — o tema aplica papel de parede e cores;
o escuro total só no 10/11). Mantém Windows Update e Defender por padrão.

**Passo 3 — Compatibilidade (opcional):** instale os runtimes (VC++ 2015-2022,
.NET 4.8 — último do Win7) e, se precisar de um app Win8/10 específico,
**VxKex-NEXT** (https://github.com/vxiiduu/VxKex) — teste em VM primeiro.
Lembre: Edge/WebView2 109 é a última versão do Win7.

**Resultado esperado:** disco ~10–14 GB após instalar, RAM idle ~1–1,5 GB.
Programas feitos até ~2020 rodam; apps que exigem Win10+ não rodam.

---

## Windows 8 / 8.1

**Requisitos:** ISO oficial do Win8.1, chave do Win8.1.

**Passo 1 — Instalar e otimizar (PowerShell como Admin):**

```powershell
.\versions\win8\Optimize-NelexWin8.ps1 -Tier Safe
```

Remove os apps pré-instalados (Bing, jogos, etc.), desliga telemetria e aplica
o visual Orion. O 8.1 já é NT 6.3 — o ganho de compatibilidade com shim é
pequeno; o limite real é o fim dos navegadores e do .NET novo.

**Resultado esperado:** disco ~12–16 GB, RAM idle ~1,5–2 GB.

---

## Windows 10 (22H2)

**Requisitos:** ISO oficial do Win10 22H2, chave do Win10. Suporte acabou em
14/10/2025 (ESU pago até 13/10/2026).

**Passo 1 — Construir a ISO:** mesmo fluxo do Windows 11 — DISM com o
`install.wim` do Win10. O `scripts/Build-NelexWindows.ps1` foi feito para o
11; para o 10, use o DISM manualmente conforme
[docs/build-guide.md](build-guide.md) (passos 1–2, trocando a ISO) ou rode
só o pós-instalação.

**Passo 2 — Instalar e otimizar (PowerShell como Admin):**

```powershell
.\versions\win10\Optimize-NelexWin10.ps1 -Tier Safe
```

Remove bloatware do Win10 (Cortana, apps Xbox, etc.), desliga telemetria,
aplica o tema escuro Orion (nativo no 10). Mantém Update e Defender.

**Resultado esperado:** ISO ~4–5,5 GB, disco ~12–16 GB, RAM idle ~2–2,5 GB.

---

## Windows 11 (26H2) — base do kit

Fluxo completo em [docs/build-guide.md](build-guide.md):

```powershell
.\scripts\Build-NelexWindows.ps1 -IsoPath C:\NelexBuild\Win11_26H2.iso -Tier Safe
.\scripts\Debloat-Nelex.ps1 -Tier Safe
.\scripts\Install-Android.ps1 -Method BlueStacks
```

A demonstração interativa (desktop Orion) representa **o visual do Windows
11** — ela é um mockup da interface do 11, não do XP/7.

---

## Verificação (todas as versões)

Depois de instalar, rode o teste da sua versão (ou o geral
`scripts/Test-Nelex.ps1` no 10/11) e anote: versão, RAM em idle, disco usado,
Update/Defender e os programas testados — com o resultado de cada um
(rodou / rodou com shim / não rodou). Sem teste, não afirme que funciona.
