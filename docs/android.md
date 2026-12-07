# Android no Windows em 2026 — a verdade e o que o Nelex Windows faz

## A verdade, sem rodeio

**O Windows Subsystem for Android (WSA) acabou.** A Microsoft tirou o WSA e a
Amazon Appstore da Microsoft Store em **05/03/2025** e arquivou o repositório
do WSA no GitHub em 20/05/2025. Não existe instalação oficial do WSA para um
Windows novo, e ele não vai voltar.

Isso significa: **não há como "rodar qualquer APK nativamente dentro do
Windows" como parte do sistema operacional em 2026.** Um APK é um pacote
Android — o Windows não tem um runtime Android próprio. O que existe são
**runtimes Android rodando dentro do Windows** (emuladores). É isso que o
Nelex Windows entrega, e ele deixa isso claro na tela, sem fingir que é
nativo.

## As opções em 2026

### 1. BlueStacks 5 — o padrão do Nelex Windows (recomendado)

- Emulador Android mantido, com Play Store completa.
- Instala APK arrastando o arquivo para a janela, ou por botão direito
  **"Instalar APK (Nelex)"** (criado pelo `Install-Android.ps1`).
- Funciona com Hyper-V ligado (versão 5.20+).
- Grátis, com anúncios; versão paga opcional sem anúncios.
- Limites: alguns apps com DRM, apps bancários e apps que exigem hardware
  real (câmera, GPS, NFC) podem não funcionar. Apps que exigem SafetyNet /
  Play Integrity podem recusar abrir.

### 2. Google Play Games para PC — oficial do Google, só jogos

- Cliente oficial do Google, catálogo Play de jogos, progresso sincronizado.
- **Não instala APKs** — só jogos do catálogo.
- Requisitos: 4 núcleos de CPU, 8 GB de RAM, SSD com 10 GB livres,
  virtualização ligada.

### 3. Android Studio (emulador oficial) — para desenvolvedores

- Emulador oficial do Google, Android mais recente, instala APK por arrastar
  ou `adb install app.apk`.
- Melhor opção para testar apps que você está criando.

### 4. LDPlayer / MuMuPlayer — alternativas

- LDPlayer 9: mínimo de 2 GB de RAM, bom para PC fraco.
- MuMuPlayer: Android 15.
- Mesmas limitações de emulador que o BlueStacks.

### 5. WSABuilds (comunidade) — NÃO recomendado, documentado por honestidade

- Projeto da comunidade (MustardChef) que reempacota o WSA antigo
  (base Android 13, último hotfix em set/2026).
- Problemas relatados: builds com Google Apps travando no Windows 11 desde
  jun/2025; sem atualizações de segurança da Microsoft; pacote não auditado.
- O `Install-Android.ps1` **não instala** o WSABuilds por padrão. Se você
  quiser testar, faça numa VM, baixe **somente** da página oficial de releases
  do projeto no GitHub e saiba que é por sua conta e risco.

### 6. Phone Link — espelha o seu celular

- Mostra os apps do **seu celular Android** em janelas no PC. O app roda no
  celular, não no PC. Não instala APK.

## Como instalar um APK depois de tudo pronto

1. Baixe o APK (de preferência da Play Store via BlueStacks, ou do site
   oficial do desenvolvedor do app).
2. Clique com o botão direito no `.apk` → **"Instalar APK (Nelex)"**.
   O script chama `adb install -r "caminho\do\app.apk"`.
3. O app aparece na tela inicial do BlueStacks e no menu Iniciar do Windows
   (o BlueStacks cria o atalho).

## Por que alguns APKs não vão rodar

| Motivo | Explicação |
|---|---|
| Exige Google Play Services / Play Integrity | Emuladores passam em alguns testes, não em todos |
| App bancário / DRM (Widevine L1) | Exige hardware e certificação que emulador não tem |
| Só existe para ARM (sem versão x86) | O emulador traduz ARM→x86; alguns apps ficam lentos ou travam |
| Precisa de câmera/GPS/NFC reais | O emulador simula, mas nem todo app aceita |

"Rodar qualquer APK" — como o Josué pediu — **não é garantido por nenhum
método em 2026**, nem pelo WSA quando existia. O que o Nelex Windows garante
é: o caminho mais fácil e mantido para rodar a **maioria** dos APKs, com um
clique, dentro do Windows.
