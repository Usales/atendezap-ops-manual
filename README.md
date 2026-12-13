# AtendeZap — Manual Ops (site estático)

Manual operacional **fora** do monorepo `atendezap`: comandos copy-paste para subir do zero, checar integridade e prompts para IAs (Cursor / cloud).

## Abrir

```powershell
cd c:\Users\gabri\Desktop\Desenvolvimento\atendezap-ops-manual
# Opção A — arquivo local
start index.html

# Opção B — servidor estático simples
npx --yes serve -l 4173 .
```

## No ar (essencial)

No site: seção **“0. No ar”** — servidor + túnel.

```powershell
cd c:\Users\gabri\Desktop\Desenvolvimento\atendezap-ops-manual
# API + painel em nova janela, túnel neste terminal
powershell -ExecutionPolicy Bypass -File .\no-ar.ps1

# Só API
powershell -ExecutionPolicy Bypass -File .\no-ar.ps1 -SoServidor

# Só túnel (API já no ar)
powershell -ExecutionPolicy Bypass -File .\no-ar.ps1 -SoTunel
```

Não precisa de build do site.

## Relação com o produto

- Código: `../atendezap`
- Docs canônicas no repo: `SERVIDOR.md`, `docs/GOLIVE.md`, `README.md`
- Este site é o **runbook visual** para humanos e IAs
