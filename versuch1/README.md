# Versuch 1 – Kombinatorische Logik

Board: TI-Board mit MAX 10 (`10M02DCU324C8G`).

- **Schalter:** oben = `0`, unten = `1`.
- **Taster:** high-aktiv, also gedrückt = `1`.
- **LEDs und 7-Segment-Anzeigen:** low-aktiv, also `0` = leuchtet.
- **I/O-Standards:** Eingänge *3.3 V Schmitt Trigger*, Ausgänge *3.3-V LVCMOS*.

Alle Module in diesem Versuch sind **rein kombinatorisch**: Der Ausgang hängt nur von den aktuellen Eingängen ab, nichts wird gespeichert. Deshalb kommt kein `process` und kein Takt vor. Jede Zuweisung ist eine **nebenläufige Anweisung**. Sie wirkt wie fest verdrahtete Gatter, die alle gleichzeitig arbeiten.

---

## 1a – Gatterschaltung

**Aufgabe:** Eine gegebene Gatterschaltung aus drei UND-Gattern und einem ODER-Gatter analysieren, minimieren und in VHDL beschreiben.

### Vom Schaltbild zur Gleichung

Die drei UND-Gatter liefern die Minterme m1 (001), m4 (100) und m5 (101):

| X2 | X1 | X0 | Y |
| --- | --- | --- | --- |
| 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | **1** |
| 0 | 1 | 0 | 0 |
| 0 | 1 | 1 | 0 |
| 1 | 0 | 0 | **1** |
| 1 | 0 | 1 | **1** |
| 1 | 1 | 0 | 0 |
| 1 | 1 | 1 | 0 |

**DNF:** Y = X̄2·X̄1·X0 + X2·X̄1·X̄0 + X2·X̄1·X0

**KV-Diagramm:** Zwei Zweierblöcke, Feld 5 wird doppelt benutzt (x + x = x):
- Block 4–5 → X2·X̄1
- Block 1–5 → X̄1·X0

**Minimiert:** Y = X2·X̄1 + X̄1·X0 = **X̄1·(X2 + X0)**

Statt 3 UND-Gattern mit je 3 Eingängen und einem ODER mit 3 Eingängen reichen ein UND, ein ODER und ein Inverter.

### Code

```vhdl
y <= (x2 and not x1) or (not x1 and x0);
```

Die Klammern sind Pflicht, weil `and` und `or` in VHDL **gleich stark binden**. `a and b or c` ist ein Syntaxfehler. Nur `not` bindet stärker.

### Verifikation

Im Labor mit einer Waveform-Simulation: X0, X1 und X2 sind Takte mit 40, 80 und 60 ns Periode, simuliert über 240 ns (kgV). In diesem Repo prüft [`tb_versuch1a.vhd`](1a_gatterschaltung/tb_versuch1a.vhd) alle 8 Kombinationen gegen die Wahrheitstabelle.

---

## 1b – Komparator „Zahl ≥ 7“

**Aufgabe:** Eine LED soll leuchten, wenn die an SW3…SW0 eingestellte Binärzahl mindestens 7 ist.

### Minimierung

f = Σm(7, 8, 9, 10, 11, 12, 13, 14, 15)

1. Die Minterme 8 … 15 haben alle S3 = 1, während S2, S1 und S0 alle 8 Kombinationen durchlaufen. Sie fassen sich deshalb zu **S3** zusammen.
2. Es bleibt f = S3 + S̄3·S2·S1·S0.
3. **Absorption** A + Ā·B = A + B ergibt **f = S3 + S2·S1·S0**.

Im KV-Diagramm entspricht das einem Achterblock (Felder 8–15) und einem Zweierblock (Felder 7 und 15).

### Code

```vhdl
architecture verhalten of versuch1b is
	signal f : std_logic;
begin
	f   <= s3 or (s2 and s1 and s0);
	led <= not f;      -- LED ist low-aktiv
end architecture verhalten;
```

**Warum ein internes Signal `f`?**
- Ein `out`-Port darf in VHDL-93 nicht gelesen werden.
- `f` bleibt die „saubere“ Funktion aus der Aufgabe, und erst am Ausgang wird für die low-aktive LED invertiert.

**Ressourcen:** Die Schaltung braucht genau **eine Logikzelle**. Eine MAX-10-Logikzelle enthält eine LUT mit 4 Eingängen, und in die passt jede Funktion von bis zu 4 Variablen.

### Pinbelegung

| Port | Pin | Bauteil |
| --- | --- | --- |
| s0 … s3 | T10, T9, U9, U8 | SW0 … SW3 |
| led | P14 | grüne LED 0 |

---

## 1c – 7-Segment-Decoder

**Aufgabe:** Eine 4-Bit-Zahl an SW3…SW0 als Hex-Ziffer 0–F auf HEX0 anzeigen.

```text
    ── 0 ──
   |       |
   5       1
   |       |
    ── 6 ──
   |       |
   4       2
   |       |
    ── 3 ──
```

