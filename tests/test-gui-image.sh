#!/usr/bin/env bash
# ==============================================================================
# Teste de Conformidade — Imagem gost-ci-gui (#70)
# ==============================================================================
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCKERFILE="$REPO_ROOT/images/gui/Dockerfile"
WORKFLOW="$REPO_ROOT/.forgejo/workflows/build-images.yml"
GHCR_WORKFLOW="$REPO_ROOT/.github/workflows/build-images.yml"

echo "🧪 [TESTE] Verificando especificações da imagem gost-ci-gui..."

# 1. Existência do Dockerfile
if [ ! -f "$DOCKERFILE" ]; then
    echo "❌ FALHA: Dockerfile não encontrado em $DOCKERFILE"
    exit 1
fi
echo "✓ Dockerfile presente em images/gui/Dockerfile"

# 1.1 Base Node Bookworm soberana
grep -q "FROM gambi.2lp.in/lumen/mirror-node:24-bookworm-slim" "$DOCKERFILE" || { echo "❌ FALHA: Base mirror-node:24-bookworm-slim ausente em $DOCKERFILE"; exit 1; }
echo "✓ Imagem base soberana mirror-node:24-bookworm-slim configurada"

# 2. Toolchain Rust canônica
grep -q "ENV RUST_VERSION=1.100.0" "$DOCKERFILE" || { echo "❌ FALHA: RUST_VERSION=1.100.0 ausente em $DOCKERFILE"; exit 1; }
grep -q "rustup component add rustfmt clippy" "$DOCKERFILE" || { echo "❌ FALHA: componentes rustfmt/clippy ausentes em $DOCKERFILE"; exit 1; }
echo "✓ Toolchain Rust 1.100.0 com rustfmt e clippy configurada"

# 3. Ferramentas canônicas do ecossistema (cccp, lunokhod, gossnab)
grep -q "generic/cccp/nightly/cccp-linux-amd64" "$DOCKERFILE" || { echo "❌ FALHA: provisão do cccp ausente em $DOCKERFILE"; exit 1; }
grep -q "generic/lunokhod/nightly/lunokhod-linux-amd64" "$DOCKERFILE" || { echo "❌ FALHA: provisão do lunokhod ausente em $DOCKERFILE"; exit 1; }
grep -q "generic/gossnab/nightly/gossnab-linux-amd64" "$DOCKERFILE" || { echo "❌ FALHA: provisão do gossnab ausente em $DOCKERFILE"; exit 1; }
echo "✓ Ferramentas canônicas cccp, lunokhod e gossnab declaradas"

# 4. pkg-config presente (pré-requisito dos bindings de sistema)
grep -q "pkg-config" "$DOCKERFILE" || { echo "❌ FALHA: pkg-config ausente em $DOCKERFILE"; exit 1; }
echo "✓ pkg-config configurado para bindings de sistema"

# 5. Pilha desktop já consolidada (glib, WebKitGTK, xdo)
grep -q "libglib2.0-dev" "$DOCKERFILE" || { echo "❌ FALHA: libglib2.0-dev ausente em $DOCKERFILE (glib-2.0.pc não seria encontrado pelo pkg-config)"; exit 1; }
grep -q "libwebkit2gtk-4.1-dev" "$DOCKERFILE" || { echo "❌ FALHA: libwebkit2gtk-4.1-dev ausente em $DOCKERFILE (webkit2gtk-4.1.pc não seria encontrado pelo pkg-config)"; exit 1; }
grep -q "libxdo-dev" "$DOCKERFILE" || { echo "❌ FALHA: libxdo-dev ausente em $DOCKERFILE"; exit 1; }
echo "✓ Pilha desktop base configurada: libglib2.0-dev, libwebkit2gtk-4.1-dev e libxdo-dev"

# 6. libayatana-appindicator3-dev para o libappindicator-sys (#70)
grep -q "libayatana-appindicator3-dev" "$DOCKERFILE" || { echo "❌ FALHA: libayatana-appindicator3-dev ausente em $DOCKERFILE (ayatana-appindicator3-0.1.pc não seria encontrado pelo pkg-config)"; exit 1; }
echo "✓ libayatana-appindicator3-dev configurado: ayatana-appindicator3-0.1.pc disponível pro libappindicator-sys"

# 7. libdbus-1-dev para o libdbus-sys da árvore transitória do muiraquita (#70)
grep -q "libdbus-1-dev" "$DOCKERFILE" || { echo "❌ FALHA: libdbus-1-dev ausente em $DOCKERFILE (dbus-1.pc não seria encontrado pelo pkg-config)"; exit 1; }
echo "✓ libdbus-1-dev configurado: dbus-1.pc disponível pro libdbus-sys transitório"

# 8. Declaração nos workflows de publicação (casa e GHCR)
grep -q "gost-ci-gui" "$WORKFLOW" || { echo "❌ FALHA: gost-ci-gui ausente em $WORKFLOW"; exit 1; }
grep -q "ghcr.io/lumenpink/gost-ci-gui" "$GHCR_WORKFLOW" || { echo "❌ FALHA: ghcr.io/lumenpink/gost-ci-gui ausente em $GHCR_WORKFLOW"; exit 1; }
echo "✓ Imagem gost-ci-gui declarada nos workflows build-images.yml (forja e GitHub)"

# 9. Testes de Mutação (Fase 7 GOST)
echo "=== [MUTAÇÃO] Testando sensibilidade contra regressão de imagem base ==="
TMP_MUTANT=$(mktemp)
trap 'rm -f "$TMP_MUTANT"' EXIT
sed 's/mirror-node:24-bookworm-slim/mirror-debian:bookworm-slim/' "$DOCKERFILE" > "$TMP_MUTANT"
if grep -q "FROM gambi.2lp.in/lumen/mirror-node:24-bookworm-slim" "$TMP_MUTANT"; then
    echo "❌ FALHA: Mutante com imagem base trocada passou despercebido!"
    exit 1
fi
echo "✓ Mutante (troca da imagem base) capturado com precisão."

echo "=== [MUTAÇÃO] Testando sensibilidade contra ausência de libayatana-appindicator3-dev (#70) ==="
sed '/libayatana-appindicator3-dev/d' "$DOCKERFILE" > "$TMP_MUTANT"
if grep -q "libayatana-appindicator3-dev" "$TMP_MUTANT"; then
    echo "❌ FALHA: Mutante sem libayatana-appindicator3-dev passou despercebido!"
    exit 1
fi
echo "✓ Mutante (remoção de libayatana-appindicator3-dev) capturado com precisão."

echo "=== [MUTAÇÃO] Testando sensibilidade contra ausência de libdbus-1-dev (#70) ==="
sed '/libdbus-1-dev/d' "$DOCKERFILE" > "$TMP_MUTANT"
if grep -q "libdbus-1-dev" "$TMP_MUTANT"; then
    echo "❌ FALHA: Mutante sem libdbus-1-dev passou despercebido!"
    exit 1
fi
echo "✓ Mutante (remoção de libdbus-1-dev) capturado com precisão."

echo "🎉 [SUCESSO] Todos os critérios de conformidade da imagem gost-ci-gui foram atendidos!"
