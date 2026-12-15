"""Make the bundled pronunciation audio: every word, example sentence and grammar sentence, US female voice.

Uses Kokoro (open-source TTS, runs on this computer). Needs a Python with kokoro-onnx and soundfile,
plus the model files (kokoro-v1.0.onnx, voices-v1.0.bin) and ffmpeg on PATH:

    C:/Users/Soobi/.venvs/kokoro/Scripts/python.exe data/tools/make_audio.py --models C:/Users/Soobi/.venvs/kokoro/models

Writes EnglishApp/Resources/Audio/<accent>-<id>.m4a and EnglishApp/Resources/Audio/index.json
(text -> id). Already-made files are kept, so it can be re-run after adding content.
"""
import argparse
import json
import pathlib
import subprocess
import sys
import tempfile
import time

ROOT = pathlib.Path(__file__).resolve().parents[2]
CONTENT = ROOT / "EnglishApp" / "Resources" / "content.json"
OUT = ROOT / "EnglishApp" / "Resources" / "Audio"

VOICES = {
    "us": ("af_heart", "en-us"),  # American English, female
}


def texts_from_content():
    data = json.loads(CONTENT.read_text(encoding="utf-8"))
    words, sentences = [], []
    for topic in data["topics"]:
        for lesson in topic["lessons"]:
            for w in lesson["words"]:
                words.append(w["en"].strip())
                if w.get("example", "").strip():
                    sentences.append(w["example"].strip())
    sys.path.insert(0, str(pathlib.Path(__file__).parent))
    import build_grammar
    sentences += build_grammar.audio_texts()
    ordered = list(dict.fromkeys(words + sentences))
    return ordered, set(words)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--models", required=True, help="folder with kokoro-v1.0.onnx and voices-v1.0.bin")
    ap.add_argument("--only", choices=list(VOICES), help="make one accent only")
    ap.add_argument("--limit", type=int, default=0, help="first N texts only (for a test)")
    args = ap.parse_args()

    from kokoro_onnx import Kokoro
    import soundfile as sf

    models = pathlib.Path(args.models)
    kokoro = Kokoro(str(models / "kokoro-v1.0.onnx"), str(models / "voices-v1.0.bin"))

    texts, word_set = texts_from_content()
    if args.limit:
        texts = texts[: args.limit]
    OUT.mkdir(parents=True, exist_ok=True)
    index_path = OUT / "index.json"
    index = json.loads(index_path.read_text(encoding="utf-8")) if index_path.exists() else {}
    next_id = max([int(v) for v in index.values()] + [0]) + 1
    for t in texts:
        if t not in index:
            index[t] = f"{next_id:04d}"
            next_id += 1
    index_path.write_text(json.dumps(index, ensure_ascii=False, indent=0, sort_keys=True), encoding="utf-8")

    accents = [args.only] if args.only else list(VOICES)
    with tempfile.TemporaryDirectory() as tmp:
        wav = pathlib.Path(tmp) / "t.wav"
        for accent in accents:
            voice, lang = VOICES[accent]
            made = 0
            start = time.time()
            for i, text in enumerate(texts, 1):
                out = OUT / f"{accent}-{index[text]}.m4a"
                if out.exists():
                    continue
                # Single words a little slower and clearer; sentences at natural speed.
                speed = 0.9 if text in word_set else 1.0
                samples, rate = kokoro.create(text, voice=voice, speed=speed, lang=lang)
                sf.write(str(wav), samples, rate)
                subprocess.run(
                    ["ffmpeg", "-loglevel", "error", "-y", "-i", str(wav),
                     "-af", "silenceremove=start_periods=1:start_threshold=-45dB,areverse,"
                            "silenceremove=start_periods=1:start_threshold=-45dB,areverse,"
                            "apad=pad_dur=0.08",
                     "-ac", "1", "-ar", "24000", "-c:a", "aac", "-b:a", "40k", str(out)],
                    check=True,
                )
                made += 1
                if made % 100 == 0:
                    print(f"{accent}: {i}/{len(texts)} ({time.time() - start:.0f}s)", flush=True)
            print(f"{accent}: done, {made} new files", flush=True)

    total = sum(f.stat().st_size for f in OUT.glob("*.m4a"))
    print(f"OK: {len(texts)} texts, {len(list(OUT.glob('*.m4a')))} files, {total / 1e6:.1f} MB")


if __name__ == "__main__":
    sys.exit(main())
