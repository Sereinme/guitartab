// guitartab/src/constants.typ — tuning definitions and default style values

/// Standard guitar tunings as arrays of note names (6th → 1st string, low → high).
#let tunings = (
  standard: ("E", "A", "D", "G", "B", "E"),
  drop-d:   ("D", "A", "D", "G", "B", "E"),
  eb:       ("Eb", "Ab", "Db", "Gb", "Bb", "Eb"),
  open-g:   ("D", "G", "D", "G", "B", "D"),
  open-d:   ("D", "A", "D", "F#", "A", "D"),
  dadgad:   ("D", "A", "D", "G", "A", "D"),
)

/// Predefined tunings as a dictionary for quick lookup.
#let get-tuning(name) = {
  if type(name) == array { name }
  else { tunings.at(name, default: tunings.standard) }
}

/// Default rendering style.
#let defaults = (
  // Canvas
  canvas-length: 0.38cm,
  // String spacing (vertical, in canvas units)
  string-spacing: 0.6,
  // Width per beat column (horizontal)
  beat-width: 0.7,
  // Minimum measure width
  min-measure-width: 2.0,
  // Padding inside measure before first beat
  measure-padding: 0.25,
  // Padding after bar line
  bar-padding: 0.3,
  // Extra vertical space between staff lines
  line-separation: 2.5,
  // Font size for fret numbers
  fret-font-size: 9pt,
  // Font for fret numbers (monospace keeps columns aligned)
  fret-font: "DejaVu Sans Mono",
  // Line stroke
  string-stroke: 0.3pt + black,
  bar-stroke: 0.5pt + black,
  thin-bar-stroke: 0.3pt + black,
)
