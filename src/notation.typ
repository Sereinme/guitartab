// guitartab/src/notation.typ — notation elements: bar lines, time sig, tempo, techniques

#import "constants.typ"
#import "@preview/cetz:0.5.2" as cetz

/// Width reserved for tuning labels on the left of each staff line.
#let tuning-label-width = 0.6

/// Draw tuning labels on the left side of a staff line.
/// `tuning`: 6-element array of note names (6th to 1st string).
/// `base-y`: Y coordinate of the 1st string (top).
/// `sp`: string spacing.
#let draw-tuning(tuning, base-y, sp) = {
  for str in range(6) {
    let y = base-y - str * sp
    cetz.draw.content(
      (-0.1, y),
      text(size: 8pt, font: "DejaVu Sans Mono", fill: luma(130))[
        #tuning.at(5 - str)
      ],
      anchor: "east",
    )
  }
}

/// Draw tempo marking above the first measure.
#let draw-tempo(tempo, base-y, sp, x) = {
  let y = base-y + 0.6
  cetz.draw.content(
    (x, y),
    text(size: 9pt, font: "DejaVu Sans Mono", style: "italic")[
      \u{2669} \= #tempo
    ],
    anchor: "west",
  )
}

/// Draw time signature above the staff.
#let draw-time-signature(time, base-y, sp, x) = {
  let y = base-y + 0.3
  let (num, den) = time
  cetz.draw.content(
    (x, y),
    text(size: 12pt, font: "DejaVu Sans", weight: "bold")[
      #num
      #den
    ],
    anchor: "center",
  )
}

/// Draw a bar line at x position.
/// `type`: "start", "single", "double", "repeat-end", "repeat-start"
#let draw-bar-line(x, base-y, sp, type) = {
  let top-y = base-y
  let bottom-y = base-y - 5 * sp

  if type == "start" {
    // Thick line at the very beginning
    cetz.draw.line((x, bottom-y), (x, top-y), stroke: constants.defaults.bar-stroke)
  } else if type == "single" {
    cetz.draw.line((x, bottom-y), (x, top-y), stroke: constants.defaults.thin-bar-stroke)
  } else if type == "double" {
    cetz.draw.line((x, bottom-y), (x, top-y), stroke: constants.defaults.thin-bar-stroke)
    cetz.draw.line((x + 0.12, bottom-y), (x + 0.12, top-y), stroke: constants.defaults.bar-stroke)
  } else if type == "repeat-end" {
    // Thick + thin line + two dots
    cetz.draw.line((x - 0.12, bottom-y), (x - 0.12, top-y), stroke: constants.defaults.thin-bar-stroke)
    cetz.draw.line((x, bottom-y), (x, top-y), stroke: constants.defaults.bar-stroke)
    // Two dots (repeat sign)
    let dot-radius = 0.07
    let dot-x = x + 0.15
    for d in (2, 5) {
      let dots-y = base-y - (d - 1) * sp
      cetz.draw.circle((dot-x, dots-y), radius: dot-radius, fill: black)
    }
  } else if type == "repeat-start" {
    // Two dots + thick + thin line
    let dot-radius = 0.07
    let dot-x = x - 0.15
    for d in (2, 5) {
      let dots-y = base-y - (d - 1) * sp
      cetz.draw.circle((dot-x, dots-y), radius: dot-radius, fill: black)
    }
    cetz.draw.line((x, bottom-y), (x, top-y), stroke: constants.defaults.bar-stroke)
    cetz.draw.line((x + 0.12, bottom-y), (x + 0.12, top-y), stroke: constants.defaults.thin-bar-stroke)
  }
}

/// Draw a section marker above the staff.
#let draw-marker(name, x, base-y, sp) = {
  let y = base-y + 0.9
  cetz.draw.content(
    (x, y),
    text(size: 8pt, font: "DejaVu Sans", weight: "bold", fill: luma(80))[
      #name
    ],
    anchor: "west",
  )
}

// ── Techniques ──

/// Draw hammer-on arc between two beat positions.
#let draw-hammer-on(x1, x2, base-y, sp, note) = {
  let string = note.string
  let y = base-y - (string - 1) * sp
  let mid-x = (x1 + x2) * 0.5
  let arc-height = sp * 0.4
  cetz.draw.arc(
    (x1, y - arc-height * 0.3),
    start: 0deg, stop: 180deg,
    radius: (x2 - x1) * 0.5,
    stroke: 0.3pt + black,
  )
  cetz.draw.content(
    (mid-x, y + sp * 0.5),
    text(size: 6pt, font: "DejaVu Sans Mono")[H],
    anchor: "north",
  )
}

/// Draw pull-off arc between two beat positions.
#let draw-pull-off(x1, x2, base-y, sp, note) = {
  let string = note.string
  let y = base-y - (string - 1) * sp
  let mid-x = (x1 + x2) * 0.5
  cetz.draw.arc(
    (x1, y - sp * 0.15),
    start: 0deg, stop: 180deg,
    radius: (x2 - x1) * 0.5,
    stroke: 0.3pt + black,
  )
  cetz.draw.content(
    (mid-x, y + sp * 0.5),
    text(size: 6pt, font: "DejaVu Sans Mono")[P],
    anchor: "north",
  )
}

/// Draw slide-up line between two beat positions.
#let draw-slide-up(x1, x2, base-y, sp, note) = {
  let y = base-y - (note.string - 1) * sp
  cetz.draw.line((x1 + 0.2, y - 0.1), (x2 - 0.2, y + 0.1), stroke: 0.4pt + black)
}

/// Draw slide-down line between two beat positions.
#let draw-slide-down(x1, x2, base-y, sp, note) = {
  let y = base-y - (note.string - 1) * sp
  cetz.draw.line((x1 + 0.2, y + 0.1), (x2 - 0.2, y - 0.1), stroke: 0.4pt + black)
}

/// Draw a bend curve above the note with label.
#let draw-bend(x, base-y, sp, note, bend-type) = {
  let y = base-y - (note.string - 1) * sp
  // Arrow/curve above the note
  cetz.draw.arc((x - 0.2, y - 0.1), start: 290deg, stop: 250deg,
    radius: 0.35,
    stroke: 0.4pt + black,
    mark: (end: ">", fill: black, scale: 0.6),
  )
  // Label
  let label = if bend-type == "full" { "full" } else if bend-type == "1/2" { "1/2" } else { bend-type }
  cetz.draw.content(
    (x + 0.3, y + sp * 0.3),
    text(size: 6pt, font: "DejaVu Sans Mono")[#label],
    anchor: "west",
  )
}

/// Draw vibrato wavy line above a note.
#let draw-vibrato(x1, x2, base-y, sp, note) = {
  let y = base-y - (note.string - 1) * sp - 0.2
  let w = x2 - x1
  let n = 4  // number of waves
  let pts = ()
  for i in range(n + 1) {
    let px = x1 + (i / n) * w
    let py = y + if calc.rem(i, 2) == 0 { 0.08 } else { -0.08 }
    pts.push((px, py))
  }
  cetz.draw.line(..pts, stroke: 0.3pt + black)
}
