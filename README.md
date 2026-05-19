# guitartab

A [Typst](https://typst.app/) package for typesetting guitar tablature, chord diagrams, and fretboard visualizations.

## Usage

```typst
#import "@preview/guitartab:0.1.0": *

// Render a tab staff
#tab-staff((
  (0, 1, none, 2, 3, none),
  (1, 2, 3, none, 0, 1),
))

// Draw a chord diagram
#chord-diagram(
  name: "C",
  fingers: ("x", 3, 2, 0, 1, 0),
)

// Show a fretboard with highlighted notes
#fretboard(
  start-fret: 1,
  end-fret: 5,
  marked-notes: ((0, 3), (1, 2), (2, 0), (3, 0), (4, 1), (5, 0)),
)
```

## API

### `tab-staff(notes, tuning, font-size, bars-per-line)`

Renders guitar tablature. Each column is a 6-element array of fret numbers (`none` for unplayed).

### `chord-diagram(name, fingers, frets, base-fret, size)`

Draws a vertical chord diagram with muted/open markers and finger positions.

### `fretboard(start-fret, end-fret, marked-notes, size)`

Draws a horizontal fretboard with optional highlighted positions.

### Tunings

Predefined tunings in the `tunings` dictionary: `standard`, `drop-d`, `eb`, `open-g`.

## License

MIT
