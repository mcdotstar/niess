#!/usr/bin/env bash
# Write BIFROST in the standard layout of the ESS instrument repositories,
# https://mccode.org/mcstas-ess-instr-citool/layout.html
#
# Usage: bifrost-citool.sh DIRECTORY
set -euo pipefail
instr="$1/instr"
mkdir -p "$instr"

cat > "$1/conda.yml" <<'YML'
name: mcstas-environment

channels:
  - conda-forge
  - nodefaults

dependencies:
  - mcstas >= 3.10.5
  - python >= 3.12
  - pip
YML

json="$(mktemp -d)/bifrost.json"
python - "$json" <<'PY'
import sys
from mccode_antlr.io.json import save_json
from niess.bifrost.bifrost import instrument
from niess.mccode import to_mccode
bifrost = to_mccode(instrument(), insert_provenance_metadata=False)
bifrost.name = 'BIFROST_main'  # the layout names the instrument after its file
save_json(bifrost, sys.argv[1])
PY

mccode-antlr extract "$json" BIFROST_main.instr -o "$instr"
mccode-antlr extract "$json" 'bifrost_*.instr' -o "$instr/snippets"
# McStas ships its own library and, since 3.10.0, mcstas-chopper-lib
mccode-antlr extract "$json" '*.comp' '*.[ch]' \
  -X '*/mccode-dev/McCode' -X '*/mcdotstar/mcstas-chopper-lib' -o "$instr/localcomps"

# mctest reads %Test from a leading comment with a * on every line. The choppers are
# stopped, and so open: their default delays let next to nothing through to the sample.
main="$instr/BIFROST_main.instr"
{
  cat <<'HEADER'
/*******************************************************************************
* Instrument: BIFROST_main
*
* %I
* Written by: niess, https://github.com/mcdotstar/niess
*
* %D
* BIFROST, the extreme environment spectrometer at ESS. Generated from niess: send
* changes there.
*
* %Test: pulse_shaping_chopper_1_rotation_speed=0 pulse_shaping_chopper_2_rotation_speed=0 frame_overlap_chopper_1_rotation_speed=0 frame_overlap_chopper_2_rotation_speed=0 bandwidth_chopper_1_rotation_speed=0 bandwidth_chopper_2_rotation_speed=0 Detector: normalization_monitor_I=1.31e+11
*
* %P
*
* %E
*******************************************************************************/
HEADER
  sed -e 's/^%include "/&snippets\//' -e 's/^TRACE$/&\
SEARCH "localcomps"/' "$main"
} > "$main.tmp"
mv "$main.tmp" "$main"
