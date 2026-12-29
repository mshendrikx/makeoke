FROM python:3.11-slim

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    WHISPER_DEVICE=cpu \
    WHISPER_MODEL_SIZE=base \
    OMP_NUM_THREADS=2 \
    MKL_NUM_THREADS=2 \
    TORCH_NUM_THREADS=2 \
    HF_HOME=/models/huggingface \
    XDG_CACHE_HOME=/models/cache

RUN apt-get update && apt-get install -y --no-install-recommends \
      ffmpeg \
      libsndfile1 \
      libgomp1 \
      build-essential \
      ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install CPU-only PyTorch first so the package extras do not pull CUDA wheels.
COPY constraints.txt /tmp/constraints.txt
RUN python -m pip install --upgrade pip \
    && python -m pip install 'torch==2.16.0+cpu' 'torchaudio==2.11.1+cpu' --index-url https://download.pytorch.org/whl/cpu \
    && python -m pip install -c /tmp/constraints.txt 'karaoke-gen[local-whisper]' \
    && apt-get purge -y --auto-remove build-essential \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work
ENTRYPOINT ["karaoke-gen"]
