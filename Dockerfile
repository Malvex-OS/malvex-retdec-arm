FROM ubuntu:focal AS builder

RUN useradd -m retdec
WORKDIR /home/retdec
ENV HOME=/home/retdec

RUN apt-get -y update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
        build-essential \
        cmake \
        git \
        python3 \
        doxygen \
        graphviz \
        upx \
        openssl \
        libssl-dev \
        zlib1g-dev \
        autoconf \
        automake \
        pkg-config \
        m4 \
        libtool \
        python-is-python3 && \
    rm -rf /var/lib/apt/lists/*

USER retdec

# Clone and build RetDec from source.
# This Dockerfile is intentionally architecture-agnostic:
# when built on an ARM host (e.g. linux/arm64), RetDec is
# compiled natively for that architecture.
RUN git clone https://github.com/avast/retdec && \
    cd retdec && \
    mkdir build && \
    cd build && \
    cmake .. \
        -DCMAKE_INSTALL_PREFIX=/home/retdec/retdec-install \
        -DCMAKE_BUILD_TYPE=Release && \
    make -j2 && \
    make install

FROM ubuntu:focal

RUN useradd -m retdec
WORKDIR /home/retdec
ENV HOME=/home/retdec

RUN apt-get -y update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y \
        openssl \
        graphviz \
        upx \
        python3 && \
    rm -rf /var/lib/apt/lists/*

USER retdec

COPY --from=builder /home/retdec/retdec-install /retdec-install

ENV PATH=/retdec-install/bin:$PATH

ENTRYPOINT ["retdec-decompiler"]
