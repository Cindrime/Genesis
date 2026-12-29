# Regressione estesa di Esodo

Sul ramo 2.1 è stato eseguito `bash Tools/regression.sh` (Swift 6.1.2, Linux). I dati verificano la simulazione e la generazione delle mesh. Le misure delle prestazioni Metal e la leggibilità dei gesti richiedono un ambiente Apple.

| Test | Risultato |
|---|---|
| [Nascita](hatch.csv) | 128 partenze su 128 con salute piena e almeno quattro unità di massa a sei secondi |
| [Apice](apex.csv) | 36 su 36 |
| [Risalita](return.csv) | 32 su 36 |
| [Partite da dieci minuti](endless.csv) | 30 su 36, 1.411 ripristini confrontati con una copia continua |
| [Corpi](morphology.csv) | 8.748 genomi, due livelli di dettaglio e 157.464 pose |
| [Mute](molts.csv) | 47.385 passaggi, con aggiunta di tessuti a tutti i gradi |

## Perché il numero di rientri è cambiato

Questa serie utilizza i tre itinerari genetici storici e lo stesso pilota di Survey. Il terzo itinerario usa mimetismo e sensori senza carapace. È diverso dal terzo percorso con carapace e zero catture del [confronto economico](../README.md). In questa serie la simulazione prosegue in mare dopo il ritorno. I due gruppi non vanno sommati.

Con le soglie nuove, la disponibilità di una mutazione può interrompere la ricerca delle prede. Sono cambiati l’itinerario e il momento della discesa. I quattro mancati rientri si concentrano nel terzo percorso, ai seed 2027, 2028, 2029 e 2034. Le cause registrate sono pressione, due attacchi e sfinimento. Dopo il rientro, due vite terminano in una sorgente termica.

Per isolare l’effetto delle decisioni, il comando seguente riapplica al solo pilota il criterio di caccia precedente. Il motore 2.1 continua a registrare le prove e ad applicare le nuove regole. I [36 risultati](classic.csv) coincidono in ogni colonna storica con la [2.0](../../Regression20/return.csv), compresi i 35 rientri. La ripetizione senza l’opzione aggiuntiva coincide byte per byte con return.csv di questa cartella. Questo riscontro riguarda solo le traiettorie testate. Prima di ritoccare la pressione conviene verificare se i giocatori comprendono il rischio di una discesa senza carapace.

```sh
out=$(mktemp -d)
swiftc -O -whole-module-optimization Core/*.swift Tools/Survey/*.swift -o "$out/survey"
"$out/survey" 12 --return --classic-policy > "$out/classic.csv"
"$out/survey" 12 --return > "$out/return.csv"
cmp "$out/return.csv" Docs/Exodus/Regression/return.csv
python3 Tools/validate.py Docs/Exodus/Regression
```
