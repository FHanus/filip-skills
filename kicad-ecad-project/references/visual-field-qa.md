# KiCad visible-field placement QA

This reference owns field geometry and schematic-wire rules. Use
[reference-circuit layout](reference-circuit-layout.md) for block arrangement
and the PDR precedent; use [native QA](native-qa.md) for the complete review loop.

## Occupied geometry

Inventory every page before the first PDF: bodies, all pin names/numbers and
stubs, visible fields, wires, labels, root sheet names/interfaces, notes and
worksheet cells. Model complete rendered envelopes, not anchors. Reserve
straight pin continuations for wiring; a future corridor is not free text space.

For multi-unit symbols, select that unit's graphics and pins, including common
unit-zero graphics. Check every displayed unit's fields, not only the last
instance of a reference. A gate's power unit needs its own field offsets.
Use individual graphic envelopes where a union would fill empty space between
LED arrows and the diode. Read the active worksheet margin; a nominal page
rectangle can incorrectly admit a wire touching the actual frame.

Reference and Value show content only. Visible `Reference:` or `Value:`
prefixes from `(show_name yes)` fail unless explicitly approved. Keep exact
MPN, voltage, tolerance and package in hidden metadata and the sourcing audit
when using a compact visible engineering value.

Place fields close to the nearest free corner/side. Keep lettering horizontal
unless the owner approves otherwise. Check the actual placed-symbol transform,
including rotation/mirroring; a field's source angle does not prove its rendered
angle. Counter-rotate fields as required, then inspect the export. Long values
need their own full-string envelope check; move to another side/line rather
than overlap a body, pin or trace.

## Placement by rendered geometry

| Class | Required placement |
| --- | --- |
| Horizontal-pin capacitor, vertical plates | Reference left and Value right, horizontal on one baseline just above the trace. Right-justify Reference and left-justify Value. Their visible inner edges align with the outer pin-to-wire transitions, not the plates or body. |
| Vertical-pin capacitor, horizontal plates | Keep the body vertical. Put horizontal, left-justified Reference right of the upper pin endpoint and Value right of the lower endpoint, with positive 1.27 mm clearance from the pin line. Centred top/bottom fields fail. |
| Resistor/inductor and other two-pin parts | Orient the body for its circuit role. Use the nearest free top/bottom side for a horizontal path; use a free lateral side for a vertical path. Keep Reference/Value consistent across repeated branches. Do not impose the capacitor-specific edge rule on another family. |
| IC/functional unit | Put Reference/Value outside the body at a free corner, even when the manufacturer illustration prints its part name inside. If top pins occupy that side, separate the fields into available external corners. Do not apply an nRF pin-49 coordinate recipe to every IC. |
| Connector/service header | Face pins toward the circuit where practical. Both fields must clear the complete outline and all pins, then the worksheet boundary. Move another grid step when the usual offset touches. |

Capacitor alignment is a hard user convention, not a nearest-plate heuristic.
Do not rotate the body merely to fit a field recipe. If a real obstruction
prevents the rule, record the specific reference, field, reason and reviewed
alternative. For a horizontal capacitor, both fields may use the first free
side with Reference left of Value when the normal left side is occupied.
Exceptions such as a reset-capacitor value moved farther right belong in both
generator and validator. They do not generalize to other components.

## Labels, pin glyphs and notes

- A label on the symbol-facing end of a pin stub must justify away from the
  symbol and pin number. Fan out adjacent labels before placing their text.
- A horizontal label on a vertical wire needs a connected positive-offset
  branch into empty space. Changing justification at the same anchor does not
  create clearance. Revalidate the net and remove stale bridge segments.
- If duplicate local labels touch on a short continuous net, remove the
  redundant glyphs and draw the explicit connection, or separate them without
  changing net identity. Never delete the only required interface name.
- Internal imported/custom pin-name glyphs count as text. Compact or hide
  uncontainable names only by a recorded symbol-specific rule, preserving
  electrical names/numbers. Check pin numbers and stubs after the change.
- Centre root Sheetname text relative to its own rectangle; keep the full
  text clear of its border. Check against other rectangles, names, pin
  names and interface labels. Require pairwise disjoint interface text and
  at least 1.27 mm rendered envelope gaps, including anti-aliased glyphs.
  Root dimension/containment checks live in
  [subschematic architecture](subschematic-architecture.md).
- Free-standing source notes and worksheet comments are visible geometry.
  Wrap notes in reserved empty areas. Fixed worksheet cells may not overflow
  into approval, logo or title rows. Inspect every page's complete worksheet.

## Routing and junctions

Route from actual native pin endpoints and net identities on an orthogonal
grid. Use the embedded symbol's selected unit and placed transform, not
reference-prefix guesses or a single package-shaped pin map for all units.
A trace may terminate at its own pin endpoint; it may not overlap pin shafts,
bodies, text, labels or reserved pin corridors.

Optimize in this order: zero topology/obstacle violations; zero non-junction
crossings and collinear overlaps; least total Manhattan length; fewest
segments. Clearance and recognizable reference topology take priority over
shortness. Record a justified new baseline when replacing disconnected label
stubs with the requested direct wiring. Never relax an obstacle gate to
improve the score. Existing deterministic helpers and relative-order checks
are enough unless a measured failure justifies a more complex router.

Split same-net branches into explicit segments. A node of degree three or
more, counting a landed component pin as an arm, gets exactly one native
junction dot. Different-net crossings get no dot and must be rerouted under
the zero-crossing rule. Reject unsplit mid-segment endpoints, missing/orphan
dots, zero-length/diagonal wires and collinear overlaps.

Run geometry/routing preflight before ERC and after every component/field
reflow. Record each block's wire count, Manhattan length, crossing/overlap
counts and junction count. Then run the complete visual loop in
[native QA](native-qa.md); mathematical or anchor-only PASS is insufficient.
A user crop or reviewer FAIL supersedes prior acceptance.

For field-only work, compare centres, wires, nets, pin mapping, hidden fields
and unchanged labels before/after. Record separately authorized label fixes.
