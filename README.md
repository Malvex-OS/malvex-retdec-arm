# Malvex OS – RetDec ARM Docker Image

[![Docker](https://img.shields.io/badge/docker-image-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![Architecture](https://img.shields.io/badge/arch-arm64-orange?logo=arm&logoColor=white)](#)
[![Ubuntu](https://img.shields.io/badge/base-Ubuntu%2020.04-E95420?logo=ubuntu&logoColor=white)](https://ubuntu.com/)
[![RetDec](https://img.shields.io/badge/tool-RetDec-2E86C1)](https://github.com/avast/retdec)

This repository provides a Docker image for building and running the
[RetDec](https://github.com/avast/retdec) machine-code decompiler on ARM
platforms (for example Apple Silicon / `linux/arm64`).  
It is part of the **Malvex OS** tool ecosystem.

The image is built directly from the official RetDec sources and is designed
to be architecture-agnostic: when you build the image on an ARM host, RetDec
is compiled natively for that ARM architecture; when you build it on x86_64,
it will compile for x86_64 instead.

---

## About Malvex OS

**Malvex OS** is a Linux platform for malware analysis and reverse engineering.

It provides a curated collection of tools for static analysis, malicious
document inspection, and network traffic analysis, allowing analysts to work
in a ready-to-use environment without having to search for, install, or
configure individual tools.

Malvex OS is deployed on top of a clean Ubuntu system and focuses on clarity,
modularity, and control, giving analysts a practical analysis workstation that
can be installed, rebuilt, and extended as needed.

This RetDec ARM Docker image extends that philosophy by providing a clean,
reproducible decompiler environment that can be pulled and used wherever an
ARM-capable Docker engine is available.

---

## Why this image exists

At the time of creating this project, there was no ready-to-use, maintained
RetDec Docker image specifically focused on ARM platforms. Building RetDec
from source can be time-consuming and non-trivial, especially on newer ARM
hardware (e.g. Apple Silicon).

This repository:

- Packages RetDec in a reproducible Docker image targeting ARM (`linux/arm64`).
- Keeps the build close to the official upstream process.
- Aims to be a drop-in component for Malvex OS and other analysis setups.

---

## Requirements

- Docker 20.10+ installed on your system.
- For cross-building (e.g. from x86_64 to `linux/arm64`), Docker Buildx or a
  compatible builder configured in your Docker installation.

---

## Building the image

Clone this repository and build the Docker image locally.

```bash
git clone https://github.com/seifreed/malvex-retdec-arm.git
cd malvex-retdec-arm
```

### Native build on ARM

On an ARM host (such as Apple M1/M2 or an ARM server), you can build the image
directly:

```bash
docker build -t retdec-arm .
```

Docker will automatically use the ARM base image (`ubuntu:focal` for
`linux/arm64`), and RetDec will be compiled natively inside the container.

### Cross-build for ARM with Buildx

If your host is x86_64 but you want to produce an ARM image (for example
`linux/arm64`), use Docker Buildx:

```bash
docker buildx build \
  --platform linux/arm64 \
  -t retdec-arm:linux-arm64 \
  .
```

You can also push directly to a registry:

```bash
docker buildx build \
  --platform linux/arm64 \
  -t your-registry/retdec-arm:latest \
  --push \
  .
```

---

## Using the image

The container entrypoint is set to `retdec-decompiler`, so running the
container without overriding the entrypoint will invoke the decompiler.

To decompile a local binary, mount it into the container and pass it as the
argument:

```bash
docker run --rm \
  -v "$PWD:/work" \
  -w /work \
  retdec-arm \
  /work/your-binary
```

This will produce output files in your current directory (inside `/work` in
the container).

If you prefer an interactive shell inside the image:

```bash
docker run --rm -it \
  -v "$PWD:/work" \
  -w /work \
  --entrypoint /bin/bash \
  retdec-arm
```

Then run RetDec tools manually, for example:

```bash
retdec-decompiler your-binary
```

---

## Notes and limitations

- This image follows the official RetDec build process from source. Building
  can take a significant amount of time and memory, especially on smaller ARM
  devices.
- RetDec itself is in limited maintenance mode, as described in the official
  project README. This image does not change or extend the upstream feature
  set; it only packages it for easier use on ARM-capable Docker hosts.
- For advanced RetDec usage, configuration files, or scripting, refer to the
  upstream documentation and wiki:  
  https://github.com/avast/retdec

---

## Author & project

- **Author / Maintainer:** Marc Rivero Lopez ([@seifreed](https://github.com/seifreed))  
- **Project:** [Malvex OS](https://github.com/seifreed)  
- **Support the author:**  
  [![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-support-FFDD00?logo=buymeacoffee&logoColor=000000)](https://buymeacoffee.com/seifreed)

If you use this image in your workflows, consider starring the repository and
supporting the author via Buy Me A Coffee.

---

## License

This repository only contains a Dockerfile and helper documentation. RetDec
itself is distributed under its own licenses as provided by the upstream
project. Please consult the original RetDec repository for license details:  
https://github.com/avast/retdec
