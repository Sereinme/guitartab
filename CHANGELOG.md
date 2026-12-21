# Changelog

## 0.3.0

- Use the name `fretloom` for the repository and Typst package. Reinstall the
  ZIP and update local imports to `@local/fretloom:0.3.0`. The score API is unchanged.
- Draw dedicated TAB digits and center dead notes on the strings. Space
  double digits by width and align repeated sixteenth-note runs by beat.
- Add the `gp-book` print edition with lettered sections, running titles,
  measure ranges and optional manual system and page breaks.
- Add `gp-score` for monochrome, compact tablature with in-staff rests,
  slurred phrases, below-staff tuplets and a Guitar Pro 5 style heading.
- Add a single-voice GP5 converter to the source repository. The Typst
  package includes two original studies and requires no external music font.
- Engrave multi-stage bends, pre-bends, releases, vibrato across ties,
  directional and grace slides, accents and staccato.
- Support natural and octave artificial harmonics, including diamond heads
  and pitch checks in linked notation. Add an original 18-bar study.
- Check note-level slide, hammer-on and pull-off directions. Existing scores
  may need corrected targets or new line breaks with the updated fret widths.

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
