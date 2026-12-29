# Makeoke: karaoke-gen on local CPU

This container runs the [karaoke-gen](https://github.com/nomadkaraoke/karaoke-gen) local CLI. It can download a source from YouTube and process it on the host CPU. Audio separation and Whisper transcription can take a long time on CPU; the default Whisper model is `base` to keep the first run practical. Set `WHISPER_MODEL_SIZE=small` or `medium` for higher accuracy at the cost of speed and memory.

## Requirements

- Docker Engine with Docker Compose v2
- Internet access for the YouTube download and initial model downloads
- Enough free disk space for downloaded media, models, and rendered output

## Build

```sh
docker compose build
```

## Process a YouTube URL

Pass the URL, artist, and title as the CLI's three positional arguments. Use a URL and media you have the right to download and process.

```sh
docker compose run --rm karaoke-gen \
  'https://www.youtube.com/watch?v=VIDEO_ID' \
  'Artist Name' \
  'Song Title'
```

Generated files are written in karaoke-gen's working directory, mounted at `./output` on the host. The named `karaoke-models` volume keeps downloaded Whisper/model files between runs.

For an instrumental-only render with no synchronized lyrics:

```sh
docker compose run --rm karaoke-gen --skip-lyrics \
  'https://www.youtube.com/watch?v=VIDEO_ID' \
  'Artist Name' \
  'Song Title'
```

## Tune CPU and memory

Compose defaults to four CPU cores and an 8 GiB memory cap. Override them for your machine:

```sh
KARAOKE_CPUS=8 KARAOKE_MEMORY=16g KARAOKE_THREADS=8 \
WHISPER_MODEL_SIZE=small \
docker compose run --rm karaoke-gen \
  'https://www.youtube.com/watch?v=VIDEO_ID' 'Artist Name' 'Song Title'
```

`WHISPER_MODEL_SIZE` accepts `tiny`, `base`, `small`, `medium`, or `large`. CPU audio separation is substantially slower than GPU processing. You can also use any other `karaoke-gen` CLI options before the three positional arguments; see `docker compose run --rm karaoke-gen --help`.

## Configure a transcription provider

Local Whisper is installed and selected by default (`WHISPER_DEVICE=cpu`). To use AudioShake instead, pass its token as an environment variable without putting it in this file:

```sh
AUDIOSHAKE_API_TOKEN='your-token' docker compose run --rm \
  -e AUDIOSHAKE_API_TOKEN karaoke-gen \
  'https://www.youtube.com/watch?v=VIDEO_ID' 'Artist Name' 'Song Title'
```
