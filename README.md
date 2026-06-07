# Finora

> Controle financeiro pessoal, rápido e 100% offline.

Finora é um aplicativo mobile de finanças pessoais construído com **Flutter**, focado em velocidade de entrada, privacidade e uma experiência visual premium. Todo o armazenamento é local e nenhum dado seu sai do dispositivo.

---

## Telas

| Dashboard | Entrada Rápida | Movimentações | Relatórios | Configurações |
|:---------:|:--------------:|:-------------:|:----------:|--------------:|
| Saldo, resumo mensal e últimas movimentações | Registre uma transação (gastos ou entradas) rapidamente | Lista de registros de gastos e entradas | Gastos por categoria, receita mensal e comparativo | Backup, exportação e biometria |

---

## Funcionalidades

- **Entrada rápida** — registre uma despesa ou receita em menos de 3 segundos com o campo de texto inteligente
- **Dashboard completo** — saldo atual, receitas, despesas, economia do mês e comparativo com o mês anterior
- **Relatórios visuais** — gráfico de pizza por categoria, barras de receita mensal e comparativo receita × despesa com filtros de 7 dias até 12 meses
- **Detalhe de movimentação** — visualize e exclua qualquer transação registrada
- **Offline-first** — 100% funcional sem conexão com a internet, dados armazenados localmente
- **Biometria** — proteção de acesso com impressão digital ou Face ID
- **Backup e exportação** — exporte seus dados em JSON ou CSV
- **Tema claro e escuro** — suporte nativo ao tema do sistema

---

## Stack

| Camada | Tecnologia |
|--------|-----------|
| UI | Flutter (Material 3) |
| Estado | Provider + ChangeNotifier |
| Banco de dados | SQLite via `sqflite` |
| Autenticação local | `local_auth` (biometria) |
| Exportação | `share_plus` + `path_provider` |

---

## Arquitetura

O projeto tenta seguir o **Clean Architecture** com separação por feature. Cada feature tem suas próprias camadas de domínio, dados e apresentação, sem acoplamento entre elas.

```
lib/
├── core/
│   ├── database/
│   │   ├── app_database.dart          # Singleton SQLite com migrations e seeds
│   │   └── database_constants.dart    # Nomes de tabelas e colunas
│   ├── error/
│   │   └── failures.dart              # Hierarquia de falhas (sealed class)
│   └── services/
│       ├── keyboard_service.dart      # Detecta visibilidade do teclado
│       └── biometric_service.dart     # Wrapper de autenticação biométrica
│
├── features/
│   ├── transactions/
│   │   ├── domain/
│   │   │   ├── entities/              # TransactionEntity, CategoryEntity
│   │   │   ├── repositories/          # Contratos (abstract interface)
│   │   │   └── usecases/              # SaveTransaction, DeleteTransaction, GetTransactions, GetDashboardSummary
│   │   ├── data/
│   │   │   ├── datasources/           # SQL direto no SQLite
│   │   │   └── repositories/          # Implementações concretas
│   │   └── presentation/
│   │       ├── controllers/           # TransactionController (ChangeNotifier)
│   │       └── screens/               # DashboardScreen, QuickEntryScreen, TransactionDetailScreen, TransactionsScreen
│   │
│   ├── reports/
│   │   ├── domain/
│   │   │   ├── entities/              # ReportsSummaryEntity, CategorySliceEntity, MonthBarEntity
│   │   │   ├── repositories/          # IReportsRepository
│   │   │   └── usecases/              # GetReportsSummary + ReportsPeriod enum
│   │   ├── data/
│   │   │   ├── datasources/           # 3 queries SQL em paralelo (categoria, mensal, totais)
│   │   │   └── repositories/          # ReportsRepositoryImpl
│   │   └── presentation/
│   │       ├── providers/             # ReportsProvider
│   │       └── screens/               # ReportsScreen
│   │
│   └── settings/
│       ├── domain/
│       │   ├── repositories/          # SettingsRepository
│       │   └── usecases/              # GetBiometricEnabled, SetBiometricEnabled
│       ├── data/
│       │   ├── datasources/           # SettingsLocalDatasource (key-value SQLite)
│       │   └── repositories/          # SettingsRepositoryImpl
│       └── presentation/
│           ├── controllers/           # SettingsController
│           ├── providers/             # SettingsProvider (userName)
│           └── screens/               # SettingsScreen, AppLockGate
│
└── shared/
    ├── theme/
    │   ├── app_colors.dart            # AppColors + AppColorScheme (light/dark)
    │   ├── app_typography.dart        # Escala tipográfica completa
    │   ├── app_spacing.dart           # AppSpacing + AppRadius + AppSizes
    │   ├── app_motion.dart            # Durações e curvas de animação
    │   ├── app_shadows.dart           # Sombras light/dark
    │   ├── app_theme.dart             # ThemeData completo (Material 3)
    │   └── theme.dart                 # Barrel export
    └── widgets/
        └── header_custom.dart         # Header reutilizável entre telas
```

