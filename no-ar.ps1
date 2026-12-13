#Requires -Version 5.1
<#
.SYNOPSIS
  Coloca o AtendeZap no ar: API+painel (servidor.ps1) e/ou túnel Cloudflare.

.PARAMETER Root
  Pasta do monorepo. Default: ..\atendezap

.PARAMETER SoServidor
  Só sobe a API (build + node dist). Sem túnel.

.PARAMETER SoTunel
  Só sobe o túnel (servidor já precisa estar no ar em :3000).

.PARAMETER TunelFixo
  Usa tunel-nomeado.ps1 (URL fixa). Default = tunel rápido trycloudflare.
#>
param(
  [string]$Root = "",
  [switch]$SoServidor,
  [switch]$SoTunel,
  [switch]$TunelFixo
)

$ErrorActionPreference = 'Stop'
$ManualDir = $PSScriptRoot
if (-not $Root) {
  $Root = Join-Path (Split-Path -Parent $ManualDir) 'atendezap'
}
if (-not (Test-Path $Root)) {
  throw "Monorepo não encontrado: $Root"
}

$servidor = Join-Path $Root 'scripts\servidor.ps1'
$tunelRapido = Join-Path $Root 'scripts\tunel.ps1'
$tunelFixo = Join-Path $Root 'scripts\tunel-nomeado.ps1'
$tunelScript = if ($TunelFixo) { $tunelFixo } else { $tunelRapido }

if (-not (Test-Path $servidor)) { throw "Falta $servidor" }
if (-not (Test-Path $tunelScript)) { throw "Falta $tunelScript" }

$subirServidor = -not $SoTunel
$subirTunel = -not $SoServidor

Write-Host "AtendeZap — no ar" -ForegroundColor Cyan
Write-Host "Root: $Root"

if ($subirServidor -and $subirTunel) {
  Write-Host "Abrindo SERVIDOR em outra janela (API + painel :3000)..." -ForegroundColor Yellow
  Start-Process powershell -ArgumentList @(
    '-NoExit',
    '-ExecutionPolicy', 'Bypass',
    '-File', $servidor
  )
  Write-Host "Aguardando API responder em http://127.0.0.1:3000/health ..." -ForegroundColor Yellow
  $ok = $false
  for ($i = 0; $i -lt 90; $i++) {
    try {
      $h = Invoke-RestMethod -Uri 'http://127.0.0.1:3000/health' -TimeoutSec 2
      if ($h.ok) { $ok = $true; break }
    } catch { }
    Start-Sleep -Seconds 2
  }
  if (-not $ok) {
    Write-Host "Health ainda não respondeu — subindo túnel mesmo assim. Confira a janela do servidor." -ForegroundColor Yellow
  } else {
    Write-Host "API ok." -ForegroundColor Green
  }
  Write-Host "Subindo TÚNEL neste terminal (deixe aberto)..." -ForegroundColor Cyan
  & $tunelScript
  return
}

if ($subirServidor) {
  Write-Host "Só servidor (Ctrl+C para parar)..." -ForegroundColor Green
  & $servidor
  return
}

Write-Host "Só túnel → http://127.0.0.1:3000 (Ctrl+C para parar)..." -ForegroundColor Green
& $tunelScript
