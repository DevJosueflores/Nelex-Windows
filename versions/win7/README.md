# Windows 7 SP1 — Nelex Windows

- Script: `Optimize-NelexWin7.ps1 -Tier Safe`
- Desabilita recursos (Media Center, jogos), desliga serviços e telemetria,
  aplica o visual Orion (papel de parede + cores — **não há modo escuro
  nativo no 7**; o escuro total só no 10/11).
- Compatibilidade: instale VC++ 2015-2022 e .NET 4.8. Para apps Win8/10
  específicos, **VxKex-NEXT** — em VM primeiro.
- Suporte acabou em **14/01/2020** (ESU até 10/01/2023). Use offline ou em
  VM isolada. Detalhes em [docs/versions-guide.md](../../docs/versions-guide.md)
  e [docs/compatibility.md](../../docs/compatibility.md).
