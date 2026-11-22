# Especificação Técnica — Ticket #58: Atualizar Toolchain Rust para 1.100.0 nas Imagens de CI

- **Ticket:** [#58](https://gambi.2lp.in/lumen/gost-ci/issues/58)
- **Branch:** `feat/58-atualizar-toolchain-rust-para-1-100-0`
- **Autoridade Normativa:** GOST v3.0.0 (`tier: fundamental`), Kollontai v2.2.0 (`tier: tactical`)

---

## 1. Contexto & Motivação

Com o avanço do padrão Kollontai para a versão `2.2.0`, fixou-se a exigência canônica de `rustc >= 1.100.0` para toda a stack Rust. As imagens conteinerizadas do ecossistema de CI (`gost-ci-rust`, `gost-ci-cross`, `gost-ci-wasm`, `gost-ci-gui`, `gost-ci-android` e a derivada `gost-ci-lauda`) devem ser atualizadas para embutir nativamente o Rust 1.100.0.

---

## 2. Decisão Arquitetural

### 2.1 Atualização de `ENV RUST_VERSION=1.100.0`
Os Dockerfiles das seguintes imagens passam a declarar `ENV RUST_VERSION=1.100.0`:
- `images/rust/Dockerfile`
- `images/cross/Dockerfile`
- `images/wasm/Dockerfile`
- `images/gui/Dockerfile`
- `images/android/Dockerfile`

### 2.2 Tags Canônicas de Imagem
No workflow `.forgejo/workflows/build-images.yml`, a tag canônica versionada das imagens baseadas em Rust passa de `:1.99.1` para `:1.100.0` (preservando também a tag `:latest`).

### 2.3 Auditoria e Paridade
- `tests/test-cross-multiarch.sh` valida a presença de `RUST_VERSION=1.100.0` em `images/cross/Dockerfile`.
- `tests/test-docker-canonical-tags.sh` audita a matriz de tags garantindo a presença da tag `:1.100.0` no workflow de publicação.

---

## 3. Árvore de Decisões e Alternativas Descartadas (Para a Natasha)

- **Alternativa Descartada 1: Atualizar apenas `gost-ci-cross` e manter `rust` e `wasm` em 1.99.1.**
  - *Motivo do Descarte:* Cria assimetria e inconsistências sutis de compilação entre a etapa de validação (`cargo check`/`test` em `gost-ci-rust`) e a etapa de empacotamento (`cargo zigbuild` em `gost-ci-cross`).
- **Alternativa Descartada 2: Usar toolchain dinâmica (`stable`) no Dockerfile sem fixar versão.**
  - *Motivo do Descarte:* Fere o princípio da hermeticidade e determinismo de compilação estabelecido pelo padrão GOST.

---

## 4. Critérios de Aceite e Matriz de Testes (Fase 4 - Red Test)

1. `test-cross-multiarch.sh`:
   - Verifica `RUST_VERSION=1.100.0` em `images/cross/Dockerfile`.
2. `test-docker-canonical-tags.sh`:
   - Valida que as 5 imagens Rust possuem `:1.100.0` e `:latest` no workflow Kaniko.

---

## 5. Resultados de Validação (Quality Gate)
- **Suíte Normativa:** Todas as 21 suítes de teste em `tests/*.sh` executadas com 100% de sucesso.
- **Cobertura de Mutações:** Mutantes eliminados com sucesso em `test-cross-multiarch.sh`, `test-docker-canonical-tags.sh` e suítes correlatas.
- **Auditoria Strict:** `cccp check --strict` aprovado com 24/24 (100% de conformidade).