Bitreihenfolge `led_hex(6 downto 0)` = Segment 6 … Segment 0, low-aktiv. Ein Muster bestimmt man so: Leuchtende Segmente bekommen `0`, alle anderen `1`. Die Bits schreibt man dann von Segment 6 bis Segment 0 auf.

| Ziffer | bin | led_hex | Ziffer | bin | led_hex |
| --- | --- | --- | --- | --- | --- |
| 0 | 0000 | 1000000 | 8 | 1000 | 0000000 |
| 1 | 0001 | 1111001 | 9 | 1001 | 0010000 |
| 2 | 0010 | 0100100 | A | 1010 | 0001000 |
| 3 | 0011 | 0110000 | b | 1011 | 0000011 |
| 4 | 0100 | 0011001 | C | 1100 | 1000110 |
| 5 | 0101 | 0010010 | d | 1101 | 0100001 |
| 6 | 0110 | 0000010 | E | 1110 | 0000110 |
| 7 | 0111 | 1111000 | F | 1111 | 0001110 |

b und d werden kleingeschrieben, weil ein großes B wie die 8 und ein großes D wie die 0 aussähe.

### Code

```vhdl
with bin select
	led_hex <= "1000000" when "0000",   -- 0
	           "1111001" when "0001",   -- 1
	           ...
	           "0001110" when "1111",   -- F
	           "0111111" when others;   -- "-"
```

**Warum ist `when others` Pflicht, obwohl alle 16 Kombinationen abgedeckt sind?** `std_logic` hat 9 Werte (`'U'`, `'X'`, `'Z'`, …). Mit nur `0` und `1` sind also nicht alle Fälle abgedeckt. Ohne `when others` meldet der Compiler einen Fehler.

---

## 1d – 8:1-Multiplexer

**Aufgabe:** Die Taster PB2…PB0 wählen eines der 8 Schalterbits SW7…SW0 aus, und LEDR0 zeigt dieses Bit an.

```text
A(0) ──┐
A(1) ──┤
  …    │ 8:1 MUX ├── X (LEDR0)
A(7) ──┘
         ▲ S(2..0) (PB2..PB0)
```

Ein Multiplexer ist ein elektronischer Wahlschalter. Mit n Adressbits kann er zwischen 2ⁿ Eingängen wählen, hier 3 → 8.

### Code

```vhdl
with S select
	X <= not A(0) when "000",
	     not A(1) when "001",
	     ...
	     not A(7) when "111",
	     '1'      when others;   -- LED aus
```

**Die ganze Kette** (typische Testatfrage):
1. Kein Taster gedrückt, also S = 000.
2. Der MUX wählt A(0) = SW0.
3. Ist SW0 = 1, dann ist X = `not 1` = 0.
4. Weil die LED low-aktiv ist, leuchtet sie.

**Ressourcen:** X hängt von 11 Eingängen ab, eine LUT hat aber nur 4. Quartus baut den MUX deshalb als Baum aus mehreren LUTs und braucht 5 Logikzellen.

---

## 1e – 1:8-Demultiplexer

**Aufgabe:** Das Signal von SW0 auf die grüne LED legen, die über PB2…PB0 adressiert wird. Alle anderen LEDs bleiben aus.

| | MUX (1d) | DEMUX (1e) |
| --- | --- | --- |
| Eingänge | 8 Daten | 1 Datum |
| Ausgänge | 1 | 8 |
| Aufgabe | einen von vielen Eingängen auswählen | ein Signal auf einen von vielen Ausgängen verteilen |

### Code

```vhdl
x(0) <= not a when s = "000" else '1';
x(1) <= not a when s = "001" else '1';
...
x(7) <= not a when s = "111" else '1';
```

- **Acht Zuweisungen:** Jede Zeile ist eine eigene nebenläufige Zuweisung für ein Bit. Alle arbeiten gleichzeitig, die Reihenfolge ist egal.
- **`when … else` gegenüber `with … select`:**
  - `when … else` prüft die Bedingungen von oben nach unten (Prioritätskette).
  - Bei `with … select` sind alle Fälle gleichrangig, und jeder Wert muss genau einmal vorkommen.
- **Testen mit SW0 = 1:** Bei SW0 = 0 sind alle LEDs dunkel, und man sieht nicht, welche gerade adressiert ist.

---

## Typische Fehlermeldungen in Quartus

| Meldung | Ursache |
| --- | --- |
| `Top-level design entity "…" is undefined` | Entity-Name ≠ Projektname |
| `std_logic is not declared` | `library ieee; use ieee.std_logic_1164.all;` fehlt |
| `near text ")"; expecting an identifier` | Semikolon nach dem letzten Port |
| `near text "or"; expecting ";"` | `and`/`or` ohne Klammern gemischt |
| `Case statement choices must cover all possible values` | `when others` fehlt |
