# Controle de Vendas · Cosméticos BIA

Aplicação web em **Flutter** para controle financeiro das vendas da loja, construída a partir da
planilha *Operação da Loja - Cosméticos BIA (padronizado)*. Roda 100% no navegador, sem servidor.

**Acesso de demonstração:** `bia@admin.com` / `Bia@2026`

## Funcionalidades

- **Login** com e-mail e senha (hash SHA-256 + salt) e cadastro de novos usuários.
- **CRUD de vendas**: listagem paginada e ordenável, busca, filtros, cadastro, edição e exclusão.
- **Tags de status:** Pago, Pendente, Enviado, Cancelado, Devolvido.
- **Tags de pagamento:** Cartão, Dinheiro, Transferência, Pix.
- **Valor em Real** (`R$ 1.234,56`) e **data dd/mm/aaaa** com seletor de data.
- **Dashboard 2.0**: faturamento em gráfico com filtro **Diário, Semanal, Mensal ou Personalizado**,
  indicadores (recebido, a receber, perdido) e recebido por forma de pagamento.

## Banco de dados local

Não há servidor: os dados ficam no **próprio navegador** (localStorage). No primeiro acesso a base é
criada com os 192 pedidos da planilha padronizada (`assets/data/sales_seed.json`). Cada visitante tem
a sua própria cópia; alterações de uma pessoa não aparecem para outra. Para trocar por um banco
compartilhado (ex.: Firebase), basta uma nova implementação de `SaleRepository`.

## Rodar localmente

```bash
flutter pub get
flutter run -d chrome
```

Testes: `flutter test`

## Publicar (GitHub + Vercel)

1. Crie um repositório no GitHub e envie o projeto:
   ```bash
   git init
   git add .
   git commit -m "Controle de vendas"
   git branch -M main
   git remote add origin https://github.com/<seu-usuario>/<repositorio>.git
   git push -u origin main
   ```
2. Na Vercel: **Add New → Project**, importe o repositório e clique em **Deploy**.
   O `vercel.json` já instala o Flutter, roda `flutter build web --release` e publica `build/web`.

## Arquitetura

Camadas por feature (`domain` ← `data`, `presentation` → `domain`), com SOLID e padrões
Repository, Use Case, Adapter, Strategy, Observer (ChangeNotifier/Provider) e injeção de dependência
(get_it).

```
lib/
├── core/                 # DI, rotas, tema, formatadores (R$, data), validações, widgets
└── features/
    ├── auth/             # login, cadastro e sessão
    └── sales/
        ├── domain/       # Sale, tags, regras (SalesSummary, RevenueReport), use cases
        ├── data/         # banco local, carga inicial da planilha, repositório
        └── presentation/ # vendas (CRUD) e Dashboard 2.0
```
