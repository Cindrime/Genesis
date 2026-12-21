# La fauna della 0.5

[Guarda i primi 20 secondi](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Population/FirstDive.mp4) · [Confronta le popolazioni](../../TEST_RESULTS.md)

[![Nuoto verso i semi nella Culla](swim.jpg)](https://raw.githubusercontent.com/Cindrime/Genesis/feature/living-abyss/Media/Population/FirstDive.mp4)

Nel filmato la larva segue una scia di semi, entra nel laboratorio, sviluppa le prime pinne e apre il diario. Il test usa comandi automatici e sospende l’avanzamento durante le acquisizioni. Le attese sono conservate. Registrazione simctl senza audio, ruotata per la visione in orizzontale e convertita in H.264 a 1560 × 720, con 30 fotogrammi al secondo in uscita. La cadenza del file non misura le prestazioni dell’app.

![La prima muta della 0.5](molt.jpg)

## Censimento a 48 m

| Foresta Sinaptica | Atlante |
|---|---|
| [![Scena a 48 m](forestScene.jpg)](forestScene.jpg) | [![Popolazione nella Foresta](forestCensus.jpg)](forestCensus.jpg) |

[Dati del simulatore nella Foresta](census-48.csv)

## Censimento a 132 m

| Abisso Silente | Atlante |
|---|---|
| [![Scena a 132 m](deepScene.jpg)](deepScene.jpg) | [![Popolazione nell’Abisso](deepCensus.jpg)](deepCensus.jpg) |

[Dati del simulatore nell’Abisso](census-132.csv)

Le due scene mostrano anche un problema di leggibilità. Più predatori raggiungono l’osservatore, che rimane in vita grazie al ripristino di salute della prova. In modalità foto le sagome finiscono per coprirlo in parte. Queste immagini sono riferimenti per il prossimo controllo sulle collisioni.

## Metodo

Il filmato e le due immagini iniziali provengono dalla [sessione 35dc5f7](https://github.com/Cindrime/Genesis/actions/runs/50731254920). Le due coppie di immagini successive provengono dalla [sessione bee485c](https://github.com/Cindrime/Genesis/actions/runs/50732284396). Entrambe usano l’app iOS Debug sul simulatore di iPhone 14 Pro Max.

I due censimenti sono prove separate dal filmato. Ogni mondo nasce dal seed 2026 a una quota prestabilita. Il test lascia l’osservatore in deriva e ne ripristina energia e salute per 1.800 passi. La modalità foto blocca il tempo. Poi il test apre l’Atlante, salva e confronta i conteggi con quelli riletti dal disco. I tratti favoriti possono richiedere più generazioni per diffondersi. La freccia indica la preferenza locale e le barre contano i portatori vivi.

Per ripetere l’intera prova su macOS con Xcode eseguire `Tools/simulator.sh`. Le immagini e i dati si trovano in `DerivedData/Checks`.
