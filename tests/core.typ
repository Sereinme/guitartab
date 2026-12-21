#import "../lib.typ": *
#import "../src/timing.typ": timeline, ppq
#let n = (string: 3, fret: 5)
#let b = (notes: (n,))
#assert.eq(validate-note(n), n)
#assert.eq(validate-measure((beats: (b,), custom: 3)), (beats: (b + (duration: "4"),), custom: 3))
#let eight = b + (duration: "8")
#let groups = timeline(((time: (3, 4), beats: (eight,)*6), (time: (6, 8), beats: (eight,)*6)), strict: true)
#assert.eq(groups.map(m => m.beats.map(e => e.group)), ((0, 0, 1, 1, 2, 2), (0, 0, 0, 1, 1, 1)))
#let trip = (eight + (tuplet: (3, 2)), eight, eight)
#assert.eq(timeline(((beats: trip),)).first().ticks, ppq)
#assert.eq(timeline(((beats: (b + (dots: 1), eight)),)).first().ticks, 2*ppq)
#import "../src/pitch.typ"
#import "../src/layout.typ" as engrave
#let strings = pitch.tuning-info("standard", tunings.standard, true)
#assert.eq(pitch.written((string: 6, fret: 0), strings, 0).midi, 40)
#assert.eq(pitch.written((string: 1, fret: 0), strings, 0).step, 7)
#let mixed = (beats: (b, eight, eight, b + (duration: "2")))
#context {
  let bars = engrave.prepare(timeline((mixed,)*4, strict: true), strings, 0, true, 9)
  let wide = engrave.systems(bars, 32, 160mm/1pt, 4)
  let narrow = engrave.systems(bars, 32, 85mm/1pt, 4)
  assert(narrow.len() > wide.len())
  for row in narrow { assert(calc.abs(row.width - 85mm/1pt) < 0.01) }
  let ev = engrave.systems((bars.first(),), 32, 360, 4).first().bars.first().beats
  assert(calc.abs(ev.first().span - 2*ev.at(1).span) < 0.01)
}

#import "../src/rhythm.typ"
#assert.eq(duration-to-beats("32"), 0.125)
#assert.eq(duration-to-beats("1"), 4)
#assert.eq(validate-beat((notes: ())), (notes: (), duration: "4"))
#let short = (beats: (b,), partial: true)
#assert.eq(timeline((short,), strict: true).first().ticks, ppq)
#let meters = timeline(((beats: (), time: (3, 4)), (beats: ()), (beats: (), time: (3, 4)), (beats: (), time: (4, 4))))
#assert.eq(meters.map(m => m.change), (true, false, false, true))
#assert.eq(meters.at(1).time, (3, 4))
#let micro = b + (duration: "32", dots: 2)
#let three = timeline(((beats: (micro + (tuplet: (3, 2)), micro, micro)),)).first()
#assert.eq(three.ticks, 42)
#assert.eq(three.beats.map(e => e.start), (0, 14, 28))
#assert.eq(rhythm.groups(three.beats).map(g => g.len()), (3,))
#assert.eq(groups.map(m => rhythm.groups(m.beats).map(g => g.len())), ((2, 2, 2), (3, 3)))
#let tagged = timeline(((beats: (b + (grace: n, dynamic: "p"), b),), (beats: (b, b),)))
#assert.eq(tagged.map(m => m.beats.map(e => e.absolute)), ((0, 96), (192, 288)))
#let pair = timeline(((beats: ((notes: (n + (tie: true),)),), repeat-start: true), (beats: (b,), repeat-end: false)))
#assert(pair.first().left-repeat and not pair.last().right-repeat)
#assert.eq(pair.first().beats.first().outgoing, ((kind: "tie", string: 3),))
#assert.eq(pair.last().beats.first().incoming, pair.first().beats.first().outgoing)
#let finger = (string: 2, fret: 3, techniques: (slide-down: true))
#let multi = timeline(((beats: ((notes: (n, finger)), (notes: ((string: 2, fret: 1),)))),))
#assert.eq(multi.first().beats.first().outgoing, ((kind: "slide-down", string: 2),))
#let disabled = timeline(((beats: ((notes: (n + (techniques: (vibrato: false),),), techniques: (vibrato: true)),)),))
#assert(not disabled.first().beats.first().notes.first().tech.vibrato)
#let drop = pitch.tuning-info("drop-d", tunings.drop-d, true)
#let open6 = (string: 6, fret: 0)
#assert.eq(pitch.written(open6, drop, 0).midi, 38)
#assert.eq(pitch.written(open6, drop, 2), pitch.written(open6, strings, 0))
#assert.eq(pitch.written(open6, strings, 0).step, -7)
#assert.eq(pitch.written((string: 2, fret: 5), strings, 0), pitch.written((string: 1, fret: 0), strings, 0))
#assert.eq(pitch.written((string: 1, fret: "x"), strings, 3).midi, none)
#for (name, labels) in tunings {
  let open = pitch.tuning-info(name, labels, true)
  assert.eq(open.map(s => s.label), labels)
  assert.eq(open.map(s => s.midi), open.map(s => s.midi).sorted())
}
#let chromatic = (0, 2, 2, 1).map(f => (notes: ((string: 1, fret: f),)))
#let accidental = timeline(((beats: chromatic), (beats: chromatic)))
#for bar in accidental {
  let spelled = pitch.spell(bar, strings, 0)
  assert.eq(spelled.beats.map(e => e.heads.first().sign), (false, true, false, true))
}
#let unison = (notes: ((string: 1, fret: 0), (string: 2, fret: 5)))
#let second = (notes: ((string: 1, fret: 0), (string: 2, fret: 3)))
#let chords = pitch.spell(timeline(((beats: (unison, second)),)).first(), strings, 0)
#assert.eq(chords.beats.first().heads.len(), 1)
#assert.eq(chords.beats.last().heads.last().shift, 6)
#context {
  for both in (false, true) {
    let bars = engrave.prepare(timeline((mixed,)*8), strings, 0, both, 9)
    let lines = engrave.systems(bars, 30, 85mm/1pt, 4)
    assert.eq(lines.map(r => r.bars.map(m => m.index)).flatten(), range(8))
    for row in lines {
      let occupied = measure(staff.render(row, strings, 9, both, false, "")).width
      assert(calc.abs(occupied - 85mm) < 0.5pt, message: repr(occupied))
      for (i, m) in row.bars.enumerate() {
        if i > 0 { assert.eq(row.bars.at(i - 1).end, m.x) }
        for e in m.beats {
          assert(e.span >= e.gap)
          assert(e.x - e.left >= m.x and e.x + e.right <= m.end)
        }
      }
    }
    let compact = engrave.systems((bars.first(),), 30, 1000, 1, compact: true)
    assert(compact.first().width < 1000)
    let marks = engrave.prepare(pair, strings, 0, both, 9)
    let split = engrave.systems(marks, 30, 300, 1)
    assert.eq(split.len(), 2)
    assert.eq(split.first().bars.last().beats.last().outgoing, split.last().bars.first().beats.first().incoming)
  }
}
#assert.eq(chords.beats.first().heads.first().strings, (1, 2))
#let drop-capo = pitch.tuning-info("drop-d", tunings.drop-d, true)
#let two = (beats: ((notes: ((string: 6, fret: 0),), chord: "E"),))
#context {
  let src = engrave.prepare(timeline((two,)), drop-capo, 2, true, 9).first().beats.first()
  assert.eq(src.notes.first().fret, 0)
  assert.eq(src.heads.first().midi, 40)
}
