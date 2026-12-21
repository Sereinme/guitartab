# guitartab

Typeset six-string guitar music in [Typst](https://typst.app/). Write a phrase once and print tablature alone or add a synchronized treble staff. The same input works for short exercises and multi-page scores.

[Read the two-page score *Low Water*](https://github.com/Sereinme/guitartab/releases/download/v0.2.0/Low-Water.pdf) · [Score source](demo.typ) · [Rhythm examples](examples/rhythm.typ) · [Techniques](examples/techniques.typ)

## Install 0.2.0

Use Typst 0.15.1 or newer. Download the [local package ZIP](https://github.com/Sereinme/guitartab/releases/download/v0.2.0/guitartab-0.2.0.zip) and extract it into the `local` directory under your [Typst package path](https://github.com/typst/packages#local-packages). The archive includes the `guitartab/0.2.0/` directories.

| Platform | Extract into |
| --- | --- |
| macOS | `~/Library/Application Support/typst/packages/local/` |
| Linux | `$XDG_DATA_HOME/typst/packages/local/` or `~/.local/share/typst/packages/local/` |
| Windows | `%APPDATA%\typst\packages\local\` |

You should now have `local/guitartab/0.2.0/typst.toml`. Typst downloads CeTZ 0.5.2 and its dependencies on first use. No separate music font is needed. In a checkout you can instead import `"lib.typ"` directly from a file at the root.

## A first phrase

Each event occupies one place in time. Notes in the same event sound together. Strings run from 1 (highest) to 6 (lowest). Fret 0 means the open string, relative to the capo.

```typst
#import "@local/guitartab:0.2.0": *

#let phrase = (
  (notes: ((string: 5, fret: 0), (string: 4, fret: 2))),
  (notes: ((string: 3, fret: 2),), duration: "8"),
  (notes: ((string: 2, fret: 1),), duration: "8"),
  (notes: ((string: 1, fret: 0),), duration: "2"),
)
#tab-line(notes: phrase, tempo: 92)
#tab-score(measures: ((beats: phrase), (beats: phrase)),
  mode: "both", capo: 2, strict: true)
```

## Rhythm and articulation

```typst
#import "@local/guitartab:0.2.0": *

#let eighth(f) = (notes: ((string: 3, fret: f),), duration: "8")
#tab-score(strict: true, measures-per-line: 1, measures: (
  (marker: "A", repeat-start: true, beats: (
    (notes: ((string: 3, fret: 5, techniques: (hammer-on: true)),),
     duration: "8", chord: "C", dynamic: "mp"),
    eighth(7),
    eighth(4) + (tuplet: (3, 2)), eighth(5), eighth(7),
    (notes: ((string: 3, fret: 5, tie: true),), duration: "2"),
  )),
  (repeat-end: true, beats: (
    (notes: ((string: 3, fret: 5),), dots: 1),
    (notes: (), duration: "8"),
    (notes: ((string: 3, fret: 7, techniques: (vibrato: true)),),
     duration: "2", grace: (string: 3, fret: 5)),
  )),
))
```

### Entry points

| Function | Layout |
| --- | --- |
| `tab-line(notes: …)` | One measure at natural width, compressed to fit when possible. The argument is an array of events. |
| `tab-score(measures: …)` | An array of measure dictionaries. Fills the available width, wrapping at bar lines and allowing page breaks between systems. |
| `song(title, measures: …)` | Adds optional `music` and `lyrics` credits, tuning, tempo, capo and a row of `chords` dictionaries for `chord-diagram`. |
| `chord-diagram(name: …, fingers: …)` | Six fret values **from string 6 to 1**. Use `"x"` for a muted string, 0 for an open string. Options include `frets: 5`, `base-fret: 1` and `size: 6em`. |

The three score functions accept `tuning: "standard"`, `capo: 0`, `tempo: none` (BPM), `time: (4, 4)`, `font-size: 9pt` (fret numbers), `mode: "tab"` or `"both"`, and `strict: false`. For scores and songs, `measures-per-line: 4` is an upper bound. A single bar that cannot fit reports the required width. Use a wider container or split the music at a suitable boundary.

### Event reference

| Level | Field | Meaning |
| --- | --- | --- |
| Measure | `beats` | Required array of events. A measure-level `time` takes effect at its start and persists until changed. |
| Measure | `partial` | With `strict: true`, allow a short measure. Overfull measures still fail. A short line accepts `partial: true` directly. |
| Measure | `marker`, `ending` | Section label and ending number. Repeat the number across consecutive bars of the same ending. |
| Measure | `repeat-start`, `repeat-end`, `double-bar` | Boolean bar-line marks. They do not duplicate events. |
| Event | `notes` | Required array. Use `notes: ()` for an explicit rest. All notes share a duration. |
| Event | `duration`, `dots` | Strings `"1"`, `"2"`, `"4"` (default), `"8"`, `"16"` and `"32"`. Zero, one or two dots. |
| Event | `tuplet: (3, 2)` | Place on the first of three equal values in one bar. Their combined length is two of those values. |
| Event | `grace`, `dynamic`, `chord` | A single grace-note dictionary, a marking such as `"mp"`, or a chord label. They add no time. |
| Note | `string`, `fret` | One entry per string per event. Use a nonnegative integer fret or `"x"` for a rhythmic dead note. |
| Note | `tie: true` | Connect this pitch to the next event on the same string, including across a bar or system break. |
| Note | `techniques` | A dictionary of marks. Set `hammer-on`, `pull-off`, `slide-up` or `slide-down` to true on the **starting note**. The next event must have a note on that string. |
| Note | Other techniques | Use `bend: "full"` or `bend: "1/2"`, `vibrato: true`, `palm-mute: true` and `let-ring: true`. Consecutive palm mutes and ringing events share a bracket. |

### Pitch and tuning

The presets are `standard`, `drop-d`, `eb`, `open-g`, `open-d` and `dadgad`. A custom tuning is a six-item array from low to high. For linked staves, include the octave on each note. The written pitch is one octave above the sounding pitch, including the capo. In the absence of key signatures, open strings retain their spelling and other chromatic notes use sharps. Accidentals reset at each bar.

```typst
#import "@local/guitartab:0.2.0": *

