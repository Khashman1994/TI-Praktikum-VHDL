# Versuch 2 – Sequenzielle Logik und Zustandsautomaten

Board: Terasic DE1 mit 50-MHz-Takt.

- **Taster KEY0 … KEY3:** low-aktiv, also gedrückt = `'0'`.
- **LEDs:** werden wie im Versuchsblatt direkt angesteuert.

Alle Module dieses Versuchs bauen auf derselben Idee auf: ein **getakteter Prozess** und ein **Zähler**, der bis zu einem Überlaufwert zählt.

```vhdl
process(clk, reset_n) is
begin
	if reset_n = '0' then          -- asynchroner Reset: wirkt sofort, ohne Takt
		cnt <= (others => '0');
	elsif rising_edge(clk) then    -- alles andere nur bei steigender Taktflanke
		if cnt = CNT_OFL then
			cnt <= (others => '0');
		else
			cnt <= cnt + 1;
		end if;
	end if;
end process;
```

**Grundregeln, die überall vorkommen:**
- In die **Sensitivitätsliste** gehören nur `clk` und der asynchrone Reset. Schalter und Taster werden synchron, also innerhalb von `rising_edge`, abgefragt.
- **Signale werden erst am Ende des Prozesses übernommen.** `cnt <= cnt + 1` liest noch den alten Wert.
- Mit `unsigned` aus `ieee.numeric_std` kann man rechnen und vergleichen (`cnt + 1`, `cnt = 499_999`).
- **Zählerbreite:** Man sucht das kleinste n mit 2ⁿ > Endwert. Beispiel: 2.499.999 braucht 22 Bit, weil 2²¹ = 2.097.152 zu klein ist und 2²² = 4.194.304 reicht.
- **Clock-Enable statt neuem Takt:** Ein langsamer Vorgang bekommt keinen eigenen Takt. Stattdessen gibt es einen Puls, der einen 50-MHz-Takt lang ist (`tick = '1'`). Alles bleibt in einer Taktdomäne, und das vermeidet Timing-Probleme.

---

## 2a – Taktteiler 50 MHz → 10 Hz

| Größe | Wert |
| --- | --- |
| Periode 50 MHz | 20 ns |
| Periode 10 Hz | 100 ms |
| Takte pro 10-Hz-Periode | 5.000.000 |
| Takte pro **halber** Periode | 2.500.000 → Zähler 0 … 2.499.999 |
| Zählerbreite | 22 Bit |

**Warum nur bis 2.499.999?** Jeder Überlauf erzeugt genau **eine Flanke**: Der Ausgang wird umgedreht. Eine 10-Hz-Periode besteht aus einer High- und einer Low-Phase von je 50 ms. Der Zähler muss also zweimal pro Periode überlaufen. Er startet bei 0, deshalb steht im Code `2_500_000 - 1`.

```vhdl
if rising_edge(clk) then
	if cnt = CNT_OFL then
		cnt     <= (others => '0');
		clk_int <= not clk_int;     -- Flanke erzeugen
	else
		cnt <= cnt + 1;
	end if;
end if;
...
clk_10Hz <= clk_int;
```

**Warum `clk_int`?** Ein `out`-Port darf nicht gelesen werden, deshalb ist `clk_10Hz <= not clk_10Hz` verboten. Man dreht stattdessen ein internes Signal um und legt es auf den Port.

**Erwartung am Oszilloskop:** ein Rechteck mit 3,3 V, Periode 100 ms und Tastverhältnis 50 %.

---

## 2b – Counter mit Speicher, Start/Stopp und Reset

Ein 8-Bit-Zähler läuft im 100-ms-Takt von 0 bis zu einem einstellbaren Überlaufwert.

| Port | Board | Funktion |
| --- | --- | --- |
| `switches(7..0)` | SW7 … SW0 | Überlaufwert |
| `ofl_rd` | KEY0 | Überlaufwert übernehmen |
| `cnt_rd` | KEY1 | aktuellen Zählwert speichern |
| `reset_n` | KEY3 | asynchroner Reset |
| `cnt_enable` | SW9 | Start/Stopp |
| `cnt_val_act` | rote LEDs | aktueller Zählwert |
| `cnt_val_stored_out` | grüne LEDs | gespeicherter Zählwert |

**Was sich gegenüber 2a ändert:**
1. Der Vorteiler zählt die **volle** Periode bis 5.000.000 − 1 und braucht dafür 23 Bit.
2. Statt einen Ausgang umzudrehen, erzeugt er einen **Enable-Puls** `tick_10hz`.
3. Der eigentliche Zähler läuft im selben Prozess und zählt nur, wenn `cnt_enable = '1' and tick_10hz = '1'`.

**Designentscheidungen:**
- **`cnt >= ofl_val` statt `=`:** Angenommen, der Zähler steht gerade bei 200 und man übernimmt den Überlaufwert 50.
  - Mit `=` würde er bis 255 weiterlaufen und erst über 0 wieder auf den neuen Bereich kommen.
  - Mit `>=` springt er sofort auf 0.
- **Startwert des Überlaufwerts:** Nach dem Reset ist er 255. So zählt der Counter auch, wenn noch niemand KEY0 gedrückt hat.
- **Tasterpolarität:** Sie steht in `KEY_PRESSED`. Auf dem TI-Board würde man sie auf `'1'` setzen.

---

## 2c – Sortieranlage als Moore-Automat

