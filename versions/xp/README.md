# Windows XP — Nelex Windows

Kit para Windows XP **SP3 (32 bits)** e **XP x64 SP2**.

## Ferramenta de build: nLite 1.4.9.1

O XP não usa DISM nem `install.wim` — usa o **nLite** (precisa de .NET
Framework 2.0 no PC onde roda). Passos completos em
[docs/versions-guide.md](../../docs/versions-guide.md#windows-xp-sp3--x64-sp2).

## Arquivos

| Arquivo | O que é |
|---|---|
| `Optimize-NelexXP.cmd` | Otimização pós-instalação (serviços, visual Orion, limpeza) |
| `Optimize-NelexXP-Compat.cmd` | Compatibilidade: verifica SP3, orienta runtimes e instala o One-Core-API **só com confirmação** |
| `WINNT.SIF` | Modelo de instalação automática — **troque a chave pela sua** |

## Honestidade

- Suporte do XP acabou em **08/04/2014**. Sem patches de segurança.
- Debloat **não** faz programa moderno rodar. O que ajuda é o One-Core-API
  (alguns apps Vista/7) — com instabilidade possível, documentada em
  [docs/compatibility.md](../../docs/compatibility.md).
- Programas **64 bits não rodam** no XP 32 bits. Office 2013+, Chrome/Edge
  atuais, DirectX 12 e anti-cheat **não rodam**.
- Use o XP **offline ou em VM isolada**. Nunca para banco ou senhas.
