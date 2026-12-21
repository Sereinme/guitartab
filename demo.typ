// Local GP5 demo. See scripts/import_lead.py to create the input.
#import "lib.typ": gp-score, gp-book, tab-score
#let lead = json(sys.inputs.at("lead", default: "local-scores/lead.json"))
#let mode = sys.inputs.at("mode", default: "book")
#set document(title: lead.title, author: lead.music)
#set page(width: 595pt, height: 842pt, margin: (left: 28.5pt, right: 28pt, top: 49pt, bottom: 44.5pt),
  footer-descent: 23%,
  footer: context align(right, text(8pt)[Page #counter(page).display("1/1", both: true)#h(3pt)]))
#set text(font: "Libertinus Serif", fill: black)
#if mode == "book" {
  // Page turns follow the practice arrangement's sections. No tie, slide
  // or legato phrase crosses a page. Other parts use automatic pagination.
  let pages = if lead.title == "Lady Writer" and lead.measures.len() == 141 {
    (
      (1, 5, 10, 14, 18, 22),
      (26, 33, 38, 42, 46, 50, 54),
      (58, 62, 66, 70, 74, 78),
      (82, 85, 90, 94, 98, 102, 106),
      (110, 114, 118, 120, 122, 124),
      (126, 128, 130, 132, 134, 136, 138, 140),
    )
  } else { auto }
  gp-book(lead, pages: pages)
} else if mode == "gp" {
  gp-score(measures: lead.measures, title: lead.title, artist: lead.artist,
    subtitle: lead.at("subtitle", default: ""), album: lead.at("album", default: ""),
    words: lead.at("words", default: ""), music: lead.music,
    tempo-name: lead.at("tempo-name", default: ""), tempo: lead.tempo,
    tuning: lead.tuning, capo: lead.capo, strict: true)
} else {
  align(center, text(size: 27pt, lead.title))
  align(center, text(size: 13pt, lead.artist))
  tab-score(measures: lead.measures, tuning: lead.tuning, capo: lead.capo,
    tempo: lead.tempo, mode: mode, measures-per-line: 3, system-gap: 12pt, strict: true)
}
