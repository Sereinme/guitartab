# Changelog

## 0.2.0

- Lay out each system to the available width and paginate between systems. Short phrases keep their natural width.
- Add duration-aware spacing, flags and grouped beams through 32nds, dotted values, rests, triplets and ties.
- Add linked standard notation, six octave-aware tunings, capo transposition and accidentals.
- Draw connected articulations, split cross-system links, mark repeats and endings, and support grace notes, dynamics and chord names.
- Add `song` with credits, a tuning summary and chord diagrams. See the two-page *Low Water* study.
- Fix nested validators, repeated time signatures, ignored capo settings and repeat flags. Invalid input now gives a targeted error. Meter completeness remains opt-in.
- Keep the dictionary API. Supply note-level techniques for explicit connections. Old beat-level techniques produce local marks.

## 0.1.0

Initial tablature and chord diagrams with named tunings and technique marks.
