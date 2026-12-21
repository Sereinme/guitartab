#import "@preview/cetz:0.5.2": draw as d
#import "layout.typ": label, number
#import "rhythm.typ": fine, dot, ink

#let rule = 0.38pt + rgb("#61616a")
#let bar-stroke = 0.6pt + ink

#let boundary(x, bottom, top, both, sp, start: false, end: false, double: false, final: false) = {
  let heavy = start or end or final
  d.line((x, bottom), (x, top), stroke: if heavy { 1.8pt + ink } else { bar-stroke })
  if double and not heavy or (final and not start and not end) {
    d.line((x - 3, bottom), (x - 3, top), stroke: bar-stroke)
  }
  for dir in (-1, 1) {
    if (dir == -1 and end) or (dir == 1 and start) {
      let u = x + 3.2*dir
      d.line((u, bottom), (u, top), stroke: bar-stroke)
      for i in (-1, 1) {
        dot(x + 6*dir, bottom + (2.5+i)*sp, r: 1.15)
        if both { dot(x + 6*dir, top - 12 + i*3, r: 1.1) }
      }
    }
  }
}

#let signature(x, y, time, gap) = {
  for (i, v) in time.enumerate() {
    d.content((x, y + (1 - 2*i)*gap), label(str(v), size: 13, bold: true))
  }
}

// Leave actual gaps instead of covering the strings with a background colour.
#let strings(m, sp, fs) = {
  for s in range(1, 7) {
    let y = -(s - 1)*sp
    let start = m.x
    if m.change and s not in (1, 6) {
      if m.repeat-inset > 0 {
        d.line((m.x, y), (m.x + m.repeat-inset, y), stroke: rule)
      }
      start += m.repeat-inset + m.signature
    }
    for e in m.beats {
      if "grace" in e and e.grace.string == s {
        let gx = e.x - e.grace-gap
        let half = e.grace-half
        if gx - half > start { d.line((start, y), (gx - half, y), stroke: rule) }
        d.content((gx, y), number(e.grace.fret, 7))
        start = gx + half
      }
      let n = e.notes.find(n => n.string == s)
      if n != none {
        if e.x - n.half > start { d.line((start, y), (e.x - n.half, y), stroke: rule) }
        d.content((e.x, y), number(n.fret, fs))
        start = e.x + n.half
      }
    }
    d.line((start, y), (m.end, y), stroke: rule)
  }
}

#let slur(a, b, y, dir: 1, split: 0) = {
  let h = dir*calc.min(4.2, calc.max(2.5, (b - a)*0.23))
  let left = if split == -1 { y + h } else { y }
  let right = if split == 1 { y + h } else { y }
  d.bezier((a, left), (b, right), (a + (b - a)*0.22, y + h), (b - (b - a)*0.22, y + h), stroke: fine)
}

#let articulation(e, n, y, top) = {
  let x = e.x
  let t = n.tech
  let bend = t.at("bend", default: false)
  if bend != false {
    let end = x + 10
    d.bezier((x + n.half, y + 1), (end, top + 9), (end, y + 3), stroke: fine)
    d.line((end - 1.8, top + 7), (end, top + 12), (end + 1.8, top + 7), close: true, fill: ink, stroke: none)
    d.content((end, top + 16), label(str(bend), size: 7, italic: true))
  }
  if t.at("vibrato", default: false) {
    let yy = top + if bend == false { 8 } else { 24 }
    for i in range(6) {
      let u = x - 2 + i*2.2
      d.bezier((u, yy), (u + 2.2, yy), (u + 1.1, yy + if calc.even(i) { 2 } else { -2 }), stroke: 0.95pt + ink)
    }
  }
  for key in n.local {
    if key in ("hammer-on", "pull-off") {
      slur(x - 3, x + 4, y + 3)
      d.content((x, top + 9), label(if key == "hammer-on" { "H" } else { "P" }, size: 7, italic: true))
    } else {
      let dy = if key == "slide-up" { 1.7 } else { -1.7 }
      d.line((x + n.half, y - dy), (x + n.half + 4, y + dy), stroke: fine)
    }
  }
}

