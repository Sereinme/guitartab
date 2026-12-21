# Implementation plan

1. Convert a single GP5 part into the existing dictionary schema and verify
   onsets, effects and bar lengths. Keep the input and JSON local.
2. Extend timing, pitch and drawing. Carry bend holds through ties, validate
   directions and reserve space for contours.
3. Measure native Guitar Pro 5 exports. Use their monochrome tab-only style
   for the classic preset. Separate it from the annotated and linked
   layouts. Match string geometry, fonts, title, staff density, bends, rest
   locations, beams and slurs. Do not trace or embed the reference pages.
4. Check the pickup, bars 3–4, 23, 36–37, 48–49, 71, 74–75 and 118–119.
   Audit PDF geometry and the complete note sequence against the local part.
5. Exercise harmonics separately. Keep the published study available for
   package tests and check that archives contain no private score data.
6. Add a print edition with explicit musical breaks, reusing the measured
   tab and links. Balance page density, keep sectional turns clear of ties
   and preserve the original GP rendering for matched-sample comparisons.
7. Check grayscale legibility, line starts, pitch sequences, technique labels
   and the full page set. Keep the original studies reproducible from a ZIP.
8. Compare single and double digits, stacked chords and dead notes with the
   reference at high magnification. Measure the same vector figures during
   layout and drawing. Check beat alignment and minimum gaps in dense runs.
