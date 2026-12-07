# Steckboard Versuch 2 – Schaltwerke und Automaten

Ein **Schaltnetz** (Versuch 1) hängt nur von den aktuellen Eingängen ab. Ein **Schaltwerk** hat ein Gedächtnis: Ausgänge werden auf Eingänge zurückgeführt (Rückkopplung). Dieser Versuch baut Schritt für Schritt vom einfachsten Speicher bis zu einem Zustandsautomaten auf.

**Der Trick, mit dem man jede Schaltung durchrechnet:**

| Gatter | dominanter Eingang | Folge | sonst |
| --- | --- | --- | --- |
| NOR | eine **1** | Ausgang sicher 0 | NOR(0, x) = x̄ |
| NAND | eine **0** | Ausgang sicher 1 | NAND(1, x) = x̄ |

In den Zeitdiagrammen sind Eingänge und Zwischensignale **blau** und die Ausgänge Q, Q̄ **orange**. t wird in Rasterkästchen gezählt.

---

## 2a – RS-Latch (1-Bit-Speicher)

![RS-Latch aus NOR und aus NAND](bilder/2a_rs_latch.png)

S setzt Q auf 1, R setzt Q auf 0. Sind beide Eingänge inaktiv, bleibt Q, wie es ist. Das ist das **Speichern**.

| NOR-Latch | | | | NAND-Latch | | | |
| --- | --- | --- | --- | --- | --- | --- | --- |
| R | S | Q | Bedeutung | R̄ | S̄ | Q | Bedeutung |
| 0 | 0 | Qⁿ | speichern | 1 | 1 | Qⁿ | speichern |
| 1 | 0 | 0 | Reset | 0 | 1 | 0 | Reset |
| 0 | 1 | 1 | Set | 1 | 0 | 1 | Set |
| 1 | 1 | 0, Q̄ = 0 | **verboten** | 0 | 0 | 1, Q̄ = 1 | **verboten** |

**Verboten**, weil Q = Q̄ ein Widerspruch ist. Lässt man danach beide Eingänge gleichzeitig los, gewinnt das schnellere Gatter (**Race**), und das Ergebnis ist zufällig.

---

## 2b – RS-Latch mit Zustandssteuerung

![Gesteuertes RS-Latch](bilder/2b_rs_latch_gesteuert.png)

Vor das Latch kommt eine „Tür“, der Freigabeteil mit dem low-aktiven Steuersignal C̄:
- **C̄ = 1:** Die vorderen NOR-Gatter liefern 0, das Latch speichert.
- **C̄ = 0:** Die NOR-Gatter invertieren S und R, die Tür ist offen.

![Zeitdiagramm 2b](bilder/2b_zeitdiagramm.png)

**Ist der verbotene Zustand damit ausgeschlossen? Nein.** Der Freigabeteil bestimmt nur, *wann* S und R durchkommen, aber nicht *welche* Werte. Weil die vorderen NOR-Gatter invertieren, ist hier S = R = 0 bei offener Tür verboten (t = 8 und t = 11 im Diagramm).

---

## 2c – D-Latch (NAND)

![D-Latch](bilder/2c_d_latch.png)

Statt S und R gibt es nur noch einen Dateneingang **D**. Die Rückführung von R₁ auf das untere Eingangsgatter sorgt dafür, dass R₁ und S₁ nie gleichzeitig 0 werden. Damit ist der **verbotene Zustand unmöglich**.

- **C = 1:** Q folgt D sofort, das Latch ist *transparent*.
- **C = 0:** Q hält den letzten Wert.

![Zeitdiagramm 2c](bilder/2c_zeitdiagramm.png)

---

## 2d – Flankengesteuertes D-Flip-Flop (Master-Slave)

![Master-Slave](bilder/2d_master_slave.png)

Zwei Latches hintereinander, die **nie gleichzeitig offen** sind. Das funktioniert wie eine Schleuse:

| C | Master (D-Latch aus 2c) | Slave (RS-Latch aus 2b) |
| --- | --- | --- |
| 1 | offen, nimmt D auf | zu, Q bleibt |
| 0 | zu, hält den Wert | offen, gibt den Wert an Q weiter |

Q übernimmt D also **genau an der fallenden Flanke**. Deshalb heißt das Flip-Flop *negativ flankengesteuert*.

![Zeitdiagramm 2d](bilder/2d_zeitdiagramm.png)

Zwischen t = 10 und t = 12 ist D schon 1, Q aber noch 0. Q ändert sich nur an den Flanken bei t = 12 und t = 24.

---

## 2e – JK-Flip-Flop aus dem D-Flip-Flop

| J | K | Funktion an der Flanke |
| --- | --- | --- |
| 0 | 0 | speichern |
| 1 | 0 | setzen |
| 0 | 1 | rücksetzen |
| 1 | 1 | **toggeln** |

**KV-Diagramm von Qⁿ⁺¹** (Spalten J K in Gray-Code):

| Qⁿ⁺¹ | 00 | 01 | 11 | 10 |
| --- | --- | --- | --- | --- |
| Qⁿ = 0 | 0 | 0 | 1 | 1 |
| Qⁿ = 1 | 1 | 0 | 0 | 1 |

→ **Qⁿ⁺¹ = J·Q̄ⁿ + K̄·Qⁿ**. Für das D-Flip-Flop gilt Qⁿ⁺¹ = D. Setzt man beides gleich, folgt **D = J·Q̄ + K̄·Q**.

![JK aus D-Flip-Flop](bilder/2e_jk_aus_d_ff.png)

