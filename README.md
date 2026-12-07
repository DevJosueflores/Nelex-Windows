# Nelex Windows — Windows 11 Pro otimizado, estilo "Orion", com Android

> **PT-BR** | [English below](#english)

## O que é

O **Nelex Windows** é um **kit de construção legal** para criar uma versão própria,
estilizada e otimizada do **Windows 11 Pro** — com visual escuro "Orion", menos
bloatware, menos RAM em idle e suporte a aplicativos Android (APK).

**Ele NÃO é uma ISO pronta para baixar.** A Microsoft proíbe redistribuir uma ISO
do Windows modificada. O que este repositório entrega são **scripts e guias** para
que **você mesmo** construa a sua versão a partir da **sua própria ISO oficial**
do Windows 11 e da **sua própria chave de licença** do Windows 11 Pro.

## O que ele faz

| Área | O que entrega |
|---|---|
| **Visual "Orion"** | Tema escuro, cor de destaque azul-violeta, papel de parede Nelex, barra de tarefas centralizada e limpa, menu Iniciar sem apps fixados inúteis |
| **Otimização** | Remove bloatware em 3 níveis (Seguro / Opcional / Agressivo), desliga telemetria e serviços que não fazem falta, mantendo Windows Update e Defender por padrão |
| **Tamanho e RAM** | Menor ISO e menor uso de memória (veja os números honestos em [docs/research.md](docs/research.md)) |
| **Android (APK)** | Instalador e guia para rodar APKs no Windows em 2026 — com a verdade sobre o WSA (veja [docs/android.md](docs/android.md)) |
| **Compatibilidade** | Mantém todos os programas do Windows 11 funcionando: jogos, Office, navegadores, drivers |

## Demonstração ao vivo

![Demonstração do Nelex Windows — loop](assets/demo.gif)

*Loop de demonstração da interface interativa (pré-visualização, não é um
Windows em execução). Vídeo completo com narração (1:23): `assets/demo-video.mp4`.*

### Como funciona

1. **Você baixa a ISO oficial** do Windows 11 Pro (26H2) em
   microsoft.com/software-download/windows11 — é a sua ISO, com a sua licença.
2. **Joga a ISO no script** e roda como administrador:
   `.\scripts\Build-NelexWindows.ps1 -IsoPath C:\NelexBuild\Win11_26H2.iso -Tier Safe`
   O script monta a ISO, remove o bloatware do nível escolhido, aplica o tema
   Orion e gera `NelexWindows.iso`.
3. **Grava no pendrive com o Rufus e instala** (teste primeiro numa VM).
4. **Pós-instalação:** `.\scripts\Debloat-Nelex.ps1 -Tier Safe` e
   `.\scripts\Install-Android.ps1 -Method BlueStacks` — aí o botão direito em
   qualquer `.apk` vira **"Instalar APK (Nelex)"** e o app Android abre numa
   janela, como qualquer programa do Windows.

O vídeo acima mostra exatamente esse fluxo na interface: Iniciar →
Configurações → Explorador → instalar o APK → o Nelex Player abrindo.

## Todas as versões — do XP ao 11

O kit agora cobre **XP, 7, 8/8.1, 10 e 11** — cada versão na sua pasta em
[`versions/`](versions/), com o seu próprio script, guia e limites. Passo a
passo por versão: **[docs/versions-guide.md](docs/versions-guide.md)**.

> ⚠️ **Honestidade sobre o XP:** debloat **não** faz programa moderno rodar
> no XP. O XP é 32 bits, tem kernel e APIs de 2001 e não recebe patches desde
> **08/04/2014**. Programa **64 bits nunca roda** no XP 32 bits, e programas
> que exigem DirectX 12, anti-cheat ou .NET 4.5+ **não rodam**. O que volta a
> funcionar em alguns casos é o **One-Core-API** (camada de compatibilidade)
> mais os runtimes certos — com instabilidade possível. A tabela completa do
> que cada versão pode e não pode rodar está em
> **[docs/compatibility.md](docs/compatibility.md)**. Use XP/7/8.1 **offline
> ou em VM isolada** — nunca para banco ou senhas.

| Versão | Ferramenta | Script |
|---|---|---|
| Windows XP SP3 / x64 SP2 | nLite 1.4.9.1 | `versions/xp/Optimize-NelexXP.cmd` (+ `Optimize-NelexXP-Compat.cmd` p/ One-Core-API) |
| Windows 7 SP1 | DISM / pós-instalação | `versions/win7/Optimize-NelexWin7.ps1` |
| Windows 8 / 8.1 | DISM / pós-instalação | `versions/win8/Optimize-NelexWin8.ps1` |
| Windows 10 (22H2) | DISM (mesmo fluxo do 11) | `versions/win10/Optimize-NelexWin10.ps1` |
| Windows 11 (26H2) | `scripts/Build-NelexWindows.ps1` | `scripts/Debloat-Nelex.ps1` |

## Requisitos

- Um PC com Windows 10/11 (para rodar os scripts de construção) ou uma VM
- **ISO oficial do Windows 11 Pro, versão 26H2** (build 26300, lançada em 29/09/2026)
  — baixe em: https://www.microsoft.com/software-download/windows11
  (escolha "Download Windows 11 Disk Image (ISO)", edição Windows 11, idioma pt-BR)
- **Chave de licença do Windows 11 Pro** (a sua, comprada ou a que veio com o PC)
- Pendrive de 16 GB ou mais (para gravar com o Rufus)
- Virtualização ativada na BIOS (para rodar apps Android)
- ~20 GB livres em disco para construir a ISO

## Instalador (.exe) — o jeito mais simples

Prefere não digitar comando? Baixe o instalador **NelexWindows-Setup.exe**
(aba **Actions** do repositório → workflow *"Build Nelex Windows
installer (.exe)"* → artefato **NelexWindows-Setup**). É um instalador
padrão do Windows (Inno Setup 6), em português, **sem anúncios e sem
nenhum programa embutido**: Boas-vindas → Licença → Pasta de instalação
→ Atalhos → Instalar → Concluir, com desinstalador próprio no Painel de
Controle. Depois de instalado, abra o **Nelex Windows**, escolha a ISO
oficial, o nível de limpeza e clique em **"Criar ISO do Nelex Windows"**
— o programa faz todo o resto e mostra o progresso e o log na tela.
Detalhes em [installer-app/README.md](installer-app/README.md).

## Como construir (resumo, via PowerShell)

```powershell
# 1. Baixe a ISO oficial e coloque em C:\NelexBuild\Win11_26H2.iso
# 2. Abra o PowerShell COMO ADMINISTRADOR e rode:
cd C:\NelexBuild\Nelex-Windows
.\scripts\Build-NelexWindows.ps1 -IsoPath C:\NelexBuild\Win11_26H2.iso -Tier Safe

# 3. Grave a ISO gerada (C:\NelexBuild\NelexWindows.iso) no pendrive com o Rufus
# 4. Instale normalmente. Depois da instalação, rode o pós-instalação:
.\scripts\Debloat-Nelex.ps1 -Tier Safe
.\scripts\Install-Android.ps1 -Method BlueStacks
```

Passo a passo completo: **[docs/build-guide.md](docs/build-guide.md)**

## Os 3 níveis de remoção (tiers)

| Tier | O que remove | Risco |
|---|---|---|
| **Safe** (padrão) | Apps pré-instalados óbvios (jogos, TikTok, Clipchamp, etc.), telemetria básica, sugestões e anúncios no Iniciar | Baixo — Windows Update e Defender intactos |
| **Optional** | OneDrive, Copilot, Widgets, Recall/IA, apps de mídia extras | Médio — dá para reverter pela Microsoft Store |
| **Aggressive** | Microsoft Store, Edge, Defender, Windows Update | **Alto — NÃO recomendado.** Quebra atualizações e segurança. Só para VM de testes |

> ⚠️ **Nunca** remova o Windows Update e o Defender no seu PC principal. Um Windows
> sem atualização é um Windows vulnerável. O nível Aggressive existe só para
> laboratório, e o script pede confirmação digitada.

## Android: a verdade em 2026

A Microsoft **encerrou o Windows Subsystem for Android (WSA) em 05/03/2025**.
Não existe mais instalação oficial do WSA, e ele não volta. Por isso, "rodar
qualquer APK nativamente dentro do Windows" **não é possível em 2026** do jeito
que era em 2023. O que funciona hoje:

1. **BlueStacks 5** (recomendado para apps comuns) — emulador mantido, com Play
   Store, instala APK por arrastar e soltar. É um app dentro do Windows, não
   parte do sistema.
2. **Google Play Games para PC** — oficial do Google, só para jogos.
3. **Android Studio (emulador oficial)** — para quem desenvolve/testa apps.
4. **WSABuilds (comunidade, não oficial)** — WSA antigo (Android 13) reempacotado;
   sem suporte, sem atualizações de segurança. Use só se souber o risco.

Detalhes, prós/contras e passo a passo: **[docs/android.md](docs/android.md)**

O script `Install-Android.ps1` instala o método escolhido, configura o ADB e
cria o atalho **"Instalar APK"** (botão direito no arquivo `.apk`).

## Estrutura do projeto

```
nelex-windows/
├── README.md                  # este arquivo
├── LICENSE                    # MIT
├── autounattend.xml           # instalação automática (nome, idioma, partição)
├── theme/
│   ├── orion-wallpaper.png    # papel de parede escuro "Orion" (gerado)
│   └── orion-theme.reg        # tema escuro + cor de destaque
├── scripts/
│   ├── Build-NelexWindows.ps1 # constrói a ISO customizada (DISM, offline)
│   ├── Debloat-Nelex.ps1      # debloat pós-instalação (3 tiers)
│   ├── Install-Android.ps1    # instala o suporte a Android + APK
│   └── Test-Nelex.ps1         # checklist de verificação
├── versions/                  # XP → 11 (cada versão na sua pasta)
│   ├── xp/                    # nLite + Optimize-NelexXP.cmd + Compat (One-Core-API)
│   ├── win7/                  # Optimize-NelexWin7.ps1
│   ├── win8/                  # Optimize-NelexWin8.ps1
│   ├── win10/                 # Optimize-NelexWin10.ps1
│   └── win11/                 # aponta para scripts/ (base do kit)
├── docs/
│   ├── research.md            # pesquisa (fontes, números, WSA)
│   ├── build-guide.md         # passo a passo completo (Win11)
│   ├── versions-guide.md      # passo a passo por versão (XP → 11)
│   ├── compatibility.md       # por que um programa não roda + tabela por versão
│   └── android.md             # Android no Windows em 2026
└── assets/
    ├── preview.png            # prévia do visual (mockup)
    ├── demo.gif               # loop da demonstração (para o README)
    └── demo-video.mp4         # vídeo completo com narração (não vai para o git)
```

## Verificação

Depois de instalar, rode `.\scripts\Test-Nelex.ps1`. Ele verifica: versão do
Windows, RAM em idle, espaço em disco usado, Windows Update funcionando,
Defender ativo, virtualização ligada e Android instalado. Compare com a tabela
em [docs/build-guide.md](docs/build-guide.md).

## Aviso legal

- Este projeto **não inclui, não distribui e não baixa** nenhuma cópia do Windows.
  Você usa a **sua** ISO oficial e a **sua** licença.
- Windows, Windows 11 e Microsoft são marcas da Microsoft Corporation.
- Android é marca da Google LLC. BlueStacks é marca da BlueStack Systems.
- Use por sua conta e risco; faça backup antes de instalar.

---

<a name="english"></a>
## English

**Nelex Windows** is a **legal builder kit** to create your own stylized, optimized
Windows 11 Pro — dark "Orion" look, less bloatware, lower idle RAM, and Android
(APK) app support.

It is **NOT a ready-made ISO to download** — Microsoft forbids redistributing a
modified Windows ISO. This repo ships **scripts and guides** so **you** build your
own version from **your own official Windows 11 ISO** and **your own Pro license key**.

- Base: official Windows 11 **26H2** ISO (build 26300, GA 29 Sep 2026),
  https://www.microsoft.com/software-download/windows11
- Tiers: **Safe** (default) / **Optional** / **Aggressive** (lab only — breaks
  updates/security, asks for typed confirmation)
- Android: WSA was discontinued by Microsoft on **5 Mar 2025** — no official
  reinstall path. The kit installs the best working 2026 options (BlueStacks 5
  recommended, Google Play Games for games, Android Studio emulator for devs)
  and an APK right-click installer. See [docs/android.md](docs/android.md).
- **All versions, XP → 11:** per-era scripts in [`versions/`](versions/)
  (XP via nLite + One-Core-API notes, 7/8/8.1/10 via DISM/post-install
  scripts). Honest limits: debloat does **not** make modern 64-bit or
  Win10/11-only programs run on XP — see
  [docs/compatibility.md](docs/compatibility.md) and
  [docs/versions-guide.md](docs/versions-guide.md). XP/7/8.1 are unsupported
  (XP support ended 8 Apr 2014) — use offline or in an isolated VM.
- Full steps: [docs/build-guide.md](docs/build-guide.md)
