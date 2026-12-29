# Il Vivaio

## Perle e trofei · 2.1

Le [missioni e prove degli organi](Exodus/README.md) offrono fino a 18 perle per vita. Due perle danno una dose a resa base, indipendente dalle colture e dall’attesa di Eco e Corrente. La conferma mostra i benefici e il saldo residuo. Se il salvataggio fallisce, non viene applicata la spesa. Non esiste un prodotto per acquistare perle. In Menu › Shop › Trofei puoi provare tre tinte ottenibili solo giocando. Aurora resta una livrea opzionale separata. Il catalogo è di prova e le vendite reali sono disattivate.

## Prove precedenti · 2.0

[Tre colture](../Media/Vivaio/README.md) · [Prima e dopo la cura](../Media/Vivaio/Recupero/README.md) · [Corrente gratuita e Aurora](../Media/Vivaio/Corrente/README.md)

## Come giocare

Apri Pausa › Missioni › Vivaio. Scegli un campione. Puoi scegliere liberamente tra due prove. In Eco osserva cinque simboli, nascondili e ricostruisci la sequenza. In Corrente accendi le sei cellule entro otto tocchi. Ogni tocco inverte la cellula e le vicine ortogonali. Non c’è un cronometro. Puoi uscire o riprovare senza perdere risorse. Premi Assimila per incassare e nuota per 25 secondi di simulazione prima della prossima prova. Cambiare campione o riaprire l’app conserva l’intervallo.

| Campione | Vittoria gratuita | Vittoria con la sua coltura | Effetto in entrambe le modalità |
|---|---:|---:|---|
| Ambra | 6 | 9 | Maggiore resa in massa |
| Azzurra | 4 | 6 | 32 energia fino a 100 |
| Corallina | 4 | 6 | 18 salute fino a 100 e riparazione fino a 25 punti percentuali per arto |

In pausa, controlla il recupero indicato accanto al campione e alla fine della prova. Per esempio, con energia a 97,5, Azzurra restituisce 2,5 punti di energia e tutta la massa indicata. Corallina calcola separatamente il recupero dei due arti. Se sei al massimo l’anteprima avverte che otterrai solo massa. Dopo il salvataggio, la riga Recupero indica i benefici appena ottenuti e l’anteprima mostra quanto darebbe un’altra dose. Puoi tenere la prima dose per dopo. Una vittoria va riscossa prima di uscire dalla prova.

Il negozio è accessibile anche dal menu. Ogni coltura acquistata dà una dose manuale alla resa base per partita, compresa quella corrente. Puoi conservarla per quando serve. Il vantaggio permanente del 50% si applica solo alle vittorie della stessa varietà. Le colture non si sommano su una vittoria. Chi ha tutte e tre le colture può scegliere di consumare subito le tre dosi, per 14 di massa totali. Vincendo anche la prima prova di Ambra si può iniziare con 23 di massa contro 6 senza colture. Questo vantaggio iniziale permette fino a tre gradi rapidi e richiede ulteriori prove di bilanciamento prima di abilitare vendite. Nessuna modifica alle prede richieste o agli organi disponibili. Aurora è una livrea indipendente con anteprima sul modello.

## Decisioni economiche

L’acquisto permanente limita il costo per giocatore. La soluzione evita la vendita di valute intermedie, vendita di tentativi, pubblicità, casualità a pagamento e incentivi legati alla sconfitta. I prezzi 1,99 per coltura e 0,99 per Aurora sono dati fittizi del test italiano. Solo StoreKit può mostrare un prezzo effettivo. Non sono stati stabiliti prezzi di vendita.

Con i prezzi evolutivi della 2.0 e nove gradi prefissati, una partita alimentata solo da Ambra richiede 27 prove vinte gratis o 18 con la coltura, escludendo la dose iniziale. Il limite inferiore di nuoto fra prove è rispettivamente 650 e 425 secondi. Il test esclude ricerca delle prede, tempo delle prove e bottino. Ripetere il confronto dopo ogni revisione dell’economia.

## Verifica e attivazione

Eseguire swift test --filter CultureTests e, da un Mac con Xcode, Tools/Release/nursery.sh. Il secondo crea un simulatore pulito, avvia una sessione StoreKitTest con UITests/Vivaio.storekit e apre il negozio reale della partita in pausa. Il test locale delle transazioni tiene separata la grafica 3D per diagnosticare un guasto di rendering indipendentemente da un errore di acquisto. L’accesso dal menu, la prova della livrea e il ritorno alla prima immersione sono verifiche di Tools/Release/journey.sh. Il catalogo è nel target di test. Non aggiungerlo all’app. Ripristina usa AppStore.sync solo al tocco. Al rientro e all’avvio si rileggono le transazioni verificate del dispositivo. L’archivio della vita non contiene sblocchi commerciali. Il gioco e le prove gratuite funzionano offline. La prima verifica, il catalogo reale e il ripristino possono richiedere rete.

Il [lettore di prova](../Tools/Vivaio/README.md) usa un insieme di problemi generati in Swift e permette tentativi immediati e indipendenti. Non trasferisce risorse al gioco.

Le build ordinarie hanno le vendite disattivate. Solo un esplicito ciclo successivo autorizzato potrà configurare i quattro ID non consumabili in App Store Connect, gli accordi e i prezzi, collaudare in sandbox e abilitare GENESIS_LIVE_STORE. Prima della vendita verificare anche annullamento, acquisto in attesa, cambio account, ripristino da nuova installazione, rimborsi, uso offline e impatto della crescita sulla difficoltà. Una revoca rimuove il bonus futuro e non cancella la crescita già assimilata.

## Ripetere le prove in isolamento

Ogni comando usa un simulatore nuovo. Il catalogo dei test contiene soltanto acquisti locali.

- `bash Tools/Release/nursery.sh` controlla le tre varietà, il ripristino, Eco e il rimborso.
- `bash Tools/Release/nursery.sh --free-journey` risolve Corrente con i controlli accessibili e verifica la ricompensa gratuita. Poi usa StoreKitTest per Aurora. Questo percorso include la grafica diagnostica su CPU.
- `bash Tools/Release/nursery.sh --recovery` parte dalla pausa con una creatura a 68 energia e 87 salute, due lesioni e nessuno sblocco. Prova la richiesta di autorizzazione simulata di Azzurra e la cura con Corallina. Dopo il riavvio deve leggere i valori dal salvataggio.

In caso di richiesta in attesa di autorizzazione, la scheda interessata offre Aggiorna stato. Il messaggio riguarda la richiesta corrente. Il pulsante rilegge il catalogo e le autorizzazioni verificate. Una richiesta in attesa non concede diritti e il messaggio non viene salvato nella partita.

Gli esiti delle esecuzioni sono nel [registro Apple](APPLE_CHECKS.md).
