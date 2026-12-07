# Steckboard Versuch 1 – Gatter, Pegel und Addierer

Board: Digi-Board 2. Die Positionsnummern (Pos.) beziehen sich auf die Frontansicht im Datenblatt des Boards.

| Baustein | Pos. | Offene Eingänge |
| --- | --- | --- |
| UND/NAND, 4 Eingänge | 32 | Pull-up → **1** |
| ODER/NOR, 4 Eingänge | 34 | Pull-down → **0** |
| Äquivalenz / Antivalenz | 22 / 23 | keine, alle Eingänge beschalten |
| 1-Bit-Komparator | 21 | keine, alle Eingänge beschalten |
| Eingabetastatur | 31 | jedes Signal als Q **und** Q̄, spart Inverter |

---

## 1a / 1b – Pegel und offene Eingänge

**Messung:** Die Versorgungsspannung liegt bei ca. 5 V, gemessen zwischen +5 V (Pos. 2) und GND (Pos. 6).

| Messung | Erwartung |
| --- | --- |
| UND-Ausgang, alle Eingänge offen | High (≥ 2,4 V) |
| NAND-Ausgang, alle Eingänge offen | Low (≤ 0,4 V) |
| offener Eingang UND/NAND | High: Pull-up |
| offener Eingang ODER/NOR | Low: Pull-down |

**Warum gerade diese Pegel?** Der Hersteller legt offene Eingänge auf das **neutrale Element** der jeweiligen Verknüpfung (Huntington-Axiome):

- UND: a · 1 = a. Ein offener Eingang verändert die Funktion nicht. Läge er auf 0, wäre der Ausgang wegen a · 0 = 0 immer 0.
- ODER: a + 0 = a. Läge der Eingang auf 1, wäre der Ausgang wegen a + 1 = 1 immer 1.

Das ist die Dualität der Booleschen Algebra.

---

## 1c – Umschaltschwelle messen

![Messaufbau 1c](bilder/1c_messaufbau.png)

**So arbeitet die Schaltung:**
- **NAND als Inverter:** E2 bis E4 sind offen und damit 1, also gilt Y = NOT(E1 · 1 · 1 · 1) = Ē1.
- **Ablauf der Messung:** Bei 0 V leuchtet die LED. Man dreht die Spannung langsam hoch, bis die LED erlischt. In diesem Moment liegt die Eingangsspannung genau an der **Schaltschwelle**.
- **Messpunkt:** Das Multimeter liegt **parallel direkt am Gatterpin**. Die Quelle hat einen internen 100-Ω-Schutzwiderstand, an dem der Eingangsstrom des Gatters Spannung abfallen lässt. Am Ausgang der Quelle würde man deshalb einen falschen Wert ablesen.
- **Gemeinsame Masse:** Alle Teile hängen an derselben Masse. Ohne gemeinsames Bezugspotenzial ist eine gemessene Spannung nicht definiert.

**Einordnung:**
- TTL garantiert U_IL ≤ 0,8 V (Low) und U_IH ≥ 2,0 V (High). Die Schwelle liegt dazwischen, typisch bei **1,3 bis 1,5 V**.
- Bei CMOS (74HC) läge sie eher bei 2,5 V.
- Die Lücke zwischen dem garantierten Ausgangspegel (≥ 2,4 V bzw. ≤ 0,4 V) und dem nötigen Eingangspegel ist der **Störabstand**.

---

## 1d – XOR nur aus NAND-Gattern

| X | Y | X ⊕ Y |
| --- | --- | --- |
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

**DNF:** X ⊕ Y = X̄Y + XȲ

**Umformung in reine NAND-Form:**

| Schritt | Gesetz |
| --- | --- |
| X̄Y + XȲ = ¬¬(X̄Y + XȲ) | doppelte Negation |
| = ¬( ¬(X̄Y) · ¬(XȲ) ) | De Morgan |
| X̄ = ¬(X·X) | Idempotenz |

**X ⊕ Y = NAND( NAND(X̄, Y), NAND(X, Ȳ) )**

![XOR aus 5 NAND-Gattern](bilder/1d_xor_aus_nand.png)

Auf dem Board kann man X̄ und Ȳ direkt von den Q̄-Buchsen der Eingabetastatur nehmen. Dann entfallen N1 und N2, und es bleiben 3 NAND-Gatter. → VHDL-Modell: [`xor_nand.vhd`](vhdl/xor_nand.vhd)

---

## 1e – 1-Bit-Komparator mit Enable

| X | Y | Z₀ (X < Y) | Z₁ (X = Y) | Z₂ (X > Y) |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 1 | 0 |
| 0 | 1 | 1 | 0 | 0 |
| 1 | 0 | 0 | 0 | 1 |
| 1 | 1 | 0 | 1 | 0 |

**Mit Enable:**
- Z₀ = EN · X̄ · Y
- Z₁ = EN · ¬(X ⊕ Y)
- Z₂ = EN · X · Ȳ

Mit EN = 0 sind alle Ausgänge 0 (a · 0 = 0). Mit EN = 1 arbeitet die Schaltung normal (a · 1 = a).

![Komparator mit Enable](bilder/1e_komparator_enable.png)

**Wozu ein Enable?**
- **Bussysteme:** Nur ein Baustein darf gleichzeitig auf eine gemeinsame Leitung treiben, wie bei CS̄ und OĒ an RAM und EEPROM.
- **Kaskadierung:** Aus mehreren 1-Bit-Komparatoren entsteht ein n-Bit-Vergleich.
- **Gültigkeit:** Die Ausgänge werden erst bei stabilen Eingängen freigegeben, so kommen keine Glitches durch.

