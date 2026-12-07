# Windows 11 (26H2) — Nelex Windows

Base do kit. Fluxo completo em [docs/build-guide.md](../../docs/build-guide.md):

```powershell
.\scripts\Build-NelexWindows.ps1 -IsoPath C:\NelexBuild\Win11_26H2.iso -Tier Safe
.\scripts\Debloat-Nelex.ps1 -Tier Safe
.\scripts\Install-Android.ps1 -Method BlueStacks
```

A demonstração interativa (desktop Orion) representa **o visual do
Windows 11** — é um mockup da interface do 11, não do XP/7.
