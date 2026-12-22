# Controlli Apple di Awakening

Le versioni nel ramo di sviluppo indicano il contenuto della build. L’esito del simulatore e della compilazione iPhoneOS va letto separatamente. La convalida su iPhone fisico è rinviata.

## Registro dei tentativi

| Build | Riferimento | Risultato osservato |
|---|---|---|
| 11 | [3798cc4](https://github.com/Cindrime/Genesis/actions/runs/50942243380) | Nessun runner ARM assegnato entro la finestra utile |
| 12 | [aa76121](https://github.com/Cindrime/Genesis/actions/runs/50943330792) | Job annullati prima dell’esecuzione |
| 12 con Vivaio | [2f9cc62](https://github.com/Cindrime/Genesis/actions/runs/50944213064) | Nessun esito funzionale |
| 13 | [e4ab3a6](https://github.com/Cindrime/Genesis/actions/runs/50944567633) | Nessun esito funzionale |
| 14 | [fc07e4d](https://github.com/Cindrime/Genesis/actions/runs/50944848942) | Build senza firma e XCTest riusciti. Avvio della partita e accesso allo shop falliti |
| 18 | [0fb9012](https://github.com/Cindrime/Genesis/actions/runs/50946247204) | 250 Debug e 249 Release superati. Errore Metal in Abyssal |
| 19 | [67898bc](https://github.com/Cindrime/Genesis/actions/runs/50946731591) | 260 Debug e 259 Release superati. Errore Metal in Abyssal |
| 20 | [054ada6](https://github.com/Cindrime/Genesis/actions/runs/50947202907) | 283 Debug e 279 Release superati. Il compilatore Metal respinge thread come nome di variabile |
| 20 | [d52b9d9](https://github.com/Cindrime/Genesis/actions/runs/50948672555) | Diagnostica di avvio aggiunta. Esecuzione superata dalla correzione Metal |
| 20 | [fb4019c](https://github.com/Cindrime/Genesis/actions/runs/50949291352) | Primo fotogramma SwiftUI anticipato. Inizializzazione audio differita. Test acquisti isolato in pausa. Esecuzione superata dalla correzione Metal |
| 20 | [2bc98a5](https://github.com/Cindrime/Genesis/actions/runs/50951088553) | Corretto lo shader dei titani. In coda ARM, annullato dopo il riscontro del compilatore Intel |
| 20 | [4628154](https://github.com/Cindrime/Genesis/actions/runs/50951273172) | 283 Debug e 279 Release superati. iPhoneOS arm64 senza firma e controlli del prodotto superati. Debug simulatore fallito per conversione da Double a Float in CinemaCheck |
| 20 | [eca6ef0](https://github.com/Cindrime/Genesis/actions/runs/50953061097) | Anteprima delle tre colture. Prova di StoreKitTest isolata dalla scena RealityKit |
| 20 | [ab6ddf9](https://github.com/Cindrime/Genesis/actions/runs/50953190402) | Coordinate della lente corrette. Richieste la compilazione di entrambi i prodotti, la prima partita e la traversata |
| 20 | [84023a0](https://github.com/Cindrime/Genesis/actions/runs/50954092927) | Esecuzione cumulativa dei capitoli da 11 a 20 su ARM |

## Come leggere un risultato

- Il job verify usa prima SwiftPM su macOS e poi Xcode per la build senza firma. Dalla 2.0 compila anche il target Debug del simulatore. Una compilazione riuscita non garantisce il primo fotogramma.
- I job simulator aspettano un segnale di scena pronta. Ogni schermata acquisita ha un rapporto dei dati di gioco. Dal commit d52b9d9 la procedura raccoglie anche l’ultimo passaggio di avvio e, se presente, un estratto delle chiamate del processo Genesis dopo la chiusura.
- La prova journey usa i comandi SwiftUI reali e controlla la presenza della creatura nelle immagini. Il test nursery apre una sessione locale StoreKitTest. Un errore prima dell’acquisto non dà informazioni sulla consegna della dose né sul rimborso.
- La cella di origine, la muta e il combattimento di Metamorfosi.mp4 sono scenari controllati. Awakening.mp4 parte da Apice. Il pilota sceglie i comandi e sblocca gli adattamenti soltanto al raggiungimento dei requisiti. I file nativi sono previsti nell’artefatto solo dopo l’avvio e la conferma della registrazione.
- FullCycle.mp4 è indipendente dai job Apple. Il pilota attraversa l’intero ciclo vitale senza usare lo shop e conserva l’ordine delle scene. Il renderer di riferimento su CPU e l’overlay diagnostico sono descritti in [Playback](../Tools/Playback/README.md).

## Criteri aperti

Verificare il controllo multitocco, l’acquisto locale, la revoca e il ripristino, l’integrità delle immagini, il caricamento della scena, il passaggio a terra e il ritorno in acqua. Prima di eventuali acquisti reali servono una decisione commerciale e una sessione sandbox Apple autorizzata. La prova della batteria, la temperatura e la misurazione dei fotogrammi richiedono il dispositivo.
