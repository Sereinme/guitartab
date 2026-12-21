// From the repository root: typst compile --root . examples/demo.typ
#import "../lib.typ": *

= Chord diagrams
#grid(columns: 4,
  chord-diagram(name: "C", fingers: ("x", 3, 2, 0, 1, 0)),
  chord-diagram(name: "Am", fingers: ("x", 0, 2, 2, 1, 0)),
  chord-diagram(name: "G", fingers: (3, 2, 0, 0, 0, 3)),
  chord-diagram(name: "F", fingers: (1, 3, 3, 2, 1, 1)),
)

= Short phrase
#let phrase = (
  (notes: ((string: 5, fret: 0), (string: 4, fret: 2))),
  (notes: ((string: 3, fret: 2),), duration: "8"),
  (notes: ((string: 2, fret: 1),), duration: "8"),
  (notes: ((string: 1, fret: 0),), duration: "2"),
)
#tab-line(notes: phrase, tempo: 92, strict: true)

= Linked notation
#tab-score(measures: ((beats: phrase), (beats: phrase)), mode: "both", strict: true, capo: 2)

= Alternate tuning
#tab-score(tuning: "drop-d", mode: "both", measures: (
  (beats: (
    (notes: ((string: 6, fret: 0), (string: 5, fret: 0), (string: 4, fret: 0))),
    (notes: ((string: 6, fret: 3), (string: 5, fret: 3), (string: 4, fret: 3))),
    (notes: ((string: 6, fret: 5), (string: 5, fret: 5), (string: 4, fret: 5)), duration: "2"),
  )),
))
