#import "../lib.typ": *
#set page(width: 190mm, height: auto, margin: 15mm, fill: rgb("#faf7ed"))
#let n(f, duration: "4", ..extra) = (notes: ((string: 3, fret: f),), duration: duration) + extra.named()
#let bars = (
  (beats: (n(5), n(7, duration: "8"), n(9, duration: "8"), n(12, duration: "2"))),
  (beats: (n(7, dots: 1), (notes: (), duration: "8"), (notes: ((string: 3, fret: 5, tie: true),), duration: "2"))),
  (beats: (n(5), n(4, duration: "8", tuplet: (3, 2)), n(5, duration: "8"), n(7, duration: "8"), n(9, duration: "2"))),
  (beats: (n(12, duration: "32"), n(10, duration: "32"), n(9, duration: "16"), n(7, duration: "8"), n(5), n(4, duration: "2"))),
)
= Meter and phrasing
#tab-score(measures: bars, strict: true)
#v(8pt)
#block(width: 85mm, tab-score(measures: bars, strict: true, measures-per-line: 2))
#v(8pt)
#tab-score(measures: bars, strict: true, measures-per-line: 2, mode: "both")
