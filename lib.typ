// guitartab — Guitar tablature typesetting for Typst
// (c) 2026 Sereinme. MIT License.
//
// Usage:
//   #import "@preview/guitartab:0.1.0": *
//   #tab-score(measures: (...), tuning: "standard")

#import "src/constants.typ"
#import "src/types.typ"
#import "src/staff.typ"
#import "src/notation.typ"
#import "src/chord.typ"
#import "src/rhythm.typ"

// Re-export public API
#let tunings = constants.tunings
#let get-tuning = constants.get-tuning
#let defaults = constants.defaults
#let palette = constants.palette

#let tab-score = staff.tab-score
#let tab-line = staff.tab-line

#let chord-diagram = chord.chord-diagram

#let duration-to-beats = types.duration-to-beats
#let validate-note = types.validate-note
#let validate-beat = types.validate-beat
#let validate-measure = types.validate-measure
