# Changelog

## [Unreleased]

### Fixed
- **gui:** incluir `libayatana-appindicator3-dev` e `libdbus-1-dev` na imagem `gost-ci-gui` para os crates `libappindicator-sys` e `libdbus-sys` encontrarem `ayatana-appindicator3-0.1.pc` e `dbus-1.pc` via pkg-config (closes #70)
- **rust:** incluir `libglib2.0-dev` na imagem `gost-ci-rust` para crates dependentes de `glib-sys` encontrarem `glib-2.0.pc` via pkg-config (closes #68)
- **cross:** republicar a imagem `gost-ci-cross` a partir da main — o `:latest` foi sobrescrito fora da esteira sem a camada do `cccp` e o `deploy-banca` do tatupeba morria com `command not found` (closes #64)
- **banca:** republicar a imagem `gost-ci-banca` a partir da main — o `:latest` foi sobrescrito fora da esteira sem a camada do `cccp` e a CI da Banca morria com `command not found` (closes #62)
- **ci:** adicionar `ARG CCCP_CACHEBUST` nos Dockerfiles e `--build-arg` no Kaniko para sempre puxar o `cccp` nightly mais recente (closes #56)
- **android:** incluir `libclang-dev` e `LIBCLANG_PATH` na imagem `gost-ci-android` para bindgen (ex.: `rquickjs-sys`) em builds Rust Android (closes #60)

### Fixes
  - (ci) injetar proxy explicito 172.17.0.1:3142 no kaniko e 01proxy temporario no apt (closes #45)
  - (ci) propagar proxy local de build no kaniko e timeouts defensivos no apt (closes #44)
  - (cross) remover linker musl-gcc em alvos musl x86_64 para evitar SIGSEGV (closes #42)
  - (images) estabilizar php com install-php-extensions, resiliencia sccache e condensar readme (closes #41)
  - (images) isolar dependencias de php e dioxus em espelhos e pacotes locais (closes #40)
  - (cross) instalar binario nativo linux-amd64 do cccp da Generic Package (closes #39)
  - (cross) usar script portatil cccp.sh para evitar mismatch de libc (closes #38)
  - (android) usar base soberana mirror-node trixie com node 24 nativo (#33)

### Features
  - (cross) incluir utilitario cccp nas imagens gost-ci-cross e gost-ci-rust (closes #37)
  - (cross) adicionar cmake na imagem gost-ci-cross para libgit2 (closes #29)
  - (images) adicionar sub-imagens atomicas gost-ci-python e gost-ci-go (closes #28)
  - (wasm) pre-instalar wasm-bindgen, wasm-opt e esbuild (closes #22)
  - (ci) publicar no registry gambi e remover dockerhub (closes #21)
  - (images) criar espelho de imagens upstream e referenciá-las (closes #23)
  - (docker) garantir tags canonicas para todas as imagens (closes #19)
  - (packages) auditar e garantir versao canonica nos workflows (closes #18)
  - (images) adicionar sccache v0.18.0 nas imagens rust, wasm, cross e gui (closes #20)
  - (images) adicionar libxdo-dev nas imagens cross e gui para linkagem desktop (closes #17)
  - (ci) atualizar rust para 1.99.1 e incluir bibliotecas desktop gui (closes #16)
  - (cross) incluir rustfmt e clippy hermeticos na imagem gost-ci-cross (closes #15)
  - (ci) migrar publicacao de containers para Docker Hub (closes #14)
  - (cross) adicionar suporte a alvos multiarch aarch64, musl e windows mingw (closes #13)
  - (images) criar imagem gost-ci-gui com WebKitGTK e áudio para aplicações desktop (resolves #8)
  - (images) criar imagem gost-ci-php com PHP 8.4, Composer e extensões de QA (resolves #7)
  - (images) criar imagem gost-ci-shell com shellspec, shellcheck e shfmt (resolves #6)
  - (images) criar imagem gost-ci-wasm com toolchain Rust e wasm-pack (resolves #5)
  - (infra) bootstrap gost-ci repository and specialized container matrix (closes #1)

## Previous Releases

