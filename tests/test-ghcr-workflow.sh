#!/usr/bin/env bash
# ==============================================================================
# tests/test-ghcr-workflow.sh — Publicação da família gost-ci no GHCR (#66)
# O workflow .github/workflows/build-images.yml deve construir as 13 imagens
# e publicar em ghcr.io/lumenpink/gost-ci-* com :latest + tag canônica,
# autenticando só com o GITHUB_TOKEN do Actions (packages: write).
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
WORKFLOW="$REPO_ROOT/.github/workflows/build-images.yml"

echo "================================================================="
echo "🧪 [TESTE] Workflow de publicação no GHCR (#66)"
echo "================================================================="

FAILURES=0

if [ ! -f "$WORKFLOW" ]; then
    echo "❌ FALHA: Workflow $WORKFLOW não encontrado!"
    echo "💥 ESPERADO na Fase Red do DD-TDD: o workflow do GHCR ainda não existe."
    exit 1
fi

# Matriz canônica: diretório images/<dir> -> tag de versão (além de :latest)
declare -A CANONICAL_TAGS=(
    ["rust"]="1.100.0"
    ["cross"]="1.100.0"
    ["deploy"]="node24"
    ["wasm"]="1.100.0"
    ["shell"]="0.28.1"
    ["php"]="8.4"
    ["gui"]="1.100.0"
    ["lauda"]="1.100.0"
    ["banca"]="node24"
    ["flutter"]="android34"
    ["android"]="ndk27-sdk34"
    ["python"]="3.11"
    ["go"]="1.24"
)

echo "-> Verificando publicação das 13 imagens em ghcr.io/lumenpink/..."

for dir in "${!CANONICAL_TAGS[@]}"; do
    img="gost-ci-${dir}"
    expected_ver="${CANONICAL_TAGS[$dir]}"
    echo -n "   • $img (esperado: ghcr.io/lumenpink/$img:latest e :$expected_ver, contexto images/$dir)... "

    ok=true
    grep -q "ghcr.io/lumenpink/${img}:latest" "$WORKFLOW" || ok=false
    grep -q "ghcr.io/lumenpink/${img}:${expected_ver}" "$WORKFLOW" || ok=false
    grep -q "images/${dir}" "$WORKFLOW" || ok=false

    if [ "$ok" = true ]; then
        echo "✅ OK"
    else
        echo "❌ FALHOU"
        FAILURES=$((FAILURES + 1))
    fi
done

echo -n "-> Autenticação exclusiva via GITHUB_TOKEN com packages: write... "
if grep -q "packages: write" "$WORKFLOW" && grep -q "secrets.GITHUB_TOKEN" "$WORKFLOW"; then
    echo "✅ OK"
else
    echo "❌ FALHOU"
    FAILURES=$((FAILURES + 1))
fi

echo -n "-> Nenhuma credencial pessoal (GAMBI_2LP_IN_TOKEN) no workflow do GHCR... "
if grep -q "GAMBI_2LP_IN_TOKEN" "$WORKFLOW"; then
    echo "❌ FALHOU (segredo pessoal presente)"
    FAILURES=$((FAILURES + 1))
else
    echo "✅ OK"
fi

# ==============================================================================
# Testes de Mutação — Sensibilidade a Regressões
# ==============================================================================
echo -n "-> [MUTAÇÃO 1] Sensibilidade à ausência da tag canônica... "
TMP_WF=$(mktemp)
cat << 'EOF' > "$TMP_WF"
tags: |
  ghcr.io/lumenpink/gost-ci-cross:latest
EOF
if ! grep -q "ghcr.io/lumenpink/gost-ci-cross:1.100.0" "$TMP_WF"; then
    echo "✅ OK (Detectou ausência da tag 1.100.0)"
else
    echo "❌ FALHOU na mutação 1"
    FAILURES=$((FAILURES + 1))
fi
rm -f "$TMP_WF"

echo -n "-> [MUTAÇÃO 2] Sensibilidade ao host errado (registro local)... "
TMP_WF2=$(mktemp)
cat << 'EOF' > "$TMP_WF2"
tags: |
  gambi.2lp.in/lumen/gost-ci-rust:latest
  gambi.2lp.in/lumen/gost-ci-rust:1.100.0
EOF
if ! grep -q "ghcr.io/lumenpink/gost-ci-rust:latest" "$TMP_WF2"; then
    echo "✅ OK (Detectou host divergente do GHCR)"
else
    echo "❌ FALHOU na mutação 2"
    FAILURES=$((FAILURES + 1))
fi
rm -f "$TMP_WF2"

echo "================================================================="
if [ "$FAILURES" -gt 0 ]; then
    echo "💥 $FAILURES VERIFICAÇÃO(ÕES) NÃO ATENDEM AOS CRITÉRIOS."
    exit 1
else
    echo "🎉 WORKFLOW DO GHCR CONFORME: 13 IMAGENS, TAGS CANÔNICAS, SÓ GITHUB_TOKEN!"
    exit 0
fi
