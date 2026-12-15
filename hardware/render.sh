#!/usr/bin/env bash
# Regenerate STLs and PNG previews. Needs OpenSCAD on PATH.
# PNG export must pass --render. Without it, OpenSCAD 2021's preview
# normalizer aborts on this model and writes a blank image.
set -euo pipefail
cd "$(dirname "$0")/.."
SCAD=hardware/cat-hopper-case.scad
mkdir -p hardware/stl hardware/preview

for part in case cover nut test_lid; do
  openscad -o "hardware/stl/${part}.stl" -D "part=\"${part}\"" "$SCAD"
done

shot() {
  local part="$1" out="$2" cam="$3"
  xvfb-run -a openscad --render -o "hardware/preview/${out}" \
    --imgsize=1400,1000 --colorscheme=Tomorrow --projection=perspective \
    --camera="${cam}" --viewall --autocenter \
    -D "part=\"${part}\"" "$SCAD"
}

shot case case-iso.png "0,0,0,58,0,28,0"
shot case case-bottom.png "0,0,0,180,0,0,0"
shot case case-top.png "0,0,0,0,0,0,0"
# Face-on USB stadium. Opening center is z=12.43, outer face x=-19.8.
xvfb-run -a openscad --render -o hardware/preview/case-usb.png \
  --imgsize=1400,1000 --colorscheme=Tomorrow --projection=ortho \
  --camera="-80,2.1,12.4,-19.8,2.1,12.4" -D 'part="case"' "$SCAD"
# Section on Y=0, through the chip and the pipe.
xvfb-run -a openscad --render -o hardware/preview/case-section.png \
  --imgsize=1400,1000 --colorscheme=Tomorrow --projection=ortho \
  --camera="0,120,2,0,0,-2" -D 'part="section"' "$SCAD"
shot cover cover.png "0,0,0,55,0,40,0"
# Outer face. In the model that face is on the bed (z = 0), so this looks up at it.
shot cover cover-top.png "0,0,0,180,0,0,0"
# Cover as printed: outer face on the bed, the chip leg toward +Z. This looks
# down on that leg (the underside, once the cover is turned over onto the case).
shot cover cover-underside.png "0,0,0,22,0,28,0"
shot nut nut.png "0,0,0,60,0,30,0"
shot test_lid test-lid.png "0,0,0,55,0,25,0"
