// guitartab — Guitar tablature typesetting for Typst
// (c) 2026 Your Name. MIT License.

// ── Tuning definitions ──

/// Standard guitar tunings as 6-element string arrays (low → high).
#let tunings = (
  standard: ("E2", "A2", "D3", "G3", "B3", "E4"),
  drop-d:   ("D2", "A2", "D3", "G3", "B3", "E4"),
  eb:       ("Eb2", "Ab2", "Db3", "Gb3", "Bb3", "Eb4"),
  open-g:   ("D2", "G2", "D3", "G3", "B3", "D4"),
)

// ── Constants ──

/// Vertical spacing between tab lines.
#let tab-line-spacing = 0.5em

/// Default font size for fret numbers.
#let default-number-size = 9pt

// ── Tab staff ──

/// Render a single guitar tablature staff with optional standard notation.
///
/// - `notes` (array): Array of 6-element arrays (one per string, low E to high e),
///   where each element is a fret number or `none` (unplayed). Or a 2D string, one column per beat.
/// - `tuning` (array): Custom tuning labels for the left side of the staff.
/// - `font-size` (length): Size of fret numbers.
/// - `bars-per-line` (int): How many note columns before wrapping to a new staff line.
#let tab-staff(
  notes,
  tuning: tunings.standard,
  font-size: default-number-size,
  bars-per-line: 16,
) = {
  let tuning-labels = tuning.map(s => s.slice(0, -1)) // strip octave
  let n-strings = 6
  let total-bars = notes.first().len()

  set text(size: font-size, font: "DejaVu Sans Mono")

  for (col, col-index) in notes.enumerate() {
    if col-index > 0 and calc.rem(col-index, bars-per-line) == 0 {
      v(tab-line-spacing)
    }

    // Tuning label at the start of each staff line
    if calc.rem(col-index, bars-per-line) == 0 {
      align(right, text(fill: luma(120))[
        #tuning-labels.at(0)
        #for s in tuning-labels.slice(1) {
          #linebreak()
          #s
        }
      ])
      h(0.4em)
    }

    // Draw the string grid for this column
    stack(
      dir: ltr,
      spacing: tab-line-spacing,
      ..range(n-strings).map(i => {
        let note = col.at(i)
        if note == none {
          box(width: 1.2em)[—]
        } else {
          box(width: 1.2em, align(center, str(note)))
        }
      })
    )

    if calc.rem(col-index + 1, bars-per-line) != 0 {
      h(0.3em)
    }
  }
}

// ── Chord diagram ──

/// Render a single chord diagram (fretboard grid).
///
/// - `name` (str): Chord name displayed above the diagram.
/// - `fingers` (array): 6-element array (low E → high e). Fret number, `0` = open, `x` = muted.
/// - `frets` (int): How many frets to show (default 5).
/// - `base-fret` (int): The fret number the diagram starts at (for chords above the 1st fret).
/// - `size` (length): Width/height of the diagram.
#let chord-diagram(
  name: "",
  fingers: (),
  frets: 5,
  base-fret: 1,
  size: 6em,
) = {
  let strings = 6
  let cell = size / (frets + 1)

  set text(size: cell * 0.5, font: "DejaVu Sans Mono")

  block(width: size, {
    // Chord name
    if name != "" {
      align(center, strong(name))
    }

    // Draw via a grid of cells
    grid(
      columns: strings,
      rows: frets + 1,
      row-gutter: 0pt,
      column-gutter: 0pt,

      // First row: muted/open markers
      ..range(strings).map(s => {
        let f = fingers.at(s, default: none)
        let mark = if f == "x" { "×" } else if f == 0 { "○" } else { "" }
        box(width: cell, height: cell, align(center + horizon, mark))
      }),

      // Fret rows
      ..range(frets).map(r => {
        range(strings).map(s => {
          let f = fingers.at(s, default: none)
          if f == none or f == "x" or f == 0 { f = none }
          let is-active = (f != none and f == base-fret + r)
          box(
            width: cell,
            height: cell,
            stroke: if r == 0 { (top: 0.5pt + luma(0)) } else { none },
            align(center + horizon, if is-active { "●" } else { "" })
          )
        })
      }).flatten(),
    )
  })
}

// ── Fretboard ──

/// Render a full fretboard diagram showing note positions across all strings.
///
/// - `start-fret` (int): First visible fret.
/// - `end-fret` (int): Last visible fret.
/// - `marked-notes` (array): Positions to highlight, each as `(string, fret)` pairs.
/// - `size` (length): Width of the diagram.
#let fretboard(
  start-fret: 1,
  end-fret: 12,
  marked-notes: (),
  size: 100%,
) = {
  let n-frets = end-fret - start-fret + 1
  let cell-h = 1.2em
  let cell-w = 1em

  set text(size: 7pt, font: "DejaVu Sans Mono")

  block(width: size, {
    // Fret numbers
    align(center, {
      for f in range(start-fret, end-fret + 1) {
        box(width: cell-w, align(center, str(f)))
      }
    })

    v(0.2em)

    // Strings
    for s in range(6) {
      grid(
        columns: n-frets,
        rows: 1,
        row-gutter: 0pt,
        column-gutter: 0pt,
        ..range(n-frets).map(f => {
          let is-marked = marked-notes.any(m => m.at(0) == s and m.at(1) == start-fret + f)
          box(
            width: cell-w,
            height: cell-h,
            fill: if is-marked { luma(200) },
            align(center + horizon, if is-marked { "●" } else {
              if (s == 0 or s == 2 or s == 4) { "┈" } else { "" }
            })
          )
        })
      )
    }
  })
}
