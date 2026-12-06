---
name: voice-transcription
description: Transcribe voice messages, audio and video recordings. Runs on the lab station (HULD) over SSH via the Malnus Transcription pipeline, never locally. Use for any .ogg, .opus, .m4a, .mp3, .mp4 or chat voice attachment the user wants as text.
---

# Voice transcription: lab station only

Authority: `C:\Users\filip\Nextcloud\Malnus Workspace\Transcription\voice_transcription_skill\AGENTS.md`. Read it before the first run. Text transcripts use `Transcription\AGENTS.md` instead.

## Rule

1. Transcribe on the lab station (`huld-@10.91.51.100`, HULD) over SSH, through `tools/transcribe/transcribe_remote.sh` in that folder.
2. Probe first. Windows form from `lab-remote-access\README.md`: `ssh -o IdentitiesOnly=yes -i "$env:USERPROFILE\.ssh\id_lab" huld-@10.91.51.100 "echo ok"`. Proceed only on `ok`.
3. Station unreachable, key missing or not on the lab LAN: stop, name the failed check, wait for explicit user input. No retry loop, no other method in the same turn.
4. Never transcribe locally. No `pip install faster-whisper` or `whisper`, no model download (a 3.4 GB local run on 2026-10-02 had to be deleted).
5. The station only transcribes. Cleanup and the meeting note are written locally by the pipeline.

## Chat attachment, one file

1. Copy it into `Transcription\voice_records_todo\`.
2. Run `transcribe_remote.sh "<file name>"` from `voice_transcription_skill`.
3. Report the raw transcript path in `transcriptions\archive\` and the note path in `clean\`. The original moves to `voice_records_todo\done-check-remove\`.

## Language

Do not force a language. Check the detected language first. A voice message forced to Czech came out as garbage when it was English.
