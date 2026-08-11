#!/usr/bin/env bash
set -euo pipefail

# Generate the clock IP, create the Vivado project, implement it, and write
# the bitstream/reports. This intentionally has no artifact-cache or lint step.
# Usage: ./src/vivado_cannot/build_vivado.sh <FREQ_MHZ>

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <FREQ_MHZ>" >&2
    exit 2
fi

freq_mhz=$1
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

if ! command -v vivado >/dev/null 2>&1; then
    echo "ERROR: vivado is not in PATH; load Vivado 2019.2 before running this script" >&2
    exit 1
fi

vivado_batch=(vivado -mode batch -nolog -nojournal -notrace)

echo "Generating clk_boost for ${freq_mhz} MHz..."
"${vivado_batch[@]}" \
    -source "$repo_root/src/vivado_cannot/generate_clk_boost.tcl" \
    -tclargs "$freq_mhz"

cd "$repo_root/run_vivado"
echo "Creating Vivado project and reading RTL, constraints, and IP..."
"${vivado_batch[@]}" -source ./flow/create_vivado_project.tcl

echo "Setting RTL clock frequency define FREQ=${freq_mhz} MHz..."
"${vivado_batch[@]}" \
    -source "$repo_root/src/vivado_cannot/set_freq_define.tcl" \
    -tclargs "$repo_root/run_vivado/project/thinpad_top.xpr" "$freq_mhz"

echo "Running synthesis/implementation and writing reports..."
"${vivado_batch[@]}" -source ./flow/implement_design.tcl

echo "Generating bitstream..."
"${vivado_batch[@]}" -source ./flow/generate_bitstream.tcl

echo "Build complete."
echo "Bitstream: $repo_root/run_vivado/project/thinpad_top.runs/impl_1/*.bit"
echo "Reports:    $repo_root/run_vivado/project/thinpad_top.runs/impl_1/{timing_summary.rpt,utilization.rpt}"
