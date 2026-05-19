// guitartab/src/rhythm.typ — rhythm notation: stems, beams, flags, rests
// Phase 2 — skeleton for now

#let stem-up-length = 0.8
#let stem-down-length = 0.8
#let beam-thickness = 0.08

/// Draw an upward stem from a note position.
#let stem-up(x, y, length: stem-up-length) = {
  let top = y + length
  line((x, y), (x, top), stroke: 0.4pt + black)
}

/// Draw a downward stem from a note position.
#let stem-down(x, y, length: stem-down-length) = {
  let bottom = y - length
  line((x, y), (x, bottom), stroke: 0.4pt + black)
}

/// Connect stems with a beam.
#let beam(x1, x2, y, above: true) = {
  let h = if above { beam-thickness } else { -beam-thickness }
  line((x1, y), (x2, y), stroke: 0.8pt + black)
  line((x1, y + h), (x2, y + h), stroke: 0.8pt + black)
}