Wo das RS-Latch „verboten“ wäre, toggelt das JK-Flip-Flop einfach. Bei J = K = 1 gilt nämlich D = Q̄.

---

## 2f – 4-Bit-Schieberegister

![Schieberegister](bilder/2f_schieberegister.png)

**Aufbau:**
- Alle Flip-Flops hängen am selben Takt.
- Mit J = x und K = x̄ wird Qⁿ⁺¹ = x. Jede Stufe übernimmt so bei jeder Flanke den Wert der vorigen.
- Es ist ein **SIPO**-Register: seriell rein, parallel raus.

| QD QC QB QA | Dezimal | |
| --- | --- | --- |
| 0001 | 1 | 2⁰ |
| 0010 | 2 | 2¹ |
| 0100 | 4 | 2² |
| 1000 | 8 | 2³ |

**Arithmetisch** bedeutet jeder Takt eine **Multiplikation mit 2** (Linksschieben). Nach 1000 fällt das Bit heraus (Überlauf). → [`schieberegister.vhd`](vhdl/schieberegister.vhd)

---

## 2g – Synchroner Zähler als Moore-Automat

**Regel:**
- G = 1: Der Zähler springt zur nächsten **geraden** Zahl, also 0 → 2 → 4 → 6 → 0.
- G = 0: Er springt zur nächsten **ungeraden** Zahl, also 1 → 3 → 5 → 7 → 1.
- Die Ausgabe **Zykl** meldet den Zyklusanfang, also Z0 bzw. Z1.

Die 8 Zustände sind in 3 JK-Flip-Flops gespeichert (QC QB QA).

![Zustandsdiagramm](bilder/2g_zustandsdiagramm.png)

### Entwurf in fünf Schritten

1. **Zustandsdiagramm** (oben)
2. **Übergangstabelle:**

| Von | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| G = 0 → | 1 | 3 | 3 | 5 | 5 | 7 | 7 | 1 |
| G = 1 → | 2 | 2 | 4 | 4 | 6 | 6 | 0 | 0 |

3. **J und K pro Stufe** aus der Bedingungstabelle des JK-Flip-Flops:

| Qⁿ → Qⁿ⁺¹ | J | K |
| --- | --- | --- |
| 0 → 0 | 0 | X |
| 0 → 1 | 1 | X |
| 1 → 0 | X | 1 |
| 1 → 1 | X | 0 |

X heißt „egal“. Diese Felder helfen im KV-Diagramm, größere Blöcke zu bilden.

4. **KV-Diagramme** (6 Stück: J und K für jede der drei Stufen) ergeben:

| Signal | Gleichung |
| --- | --- |
| J_A, K_A | J_A = Ḡ, K_A = G |
| J_B, K_B | J_B = K_B = G + QA |
| J_C, K_C | J_C = K_C = QB · (G + QA) |
| Zykl | Zykl = Q̄C · Q̄B = NOR(QC, QB) |

5. **Schaltplan:**

![Schaltplan 2g](bilder/2g_schaltplan.png)

**Probe** (Z2 = 010, G = 1):
- J_A = 0, K_A = 1, also wird QA = 0.
- G + QA = 1, also toggelt QB von 1 auf 0.
- QB · (G + QA) = 1, also toggelt QC von 0 auf 1.
- Ergebnis: 100 = **Z4** ✓

**Moore-Automat:** Die Ausgabe hängt nur vom Zustand ab. G entscheidet nur über den Folgezustand.

**Synchron:** Alle Flip-Flops schalten am selben Takt. Im Praktikum kommt der Takt zuerst vom Taster, danach vom 1-Hz-Abgriff des Frequenzteilers (100 kHz ÷ 10⁵).

→ [`zaehler_g.vhd`](vhdl/zaehler_g.vhd), [`jk_ff.vhd`](vhdl/jk_ff.vhd)

---

## Verifikation

[`tb_steckboard_v2.vhd`](vhdl/tb_steckboard_v2.vhd) simuliert die Schaltungen mit einem JK-Flip-Flop-Modell, das sich wie das auf dem Board verhält: Es schaltet bei der fallenden Flanke, und R̄/S̄ wirken asynchron.

- **JK-Flip-Flop:** alle vier Funktionen, der asynchrone Reset und keine Reaktion auf die steigende Flanke.
- **Schieberegister:** 0001 → 0010 → 0100 → 1000 → 0000.
- **Zähler:** **alle 16 Übergänge** (8 Zustände × G), verglichen mit der Regel „nächste gerade bzw. ungerade Zahl“.

Damit ist nachgewiesen, dass die aus den KV-Diagrammen gewonnenen Gleichungen stimmen.

---

## Typische Testatfragen

| Frage | Kurzantwort |
| --- | --- |
| D-Latch oder D-Flip-Flop? | Latch: zustandsgesteuert, Q folgt D, solange C = 1. Flip-Flop: übernimmt D nur an der Flanke. |
| Warum hat das JK-FF keinen verbotenen Zustand? | Bei J = K = 1 ist D = Q̄, es toggelt. |
| Was machen S̄ und R̄ am JK-FF des Boards? | Asynchron und low-aktiv: wirken sofort, ohne Takt. Offen sind sie wegen der Pull-ups inaktiv. |
| Warum ist der Zähler synchron? | Alle Flip-Flops hängen am selben Takt, die Logik berechnet vorher J und K. |
| Warum Moore? | Die Ausgabe hängt nur vom Zustand ab, nicht direkt von G. |
