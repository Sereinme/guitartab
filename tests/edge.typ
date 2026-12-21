#import "../lib.typ": *
#set page(width: auto, height: auto, margin: 14pt)
#let fretted(f) = (notes: ((string: 2, fret: f),))
#let durs = ("1", "2", "4", "8", "16", "32")
#let rests = durs.map(d => (notes: (), duration: d, techniques: (:)))
#let flags = durs.map(d => (fretted(11) + (duration: d, dots: 2), (notes: (), duration: "8"))).flatten()
#tab-score()
#tab-line(notes: ())
#tab-line(notes: rests)
#tab-line(notes: rests, mode: "both")
#tab-score(measures: ((beats: flags),), mode: "both")
#tab-line(notes: flags)
#tab-score(measures: (
  (beats: (), marker: "Interlude"),
  (beats: (), time: (3, 4)),
  (beats: ((notes: ((string: 6, fret: 0), (string: 5, fret: 1)),), fretted(0), fretted(1))),
), mode: "both", tuning: "eb")
#tab-line(notes: (fretted(0), fretted(1), fretted(2), fretted(3)), mode: "both",
  tuning: ("D2", "A2", "D3", "F#3", "Bb3", "E4"))
#tab-line(notes: (fretted(12),), mode: "both", strict: true, partial: true, capo: 2)
#tab-line(notes: ((notes: ((string: 6, fret: 0), (string: 5, fret: 0), (string: 1, fret: 24))),), mode: "both", tuning: "drop-d")
#tab-score(measures: ((beats: ((notes: ((string: 3, fret: 0),), techniques: (vibrato: false)),)),), font-size: 14pt)
#let a = (string: 1, fret: 0)
#let other = (string: 2, fret: 5)
#tab-score(mode: "both", measures: (
  (beats: ((notes: (a, other + (tie: true))),)),
  (beats: ((notes: (other, a)),), time: (3, 4)),
))
#tab-line(tempo: 150, capo: 2, notes: ((notes: (a,)),))
#tab-line(notes: (
  (notes: (a,), duration: "16"), (notes: (a,), duration: "8"), (notes: (a,), duration: "16"),
))
