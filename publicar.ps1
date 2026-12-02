# Publica o projeto no GitHub pessoal (github.com/marcondesgio).
# Uso (na pasta desafio):  powershell -ExecutionPolicy Bypass -File .\publicar.ps1
param([string]$Repo = "controle-vendas-bia")
Set-Location $PSScriptRoot

Write-Host "1/3 Removendo pastas e arquivos de versoes anteriores..." -ForegroundColor Cyan
$antigos = @(
  "controle_vendas",
  "server",
  "lib\features\sales\data\codecs",
  "lib\features\sales\data\datasources\spreadsheet_file_gateway.dart",
  "lib\features\sales\data\datasources\web_spreadsheet_file_gateway.dart",
  "lib\features\sales\data\repositories\xlsx_sale_repository.dart",
  "lib\features\sales\data\repositories\http_sale_repository.dart",
  "lib\features\sales\domain\entities\spreadsheet_info.dart",
  "lib\features\sales\domain\repositories\spreadsheet_repository.dart",
  "lib\features\sales\domain\usecases\spreadsheet_usecases.dart"
)
foreach ($p in $antigos) {
  if (Test-Path $p) { Remove-Item -Recurse -Force $p; Write-Host "  removido: $p" }
}

Write-Host "2/3 Criando o commit..." -ForegroundColor Cyan
if (-not (Test-Path ".git")) { git init | Out-Null }
git add -A
git commit -m "Controle de vendas - Cosmeticos BIA (Flutter Web)"
git branch -M main

Write-Host "3/3 Enviando para o GitHub..." -ForegroundColor Cyan
if (Get-Command gh -ErrorAction SilentlyContinue) {
  gh repo create $Repo --public --source . --remote origin --push
} else {
  Write-Host ""
  Write-Host "Crie um repositorio VAZIO em https://github.com/new com o nome: $Repo" -ForegroundColor Yellow
  Write-Host "(sem README, sem .gitignore) e depois pressione Enter aqui."
  Read-Host | Out-Null
  git remote remove origin 2>$null
  git remote add origin "https://github.com/marcondesgio/$Repo.git"
  git push -u origin main
}

Write-Host ""
Write-Host "Pronto: https://github.com/marcondesgio/$Repo" -ForegroundColor Green
