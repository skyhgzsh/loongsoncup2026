#!/usr/bin/env bash
set -euo pipefail

# Build the full thinpad_top board flow (project creation, synthesis +
# implementation, bitstream) in an isolated fpga/ directory.
#
# Layout of the generated directory:
#   fpga/<timestamp>-thinpad_top-<freq_mhz>/
#     src/soc/                          RTL snapshot
#       xilinx_ip/clk_boost/            generated clk_wiz, XCI/XCIX only
#     run_vivado/
#       constraints/                    XDC snapshot
#       flow/                           project/implement/bitstream scripts
#       project/                        Vivado project and runs
#
# Usage: ./src/vivado_cannot/build_thinpad_fpga.sh <FREQ_MHZ>

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <FREQ_MHZ>" >&2
    exit 2
fi

freq_mhz=$1
if ! [[ "$freq_mhz" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
    echo "ERROR: FREQ_MHZ must be a positive number, got '$freq_mhz'" >&2
    exit 2
fi

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)

if ! command -v vivado >/dev/null 2>&1; then
    echo "ERROR: vivado is not in PATH; load Vivado 2019.2 before running this script" >&2
    exit 1
fi

timestamp=$(date +%Y%m%d-%H%M%S)
target="$repo_root/fpga/${timestamp}-thinpad_top-${freq_mhz}"

echo "Building thinpad_top @ ${freq_mhz} MHz in $target"
mkdir -p "$target/src" "$target/run_vivado"

# Isolate RTL, constraints and flow scripts in the target directory.
cp -a "$repo_root/src/soc" "$target/src/soc"
cp -a "$repo_root/run_vivado/constraints" "$target/run_vivado/constraints"
cp -a "$repo_root/run_vivado/flow" "$target/run_vivado/flow"

vivado_batch=(vivado -mode batch -nolog -nojournal -notrace)

cd "$target"

echo "Generating clk_boost for ${freq_mhz} MHz..."
"${vivado_batch[@]}" \
    -source "$repo_root/src/vivado_cannot/generate_clk_boost.tcl" \
    -tclargs "$freq_mhz" "$target"

echo "Creating Vivado project and reading RTL, constraints, and IP..."
"${vivado_batch[@]}" -source ./run_vivado/flow/create_vivado_project.tcl

echo "Setting RTL clock frequency define FREQ=${freq_mhz} MHz..."
"${vivado_batch[@]}" \
    -source "$repo_root/src/vivado_cannot/set_freq_define.tcl" \
    -tclargs "$target/run_vivado/project/thinpad_top.xpr" "$freq_mhz"

echo "Running synthesis/implementation and writing reports..."
"${vivado_batch[@]}" -source ./run_vivado/flow/implement_design.tcl

echo "Generating bitstream..."
"${vivado_batch[@]}" -source ./run_vivado/flow/generate_bitstream.tcl

echo "Cleaning derived clk_boost files (keeping only XCI/XCIX)..."
find "$target/src/soc/xilinx_ip/clk_boost" -type f \
    ! -name '*.xci' ! -name '*.xcix' -delete

echo "Build complete."
echo "Bitstream: $target/run_vivado/project/thinpad_top.runs/impl_1/*.bit"
echo "Reports:   $target/run_vivado/project/thinpad_top.runs/impl_1/{timing_summary.rpt,utilization.rpt}"
