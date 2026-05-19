// guitartab/src/staff.typ — core tab staff rendering using Cetz

#import "@preview/cetz:0.5.2"
#import "constants.typ"
#import "notation.typ"
#import "types.typ"

/// Render a complete guitar tablature score.
///
/// - `measures` (array): Array of measure dictionaries, each with `beats` key.
/// - `tuning` (str or array): Tuning name ("standard", "drop-d", etc.) or custom 6-element array.
/// - `capo` (int): Capo fret position (fret numbers are displayed as-is; capo info shown at start).
/// - `tempo` (int or none): BPM displayed at the start.
/// - `time` (tuple): Default time signature as `(numerator, denominator)`.
/// - `measures-per-line` (int): How many measures per staff line before wrapping.
/// - `font-size` (length): Fret number font size.
#let tab-score(
  measures: (),
  tuning: "standard",
  capo: 0,
  tempo: none,
  time: (4, 4),
  measures-per-line: 4,
  font-size: constants.defaults.fret-font-size,
) = {
  let tune = types.normalize-tuning(tuning)
  let s = constants.defaults

  // Group measures into lines
  let lines = ()
  for (i, measure) in measures.enumerate() {
    let line-idx = int(calc.quo(i, measures-per-line))
    if line-idx >= lines.len() {
      lines.push(())
    }
    lines.at(line-idx).push(measure)
  }

  // Global time signature
  let current-time = time

  cetz.canvas(length: s.canvas-length, {
    import cetz.draw: *

    set-style(
      stroke: (cap: "round", join: "round"),
    )

    let sp = s.string-spacing
    let bw = s.beat-width
    let mp = s.measure-padding
    let bp = s.bar-padding
    let mmw = s.min-measure-width
    let ls = 5 * sp + s.line-separation  // total vertical offset per staff line

    // Staff origin: each line starts at y=0 and goes down
    for (staff-line-i, staff-line) in lines.enumerate() {
      let base-y = -staff-line-i * ls

      // Draw tuning labels at left edge
      notation.draw-tuning(tune, base-y, sp)

      // Track running x position on this line
      // Start after tuning labels
      let running-x = notation.tuning-label-width + 0.3

      // Tempo + time signature above first line
      if staff-line-i == 0 {
        if tempo != none {
          notation.draw-tempo(tempo, base-y, sp, running-x)
        }
        notation.draw-time-signature(current-time, base-y, sp, running-x)
      }

      for (m-i, measure) in staff-line.enumerate() {
        let beats = measure.beats
        let num-beats = beats.len()
        let mw = calc.max(num-beats * bw + 2 * mp, mmw)

        // Left bar line for first measure on line, or standard bar line
        if m-i == 0 {
          notation.draw-bar-line(running-x, base-y, sp, "start")
        }

        let content-start = running-x + mp
        let beat-x = content-start

        // Draw the 6 string lines spanning this measure
        for string-i in range(6) {
          let y = base-y - string-i * sp
          line(
            (content-start, y),
            (content-start + num-beats * bw, y),
            stroke: s.string-stroke,
          )
        }

        // Draw notes for each beat
        for beat in beats {
          // Check for time signature change
          if "time" in measure {
            current-time = measure.time
            notation.draw-time-signature(current-time, base-y, sp, beat-x - 0.1)
          }

          let center-x = beat-x + bw * 0.5
          for note in beat.notes {
            let y = base-y - (note.string - 1) * sp
            content(
              (center-x, y),
              text(size: font-size, str(note.fret)),
              anchor: "center",
              frame: "rect",
              fill: white,
              padding: 0.08,
            )
          }

          // Check for techniques on this beat
          let techniques = beat.at("techniques", default: ())
          if type(techniques) == dictionary {
            let ref-note = beat.notes.first()
            if "hammer-on" in techniques {
              notation.draw-hammer-on(beat-x, beat-x + bw, base-y, sp, ref-note)
            }
            if "pull-off" in techniques {
              notation.draw-pull-off(beat-x, beat-x + bw, base-y, sp, ref-note)
            }
            if "slide-up" in techniques {
              notation.draw-slide-up(beat-x, beat-x + bw, base-y, sp, ref-note)
            }
            if "slide-down" in techniques {
              notation.draw-slide-down(beat-x, beat-x + bw, base-y, sp, ref-note)
            }
            if "bend" in techniques {
              notation.draw-bend(center-x, base-y, sp, ref-note, techniques.bend)
            }
            if "vibrato" in techniques {
              notation.draw-vibrato(beat-x, beat-x + bw, base-y, sp, ref-note)
            }
          }

          beat-x += bw
        }

        // Right bar line
        let right-x = content-start + num-beats * bw + mp
        let bar-type = "single"
        if "double-bar" in measure and measure.double-bar {
          bar-type = "double"
        }
        if "repeat-end" in measure {
          bar-type = "repeat-end"
        }
        notation.draw-bar-line(right-x, base-y, sp, bar-type)

        // Check for repeat-start on next measure
        if m-i + 1 < staff-line.len() {
          if "repeat-start" in staff-line.at(m-i + 1) and staff-line.at(m-i + 1).at("repeat-start") {
            notation.draw-bar-line(right-x, base-y, sp, "repeat-start")
          }
        }

        // Section marker
        if "marker" in measure {
          notation.draw-marker(measure.marker, content-start, base-y, sp)
        }

        running-x = right-x + bp
      }
    }
  })
}

/// Simple single-line tab for quick usage.
/// `notes` is an array of beats, same format as a measure's beats.
#let tab-line(
  notes: (),
  tuning: "standard",
  capo: 0,
  tempo: none,
  time: (4, 4),
  font-size: constants.defaults.fret-font-size,
) = {
  tab-score(
    measures: ((beats: notes, time: time),),
    tuning: tuning,
    capo: capo,
    tempo: tempo,
    time: time,
    measures-per-line: 1,
    font-size: font-size,
  )
}