### Fluxo de dados

```
UI (Screen/Widget)
    ↕ watch / read
Provider / Controller (ChangeNotifier)
    ↕ call
Use Case (regra de negócio pura)
    ↕ interface
Repository (contrato abstrato)
    ↕ implementação concreta
Datasource (SQL direto no SQLite)
    ↕
AppDatabase.instance (singleton)
```

---

## Design System

O app tem um design system completo documentado em [`DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md), com tokens implementados em Dart como classes `abstract final`.

**Paleta — Light**

| Token | Hex | Uso |
|-------|-----|-----|
| `brand.primary` | `#5E4AE3` | CTAs, tab ativa, FAB |
| `semantic.income` | `#0D9F6E` | Receitas, saldo positivo |
| `semantic.expense` | `#E03E3E` | Despesas |
| `background.base` | `#F4F5F9` | Fundo da app |
| `background.surface` | `#FFFFFF` | Cards, sheets |

**Paleta — Dark**

| Token | Hex | Uso |
|-------|-----|-----|
| `brand.primary` | `#8B7CFF` | Acento principal |
| `semantic.income` | `#34D399` | Receitas |
| `semantic.expense` | `#F87171` | Despesas |
| `background.base` | `#08090D` | Fundo |
| `background.surface` | `#12141C` | Cards |

**Tipografia:** Plus Jakarta Sans — escala com 9 níveis, de `display` (32px/700) a `label` (12px/600). Valores monetários usam `FontFeature.tabularFigures()` para alinhamento vertical em listas.

**Animações:** todas as interações têm feedback — scale tap em botões (150ms), fade + slide em transições de tela (250ms), animação de entrada nos gráficos (400ms).

---

## Banco de dados

O SQLite é inicializado via singleton `AppDatabase` com suporte a migrations. Na versão 1, o schema contém:

```sql
-- Categorias (seed automático com 10 categorias padrão)
CREATE TABLE categories (id, name, icon, color, type)

-- Transações
CREATE TABLE transactions (
  id, title, amount, type,
  category_id REFERENCES categories(id),
  date, notes, payment_method, created_at
)

-- Configurações key-value (biometria, tema, nome do usuário)
CREATE TABLE settings (key PRIMARY KEY, value)
```

Todas as foreign keys são habilitadas via `PRAGMA foreign_keys = ON`.

---

## Como rodar

**Pré-requisitos:** Flutter SDK ≥ 3.19, Dart ≥ 3.3

```bash
# Clone o repositório
git clone https://github.com/seu-usuario/finora.git
cd finora

# Instale as dependências
flutter pub get

# Rode em modo debug
flutter run

# Build de release para Android
flutter build apk --release

# Build de release para iOS
flutter build ipa --release
```

---

## Dependências principais

```yaml
dependencies:
  flutter_localizations:    # Localização pt-BR
  provider:                 # Gerenciamento de estado
  sqflite:                  # Banco de dados SQLite local
  path:                     # Utilitário de paths do banco
  local_auth:               # Autenticação biométrica
  share_plus:               # Exportação de arquivos
  path_provider:            # Diretório de documentos do dispositivo
  uuid:                     # Geração de IDs únicos
```

---

## Princípios de UX

- **Entrada em menos de 3s** — campo de texto inteligente que interpreta valor e descrição juntos (ex: `15,90 café`)
- **Visão em 1 olhar** — dashboard com saldo hero, resumo mensal e últimas movimentações na mesma tela
- **Zero ruído** — hierarquia clara, densidade baixa, muito respiro entre blocos
- **Offline primeiro** — nenhuma funcionalidade depende de rede; backup é local

---

## Roadmap

- [ ] Metas financeiras
- [ ] Orçamentos por categoria
- [ ] Múltiplas contas com saldo individual
- [ ] Patrimônio líquido
- [ ] Transações recorrentes
- [ ] Widget de saldo para a tela inicial
- [ ] Importação de extrato (OFX/CSV)

---

## Licença

MIT © Juliano
