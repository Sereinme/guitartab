"""Import a single-voice GP5 lead track into a local guitartab score.

Run with uv run --with PyGuitarPro==0.11 python scripts/import_lead.py FILE.
This imports written bars, without unrolling repeats or rendering audio.
"""
import argparse
from collections import Counter
import json
from pathlib import Path
import guitarpro

ROOT = Path(__file__).resolve().parents[1]


def note_name(midi):
    names = "C C# D D# E F F# G G# A A# B".split()
    return names[midi % 12] + str(midi // 12 - 1)


def convert(song, track):
    if len(track.strings) != 6 or track.isPercussionTrack:
        raise ValueError("Select a six-string guitar part")
    bars, stream = [], []
    counts = Counter()
    for measure in track.measures:
        path = f"bar {measure.number}"
        voices = [[b for b in v.beats if b.status.name != "empty"] for v in measure.voices]
        voices = [v for v in voices if v]
        if len(voices) != 1:
            raise ValueError(f"{path}: expected one non-empty voice")
        head = measure.header
        time = [head.timeSignature.numerator, head.timeSignature.denominator.value]
        events = []
        bar = {"beats": events, "time": time, "number": measure.number}
        if head.marker:
            bar["marker"] = head.marker.title
        if head.isRepeatOpen:
            bar["repeat-start"] = True
        if head.repeatClose > 0:
            bar["repeat-end"] = True
        cursor = remaining = 0
        for beat in voices[0]:
            if beat.start != measure.start + cursor:
                raise ValueError(f"{path}: discontiguous beat at {cursor}")
            d = beat.duration
            cursor += d.time
            event = {"duration": str(d.value), "notes": []}
            if beat.text:
                event["text"] = beat.text.strip()
            if d.isDotted:
                event["dots"] = 1
            ratio = d.tuplet.enters, d.tuplet.times
            if ratio == (3, 2):
                if not remaining:
                    event["tuplet"] = ratio
                    remaining = 3
                    counts["triplets"] += 1
                remaining -= 1
            elif ratio != (1, 1) or remaining:
                raise ValueError(f"{path}: unsupported or incomplete tuplet")
            events.append(event)
            stream.append((measure.number, event, beat))
        if remaining or cursor != head.length:
            raise ValueError(f"{path}: incomplete bar or tuplet")
        bars.append(bar)

    for index, (number, event, beat) in enumerate(stream):
        previous = stream[index - 1][1]["notes"] if index else []
        following = stream[index + 1][2].notes if index + 1 < len(stream) else []
        for src in beat.notes:
            string = src.string
            path = f"bar {number}, string {string}"
            if src.type.name == "tie":
                origin = next((n for n in previous if n["string"] == string), None)
                if not origin or origin["fret"] != src.value:
                    raise ValueError(f"{path}: orphan tie")
                origin["tie"] = True
                counts["tie"] += 1
            fret = "x" if src.type.name == "dead" else src.value
            if fret == "x":
                counts["dead"] += 1
            note = {"string": string, "fret": fret}
            event["notes"].append(note)
            fx = src.effect
            tech = {}
            for key, enabled in (("accent", fx.accentuatedNote), ("staccato", fx.staccato),
                                 ("vibrato", fx.vibrato), ("palm-mute", fx.palmMute),
                                 ("let-ring", fx.letRing)):
                if enabled:
                    tech[key] = True
            target = next((n for n in following if n.string == string), None)
            if fx.hammer or any(sl.name in ("legatoSlideTo", "shiftSlideTo") for sl in fx.slides):
                if target is None or target.value == src.value:
                    raise ValueError(f"{path}: ambiguous connection")
                up = target.value > src.value
                if fx.hammer:
                    tech["hammer-on" if up else "pull-off"] = True
                else:
                    tech["slide-up" if up else "slide-down"] = True
                    if any(sl.name == "legatoSlideTo" for sl in fx.slides):
                        tech["legato"] = True
            for sl in fx.slides:
                if sl.name not in ("legatoSlideTo", "shiftSlideTo"):
                    tech[{"outDownwards": "slide-out-down", "outUpwards": "slide-out-up",
                          "intoFromBelow": "slide-in-up", "intoFromAbove": "slide-in-down"}[sl.name]] = True
            if fx.bend:
                # PyGuitarPro uses 12 time divisions and quarter-tone increments.
                tech["bend"] = [[p.position, p.value / 4] for p in fx.bend.points]
                counts["points"] += len(fx.bend.points)
            if fx.harmonic:
                if type(fx.harmonic).__name__ != "NaturalHarmonic":
                    raise ValueError(f"{path}: non-natural GP harmonic needs manual specification")
                tech["harmonic"] = "natural"
            if fx.grace:
                if "grace" in event:
                    raise ValueError(f"{path}: only one grace note per event is supported")
                event["grace"] = {"string": string, "fret": fx.grace.fret,
                                  "transition": fx.grace.transition.name}
                counts["grace"] += 1
            if tech:
                note["techniques"] = tech
                counts.update(tech.keys())
    return {
        "title": song.title.strip(), "subtitle": song.subtitle, "artist": song.artist, "album": song.album,
        "music": song.music, "words": song.words, "tempo": song.tempo, "tempo-name": song.tempoName,
        "tuning": [note_name(s.value) for s in reversed(track.strings)], "capo": track.offset,
        "measures": bars,
    }, counts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--track", type=int, default=1)
    parser.add_argument("--encoding", default="cp1252", help="GP5 text encoding, e.g. gbk for older Chinese files")
    parser.add_argument("--chords", type=Path, help="Optional JSON mapping bar numbers to chord-name arrays")
    parser.add_argument("--out", type=Path, default=ROOT / "local-scores/lead.json")
    args = parser.parse_args()
    song = guitarpro.parse(str(args.source), encoding=args.encoding)
    if not 1 <= args.track <= len(song.tracks):
        parser.error("track number is out of range")
    data, counts = convert(song, song.tracks[args.track - 1])
    if args.chords:
        harmony = json.loads(args.chords.read_text(encoding="utf-8"))
        for bar in data["measures"]:
            names = harmony.get(str(bar["number"]), [])
            if names:
                bar["harmony"] = "   /   ".join(names)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    events = [b for m in data["measures"] for b in m["beats"]]
    print(len(data["measures"]), "bars,", len(events), "events,",
          sum(len(b["notes"]) for b in events), "notes")
    print(dict(counts))


if __name__ == "__main__":
    main()
