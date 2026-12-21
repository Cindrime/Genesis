# Geometria della risalita 0.7

Riprodurre dal clone con Git, tar, Python 3.10+ e Swift su Linux.

```sh
python3 Tools/Ascent/View/estimate.py > /tmp/visibility.csv
diff -u Docs/visibility-07.csv /tmp/visibility.csv
```

Lo strumento estrae Core e Tools/Survey da `648c947` in una cartella temporanea. Prima di restituire i risultati confronta i 36 esiti finali con `Docs/voyages-07.csv`, le 34 risalite con `Docs/ascents-07.csv` e il totale di 10.222 passi con meno di 15 energia. Si osserva lo stato prima del comando di ciascun passo. Gli input del giocatore automatico restano quelli della versione misurata.

## Colonne

Le colonne di visibilità contano passi di simulazione sotto soglia, a 60 passi/s. Ogni centro deve essere nel raggio sensoriale. Il conteggio considera solo la vista diretta sul campo, non la mappa del sonar.

- `anyInFrame` e `anyUnmasked` contano i passi con almeno un centro proiettato sullo schermo e quelli in cui almeno un centro supera anche le maschere stimate.
- `clearOfVents`, `clearInFrame`, `clearUnmasked` ripetono i controlli in sequenza sui semi per cui il segmento dal giocatore lascia almeno 1,73 unità dal centro di ogni sorgente. Nessuna previsione delle traiettorie o degli altri pericoli.
- `nearestOutside`, `nearestHUD`, `nearestHero`, `nearestUnmasked` classificano in quest’ordine il centro del seme più vicino fra quelli con segmento libero, **prima** di applicare i filtri di proiezione. In caso di parità vale l’ordine della simulazione. La somma corrisponde a `low` nelle risalite osservate. `longestNearestHidden` conta i passi critici consecutivi senza quel centro libero dalle maschere, anche quando il bersaglio cambia. `meanNearestDistance` è la media della distanza del seme scelto in unità di gioco (vuota senza passi critici).
- `energyText` conta quando il testo dell’avviso energia ha priorità nella logica di DiveHUD. Sorgente, attacco in arrivo, pressione e calore hanno precedenza. `energyTextBeforeFirstZero` conta i passi cumulativi di testo prioritario prima del primo esaurimento durante la risalita, oppure −1 se non avviene. Non misura il tempo letto.

## Ipotesi

Proiezione prospettica in 932 × 430 punti, campo verticale di 49°, un aggiornamento camera per passo. Posizione, zoom e tremore imitano OceanRenderer in modalità nuoto. Il tracciamento comincia alla partenza per la Foresta. La posa della mesh dettagliata parte dal tratto nel Santuario prima della risalita. Il tempo del mondo sostituisce il clock grafico reale, che può avanzare durante menu e metamorfosi.

Stimiamo l’ingombro dell’interfaccia standard con aree sicure di 59 punti ai lati e 21 in basso, rettangoli per i testi e cerchi per i comandi e il sonar. La maschera dell’eroe proietta le superfici animate e confronta la profondità del centro del seme con i triangoli usando l’inverso della distanza lungo l’asse della camera. Trattiamo tutti i tessuti come opachi. Non simuliamo compositing, alone del seme, contrasto, altri organismi, ritardo dell’interfaccia, dita del giocatore o dimensioni del testo modificate. I risultati sono stime geometriche. Per la leggibilità servono acquisizioni e prove su dispositivo.

## Lettura del campione

Nelle 34 risalite il seme più vicino con segmento libero dalle sorgenti entra nell’inquadratura in tutti i 10.222 passi critici. Il suo centro passa sotto i comandi stimati 8 volte e dietro la mesh del giocatore 1.177 volte. Rimangono 9.037 passi senza queste coperture. Accettando anche semi più lontani, ma sempre nel raggio sensoriale e con il segmento libero dalle sorgenti, il conteggio sale a 10.160. Il testo per l’energia ha priorità in 9.398 passi.

Nella configurazione 2 sul seed 2033 il seme più vicino è coperto dall’eroe in 406 dei 771 passi, fino a 194 consecutivi (3,23 s). Un’alternativa supera le maschere in tutti i passi in cui il centro più vicino è coperto. Il messaggio energia avrebbe la precedenza in 574 passi. La risalita inizia però con energia già a zero, quindi il messaggio durante la risalita non può prevenire il primo esaurimento.
