#!/usr/bin/env bash
# Simuliert alle Module mit GHDL und prueft die Testbenches.
# Aufruf aus dem Repo-Hauptordner: ./sim/run_all.sh
set -euo pipefail
cd "$(dirname "$0")/.."
WORK=sim/work
rm -rf "$WORK" && mkdir -p "$WORK"
OPTS="--std=93c --workdir=$WORK"

# Reihenfolge: Hilfsmodule vor den Modulen, die sie benutzen
DESIGNS=(
  versuch1/1a_gatterschaltung/versuch1a.vhd
  versuch1/1b_komparator/versuch1b.vhd
  versuch1/1c_sieben_segment/sieben_segment.vhd
  versuch1/1d_multiplexer/multiplexer.vhd
  versuch1/1e_demultiplexer/demultiplexer.vhd
  versuch2/2a_taktteiler/taktteiler.vhd
  versuch2/2b_counter/counter.vhd
  versuch2/2c_sortieranlage/sortierer.vhd
  versuch2/2d_stoppuhr/hex_to_seven.vhd
  versuch2/2d_stoppuhr/stoppuhr.vhd
  versuch2/2e_ampel/ampel.vhd
  steckboard/versuch1_gatter_und_addierer/vhdl/xor_nand.vhd
  steckboard/versuch1_gatter_und_addierer/vhdl/komparator_1bit.vhd
  steckboard/versuch1_gatter_und_addierer/vhdl/pseudotetraden.vhd
  steckboard/versuch1_gatter_und_addierer/vhdl/halbaddierer.vhd
  steckboard/versuch1_gatter_und_addierer/vhdl/volladdierer.vhd
  steckboard/versuch2_schaltwerke/vhdl/jk_ff.vhd
  steckboard/versuch2_schaltwerke/vhdl/schieberegister.vhd
  steckboard/versuch2_schaltwerke/vhdl/zaehler_g.vhd
)
for f in "${DESIGNS[@]}"; do ghdl -a $OPTS "$f"; done

fail=0
for tb in versuch*/*/tb_*.vhd steckboard/*/vhdl/tb_*.vhd; do
  name=$(basename "$tb" .vhd)
  ghdl -a $OPTS "$tb"
  ghdl -e $OPTS "$name"
  out=$(ghdl -r $OPTS "$name" --assert-level=error --ieee-asserts=disable 2>&1) || { echo "FAIL  $name"; echo "$out"; fail=1; continue; }
  if echo "$out" | grep -q "PASS"; then echo "PASS  $name"; else echo "FAIL  $name"; echo "$out"; fail=1; fi
done
rm -f *.o e~*.o "${DESIGNS[@]/%/.o}" 2>/dev/null || true
exit $fail
