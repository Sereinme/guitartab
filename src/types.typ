// guitartab/src/types.typ — data types and validation helpers

#import "constants.typ": tunings

/// Validate a note dictionary. Returns the note or raises an error.
#let validate-note(note) = {
  assert(type(note) == dictionary, message: "Note must be a dictionary, got " + type(note))
  assert("string" in note, message: "Note missing 'string' key")
  assert("fret" in note, message: "Note missing 'fret' key")
  let s = note.string
  assert(type(s) == integer and s >= 1 and s <= 6,
    message: "Note string must be 1-6, got " + str(s))
  note
}

/// Validate a beat dictionary.
#let validate-beat(beat) = {
  assert(type(beat) == dictionary, message: "Beat must be a dictionary")
  assert("notes" in beat, message: "Beat missing 'notes' key")
  for note in beat.notes {
    validate-note(note)
  }
  // Default duration to quarter note
  if "duration" not in beat {
    beat.duration = "4"
  }
  beat
}

/// Validate a measure dictionary.
#let validate-measure(measure) = {
  assert(type(measure) == dictionary, message: "Measure must be a dictionary")
  assert("beats" in measure, message: "Measure missing 'beats' key")
  assert(type(measure.beats) == array, message: "Measure beats must be an array")
  for beat in measure.beats {
    validate-beat(beat)
  }
  measure
}

/// Parse duration string to a numeric multiplier.
/// "1" → 4.0, "2" → 2.0, "4" → 1.0, "8" → 0.5, "16" → 0.25, "32" → 0.125
#let duration-to-beats(dur) = {
  if type(dur) == str {
    let base = int(dur)
    if base == 1 { return 4.0 }
    if base == 2 { return 2.0 }
    if base == 4 { return 1.0 }
    if base == 8 { return 0.5 }
    if base == 16 { return 0.25 }
    if base == 32 { return 0.125 }
  }
  // Default: quarter note = 1 beat
  1.0
}

/// Calculate total beats in a measure (sum of beat durations).
#let measure-total-beats(measure, time-sig) = {
  let total = 0.0
  for beat in measure.beats {
    total += duration-to-beats(beat.at("duration", default: "4"))
  }
  total
}

/// Convert user tuning input to display labels (just the note name).
#let normalize-tuning(input) = {
  if type(input) == str {
    tunings.at(input, default: tunings.standard)
  } else if type(input) == array {
    input
  } else {
    tunings.standard
  }
}
