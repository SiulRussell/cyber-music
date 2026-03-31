# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

CyberMusic is a single-file Bash terminal music player (`music.sh`) that searches and streams audio from YouTube via `yt-dlp` and `mpv`. The UI uses ANSI escape codes for a cyberpunk aesthetic. Language: Spanish.

## Running

```bash
# Direct search
bash music.sh <search query>

# Interactive mode (no args, prompts for input)
bash music.sh
```

## Dependencies

- `yt-dlp` — YouTube search and audio extraction
- `mpv` — audio playback (uses PulseAudio via `--ao=pulse`)
- `node` — required by yt-dlp for JS runtime (`--js-runtimes node`)

## Architecture

Everything lives in `music.sh`. The flow is:
1. `buscar_audio()` — uses `yt-dlp` to search YouTube and get a stream URL
2. `play_stream()` — streams audio via `mpv` (no download)
3. `download_and_play()` — fallback: downloads to temp mp3, plays, then deletes
4. Main loop prompts for next search after each track finishes

Temp files are written to `/tmp/` and `$HOME/` (cache), cleaned up on exit via `trap`.
