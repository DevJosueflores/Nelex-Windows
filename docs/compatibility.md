# Compatibilidade — por que um programa não roda, e o que realmente ajuda

> **A verdade primeiro:** nenhum script de "otimização" muda o kernel nem as
> APIs de um Windows. Debloat deixa o sistema mais leve; ele **não** faz um
> programa moderno rodar num Windows antigo. O que faz alguns programas
> voltarem a rodar são **camadas de compatibilidade** (One-Core-API, VxKex),
> **runtimes que faltam** e **modo de compatibilidade** — e mesmo assim, com
> limites duros. Leia este documento antes de prometer qualquer coisa a
> alguém.

## Por que um programa não roda no XP (e em versões antigas)

| Causa | Explicação |
|---|---|
| **API inexistente** | O programa chama funções do Windows Vista/7/8/10/11 (ex.: `GetTickCount64`, APIs de DirectX 10/11, `api-ms-win-*`) que **não existem** no XP. O Windows responde "não é um aplicativo Win32 válido" ou "ponto de entrada não encontrado". Debloat não cria APIs. |
| **Arquitetura 32 × 64 bits** | O XP comum é **32 bits**. Um programa **64 bits não roda** em Windows 32 bits, nunca — nem com compatibilidade. O XP x64 (SP2) é 64 bits, mas tem poucos drivers. |
| **.NET / Visual C++** | Muitos programas precisam de .NET Framework ou VC++ Redistributable de uma versão que o XP não aceita (ex.: .NET 4.5+ não instala no XP; o último .NET do XP é o 4.0). Sem o runtime certo, o programa nem abre. |
| **Drivers** | Hardware novo (NVMe, USB 3, placas de vídeo atuais) não tem driver para XP/7. Sem driver, o hardware não funciona — nenhum script resolve isso. |
| **TLS / certificados** | O XP só fala TLS 1.0 (e com esforço, TLS 1.2 parcial). Sites e serviços modernos recusam a conexão. Navegador novo no XP não resolve o TLS do sistema em todos os casos. |
| **Assinatura / instalador** | Instaladores modernos (MSI 5, assinaturas SHA-256, UAC) podem falhar no XP por falta de suporte no instalador do sistema. |
| **DRM / anti-cheat** | Jogos e apps com DRM, Play Integrity ou anti-cheat de kernel **não rodam** em Windows sem suporte — e nunca vão rodar via shim. |

## O que realmente ajuda (por ordem de efeito)

1. **Instalar os runtimes que faltam** — Visual C++ 2005–2015-2022 (o que cada
   versão aceita), .NET Framework da versão suportada, DirectX 9.0c. Resolve
   a maioria dos "DLL não encontrada".
2. **Modo de compatibilidade** — botão direito no `.exe` → Propriedades →
   Compatibilidade → "Executar em modo de compatibilidade". Só engana o
   programa sobre a versão do Windows; não cria APIs.
3. **Camada de compatibilidade (shim)** — One-Core-API (XP), VxKex-NEXT
   (Windows 7), Extended Kernel (Vista). Elas **adicionam DLLs** com as APIs
   novas implementadas sobre o sistema antigo. Funcionam para **alguns**
   programas; causam instabilidade em outros. **Sempre testar em VM primeiro.**
4. **Versão antiga do programa** — a versão do programa feita para aquela
   época do Windows. É o caminho mais seguro e o que mais funciona.
5. **Máquina virtual / PC dedicado** — rodar o programa no Windows certo,
   dentro de uma VM, em vez de forçar o XP a ser o Windows 10.

## O que é impossível

- ❌ Rodar programa **64 bits** em Windows **32 bits**.
- ❌ Rodar programa que exige **driver de kernel moderno** (WDDM, anti-cheat,
  DRM de kernel) no XP/7.
- ❌ Fazer o XP receber **atualizações de segurança da Microsoft** — o suporte
  acabou em **08/04/2014**. Nenhum script muda isso.
- ❌ Fazer o XP/7/8.1 serem "seguros para internet" — um navegador novo sobre
  um kernel sem patch continua inseguro. **Não use XP/7 online para banco,
  e-mail ou senhas.** Use offline ou em VM isolada.
