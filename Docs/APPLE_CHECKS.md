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
| 20 | [eca6ef0](https://github.com/Cindrime/Genesis/actions/runs/50953061097) | 284 Debug e 280 Release superati. iPhoneOS compilato. Simulatore Debug fallito sulla coordinata fotografica. StoreKitTest interrotto per tempo dopo Revoca |
| 20 | [ab6ddf9](https://github.com/Cindrime/Genesis/actions/runs/50953190402) | 284 Debug e 280 Release superati. iPhoneOS e simulatore compilati. Avvio della partita fallito su Intel, errore CoreRE alla creazione di ARView |
| 20 | [84023a0](https://github.com/Cindrime/Genesis/actions/runs/50954092927) | Nessun Mac ARM assegnato dopo più tentativi. GitHub ha annullato la prova per capacità insufficiente |
| 20 | [0af7641](https://github.com/Cindrime/Genesis/actions/runs/50954542071) | macOS, 288 Debug e 284 Release superati. iPhoneOS arm64, pacchetto e simulatore compilati con successo |
| 20 | [3b58aa6](https://github.com/Cindrime/Genesis/actions/runs/50956739817) | [Prova StoreKit superata](../Media/Vivaio/README.md). Tre acquisti locali, riavvio, ripristino, Eco, revoca e totale 23 |
| 20 | [2578b86](https://github.com/Cindrime/Genesis/actions/runs/50957616239) | Nessun Mac ARM disponibile anche con macOS 26. Annullata da GitHub prima del primo passo |
| 20 | [4e46f3d](https://github.com/Cindrime/Genesis/actions/runs/50958196807) | Compilazione per simulatore e iPhoneOS riuscita. Test macOS 288 Debug e 284 Release superati. [Traversata su CPU](https://github.com/Cindrime/Genesis/actions/runs/50958196807/job/157313956704) riuscita. Gesti XCUITest riusciti ma verifica delle immagini fallita per il colore della membrana |
| 20 | [3d18c45](https://github.com/Cindrime/Genesis/actions/runs/50962216613) | [Traversata](../Media/Awakening/README.md), [gesti e immagine](../Media/Awakening/Journey/README.md) superati nel simulatore con il renderer Swift su CPU |
| 20 | [40aae6a](https://github.com/Cindrime/Genesis/actions/runs/50963522089) | [288 test SwiftPM](SIMULATOR_TESTS.csv) su iOS Simulator, 54 suite, nessun errore |

## Diagnosi su Intel

La [traccia di avvio in Debug](https://github.com/Cindrime/Genesis/actions/runs/50953190402/job/157297375914) indica SwiftUI e la presenza di Metal. Il processo termina con EXC_ARITHMETIC e SIGFPE in CoreRE, re::TextureManager::init, nella creazione di ARView. Non ha raggiunto il codice che costruisce la scena. La [prova dei comandi in Release](https://github.com/Cindrime/Genesis/actions/runs/50953190402/job/157297375335) non ha rilevato menu-new. Queste osservazioni non identificano la causa interna ad Apple e non dimostrano un difetto o una compatibilità su dispositivo fisico.

[Il primo tentativo isolato del Vivaio](https://github.com/Cindrime/Genesis/actions/runs/50953061097/job/157296937905) ha attraversato conferma locale, riapertura, ripristino, prima dose, selezione di Corrente, vittoria in Eco, resa di 9 e revoca. Il limite di 21 minuti ha interrotto il job dopo la chiusura dell’app. L’esito complessivo è fallito, senza esportazione delle schermate.

## Come leggere un risultato

- Il job verify usa prima SwiftPM su macOS e poi Xcode per la build senza firma. Dalla 2.0 compila anche il target Debug del simulatore. Una compilazione riuscita non garantisce il primo fotogramma.
- I job simulator aspettano un segnale di scena pronta. Ogni schermata acquisita ha un rapporto dei dati di gioco. Dal commit d52b9d9 la procedura raccoglie anche l’ultimo passaggio di avvio e, se presente, un estratto delle chiamate del processo Genesis dopo la chiusura.
- La prova journey usa i comandi SwiftUI reali e controlla la presenza della creatura nelle immagini. Il test nursery apre una sessione locale StoreKitTest. Un errore prima dell’acquisto non dà informazioni sulla consegna della dose né sul rimborso.
- La cella di origine, la muta e il combattimento di Metamorfosi.mp4 sono scenari controllati. Awakening.mp4 parte da Apice. Il pilota sceglie i comandi e sblocca gli adattamenti soltanto al raggiungimento dei requisiti. I file nativi sono previsti nell’artefatto solo dopo l’avvio e la conferma della registrazione.
- FullCycle.mp4 è indipendente dai job Apple. Il pilota attraversa l’intero ciclo vitale senza usare lo shop e conserva l’ordine delle scene. Il renderer di riferimento su CPU e l’overlay diagnostico sono descritti in [Playback](../Tools/Playback/README.md).

## Criteri aperti

Sulla configurazione ordinaria RealityKit e Metal occorre ancora verificare la prima luce, il multitocco, le immagini dei dieci capitoli, lo scatto con ARView.snapshot e il passaggio fra mare e terra. La suite SwiftPM copre la logica dei capitoli, inclusi il ritorno in acqua e i salvataggi. Le registrazioni Swift su CPU non verificano gli shader Metal. Prima di eventuali acquisti reali servono una decisione commerciale e una sessione sandbox Apple autorizzata. La prova della batteria, la temperatura e la misurazione dei fotogrammi richiedono il dispositivo.