Auf dem Board verhält sich der fertige Baustein Pos. 21 genau gleich. → [`komparator_1bit.vhd`](vhdl/komparator_1bit.vhd)

---

## 1f – Pseudotetraden erkennen (Wert > 9)

Die LED soll bei den Werten 10 bis 15 leuchten, also bei den Codes, die im BCD-Code nicht vorkommen.

**DNF:** Y = Σm(10, 11, 12, 13, 14, 15)

**Vereinfachung mit Booleschen Gesetzen:**

| Schritt | Gesetz |
| --- | --- |
| S₃S̄₂S₁(S̄₀ + S₀) + S₃S₂S̄₁(S̄₀ + S₀) + S₃S₂S₁(S̄₀ + S₀) | Distributivgesetz |
| = S₃S̄₂S₁ + S₃S₂S̄₁ + S₃S₂S₁ | Komplement a + ā = 1, neutrales Element |
| = S₃S̄₂S₁ + S₃S₂ | Distributiv, Komplement |
| = S₃(S₂ + S₁) | a + āb = a + b |

**KV-Diagramm zur Kontrolle:**

| | S̄₁S̄₀ | S̄₁S₀ | S₁S₀ | S₁S̄₀ |
| --- | --- | --- | --- | --- |
| S̄₃S̄₂ | 0 | 0 | 0 | 0 |
| S̄₃S₂ | 0 | 0 | 0 | 0 |
| S₃S₂ | **1** | **1** | **1** | **1** |
| S₃S̄₂ | 0 | 0 | **1** | **1** |

Es gibt zwei Viererblöcke: einer ergibt S₃S₂, der andere S₃S₁. Die Felder 14 und 15 dürfen doppelt genutzt werden. Ergebnis: **Y = S₃S₂ + S₃S₁ = S₃ · (S₂ + S₁)**, S₀ wird nicht gebraucht.

![Pseudotetraden-Erkennung](bilder/1f_pseudotetraden.png)

Statt 6 UND-Gattern mit je 4 Eingängen und einem ODER mit 6 Eingängen reichen **ein ODER und ein UND**.
- **Reine NAND-Form:** Y = NAND(NAND(S₃, S₂), NAND(S₃, S₁)), aus der DNF.
- **Reine NOR-Form:** Y = NOR(NOR(S₃), NOR(S₂, S₁)), aus der KNF.

**Test am Board:** S₃…S₀ zusätzlich auf die 7-Segment-Anzeige (Pos. 4) legen. Die Zahl erscheint dann als Hex-Ziffer, und die LED muss genau bei A bis F leuchten. → [`pseudotetraden.vhd`](vhdl/pseudotetraden.vhd)

---

## 1g – Halbaddierer

Zᵢ = Xᵢ ⊕ Yᵢ (Summenbit) und Cᵢ = Xᵢ · Yᵢ (Übertrag, *Carry*). Man braucht genau zwei Gatter: Antivalenz (Pos. 23) und UND.

| Xᵢ | Yᵢ | Cᵢ | Zᵢ | Summe |
| --- | --- | --- | --- | --- |
| 0 | 0 | 0 | 0 | 0 |
| 0 | 1 | 0 | 1 | 1 |
| 1 | 0 | 0 | 1 | 1 |
| 1 | 1 | 1 | 0 | 2 = 10₂ |

**Anzeige:** Cᵢ steht links und Zᵢ rechts auf zwei benachbarten LEDs. So kann man die Summe direkt als Binärzahl ablesen.

---

## 1h – Volladdierer

Zwei Halbaddierer und ein ODER addieren drei Bits: Xᵢ, Yᵢ und den Übertrag Cᵢ der niedrigeren Stelle.

Zᵢ = Xᵢ ⊕ Yᵢ ⊕ Cᵢ  Cᵢ₊₁ = XᵢYᵢ + Cᵢ(Xᵢ ⊕ Yᵢ)

![Volladdierer](bilder/1h_volladdierer.png)

**Warum reicht ein ODER?** c₁ und c₂ sind nie gleichzeitig 1:
- c₁ = 1 heißt Xᵢ = Yᵢ = 1. Dann ist h = 0 und deshalb c₂ = 0.
- c₂ = 1 setzt h = 1 voraus, also Xᵢ ≠ Yᵢ. Dann ist c₁ = 0.

**Aufbau am Board:** Es gibt nur ein Antivalenz-Gatter. Das zweite XOR entsteht aus **Äquivalenz (XNOR) + Inverter**.

**Bezug zur Rechnerarchitektur:** Man schaltet n Volladdierer hintereinander und gibt jeweils Cᵢ₊₁ an Cᵢ der nächsten Stelle weiter. Das ergibt einen **Ripple-Carry-Addierer**, das Grundprinzip des Addierwerks jeder ALU, auf dem Board z. B. der 74HC181 (Pos. 9).
- **Nachteil:** Der Übertrag läuft nacheinander durch alle Stufen.
- **Abhilfe:** Carry-Lookahead.

→ [`halbaddierer.vhd`](vhdl/halbaddierer.vhd), [`volladdierer.vhd`](vhdl/volladdierer.vhd)

---

## Verifikation

[`tb_steckboard_v1.vhd`](vhdl/tb_steckboard_v1.vhd) prüft jede Schaltung gegen eine Referenz, die direkt aus der Aufgabenstellung folgt:
- **XOR und Komparator:** alle Kombinationen von X, Y und EN.
- **Pseudotetraden:** alle 16 Werte.
- **Volladdierer:** Für alle 8 Kombinationen muss Xᵢ + Yᵢ + Cᵢ = 2·Cᵢ₊₁ + Zᵢ gelten.
