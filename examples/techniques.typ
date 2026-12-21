#import "../lib.typ": *
#set page(width: 180mm, height: auto, margin: 12mm)
#let t(f, ..tech) = (notes: ((string: 3, fret: f, techniques: tech.named()),))
#let bars = (
  (marker: "A", repeat-start: true, beats: (
    t(5, hammer-on: true), t(7, pull-off: true), t(5), t(7, slide-up: true),
  )),
  (ending: 1, repeat-end: true, beats: (
    t(12, bend: "full"), t(10, bend: "1/2"), t(9, vibrato: true), t(7, slide-down: true),
  )),
  (ending: 2, repeat-start: true, beats: (
    t(5, palm-mute: true), t("x", palm-mute: true), t(5, let-ring: true), t(7, let-ring: true),
  )),
  (beats: (
    (notes: ((string: 1, fret: 0), (string: 2, fret: 1, techniques: (hammer-on: true)))),
    (notes: ((string: 1, fret: 0), (string: 2, fret: 3))),
    (notes: ((string: 3, fret: 2),), grace: (string: 3, fret: 1)),
    (notes: (), duration: "4"),
  )),
)
= Articulation and repeats
#tab-score(measures: bars, measures-per-line: 2, strict: true, tempo: 112, capo: 2)
#v(12pt)
#tab-score(measures: bars, measures-per-line: 2, strict: true, mode: "both")
#v(12pt)
#tab-score(measures: bars.slice(0, 3), measures-per-line: 1, strict: true)
