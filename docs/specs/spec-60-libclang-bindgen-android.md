# Especificação Técnica — Ticket #60
## Incluir libclang na imagem gost-ci-android para bindgen

### 1. Contexto e Motivação
O job **Build Android APKs** do PR lumen/lacraia#94 falhou no build do core nativo embarcado (`lacraia-jni`): o `bindgen` do `rquickjs-sys 0.9.0` aborta com `Unable to find libclang` (exit 101), porque a imagem `gost-ci-android` não contém libclang em nenhuma camada. No host de desenvolvimento o mesmo build passa, pois há libclang do sistema (`/usr/lib/llvm-*/lib`, `/usr/lib/x86_64-linux-gnu`) descoberta pelo script do consumidor.

Pela norma GOST, imagens de CI são herméticas: as ferramentas de build vêm pré-instaladas nas camadas da imagem (precedente: `docs/specs/spec-22-hermetic-wasm-cross.md`). Corrigir no workflow do consumidor, com passo de instalação em runtime, violaria esse princípio.

### 2. Árvore de Decisões (Registro para a Natasha)
- **Decisão 1: Corrigir a imagem `gost-ci-android`, não o workflow do lacraia**
  - *Alternativa descartada:* `apt-get install libclang-dev` como passo do job consumidor.
  - *Motivo:* Natasha mantém as imagens herméticas e reproduzíveis; instalação em runtime quebra a hermeticidade e teria de ser repetida em cada consumidor que use bindgen.
- **Decisão 2: Pacote `libclang-dev` do Debian trixie + `ENV LIBCLANG_PATH=/usr/lib/llvm-19/lib`**
  - *Alternativa descartada:* Apontar o bindgen para a libclang interna do NDK.
  - *Motivo:* A libclang do NDK serve ao clang do próprio NDK e seu caminho/layout não é contrato público para bindgen de terceiros; o pacote do sistema é o caminho descoberto pelos scripts consumidores (`/usr/lib/llvm-*/lib`) e fica explícito via `LIBCLANG_PATH`.

### 3. Escopo das Alterações
1. `images/android/Dockerfile`: `libclang-dev` na lista apt da seção 1 e `ENV LIBCLANG_PATH=/usr/lib/llvm-19/lib`.
2. `tests/test-android-image.sh`: auditoria de presença (`libclang-dev`, `LIBCLANG_PATH`) e teste de mutação por remoção do pacote.
3. `CHANGELOG.md`: entrada em `[Unreleased] > Fixed`.

### 4. Critérios de Aceite e Verificação
- [ ] `tests/test-android-image.sh` cobre libclang (presença + mutação).
- [ ] Imagem republicada pelo Kaniko (`gost-ci-android:latest` e `:ndk27-sdk34`) após o merge — o lacraia consome `:latest`, sem bump de tag.
- [ ] Job **Build Android APKs** do lumen/lacraia#94 verde, com APK contendo `lib/arm64-v8a/liblacraia_jni.so`.