#song([Open strings], music: [A. Player], tempo: 80,
  mode: "both", tuning: ("D2", "A2", "D3", "G3", "B3", "E4"),
  chords: ((name: "D", fingers: (0, 0, 0, 2, 3, 2)),),
  measures: ((beats: (
    (notes: ((string: 6, fret: 0),), chord: "D"),
    (notes: ((string: 5, fret: 0),)),
    (notes: ((string: 4, fret: 0),), duration: "2"),
  )),))
```

This version supports one rhythmic voice and simultaneous chords. It does not import Guitar Pro files, derive chord names or play audio.

### Upgrading from 0.1.0

Existing beat-level techniques remain local marks on the first note. To specify an actual connection, move the technique to the starting note. For example, replace `(notes: (n,), techniques: (slide-up: true))` with `(notes: (n + (techniques: (slide-up: true),),))` and follow it with the destination on the same string. Note-level settings take precedence.

Missing durations still default to quarters and incomplete measures remain valid by default. Invalid strings, duplicate strings, unknown tunings and malformed durations now raise diagnostics. The validators `validate-note`, `validate-beat`, `validate-measure` return normalized dictionaries. The library also exports `duration-to-beats`, `get-tuning`, `tunings`, `defaults` and `palette`.

## Development

Run these commands from the checkout root. Python 3.9+ is sufficient for the test runner and ZIP builder.

```sh
typst compile --root . demo.typ demo.pdf
typst compile --root . examples/rhythm.typ rhythm.pdf
python3 tests/run.py
python3 scripts/package.py
```

The tests use Typst's embedded fonts, check diagnostics and compare the installed ZIP's score with the checkout. The ZIP builder writes to `output/release/` by default.

[MIT license](LICENSE)
