# Nelex Windows — programa instalador (.exe)

O Nelex Windows agora é um programa de verdade para Windows, com
instalador profissional. Nada de comando digitado: baixa, instala, abre,
escolhe a ISO e clica em criar.

## 1. O instalador — NelexWindows-Setup.exe

Instalador padrão do Windows (Inno Setup 6), em português, sem anúncios
e sem nenhum programa embutido:

1. **Boas-vindas** — apresenta o Nelex Windows (imagem Orion).
2. **Licença** — contrato MIT do projeto (leitura e aceite).
3. **Pasta de instalação** — padrão `C:\Program Files\Nelex Windows`
   (pode mudar).
4. **Atalhos** — Menu Iniciar (sempre) e área de trabalho (opcional).
5. **Instalar** — copia o programa, os scripts e o tema.
6. **Concluir** — opção de abrir o Nelex Windows na hora.

Depois de instalado, o programa aparece no **Painel de Controle >
Programas** e pode ser removido pelo desinstalador próprio, que limpa
todos os arquivos instalados. Atalho na área de trabalho é opcional.

O instalador instala **apenas** o Nelex Windows (o app + scripts + tema
Orion + guias). Ele **não** baixa, **não** distribui e **não** inclui
nenhuma cópia do Windows — a ISO oficial é fornecida por você, dentro
do programa. A ativação do Windows usa a sua chave, depois da instalação.

### Como obter o instalador

- **GitHub Actions** (recomendado): na aba **Actions** do repositório,
  rode o workflow **"Build Nelex Windows installer (.exe)"** e baixe o
  artefato **NelexWindows-Setup** (`NelexWindows-Setup.exe`).
- **Compilar localmente num PC com Windows:**
  ```powershell
  cd installer-app
  pip install -r requirements.txt
  pyinstaller nelex_windows.spec
  # depois, com o Inno Setup 6 instalado:
  "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" NelexWindows.iss
  # sai em: installer-app\Output\NelexWindows-Setup.exe
  ```

## 2. O programa — NelexWindows.exe

Interface gráfica com tema Orion (escuro, destaque #5B5BD6). Ao abrir,
ele pede elevação de administrador (os scripts exigem admin).

### Criar a ISO do Nelex Windows (o uso principal)

1. **Escolha a ISO oficial** do Windows 11 — botão "Procurar ISO…".
   Baixe antes em microsoft.com/software-download/windows11
   (Windows 11 26H2, pt-BR, x64, ~6,9 GB).
2. **Escolha o nível de limpeza:**
   - **Safe** (recomendado) — tira só o bloat; mantém Update, Defender
     e Store.
   - **Optional** — tira mais apps e recursos opcionais.
   - **Aggressive** — remove Store, Edge, Defender e Windows Update.
     Exige digitar `EU ENTENDO O RISCO`. Só numa máquina virtual.
3. **Edição** — `Pro` por padrão. **Saída** — onde salvar a ISO criada
   (padrão: `NelexWindows.iso`).
4. Clique em **"Criar ISO do Nelex Windows"** e acompanhe o progresso
   e o log na própria janela. Leva de 20 a 40 minutos.
5. Grave a ISO criada num pendrive (Rufus, GPT/UEFI) e instale.
   Teste primeiro numa máquina virtual.

### Depois de instalar o Nelex Windows

Os botões no rodapé da janela fazem as etapas pós-instalação, no
Windows já instalado:

- **Limpar o Windows atual** — roda o Debloat no PC atual, no nível
  escolhido (Safe/Optional/Aggressive).
- **Instalar suporte a Android (BlueStacks)** — instala o BlueStacks,
  o ADB e o atalho "Instalar APK (Nelex)". Precisa de internet.
  O WSA foi encerrado pela Microsoft em 2025; por isso o padrão é
  o BlueStacks.
- **Verificar o sistema** — roda o checklist (versão, RAM, disco,
  Update, Defender, virtualização, tema, Android/ADB).

## 3. Arquivos desta pasta

| Arquivo | O que é |
|---|---|
| `nelex_app.py` | O programa (Python + tkinter, tema Orion) |
| `nelex_windows.spec` | Receita do PyInstaller (gera o .exe, pede admin) |
| `NelexWindows.iss` | Receita do instalador (Inno Setup 6, fluxo padrão) |
| `requirements.txt` | PyInstaller (para compilar o .exe) |
| `icon.ico` | Ícone do programa e do instalador (N Orion) |
| `wizard-image.bmp` / `wizard-small-image.bmp` | Imagens do assistente de instalação (Orion) |

## 4. Honestidade sobre testes

- O código Python foi verificado por sintaxe (`py_compile`) nesta VM.
- **O .exe e o instalador NÃO foram testados num Windows de verdade:**
  esta VM é Linux — não há como rodar o PyInstaller para Windows nem
  o Inno Setup aqui. A primeira compilação acontece no GitHub Actions
  (runner Windows) e o primeiro teste deve ser numa máquina virtual,
  antes de instalar no PC principal.
- O tema Orion cobre a janela do programa e as imagens do instalador;
  as janelas do assistente do Inno Setup usam o estilo moderno padrão
  do Windows (não dá para recolorir cada controle do assistente).
