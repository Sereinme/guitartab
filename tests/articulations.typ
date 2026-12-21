#import "../lib.typ": *
#import "../src/timing.typ": timeline
#import "../src/techniques.typ" as fx
#import "../src/pitch.typ"
#import "../src/gp.typ" as gp
#import "../src/gp-marks.typ" as marks
#import "../src/book.typ" as book
#import "../src/frets.typ" as frets

#let strings = pitch.tuning-info("standard", tunings.standard, true)
#let note(fret, ..tech) = (string: 3, fret: fret, techniques: tech.named())
#let beat(n) = (notes: (n,))
#let ties(n) = beat(n + (tie: true))
#let contour = ((0, 0), (1, 1), (3, 1), (4, 0), (5, 1), (7, 1), (8, 0), (9, 1), (12, 1))
#let sequence = (
  (beats: (ties(note(12, bend: contour, vibrato: true)),)),
  (beats: (ties(note(12)), beat(note(12)), beat(note(7, slide-down: true, legato: true)),
    beat(note(5, hammer-on: true)), beat(note(7, pull-off: true)), beat(note(5)))),
)
#let score = timeline(sequence)
#let events = score.last().beats
#assert.eq(score.first().beats.first().notes.first().points, contour)
#for e in events.slice(0, 2) {
  let n = e.notes.first()
  assert(n.tied and n.hold == 1 and n.vibrato)
  assert.eq(fx.fret-label(n), "(12)")
}
#assert.eq(events.at(2).outgoing.first(), (kind: "slide-down", string: 3, legato: true))
#assert.eq(events.at(3).outgoing.first().kind, "hammer-on")
#assert.eq(events.at(4).outgoing.first().kind, "pull-off")
#assert.eq(fx.curve("1/4").last(), (12, 0.25))
#assert.eq(fx.curve("1 1/2").last(), (12, 1.5))
#for (f, semitones) in ((5, 24), (7, 19), (12, 12), (19, 19), (24, 24)) {
  let n = note(f, harmonic: "natural")
  assert.eq(pitch.written(n, strings, 2).midi, 55 + 2 + semitones)
  let m = timeline(((beats: (ties(n), beat(note(f)))),)).first()
  let spelled = pitch.spell(m, strings, 2)
  assert(spelled.beats.all(e => e.heads.first().harmonic and e.heads.first().midi == 57 + semitones))
}
#let artificial = note(5, harmonic: "artificial")
#assert.eq(pitch.written(artificial, strings, 2).midi, 74)
#let study = (beats: (beat(artificial), beat(note(7, harmonic: "natural")),
  beat(note("x", palm-mute: true)), beat(note(7, accent: true, staccato: true))))
#let normalized = timeline((study,), strict: true).first().beats
#assert.eq(fx.fret-label(normalized.first().notes.first()), "5<17>")
#assert.eq(fx.fret-label(normalized.at(1).notes.first()), "<7>")
#assert(normalized.at(2).notes.first().tech.palm-mute)
#assert(normalized.last().notes.first().tech.staccato and normalized.last().notes.first().tech.accent)
#tab-score(measures: (study,), mode: "both")
#gp-score(measures: sequence, measures-per-line: 1)
#gp-score(measures: ((beats: ()), (beats: (), time: (3,4))), tuning: "drop-d", capo: 2)

// A reference line of four bars of eighths has 14.17 pt before each first
// onset, a 15.6 pt meter and a 5 pt trailing allowance for the signature.
#assert.eq(marks.sp, 6.8)
#assert.eq(marks.string-gap(true), 7.4)
#context {
  // The real dimensions of the glyphs and their cutouts drive note spacing.
  let size(s) = measure(marks.figure(s, print: true))
  assert(size("11").width < size("12").width and size("12").width < size("22").width)
  assert(size("8").height < (marks.string-gap(true) - 1.5)*1pt)
  assert(measure(frets.number("0", size: 12)).height == size("0").height*1.5)
  for s in ("0123456789", "(12)", "x", "<7>", "10<22>") {
    assert(size(s).width > measure(frets.number(s)).width)
  }

  let b = (beats: (beat(note(12)) + (duration: "8"),)*8)
  let bars = timeline((b,)*12, strict: true).map(gp.prepare)
  let rows = gp.systems(bars, 538.5, 8)
  assert.eq(rows.map(r => r.bars.len()), (4, 4, 4))
  assert(calc.abs(rows.first().bars.first().beats.first().x - 29.77) < 0.05)
  assert(calc.abs(rows.first().bars.first().end - 150.05) < 0.05)
  for row in rows {
    assert(calc.abs(row.width - 538.5) < 0.01)
    for m in row.bars {
      for e in m.beats { assert(e.span >= e.gap and e.x + e.right <= m.end) }
    }
  }

  let part = timeline((b,)*36, strict: true).map(m => gp.prepare(m, print: true))
  let planned = book.paginate(part, ((1, 5), (9, 13, 17), (21, 25, 29, 33)))
  assert.eq(planned.map(p => p.len()), (2, 3, 4))
  let balanced = book.paginate(part, auto)
  assert.eq(balanced.map(p => p.len()), (4, 5))
  for pages in (planned, balanced) {
    let rows = pages.flatten()
    assert.eq(rows.map(r => r.bars).flatten().map(m => m.index), range(36))
    assert(rows.all(r => calc.abs(r.width - book.width) < 0.01))
  }

  let run = (beats: (beat(note(11)) + (duration: "16"),)*16)
  let slow = (beats: (beat(note(5)),)*4)
  let prep(bars) = timeline(bars, strict: true).map(m => gp.prepare(m, print: true))
  let repeated = book.fit-row(prep((run, slow, run)).slice(1))
  assert(calc.abs(repeated.bars.first().end - book.width/2) < 0.01)
  let fast = repeated.bars.last().beats
  assert(fast.all(e => calc.abs(e.span - fast.first().span) < 0.01))
  let wide = (beats: (beat(note(22)) + (duration: "16"),)*16)
  let dense = book.fit-row(prep((run, wide, run)))
  assert(dense.bars.at(1).beats.first().span > dense.bars.first().beats.first().span)
  for m in dense.bars {
    for e in m.beats {
      let n = e.notes.first()
      assert.eq(n.half*2*1pt, size(n.figure).width)
      assert(e.span >= e.gap and e.gap >= e.right + 2.7)
    }
  }
}
