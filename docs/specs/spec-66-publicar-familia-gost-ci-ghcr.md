# Spec #66 — Publicar a família gost-ci no GHCR

- **Ticket:** [#66](https://gambi.2lp.in/lumen/gost-ci/issues/66)
- **Branch:** `feat/66-publicar-a-familia-gost-ci-no-ghcr`
- **Decisão de origem:** Lumen, 2026-12-15 — imagens de contêiner locais
  abandonadas; a família `gost-ci` migra pro GHCR (fluxo “checks fora,
  publica em casa”).

## Problema

As 13 imagens da família (`rust`, `cross`, `deploy`, `wasm`, `shell`,
`php`, `gui`, `lauda`, `banca`, `flutter`, `android`, `python`, `go`)
são construídas pelo workflow `.forgejo/workflows/build-images.yml`
(Kaniko) e publicadas apenas em `gambi.2lp.in/lumen/gost-ci-*`. Fora
da fábrica, o pull é anônimo-negado na prática para os runners do
GitHub Actions — é o bloqueio que impede o consumo da imagem
hermética nos checks externos (piloto lunokhod, 2026-12-15).

## Correção

Novo workflow `.github/workflows/build-images.yml`, executado no
espelho público (github.com/lumenpink/gost-ci), que:

1. Constrói cada imagem do mesmo `images/<nome>/Dockerfile`, com a
   mesma grafo de dependências entre jobs (ondas) do workflow atual
   e o mesmo `CCCP_CACHEBUST=<sha>-<run_id>`.
2. Publica em `ghcr.io/lumenpink/gost-ci-<nome>` com as tags de hoje:
   `latest` + a tag de versão canônica de cada imagem (matriz do
   `tests/test-docker-canonical-tags.sh`, estendida a `python:3.11`
   e `go:1.24`).
3. Autentica no GHCR só com o `GITHUB_TOKEN` do próprio Actions
   (`permissions: packages: write`) — nenhuma credencial pessoal,
   nenhum segredo novo.
4. Dispara em `push` pra `main` e `workflow_dispatch`, com a mesma
   detecção de mudanças por diretório `images/<nome>/` do workflow
   da Forgejo.

Pré-condição verificada em 2026-12-15: as bases `mirror-*` e os
pacotes genéricos (`cccp`/`lunokhod`/`gossnab` nightly) da Gambi já
respondem à leitura anônima (token anônimo de registry emite e o
manifest retorna 200; download de pacote genérico retorna 200).
Logo, os Dockerfiles atuais constroem em runner público **sem
alteração** — nenhum `FROM` muda neste ticket.

## Fora de escopo

- Trocar o host nos `ci.yml` dos repos consumidores (onda 2).
- Desligar a publicação no registro local: o workflow `.forgejo`
  fica intocado e segue publicando em `gambi.2lp.in` até a onda 2.
- A base da `gost-ci-lauda` segue `gambi.2lp.in/lumen/gost-ci-rust`
  neste ticket (mesma observação da onda 2).

## Aceite

- Run do workflow no GitHub conclui verde a partir do merge deste PR
  (o push do espelho dispara o Actions na `main`).
- As 13 imagens existem em `ghcr.io/lumenpink/gost-ci-*` com
  `latest` + tag canônica, com visibilidade pública.
- Pull anônimo (sem login) de
  `ghcr.io/lumenpink/gost-ci-cross:latest` provado por token
  anônimo de registry + leitura de manifest (e blobs, se viável).
- `tests/test-ghcr-workflow.sh` verde; README e catálogo apontam o
  GHCR como host de publicação.