- ❌ Garantir que "qualquer programa" rode — nem a Microsoft, nem o One-Core-API
  prometem isso. A própria documentação do projeto avisa sobre instabilidade.

## Tabela de compatibilidade por versão (depois da modificação Nelex)

| Versão | Suporte MS acabou | O que roda bem | O que volta a rodar com shim/runtimes | O que NÃO roda |
|---|---|---|---|---|
| **Windows XP SP3 (32 bits)** | 08/04/2014 | Programas da época (Office 2003/2007/2010, jogos antigos, players) | Alguns apps Vista/7: Supermium (Chromium), LibreOffice 24, FileZilla, Telegram Desktop, Spotify (versão Win7), Discord 0.309 — via One-Core-API, com instabilidade possível | Programas 64 bits; Office 2013+; Chrome/Edge atuais; jogos com DirectX 12, anti-cheat ou DRM de kernel; apps que exigem .NET 4.5+ |
| **Windows XP x64 SP2** | 08/04/2014 | O mesmo do XP 32 bits, mais programas 64 bits da época | One-Core-API x64: mais memória (até 2 TB, segundo o projeto), alguns apps 64 bits modernos | Drivers escassos; mesmos limites de API/DRM |
| **Windows 7 SP1** | 14/01/2020 (ESU até 10/01/2023) | Quase tudo feito até ~2020; jogos DirectX 11 | Alguns apps Win8/10 via VxKex-NEXT (ex.: Blender); navegadores com suporte estendido (Supermium) | Apps que exigem Windows 10+ (Edge atual, Microsoft 365, DirectX 12, drivers novos); Edge/WebView2 109 é a última versão |
| **Windows 8 / 8.1** | 08/01/2016 / 10/01/2023 | Programas Win7/8; jogos DirectX 11 | Pouco ganho com shim — o 8.1 já é NT 6.3; o limite é o fim dos navegadores e do .NET novo | Apps UWP/Store novos, DirectX 12, drivers atuais |
| **Windows 10** | 14/10/2025 (ESU pago até 13/10/2026) | Praticamente tudo até 2025 | Nada de shim necessário — o limite é o fim do suporte e drivers novos que exigem Win11 | Apps que exigem Windows 11 (alguns drivers e recursos novos) |
| **Windows 11 26H2** | Em suporte | Tudo atual | — (é a base do kit) | Nada relevante |

## Camadas de compatibilidade — o que são

- **One-Core-API** (XP SP3 / XP x64 SP2 / Server 2003 SP2): projeto
  open-source (Skulltrail192/One-Core-API, baseado em ReactOS/Wine) que
  adiciona APIs do Vista/7/8/10 ao XP. Pacotes: Base → Additional Dlls →
  Branding → D3d → Driver Update → App Compat. A própria documentação avisa:
  pode causar instabilidade e corromper o sistema — **backup ou VM primeiro**.
  Fontes: https://github.com/Skulltrail192/One-Core-API
- **VxKex-NEXT** (Windows 7): extensões de API que permitem rodar alguns
  aplicativos exclusivos do Windows 8/8.1/10 no 7. Não é milagre: cobre
  parte das APIs, não todas.
- **Extended Kernel** (Vista): mesma ideia para o Vista, permitindo apps
  Win7/8/10.

> **Atenção:** essas camadas mexem em DLLs do sistema e desativam proteções
> (Windows File Protection). Nunca instale numa máquina com dados importantes
> sem backup. Nunca use o XP modificado para banco ou senhas.

## Segurança — leia antes de instalar qualquer versão antiga

- XP, 7 e 8.1 **não recebem mais patches de segurança**. Um Windows sem patch
  conectado à internet é um alvo fácil.
- Recomendado: usar essas versões **offline** ou numa **VM isolada** (sem
  acesso à rede local sensível), só para rodar aquele programa antigo.
- O tier **Aggressive** (remover Defender/Update) **nunca** deve ser usado
  num PC com internet — e num XP/7, que já não tem update, o risco é dobrado.
