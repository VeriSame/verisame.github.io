# Builds llama-quantize, the llama.cpp program that shrinks a model, from one exact commit.
FROM docker.io/library/ubuntu@sha256:b7521181b30c566b297c6b60a0a59124213353c05552c67c76285ffef2866486
# Ubuntu packages are locked to one archive snapshot (UBUNTU_SNAPSHOT, from the settings file).
ARG LLAMA_COMMIT
ARG UBUNTU_SNAPSHOT
COPY Containerfile /build-evidence/Containerfile
# The snapshot server needs HTTPS, but the base image has no certificate store yet. apt still checks every
# package list against Ubuntu's signing key, the same protection as the plain HTTP mirrors it replaces.
RUN test -n "$UBUNTU_SNAPSHOT" \
 && sed -i -e "s#http://archive.ubuntu.com/ubuntu/#https://snapshot.ubuntu.com/ubuntu/$UBUNTU_SNAPSHOT/#" \
      -e "s#http://security.ubuntu.com/ubuntu/#https://snapshot.ubuntu.com/ubuntu/$UBUNTU_SNAPSHOT/#" \
      /etc/apt/sources.list.d/ubuntu.sources \
 && echo 'Acquire::https::snapshot.ubuntu.com::Verify-Peer "false";' > /etc/apt/apt.conf.d/50snapshot \
 && apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates cmake g++ gcc git make
RUN git init -q /src && cd /src \
 && git fetch -q --depth 1 https://github.com/ggml-org/llama.cpp.git "$LLAMA_COMMIT" \
 && git checkout -q FETCH_HEAD \
 && test "$(git rev-parse HEAD)" = "$LLAMA_COMMIT"
RUN cp /src/src/llama-quant.cpp /build-evidence/llama-quant.cpp \
 && cd /src && cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF \
      -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_SERVER=OFF \
      -DLLAMA_BUILD_UI=OFF -DLLAMA_OPENSSL=OFF -DLLAMA_CURL=OFF -DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
 && cmake --build build --target llama-quantize -j 4
# Record what was used. "fused multiply-add instructions" is the floating-point setting.
RUN { . /etc/os-release; echo "$PRETTY_NAME"; gcc --version | head -1; cmake --version | head -1; \
      echo "ubuntu snapshot: $UBUNTU_SNAPSHOT"; \
      echo "llama.cpp commit: $(git -C /src rev-parse HEAD)"; sha256sum /src/build/bin/llama-quantize; \
      echo "compile command:"; grep '"command"' /src/build/compile_commands.json | grep 'ggml-quants\.c'; \
      echo "fused multiply-add instructions: $(objdump -d "$(find /src/build -name 'ggml-quants.c.o')" | grep -c vfmadd)"; \
      dpkg-query -W; } > /environment.txt
RUN cp /environment.txt /build-evidence/environment.txt \
 && cd /build-evidence \
 && sha256sum Containerfile llama-quant.cpp environment.txt > SHA256SUMS
