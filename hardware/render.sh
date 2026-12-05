#!/usr/bin/env bash
# Regenerate STLs and PNG previews. Needs OpenSCAD on PATH.
# PNG export must pass --render. Without it, OpenSCAD 2021's preview
# normalizer aborts on this model and writes a blank image.
set -euo pipefail
cd "$(dirname "$0")/.."
SCAD=hardware/cat-hopper-case.scad
mkdir -p hardware/stl hardware/preview

for part in case_a case_b case_c cover_a cover_b cover_c test_lid; do
  openscad -o "hardware/stl/${part}.stl" -D "part=\"${part}\"" "$SCAD"
done

shot() {
  local part="$1" out="$2" cam="$3"
  xvfb-run -a openscad --render -o "hardware/preview/${out}" \
    --imgsize=1400,1000 --colorscheme=Tomorrow --projection=perspective \
    --camera="${cam}" --viewall --autocenter \
    -D "part=\"${part}\"" "$SCAD"
}

shot case_a case-a-iso.png "0,0,0,55,0,25,0"
shot case_a case-a-top.png "0,0,0,0,0,0,0"
shot case_a case-a-bottom.png "0,0,0,180,0,0,0"
shot section_a case-a-section.png "0,0,0,80,0,90,0"
shot case_b case-b-iso.png "0,0,0,55,0,25,0"
shot section_b case-b-section.png "0,0,0,75,0,80,0"
shot case_c case-c-iso.png "0,0,0,55,0,35,0"
shot section_c case-c-section.png "0,0,0,70,0,20,0"
shot cover_a cover-a.png "0,0,0,58,0,28,0"
shot cover_b cover-b.png "0,0,0,58,0,28,0"
shot cover_c cover-c.png "0,0,0,58,0,28,0"
shot test_lid test-lid.png "0,0,0,55,0,25,0"
