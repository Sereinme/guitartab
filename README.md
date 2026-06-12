# guitartab

A [Typst](https://typst.app/) package for typesetting guitar tablature, chord diagrams, and fretboard visualizations.

## Usage

```typst
#import "@preview/guitartab:0.1.0": *

// Render a full tab score
#tab-score(
  measures: (
    (beats: (
      (notes: ((string: 5, fret: 0), (string: 4, fret: 2)), duration: "4"),
      (notes: ((string: 3, fret: 2),), duration: "4"),
    )),
    (beats: (
      (notes: ((string: 1, fret: 0), (string: 2, fret: 1)), duration: "4"),
      (notes: ((string: 3, fret: 0),), duration: "4"),
    )),
  ),
)

// Or use the simplified single-line API
#tab-line(
  notes: (
    (notes: ((string: 5, fret: 0),), duration: "4"),
    (notes: ((string: 4, fret: 2),), duration: "4"),
    (notes: ((string: 3, fret: 2),), duration: "4"),
    (notes: ((string: 2, fret: 1),), duration: "4"),
  ),
)
```

## API

### `tab-score(measures, tuning, capo, tempo, time, measures-per-line, font-size)`

Renders a complete guitar tablature score with support for measures, bar lines, repeats, time signatures, and technique notation.

- `measures` (array): Array of measure dictionaries with `beats` key. Each beat is a dictionary with `notes` (array of note dicts) and optional `duration`.
- `tuning` (str or array): Tuning name (`"standard"`, `"drop-d"`, `"eb"`, `"open-g"`, `"open-d"`, `"dadgad"`) or custom 6-element array.
- `measures-per-line` (int): Number of measures per staff line before wrapping (default: 4).

### `tab-line(notes, tuning, capo, tempo, time, font-size)`

Simplified single-measure tab staff. `notes` uses the same beat format as a measure's beats array.

### Beat format

```typst
(note1, note2, ...).map(note => (
  notes: note.map(n => (string: n.at(0), fret: n.at(1))),
  duration: "4",    // optional, defaults to quarter note
  techniques: (...), // optional: hammer-on, pull-off, slide-up, slide-down, bend, vibrato
))
```

### `chord-diagram(name, fingers, frets, base-fret, size)`

Draws a vertical chord diagram with muted/open markers and finger positions.

- `fingers` (array): 6-element array (6th → 1st string). Fret number, `0` = open, `x` = muted, integer = fret position.

```typst
#chord-diagram(
  name: "C",
  fingers: ("x", 3, 2, 0, 1, 0),
)
```

### Tunings

Predefined tunings in the `tunings` dictionary: `standard`, `drop-d`, `eb`, `open-g`, `open-d`, `dadgad`. Use `get-tuning(name)` to resolve a tuning name to its note array.

## Supported techniques

- Hammer-on (`hammer-on`)
- Pull-off (`pull-off`)
- Slide up/down (`slide-up`, `slide-down`)
- Bend (`bend`: `"full"` or `"1/2"`)
- Vibrato (`vibrato`)

## License

MIT