// Only neighbors within the current system are connected. Continuations end
// at the margins of the music, clear of clefs, signatures and repeat dots.
#let draw-links(events, left, right, sp, standard-base) = {
  for (i, e) in events.enumerate() {
    let next = events.at(i + 1, default: none)
    let pending = e.outgoing.map(l => l + (split: if next == none { 1 } else { 0 }))
    if i == 0 { pending += e.incoming.map(l => l + (split: -1)) }
    for link in pending {
      let s = link.string
      let n = e.notes.find(n => n.string == s)
      let y = -(s - 1)*sp
      let a = if link.split == -1 { left } else { e.x + n.half }
      let b = if link.split == 1 { right } else if link.split == -1 { e.x - n.half }
        else { next.x - next.notes.find(n => n.string == s).half }
      if link.kind.starts-with("slide") {
        let dy = if link.kind == "slide-up" { 2 } else { -2 }
        d.line((a, y - dy), (b, y + dy), stroke: fine)
      } else {
        let tie = link.kind == "tie"
        if tie and standard-base != none {
          let head = e.heads.find(h => s in h.strings)
          if head != none {
            let dir = if head.step < 4 { -1 } else { 1 }
            let from = if link.split == -1 { a } else { e.x + head.shift + 3 }
            let to = if link.split == 1 { b } else if link.split == -1 { e.x + head.shift - 3 }
              else { next.x + next.heads.find(h => s in h.strings).shift - 3 }
            slur(from, to, standard-base + 3*head.step + 2*dir, dir: dir, split: link.split)
          }
        } else {
          let level = if tie { y - 2.4 } else { y + 2.4 }
          slur(a, b, level, dir: if tie { -1 } else { 1 }, split: link.split)
          if not tie and link.split != -1 {
            d.content(((a+b)/2, 9), label(if link.kind == "hammer-on" { "H" } else { "P" }, size: 7, italic: true))
          }
        }
      }
    }
  }
}

#let links(bars, sp, standard-base) = {
  // A meter change or repeat between two notes needs the same clearance as
  // a system break. Keep ordinary bar lines inside the connecting curve.
  let section = ()
  let left = 0
  for (i, m) in bars.enumerate() {
    if section == () { left = m.x + m.repeat-inset + m.signature + 1 }
    section += m.beats
    let next = bars.at(i + 1, default: none)
    if next == none or m.right-repeat or next.left-repeat or next.change {
      let right = m.end - if m.right-repeat { 8 } else { 3 }
      draw-links(section, left, right, sp, standard-base)
      section = ()
    }
  }
}

#let active(e, key) = e.notes.any(n => n.tech.at(key, default: false))

#let ranges(events, y, key, name) = {
  let start = none
  for (i, e) in events.enumerate() {
    if active(e, key) {
      if start == none { start = e.x - 3 }
      if i + 1 == events.len() or not active(events.at(i+1), key) {
        let end = e.x + e.span - 2
        d.content((start, y), label(name, size: 7, italic: true), anchor: "west")
        let after = start + if key == "palm-mute" { 15 } else { 22 }
        if end > after {
          d.line((after, y), (end, y), stroke: (paint: ink, thickness: 0.5pt, dash: "dashed"))
          d.line((end, y), (end, y - 3), stroke: fine)
        }
        start = none
      }
    }
  }
}

#let endings(bars, y) = {
  for (i, m) in bars.enumerate() {
    if "ending" not in m { continue }
    let name = str(m.ending)
    let first = i == 0 or bars.at(i - 1).at("ending", default: none) != m.ending
    let last = i + 1 == bars.len() or bars.at(i + 1).at("ending", default: none) != m.ending
    if first {
      d.line((m.x, y - 10), (m.x, y), stroke: fine)
      d.content((m.x + 3, y - 5), label(name + ".", size: 8, bold: true), anchor: "west")
    }
    d.line((m.x, y), (m.end, y), stroke: fine)
    if last and m.right-repeat { d.line((m.end, y), (m.end, y - 10), stroke: fine) }
  }
}
