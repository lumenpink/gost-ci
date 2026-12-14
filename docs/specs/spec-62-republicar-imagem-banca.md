# Spec #62 — Republicar a imagem gost-ci-banca

- **Ticket:** [#62](https://gambi.2lp.in/lumen/gost-ci/issues/62)
- **Branch:** `fix/62-republicar-banca`
- **Ticket espelho:** banca#79

## Defeito

A CI da Banca falha desde 2026-12-13 23:17 -03 com
`cccp: command not found` (exit 127, ~4 s de job). O Dockerfile desta
main está correto (instala e autoverifica o trio canônico desde
2026-11-13), mas o pacote `gost-ci-banca:latest` foi sobrescrito em
2026-12-13 10:01 -03 fora da esteira `build-images.yml`, em lote com
pushes de `gost-ci-cross`/`gost-ci-shell` com tags defasadas
(`1.99.1`). A detecção de mudanças da esteira pula a imagem quando
`images/banca/` não muda, então a sobrescrita nunca se autocorrige.

## Correção

Comentário datado no cabeçalho de `images/banca/Dockerfile`
registrando a republicação forçada. O toque faz a detecção de
mudanças disparar só o job `build-banca` no push do merge; o Kaniko
recebe `CCCP_CACHEBUST=<sha>-<run_id>` novo e rebaixa a camada do
trio canônico sem reaproveitar o cache. Nenhuma instrução do
Dockerfile muda; nenhuma outra imagem é rebuildada.

## Aceite

- Run da `build-images.yml` pós-merge executa `Build & Push
  gost-ci-banca` e o pacote `latest` ganha `created_at` novo.
- CI da Banca volta a passar do passo `cccp hook -i` (verificado no
  ticket banca#79; depende da cópia local do runner acompanhar o
  registro — política de pull é do host, tulipa-infra#135).