Ein Förderband trennt **Metall** von **Kunststoff**:
1. Ein optischer Sensor erkennt, dass ein Werkstück aufgelegt wurde.
2. Ein induktiver Sensor erkennt Metall.
3. Eine Weiche lenkt das Werkstück entsprechend in Richtung K oder M.

**Die Schwierigkeit:** Der induktive Sensor meldet nur kurz `'1'`, während das Werkstück an ihm vorbeifährt. Der Automat muss sich „Metall“ merken, bis das Band stoppt. Das Gedächtnis eines Automaten ist sein **Zustand**, deshalb gibt es einen eigenen Zustand `band_metall`.

### Zustandsdiagramm

```mermaid
stateDiagram-v2
    direction LR
    [*] --> idle : reset
    idle --> band_kunststoff : opt_sens = 1
    band_kunststoff --> band_metall : ind_sens = 1
    band_kunststoff --> idle : time_s ≥ Tmax
    band_metall --> idle : time_s ≥ Tmax
    idle : Z0 – Motor STP, Weiche K, Timer reset
    band_kunststoff : Z1 – Motor RUN, Weiche K, Timer run
    band_metall : Z2 – Motor RUN, Weiche M, Timer run
```

### Zustandsübergangstabelle

Spalten = `opt_sens ind_sens` bei time ≠ Tmax bzw. time = Tmax.

| Z | 00 ≠T | 01 ≠T | 10 ≠T | 11 ≠T | 00 =T | 01 =T | 10 =T | 11 =T | Motor | Weiche |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Z0 idle | Z0 | Z0 | Z1 | Z1 | Z0 | Z0 | Z1 | Z1 | STP | K |
| Z1 band_kunststoff | Z1 | Z2 | Z1 | Z2 | Z0 | Z0 | Z0 | Z0 | RUN | K |
| Z2 band_metall | Z2 | Z2 | Z2 | Z2 | Z0 | Z0 | Z0 | Z0 | RUN | M |

**Warum Moore?** Die Ausgänge hängen nur vom Zustand ab und nicht direkt von den Eingängen. Deshalb stehen sie pro Zeile nur einmal.

**Sekundenzähler:** 1 s = 50.000.000 Takte, dafür braucht man einen 26-Bit-Zähler. Die gemessene Zeit `time_s` hat 5 Bit (0 … 31 s). Tmax ist für beide Werkstücke gleich und richtet sich nach dem längeren Weg.

---

## 2d – Stoppuhr

Die Stoppuhr zeigt `ss.hh` auf HEX3 … HEX0 an, von 00.00 bis 99.99 s.

- **Zeitbasis:** Ein Enable-Puls alle **10 ms**, also alle 500.000 Takte. Dafür braucht man einen 19-Bit-Zähler.
- **Vier BCD-Zähler 0 … 9:** einer für die Hundertstel, einer für die Zehntel, einer für die Sekunden und einer für die Zehner-Sekunden.
- **Übertrag:** Er funktioniert wie beim Kilometerzähler. Läuft eine Stelle von 9 auf 0, zählt die nächste um eins weiter.
- **Anzeige:** Das eigene Modul [`hex_to_seven`](2d_stoppuhr/hex_to_seven.vhd) wird viermal **instanziiert**, einmal für jede Stelle:

```vhdl
u_hex0 : entity work.hex_to_seven
	port map (hex => std_logic_vector(hs), seven_segment => hex0_out);
```

`hs <= 0` wäre ein Typfehler, weil `0` ein `integer` ist und `hs` ein `unsigned`. Deshalb gibt es die Konstante `ZERO4 = "0000"`.

---

## 2e – Fußgängerampel

Eine Verkehrsampel (VA) und eine Fußgängerampel (FA) werden als Moore-Automat mit 8 Zuständen gesteuert. Der Sekundenzähler läuft ab dem Reset.

| Zustand | VA | FA | verlassen bei |
| --- | --- | --- | --- |
| `reset` | rot-orange | rot | sofort |
| `wait_for_idle` | grün | rot | 7 s oder Taste |
| `idle` | grün | rot | Taste (Timer steht) |
| `r_g_r` | grün | rot | 10 s |
| `r_o_r` | orange | rot | 12 s |
| `r_r_r` | rot | rot | 13 s bzw. 20 s |
| `r_r_g` | rot | **grün** | 18 s |
| `r_ro_r` | rot-orange | rot | 21 s → `reset` |

Der Zustand `r_r_r` kommt zweimal im Ablauf vor: einmal vor und einmal nach der Grünphase der Fußgänger. Ein eigener Zustand ist dafür nicht nötig. Der Automat unterscheidet die beiden Fälle an der Zeit, also 13 s oder 20 s.

---

## Verifikation

Jedes Modul hat seine Zeitkonstanten als Generic. Die Testbenches setzen sie so klein, dass eine „Sekunde“ nur 10 Takte dauert.

| Testbench | prüft |
| --- | --- |
| `tb_taktteiler` | Periode und Tastverhältnis des Ausgangs |
| `tb_counter` | Zählzyklus, Speichern mit KEY0/KEY1, Stopp, asynchroner Reset |
| `tb_sortierer` | Kunststoff- und Metallfall, Weiche bleibt auf M, Stopp nach Tmax |
| `tb_stoppuhr` | Anzeige 12.34, Stopp, Überlauf 99.99 → 00.00 |
| `tb_ampel` | kompletter Ampelzyklus nach Tastendruck |
