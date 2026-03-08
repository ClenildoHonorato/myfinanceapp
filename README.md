# MyFinanceApp

Estrutura inicial de um app Flutter para controle financeiro pessoal com Supabase.

## Stack
- Flutter
- Supabase (Auth + PostgreSQL)
- Provider (gerenciamento de estado)
- Material Design 3

## Funcionalidades iniciais
- Login e cadastro com Supabase Auth
- Dashboard com saldo, receitas, despesas, gastos por categoria e ultimas transacoes
- Cadastro e listagem de transacoes (receitas/despesas)
- Cadastro, edicao e remocao de despesas recorrentes
- Tela de pendencias para despesas recorrentes nao pagas
- Perfil com dados do usuario e logout

## Estrutura de pastas
```text
lib/
  core/
    enums/
    providers/
    utils/
  models/
  services/
  repositories/
  screens/
    auth/
    dashboard/
    transactions/
    recurring/
    pending/
    profile/
  widgets/
  theme/
```

## Configuracao do Supabase
1. Execute a migracao SQL em `supabase/migrations/20260307153000_initial_schema.sql`.
2. Rode o app com as variaveis de ambiente via `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_ANON
```

## Observacoes
- O campo `transactions.recurring_transaction_id` foi incluido para rastrear o pagamento de recorrencias com seguranca.
- A arquitetura esta preparada para expansao (novos repositories, services e widgets sem acoplamento de tela).

