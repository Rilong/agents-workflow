# Part 1: plan frame

# <Feature> implementation plan

## Goal

<2–3 sentences: what changes and why.>

## Sources

- [<Feature>: spec](<feature>-spec.md)
- [ADR <NNNN>: <title>](../../adr/<NNNN>-<slug>.md)
- `CONTEXT.md` § <section>

## Constraints

- <Standing rule, e.g. foreign keys are constrained without cascades (`.ai/rules/migrations.md`).>
- <Scope limit, e.g. no UI changes.>

## Steps

1. [ ] [Schema](#1-schema)
   - [create_<table>_table 🟢](#create_table_table-)
   - [<Model> 🟢](#appmodelsmodelphp-)
2. [ ] [<Behaviour>](#2-behaviour)
   - [<Name>Test 🟢](#testsfeatureareanametestphp-)
   - [<Model> 🟡](#appmodelsmodelphp--1)
   - [<Action> 🟢](#appactionsactionphp-)
   - [<OldAction> 🔴](#appactionsoldactionphp-)
   - [<Controller> 🟡](#apphttpcontrollerscontrollerphp-)
3. [ ] [Frontend](#3-frontend)
   - [<Component> 🟢](#resourcesjspathcomponentvue-)
4. [ ] [Docs](#4-docs)
   - [<file> 🟡](#docsfilemd-)
- [Verification](#verification)

## At a glance

**🟢 Added: <n> · 🟡 Modified: <n> · 🔴 Deleted: <n>**

| Status | File | Steps |
| --- | --- | --- |
| 🟢 | `database/migrations/xxxx_create_<table>_table.php` | [1](#create_table_table-) |
| 🟢 | `app/Models/<Model>.php` | [1](#appmodelsmodelphp-) · [2](#appmodelsmodelphp--1) |
| 🟢 | `app/Actions/<Action>.php` | [2](#appactionsactionphp-) |
| 🔴 | `app/Actions/<OldAction>.php` | [2](#appactionsoldactionphp-) |
| 🟡 | `app/Http/Controllers/<Controller>.php` | [2](#apphttpcontrollerscontrollerphp-) |
| 🟢 | `tests/Feature/<Area>/<Name>Test.php` | [2](#testsfeatureareanametestphp-) |
| 🟢 | `resources/js/<path>/<Component>.vue` | [3](#resourcesjspathcomponentvue-) |
| 🟡 | `docs/<file>.md` | [4](#docsfilemd-) |

## 1. Schema

<One sentence: what exists once this step is done.>

**Run:** `php artisan migrate`

### Migrations

#### `create_<table>_table` 🟢

<Migration table from part 2.>

### Models

#### `app/Models/<Model>.php` 🟢

<Model tables from part 2.>

## 2. <Behaviour>

<One sentence: the behaviour that works once this step is done.>

**Run:** `php artisan test --compact tests/Feature/<Area>/<Name>Test.php`

### Tests

#### `tests/Feature/<Area>/<Name>Test.php` 🟢

<Test table from part 2: one row per behaviour, written first by `tester`.>

### Models

#### `app/Models/<Model>.php` 🟡

<Only the rows this step adds or changes.>

### Actions

#### `app/Actions/<Action>.php` 🟢

#### `app/Actions/<OldAction>.php` 🔴

### Controllers / routes

#### `app/Http/Controllers/<Controller>.php` 🟡

## 3. Frontend

<One sentence.>

**Run:** `npm run build`

### Frontend

#### `resources/js/<path>/<Component>.vue` 🟢

## 4. Docs

<One sentence.>

**Run:** —

### Docs

#### `docs/<file>.md` 🟡

<Docs table from part 2.>

## Verification

1. `php artisan migrate`
2. `php artisan test --compact <paths>`
3. `vendor/bin/pint --dirty --format agent`
4. Ask the user to run the full suite: `php artisan test --compact`.

# Part 2: file section templates

Place each template under the file's `####` heading, inside its type group in the step that builds it.

## Migration

### `create_<table>_table` 🟢

Command: `php artisan make:migration create_<table>_table --no-interaction`

| Column | Type | Nullable | Default | FK (on delete) | Notes |
| --- | --- | --- | --- | --- | --- |
| `id` | `bigint` (id) | no | — | — | |
| `<parent>_id` | `foreignId` | no | — | `<parents>.id` (restrict) | |
| `<column>` | `string` | yes | `null` | — | <meaning> |
| `created_at`, `updated_at` | `timestamp` | yes | — | — | |

| Index | Columns | Kind |
| --- | --- | --- |
| `<table>_<a>_<b>_unique` | `<a>`, `<b>` | unique |

### `<existing_table>` 🟡

| | Column | Type | Nullable | Default | FK (on delete) | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| 🟢 | `<column>` | `timestamp` | yes | `null` | — | |
| 🟡 | `<column>` | `string` → `text` | no | — | — | |
| 🔴 | `<column>` | | | | | |

## Enum

### `app/Enums/<Enum>.php` 🟢

| Case | Value | Meaning |
| --- | --- | --- |
| `<CASE>` | `'<value>'` | |

## Model

### `app/Models/<Model>.php` 🟢 / 🟡

Command (new): `php artisan make:model <Model> --factory --no-interaction`

**Casts**

| | Attribute | Cast |
| --- | --- | --- |
| 🟢 | `<attribute>` | `<Enum>::class` |

**Relations**

| | Method | Type | Related |
| --- | --- | --- | --- |
| 🟢 | `<relation>()` | `BelongsTo` | `<Model>` |

**Methods**

| | Signature | Purpose |
| --- | --- | --- |
| 🟢 | `public function <name>(): bool` | <one line> |

**Factory states**

| | State | Sets |
| --- | --- | --- |
| 🟢 | `<state>(int $x)` | `<attribute>` = `$x` |

## DTO / value object

### `app/DTOs/<Name>.php` 🟢

Readonly. <Where it is built and consumed.>

| Property | Type | Meaning |
| --- | --- | --- |
| `$<name>` | `Collection<int, <Model>>` | |

## Support / domain class

### `app/Support/<Area>/<Class>.php` 🟢

Pure, final, no Eloquent. <Role in one line.>

**Constants**

| Constant | Value | Meaning |
| --- | --- | --- |
| `<NAME>` | `0.5` | |

**Methods**

| | Signature | Purpose |
| --- | --- | --- |
| 🟢 | `public function <name>(<Type> $a, int $b): <Return>` | <one line> |

`<name>()` steps:

1. **<Step name>.** <What happens.>
2. **<Step name>.** <What happens.>

## Action

### `app/Actions/<Action>.php` 🟢 / 🟡 / 🔴

**Dependencies** (constructor): `<Class>`, `<Class>`.

| | Signature | Purpose |
| --- | --- | --- |
| 🟢 | `public function handle(<Model> $model): void` | <one line> |
| 🟡 | `private function <name>(...): void` | <what changes> |

`handle()` steps:

1. <Step.>

## Controller / route

### `app/Http/Controllers/<Controller>.php` 🟢 / 🟡

| | Method | URI | Name | Action | Middleware | Request → Response |
| --- | --- | --- | --- | --- | --- | --- |
| 🟢 | `POST` | `/<uri>` | `<name>` | `<Controller>@<method>` | `auth` | `<FormRequest>` → redirect |

## Job / event

### `app/Jobs/<Job>.php` 🟢 / 🟡

| Class | Queue | Payload | Triggered by | Retries / backoff |
| --- | --- | --- | --- | --- |
| `<Job>` | `default` | `<Model> $model` | `<Action>` | 3 / 10s |

## AI agent / prompt

### `app/Ai/Agents/<Agent>.php` 🟡

**Constructor**: <before> → <after>.

| | Prompt section | Before | After |
| --- | --- | --- | --- |
| 🟡 | <section> | <old content> | <new content> |
| 🟢 | <section> | — | <new content> |

## Config

### `config/<file>.php` 🟡

| | Key | Old | New | Notes |
| --- | --- | --- | --- | --- |
| 🔴 | `<a.b>` | `30` | — | |
| 🟡 | `<a.c>` | `20` | `40` | <constraint, e.g. multiple of 20> |

## Frontend component

### `resources/js/<path>/<Component>.vue` 🟢 / 🟡

| | Prop | Type | Required |
| --- | --- | --- | --- |
| 🟢 | `<prop>` | `<Type>` | yes |

| | Emit | Payload |
| --- | --- | --- |
| 🟢 | `<event>` | `<Type>` |

Inertia page props read: `<prop>`, `<prop>`.

## Docs

### `docs/<file>.md` 🟡

| | Section | Change |
| --- | --- | --- |
| 🟡 | <section> | <change> |

## Test

Command (new): `php artisan make:test --pest <Name>Test --no-interaction` (`--unit` for unit tests).

### `tests/Feature/<Area>/<Name>Test.php` 🟢 / 🟡

| | Spec | Case | Proves |
| --- | --- | --- | --- |
| 🟢 | R1.1 | `it('<scenario name from the spec>')` | <behaviour it locks down> |
| 🟢 | — | `it('<edge case found while planning>')` | <behaviour; confirm with the user> |
