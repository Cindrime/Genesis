# Genesis 2.1 · Esodo

[Come completare la campagna](../../Docs/Exodus/README.md) · [Risultati Apple](../../Docs/APPLE_CHECKS.md)

Schermate del simulatore iPhone 14 Pro Max con iOS 18.6. L'interfaccia SwiftUI usa la risoluzione dello schermo. La scena RealityKit con Metal è ingrandita da un terzo della larghezza e altezza. Le immagini sono orientate per la lettura orizzontale e convertite in JPEG a 1864 × 860. Non indicano la fluidità su telefono.

## Il finale sulla riva

![Presidio della pozza a nord](guard21.jpg)

Il segnale d'oro indica dove andare. Quando raggiungi la pozza, la barra Schiusa prende il posto del tempo di trasporto. Uscire prima della schiusa azzera il presidio.

| Cattura | Riscontro |
|---|---|
| [Raccolta al nido](egg21.jpg) | Al massimo dell'umidità hai 22 secondi per partire e raggiungere la pozza. |
| [Diario](log21.jpg) | Tappa 10 di 10, due prove completate, 11 perle. |
| [Vivaio](market21.jpg) | Una dose di Ambra porta il saldo da 11 a 9 e la biomassa da 117 a 123. |
| [Presidio a nord](guard21.jpg) | Trascorso il primo dei tre secondi di presidio. |
| [Seconda traversata](south21.jpg) | A sinistra la prima colonia, sotto la creatura una frattura corrosiva. |
| [Vittoria](victory21.jpg) | Due colonie, 10 perle, tinta Alba sbloccata e vittoria recuperata da un nuovo caricamento. |
| [Alba nel menu](dye21.jpg) | Pigmento indossato dopo la vittoria. |

![Tinta Alba sbloccata nel menu](dye21.jpg)

[Prova nativa su 82e0102](https://github.com/Cindrime/Genesis/actions/runs/52506079947/job/162439946587) · [Registro dei sette stati](checkpoints.txt)

Le sette catture provengono da una sessione Debug con avanzamento guidato da un organismo già all'Apice. Lo scambio e l'equipaggiamento sono invocati dal controllo automatico. I 112 secondi sono il contatore della simulazione in questo scenario. La galleria non è una registrazione continua. Le etichette Culla Primordiale e 0 m visibili sulla riva sono state corrette in 932ff18 dopo la cattura. L'uovo traslucido si confonde con le pinne in alcune angolazioni. La barra e l'indicatore mostrano quando è in trasporto.

## Il primo battito

Apri Pausa e seleziona Missioni. Il primo segmento dorato indica la tappa attiva. Scorri il diario per vedere le otto prove, oppure espandi Percorso della stirpe per vedere le prossime destinazioni.

![Il primo battito in Missioni](Missioni.jpg)

## Cosa cambia se scelgo i tentacoli

L'anteprima mostra il corpo dopo la muta e la prova di portata. In questa partita mancano ancora cinque unità di biomassa per svilupparli.

![Anteprima di un organismo con tentacoli](Organi.jpg)

## Crescita gratuita

Anche a saldo zero si possono giocare Eco o Corrente. Due perle permettono di ottenere direttamente una dose a scelta. In questa schermata si vede la resa di Ambra. Gli acquisti reali sono disattivati.

![Le due possibilità gratuite del Vivaio](Vivaio.jpg)

## Come leggere la prova del primo nuoto

Le tre schermate arrivano dal [percorso touch Release di 325d4f0](https://github.com/Cindrime/Genesis/actions/runs/52505282292/job/162437210062). I gesti di XCUITest e la riapertura del salvataggio sono riusciti. Il job ha segnalato una perdita di luce durante un [impatto in mare](Impatto.jpg). Al centro la creatura è rossa. La modifica successiva al materiale in 6a9c795 conserva il pigmento sulla membrana e applica il rosso ai bordi, al nucleo e alle appendici. Questa serie precede la modifica.

### Nuovo controllo dopo la correzione

[Nuoto](Nuoto.jpg) · [Dopo il rilascio del joystick](Inerzia.jpg) · [Misure di luminosità](light.txt) · [Campioni Metal](mantle.txt)

![Il primo nuoto nella Culla](Nuoto.jpg)

Il [percorso touch di 6a9c795](https://github.com/Cindrime/Genesis/actions/runs/52510594136/job/162455093922) ha superato i controlli. I due scatti mostrano posizioni diverse dei semi e della coda. Non mostrano un nuovo colpo. L'impulso di danno è stato verificato separatamente eseguendo su Metal la stessa funzione di colore del gioco con parametri noti. La membrana vista frontalmente ha conservato il colore di base e il nucleo è diventato rosso.
