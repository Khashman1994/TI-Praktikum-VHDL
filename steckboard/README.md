# Steckboard-Versuche – Digitaltechnik von Hand verdrahtet

Bevor im Praktikum FPGAs programmiert werden, baut man die Schaltungen auf dem **Digi-Board 2** mit Steckkabeln auf. Dazu gibt es fertige Gatter-ICs, JK-Flip-Flops, Taster, LEDs, eine 7-Segment-Anzeige und einen Taktgenerator. Jedes Kabel wird einzeln gesteckt, jede Messung am Multimeter abgelesen.

| Versuch | Inhalt |
| --- | --- |
| [Versuch 1 – Gatter, Pegel und Addierer](versuch1_gatter_und_addierer/README.md) | TTL-Pegel, offene Eingänge, Schaltschwelle, XOR aus NAND, Komparator, KV-Minimierung, Halb- und Volladdierer |
| [Versuch 2 – Schaltwerke und Automaten](versuch2_schaltwerke/README.md) | RS-Latch, D-Latch, Master-Slave-Flip-Flop, JK-Flip-Flop, Schieberegister, synchroner Zähler als Moore-Automat |

**Zusätzlich in VHDL nachgebaut:** Die wichtigsten Schaltungen beider Versuche gibt es hier auch als VHDL-Modell auf Gatterebene, jeweils im Ordner `vhdl/`. Die Gleichungen sind genau die, die auf dem Steckbrett verdrahtet werden. Zwei Testbenches prüfen sie vollständig:
- `tb_steckboard_v1` prüft alle Eingangskombinationen gegen die Wahrheitstabellen.
- `tb_steckboard_v2` prüft alle 16 Zustandsübergänge des Zählers.

So ist belegt, dass die von Hand hergeleiteten KV-Minimierungen stimmen.
