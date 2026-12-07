# TI-Praktikum – Digitale Schaltungen vom Steckbrett bis zum FPGA

![Simulation](https://github.com/Khashman1994/TI-Praktikum-VHDL/actions/workflows/simulation.yml/badge.svg)

Meine Ausarbeitungen aus dem Praktikum **Technische Informatik** (Informatik B.Sc., FH Aachen):

- **Steckboard-Versuche:** Digitaltechnik von Hand auf dem Digi-Board verdrahtet. Dazu gehören Pegelmessungen, Gatter, Addierer, Latches, Flip-Flops und ein Zähler als Zustandsautomat. Jeder Versuch ist mit Schaltplänen, Zeitdiagrammen, KV-Diagrammen und zusätzlich als VHDL-Modell dokumentiert.
- **VHDL-Versuche:** zehn Module auf dem FPGA, von Gatterschaltungen über Multiplexer und 7-Segment-Decoder bis zu getakteten Zählern und Zustandsautomaten, die eine Sortieranlage und eine Fußgängerampel steuern.

Jedes Modul hat eine **selbstprüfende Testbench**. Alle Testbenches laufen bei jedem Push automatisch mit [GHDL](https://github.com/ghdl/ghdl) über GitHub Actions.

## Inhalt

### Steckboard (Digi-Board 2)

| Versuch | Thema | Highlights |
| --- | --- | --- |
| [Versuch 1](steckboard/versuch1_gatter_und_addierer/README.md) | Gatter, Pegel und Addierer | TTL-Schaltschwelle messen, XOR aus NAND (De Morgan), KV-Minimierung, Voll- aus Halbaddierern |
| [Versuch 2](steckboard/versuch2_schaltwerke/README.md) | Schaltwerke und Automaten | RS-/D-Latch, Master-Slave-Flip-Flop, JK-Flip-Flop, Schieberegister, Zähler als Moore-Automat (Entwurf über JK-Bedingungstabelle und KV) |

### VHDL auf dem FPGA

| Nr. | Modul | Thema | Technik |
| --- | --- | --- | --- |
| 1a | [Gatterschaltung](versuch1/README.md#1a--gatterschaltung) | Schaltung → Wahrheitstabelle → KV-Diagramm → VHDL | nebenläufige Zuweisung |
| 1b | [Komparator „≥ 7“](versuch1/README.md#1b--komparator-zahl--7) | Minimierung mit Absorptionsregel | internes Signal, low-aktive LED |
| 1c | [7-Segment-Decoder](versuch1/README.md#1c--7-segment-decoder) | 4 Bit → 7 Segmente, Hex 0–F | `with … select` |
| 1d | [8:1-Multiplexer](versuch1/README.md#1d--81-multiplexer) | Datenauswahl über Adresse | `with … select` |
| 1e | [1:8-Demultiplexer](versuch1/README.md#1e--18-demultiplexer) | Datenverteilung über Adresse | `when … else` |
| 2a | [Taktteiler](versuch2/README.md#2a--taktteiler-50-mhz--10-hz) | 50 MHz → 10 Hz | getakteter Prozess, Zähler |
| 2b | [Counter](versuch2/README.md#2b--counter-mit-speicher-startstopp-und-reset) | Zähler mit Speicher, Start/Stopp, Reset | Clock-Enable, asynchroner Reset |
| 2c | [Sortieranlage](versuch2/README.md#2c--sortieranlage-als-moore-automat) | Metall/Kunststoff auf dem Förderband trennen | Moore-Automat |
| 2d | [Stoppuhr](versuch2/README.md#2d--stoppuhr) | 00.00 – 99.99 s auf vier Anzeigen | kaskadierte BCD-Zähler, Instanziierung |
| 2e | [Ampel](versuch2/README.md#2e--fußgängerampel) | Verkehrs- und Fußgängerampel | Moore-Automat mit Zeitsteuerung |

## Hardware

| | |
| --- | --- |
| Versuch 1 | TI-Board der FH Aachen mit Intel/Altera **MAX 10** (`10M02DCU324C8G`) |
| Versuch 2 | Terasic **DE1**-Board (Cyclone II) |
| Werkzeuge | Quartus Prime (13 im Labor, 20+ zu Hause), ModelSim/Questa, GHDL |
| Taktquelle | 50-MHz-Oszillator |

**Pegel, auf die man achten muss:** LEDs und 7-Segment-Anzeigen sind auf beiden Boards **low-aktiv** (`'0'` = leuchtet). Die Taster sind auf dem TI-Board high-aktiv, auf dem DE1 low-aktiv. In Versuch 2 steht die Tastenpolarität deshalb in einer Konstante `KEY_PRESSED`.

## Simulation ausführen

Voraussetzung: [GHDL](https://github.com/ghdl/ghdl) (z. B. `sudo apt install ghdl`).

```bash
./sim/run_all.sh
```

Ausgabe:

```text
PASS  tb_versuch1a
PASS  tb_versuch1b
PASS  tb_sieben_segment
PASS  tb_multiplexer
PASS  tb_demultiplexer
PASS  tb_taktteiler
PASS  tb_counter
PASS  tb_sortierer
PASS  tb_stoppuhr
PASS  tb_ampel
PASS  tb_steckboard_v1
PASS  tb_steckboard_v2
```

Die getakteten Module haben ihre Zeitkonstanten als **Generics**. Die Testbenches setzen sie klein (z. B. 1 „Sekunde“ = 10 Takte). Dadurch läuft die Simulation in Millisekunden statt in echten Sekunden, ohne dass der Code fürs Board geändert werden muss.

## Ordnerstruktur

```text
steckboard/            Digi-Board-Versuche: Erklärung, Schaltpläne, VHDL-Modelle
  versuch1_gatter_und_addierer/
  versuch2_schaltwerke/
versuch1/              VHDL: kombinatorische Logik
  1a_gatterschaltung/  versuch1a.vhd + tb_versuch1a.vhd
  ...
versuch2/              VHDL: sequenzielle Logik und Automaten
  2a_taktteiler/       taktteiler.vhd + tb_taktteiler.vhd
  ...
sim/run_all.sh         kompiliert alles und startet alle Testbenches
.github/workflows/     CI: Simulation bei jedem Push
```

## Was ich dabei gelernt habe

- **Von der Messung zum Modell:** Pegel und Schaltschwellen mit dem Multimeter messen, Schaltungen von Hand stecken und Fehler mit einer freien LED Signal für Signal suchen.
- **Hardware statt Software denken:** VHDL beschreibt Schaltungen, die gleichzeitig arbeiten. Eine nebenläufige Zuweisung ist ein Stück Draht mit Gattern, ein getakteter Prozess wird zu Flip-Flops.
- **Vom Blatt zur Hardware:** Wahrheitstabelle → DNF → KV-Minimierung → VHDL → Synthese → Pinbelegung → Test am Board.
- **Takt und Zeit:** Zählerbreiten berechnen (z. B. 22 Bit für 2.500.000 Takte), Clock-Enable statt abgeleiteter Takte, synchrone und asynchrone Resets.
- **Zustandsautomaten:** Zustände, Übergangstabellen und -diagramme entwerfen und als Moore-Automat mit `case` umsetzen.
- **Verifikation:** selbstprüfende Testbenches mit `assert`, parametrisierbare Zeiten über Generics, automatisierte Tests in CI.

## Hinweis

Die Aufgabenstellungen und Port-Namen stammen aus dem Praktikum der FH Aachen. Lösungen, Erklärungen und Testbenches sind meine eigene Ausarbeitung.
