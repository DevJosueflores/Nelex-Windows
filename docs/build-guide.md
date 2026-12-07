# Build guide — Nelex Windows (passo a passo)

## Antes de começar

1. **Faça backup** de tudo que importa no PC onde vai instalar.
2. Tenha em mãos:
   - A ISO oficial do Windows 11 Pro 26H2
     (https://www.microsoft.com/software-download/windows11 → "Download Windows
     11 Disk Image (ISO)" → Windows 11 → pt-BR). Arquivo de ~6,9 GB.
   - A sua chave do Windows 11 Pro.
   - Um pendrive de 16 GB ou mais.
   - O Rufus (https://rufus.ie) para gravar o pendrive.
3. Este guia foi feito para rodar num PC com Windows 10/11. **Não rode os
   scripts de construção no Linux** — eles usam DISM, que é ferramenta do Windows.

## Passo 1 — Preparar a pasta de build

```powershell
# No Windows, como Administrador:
mkdir C:\NelexBuild
# Copie a ISO oficial para:
#   C:\NelexBuild\Win11_26H2.iso
# Copie esta pasta do projeto para:
#   C:\NelexBuild\Nelex-Windows
```

## Passo 2 — Construir a ISO customizada (offline, com DISM)

```powershell
cd C:\NelexBuild\Nelex-Windows
.\scripts\Build-NelexWindows.ps1 -IsoPath C:\NelexBuild\Win11_26H2.iso -Tier Safe
```

O que o script faz, em ordem:
1. Monta a ISO oficial (somente leitura) e copia o `install.wim`.
2. Monta a imagem Pro com o DISM.
3. Remove os AppX de bloatware do nível escolhido (lista em `scripts\Debloat-Nelex.ps1`).
4. Aplica o tema Orion (`theme\orion-theme.reg` + papel de parede) como padrão.
5. Injeta o `autounattend.xml` na ISO (instalação automática, sem conta
   Microsoft obrigatória na configuração inicial — você entra com conta local
   e depois decide).
6. Desmonta com `/Commit` e gera `C:\NelexBuild\NelexWindows.iso`.

Tempo estimado: 20–40 minutos, dependendo do disco.

> Dica: rode primeiro numa **VM (Hyper-V ou VirtualBox)** para testar, antes de
> instalar no PC principal. O script aceita `-Edition Pro` (padrão) e
> `-WorkDir` para mudar a pasta temporária.

## Passo 3 — Gravar o pendrive

1. Abra o Rufus, selecione o pendrive e a ISO `NelexWindows.iso`.
2. Esquema de partição: **GPT** (PC moderno com UEFI) ou **MBR** (PC antigo).
3. Clique em Iniciar e aguarde.

## Passo 4 — Instalar

1. Dê boot pelo pendrive, instale normalmente.
2. O `autounattend.xml` já preenche idioma (pt-BR), teclado ABNT2 e cria o
   usuário `Josue` (troque o nome no arquivo antes de construir, se quiser).
3. Quando o Windows abrir, ative com a sua chave:
   **Configurações → Sistema → Ativação → Alterar chave do produto**.

## Passo 5 — Pós-instalação (dentro do Windows novo)

```powershell
# PowerShell COMO ADMINISTRADOR, na pasta do projeto:
.\scripts\Debloat-Nelex.ps1 -Tier Safe
.\scripts\Install-Android.ps1 -Method BlueStacks
```

- `Debloat-Nelex.ps1` remove os apps que sobraram, desliga telemetria e
  aplica os ajustes visuais Orion (tema escuro, destaque azul-violeta,
  barra centralizada, sem sugestões no Iniciar).
- `Install-Android.ps1` baixa o BlueStacks 5 do site oficial, instala,
  configura o ADB e cria o atalho de botão direito **"Instalar APK (Nelex)"**.

Reinicie o PC depois dos dois scripts.

## Passo 6 — Verificar

```powershell
.\scripts\Test-Nelex.ps1
```

Ele mostra uma tabela com: versão do Windows, RAM em idle, espaço usado no
disco, Windows Update e Defender, virtualização e Android instalado. Anote os
números e compare com a tabela abaixo.

## Resultados esperados (medir no seu PC — não são promessas)

| Medida | Windows 11 Pro padrão | Nelex Windows (Safe) — alvo |
|---|---|---|
| Tamanho da ISO | ~6,9 GB | ~5,5–6,5 GB |
| Disco usado após instalar | ~20 GB | ~12–16 GB |
| RAM em idle (área de trabalho) | ~3–4 GB | ~2–2,5 GB |
| Apps pré-instalados removidos | — | 30–45 apps |
| Windows Update | funcionando | funcionando |
| Defender | ativo | ativo |

Fontes dos números de referência: [research.md](research.md) (Tiny11 < 9 GB /
2 GB RAM; Tiny11 Builder ISO 5,5 GB e +1 GB de RAM livre em teste).

## Solução de problemas

| Problema | O que fazer |
|---|---|
| DISM falha com erro de montagem | Feche tudo, rode `dism /Cleanup-Mountpoints` como admin e tente de novo |
| ISO gerada não dá boot | Verifique se o Rufus usou GPT/UEFI; refaça o pendrive |
| Um app sumiu e você quer de volta | Microsoft Store → Biblioteca → reinstalar; ou `winget install <nome>` |
| BlueStacks pede para desligar o Hyper-V | BlueStacks 5.20+ funciona com Hyper-V ligado; atualize o BlueStacks |
| APK não instala | Veja [android.md](android.md) — o APK pode exigir Google Play Services ou ARM nativo |

## Reverter

- Debloat pós-instalação: a maioria dos apps volta pela Microsoft Store.
- Tema Orion: Configurações → Personalização → Temas → escolha outro tema.
- Para voltar ao Windows padrão: reinstale a ISO oficial (sem os scripts).
