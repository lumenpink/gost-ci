# Spec #64 — Republicar a imagem gost-ci-cross

- **Ticket:** [#64](https://gambi.2lp.in/lumen/gost-ci/issues/64)
- **Branch:** `fix/64-republicar-cross`
- **Tickets espelho:** tatupeba#33, banca#79 (mesma família do #62)

## Defeito

O job `deploy-banca` do tatupeba (run 3183, job 13693) falha no
passo `cccp package upload` com `cccp: command not found` (exit
127), dentro da `gost-ci-cross`. O pacote `gost-ci-cross:latest` foi
sobrescrito fora da esteira em 2026-12-13 09:43 -03, junto da tag
`1.99.1` (anterior ao bump 1.100.0 desta main), sem a camada do trio
canônico. O Dockerfile desta main está correto e a detecção de
mudanças da esteira nunca autocorrige uma sobrescrita externa.

## Correção

Comentário datado no cabeçalho de `images/cross/Dockerfile`
registrando a republicação forçada — mesmo procedimento do #62 para
a banca. O toque dispara só o job `build-cross`; o Kaniko recebe
`CCCP_CACHEBUST` novo e rebaixa a camada do trio sem cache. Nenhuma
instrução muda; nenhuma outra imagem é rebuildada.

## Aceite

- Run da `build-images.yml` pós-merge executa `Build & Push
  gost-ci-cross` e o pacote `latest` ganha `created_at` novo.
- Run novo na main do tatupeba conclui o `deploy-banca` verde
  (verificado no tatupeba#33; depende da cópia local do runner
  acompanhar o registro — política de pull é do host,
  tulipa-infra#135).
