// guitartab demo — test all features
#import "../../lib.typ": *

// ── Simple melody ──
#text(size: 16pt, weight: "bold")[Demo 1: Simple Melody]
#v(1em)

#tab-score(
  tuning: "standard",
  tempo: 120,
  time: (4, 4),
  measures-per-line: 4,
  measures: (
    // Measure 1: quarter notes on G string
    (
      beats: (
        (notes: ((string: 3, fret: 0),), duration: "4"),
        (notes: ((string: 3, fret: 2),), duration: "4"),
        (notes: ((string: 3, fret: 4),), duration: "4"),
        (notes: ((string: 3, fret: 5),), duration: "4"),
      ),
    ),
    // Measure 2
    (
      beats: (
        (notes: ((string: 3, fret: 4),), duration: "4"),
        (notes: ((string: 3, fret: 2),), duration: "4"),
        (notes: ((string: 3, fret: 0),), duration: "2"),
      ),
    ),
  ),
)

#v(2em)

// ── Chords ──
#text(size: 16pt, weight: "bold")[Demo 2: Chords]
#v(1em)

#tab-score(
  tuning: "standard",
  tempo: 80,
  time: (4, 4),
  measures-per-line: 4,
  measures: (
    // C chord
    (
      beats: (
        (notes: (
          (string: 5, fret: 3),
          (string: 4, fret: 2),
          (string: 3, fret: 0),
          (string: 2, fret: 1),
          (string: 1, fret: 0),
        ), duration: "1"),
      ),
    ),
    // Am chord
    (
      beats: (
        (notes: (
          (string: 5, fret: 0),
          (string: 4, fret: 2),
          (string: 3, fret: 2),
          (string: 2, fret: 1),
          (string: 1, fret: 0),
        ), duration: "1"),
      ),
    ),
    // G chord
    (
      beats: (
        (notes: (
          (string: 6, fret: 3),
          (string: 5, fret: 2),
          (string: 4, fret: 0),
          (string: 3, fret: 0),
          (string: 2, fret: 0),
          (string: 1, fret: 3),
        ), duration: "1"),
      ),
    ),
    // Repeat with different rhythm
    (
      beats: (
        (notes: ((string: 5, fret: 3), (string: 4, fret: 2), (string: 3, fret: 0)), duration: "8"),
        (notes: ((string: 5, fret: 3), (string: 4, fret: 2), (string: 3, fret: 0)), duration: "8"),
        (notes: ((string: 5, fret: 3), (string: 4, fret: 2), (string: 3, fret: 0)), duration: "8"),
        (notes: ((string: 5, fret: 3), (string: 4, fret: 2), (string: 3, fret: 0)), duration: "8"),
      ),
    ),
  ),
)

#v(2em)

// ── Techniques ──
#text(size: 16pt, weight: "bold")[Demo 3: Techniques]
#v(1em)

#tab-score(
  tuning: "standard",
  tempo: 100,
  time: (4, 4),
  measures-per-line: 4,
  measures: (
    // Bend + release
    (
      beats: (
        (notes: ((string: 3, fret: 5),), duration: "4", techniques: (bend: "full")),
        (notes: ((string: 3, fret: 7),), duration: "4"),
        (notes: ((string: 3, fret: 5),), duration: "4"),
        (notes: ((string: 3, fret: 3),), duration: "4"),
      ),
    ),
    // Hammer-on + pull-off
    (
      beats: (
        (notes: ((string: 3, fret: 5),), duration: "4"),
        (notes: ((string: 3, fret: 7),), duration: "4"),
        (notes: ((string: 3, fret: 5),), duration: "8", techniques: (hammer-on: true)),
        (notes: ((string: 3, fret: 8),), duration: "8"),
        (notes: ((string: 3, fret: 5),), duration: "8", techniques: (pull-off: true)),
        (notes: ((string: 3, fret: 3),), duration: "8"),
      ),
    ),
    // Slide
    (
      beats: (
        (notes: ((string: 3, fret: 3),), duration: "4"),
        (notes: ((string: 3, fret: 5),), duration: "4"),
        (notes: ((string: 3, fret: 7),), duration: "8", techniques: (slide-up: true)),
        (notes: ((string: 3, fret: 9),), duration: "8"),
        (notes: ((string: 3, fret: 7),), duration: "8", techniques: (slide-down: true)),
        (notes: ((string: 3, fret: 5),), duration: "8"),
      ),
    ),
  ),
)

#v(2em)

// ── Chord Diagram ──
#text(size: 16pt, weight: "bold")[Demo 4: Chord Diagrams]
#v(1em)

#grid(
  columns: 3,
  column-gutter: 1em,
  row-gutter: 0.5em,

  // Major chords
  chord-diagram(name: "C", fingers: ("x", 3, 2, 0, 1, 0)),
  chord-diagram(name: "A", fingers: ("x", 0, 2, 2, 2, 0)),
  chord-diagram(name: "G", fingers: (3, 2, 0, 0, 0, 3)),

  // Minor chords
  chord-diagram(name: "Am", fingers: ("x", 0, 2, 2, 1, 0)),
  chord-diagram(name: "Em", fingers: (0, 2, 2, 0, 0, 0)),
  chord-diagram(name: "Dm", fingers: ("x", "x", 0, 2, 3, 1)),

  // Barre chords
  chord-diagram(name: "F", fingers: (1, 3, 3, 2, 1, 1)),
  chord-diagram(name: "Bm", fingers: ("x", 2, 4, 4, 3, 2)),
  chord-diagram(name: "F#m", fingers: (2, 4, 4, 2, 2, 2)),
)

#v(2em)

// ── Drop D Tuning ──
#text(size: 16pt, weight: "bold")[Demo 5: Drop D Tuning]
#v(1em)

#tab-score(
  tuning: "drop-d",
  tempo: 140,
  time: (4, 4),
  measures-per-line: 4,
  measures: (
    // Power chords in drop D
    (
      beats: (
        (notes: ((string: 6, fret: 0), (string: 5, fret: 5), (string: 4, fret: 7)), duration: "4"),
        (notes: ((string: 6, fret: 0), (string: 5, fret: 3), (string: 4, fret: 5)), duration: "4"),
        (notes: ((string: 6, fret: 0), (string: 5, fret: 5), (string: 4, fret: 7)), duration: "8"),
        (notes: ((string: 6, fret: 0), (string: 5, fret: 5), (string: 4, fret: 7)), duration: "8"),
        (notes: ((string: 6, fret: 0), (string: 5, fret: 5), (string: 4, fret: 7)), duration: "4"),
      ),
    ),
  ),
)
