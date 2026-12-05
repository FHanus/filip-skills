# 3D / CAD design rows

- Source is parametric and versioned: OpenSCAD (/home/filip/devtools/openscad/squashfs-root/AppRun) or KiCad (/home/filip/devtools/kicad, skill kicad-ecad-project for any electronics). Never hand-edit an exported mesh.
- Inputs first: every dimension comes from a datasheet, a drawing or a caliper number Filip gave, cited path:line in the row dir. Unknown dimension = a one-line physical ask for Filip ("measure X with a caliper"), never a guess.
- Outputs per row in <campaign>/<ID>/out/: STEP (mechanical exchange), STL/3MF (printing), PNG renders from 3 views, a dims.txt with the key measured values from the model.
- Proof: renders are real files from the tool (headless `--render` via rb), opened and checked; interference or clearance checks as numbers (mm), not words.
- Printability: wall >= 1.2 mm, overhang <= 45 deg or supported, clearance 0.2-0.3 mm for fits; name printer + material. Printing on Filip's Prusa only after he approves.
- Iterations: keep v1, v2... as git commits, not copies; delete intermediate meshes at the end.
- Recovery before blocked: headless render fails = check the tool path and a 10-line minimal model; a dimension conflict = list both sources and pick the datasheet.
