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
| 20 | [40aae6a](https://github.com/Cindrime/Genesis/actions/runs/50963522089) | [288 test SwiftPM](SIMULATOR_TESTS_40aae6a.csv) su iOS Simulator, 54 suite, nessun errore |
| 20 | [104f2cb](https://github.com/Cindrime/Genesis/actions/runs/50966921401) | [Corrente gratuita, acquisto locale di Aurora, riavvio e revoca](../Media/Vivaio/Corrente/README.md) superati. La prova ordinaria su macos-latest è stata annullata da GitHub. Le annotazioni del job 157342691854 segnalano indisponibilità di runner macOS arm64 |
| 20 | [0871c82](https://github.com/Cindrime/Genesis/actions/runs/50967771853) | Compilazione iPhoneOS e simulatore riuscita. In modalità CPU 48 verifiche nella prima parte, poi errore della procedura in 1.2. La seconda parte supera 34 verifiche. Ispezione visiva, bordo dell’uovo e indicatore della branchia parzialmente coperti |
| 20 | [1d94b45](https://github.com/Cindrime/Genesis/actions/runs/50968033603) | 288 Debug e 284 Release su macOS, iPhoneOS arm64 senza firma e simulatore compilati. Autorizzazione simulata, dosi e riavvio superati. Messaggio della scheda precedente visibile su quella successiva |
| 20 | [e0af0a6](https://github.com/Cindrime/Genesis/actions/runs/50970605743) | [Capitoli iniziali](https://github.com/Cindrime/Genesis/actions/runs/50970605743/job/157354785886) superati, 53 tappe su 53 dopo la correzione del vortice |
| 20 | [fe33be2](https://github.com/Cindrime/Genesis/actions/runs/50971337897) | [289 test](SIMULATOR_TESTS.csv) su [iOS Simulator](https://github.com/Cindrime/Genesis/actions/runs/50971337897/job/157357213371) superati, 54 suite. Anche 289 Debug e 285 Release su macOS. Compilate le due configurazioni. [Capitoli finali](https://github.com/Cindrime/Genesis/actions/runs/50971337897/job/157357213341) superati, 34 tappe su 34. [Confronto delle inquadrature](../Media/Awakening/Chapters/README.md) |
| 20 | [8ae50c7](https://github.com/Cindrime/Genesis/actions/runs/50973060025) | [Autorizzazione e isolamento delle schede](../Media/Vivaio/Recupero/README.md) superati con le due dosi e riavvio. Compilato il codice finale per simulatore e iPhoneOS arm64 senza firma. macOS 289 Debug e 285 Release superati |
| 20 | [4ad4273](https://github.com/Cindrime/Genesis/actions/runs/50977569131) | [30 campioni Metal](Metal/README.md) superati. iOS 18.5 arriva alla prima posa, poi SIGSEGV in CoreRE. Nessun runner ARM assegnato. macOS e Linux, 289 test Debug e 285 Release superati. Xcode ha compilato entrambe le piattaforme |
| 20 | [90414a9](https://github.com/Cindrime/Genesis/actions/runs/50981080553) | Compilazione fallita su iOS 18.5 e 18.6 per l’opacità intera della scena di controllo. Corretta in 6e9db85 |
| 20 | [6e9db85](https://github.com/Cindrime/Genesis/actions/runs/50982589037) | macOS 289 Debug e 285 Release. Verifica dei due target superata. [Sei immagini isolate e 30 campioni Metal su iOS 18.6](Metal/README.md). SIGSEGV avviando il gioco. Su iOS 18.5 confermata la prima luce del menu e avviata la registrazione. Esaurito il tempo prima della verifica di spawn20 e durante il successivo caricamento delle immagini. |
| 20 | [b9f789a](https://github.com/Cindrime/Genesis/actions/runs/50986682925) | 18.5 ha restituito la [corolla statica](Metal/corolla.jpg). Su 18.6 nove scatti isolati segnalati nel log. Confermati spawn20, forage20 e lab20 con RealityKit, poi scadenza del tempo. Caricamento di 18.6 interrotto, nessun giudizio sulle immagini mancanti |
| 20 | [42ded92](https://github.com/Cindrime/Genesis/actions/runs/50987314687) | Verifica ARM annullata prima del test. La compilazione successiva include le stesse modifiche |
| 20 | [f5c3d15](https://github.com/Cindrime/Genesis/actions/runs/50987631672) | 289 Debug, 285 Release, build simulatore e iPhoneOS superate. 352 scatti in RealityKit. Inquadratura insufficiente dopo il quinto grado |
| 20 | [60617e7](https://github.com/Cindrime/Genesis/actions/runs/50990508018) | 289 Debug, 285 Release e build superate. Su iOS 18.5 dopo Scene built, [SIGILL nel percorso di riverbero di CoreRE](Metal/audio-18.5.txt). Nessun fotogramma verificato |
| 20 | [1beb385](https://github.com/Cindrime/Genesis/actions/runs/50993873986) | [Ripresa corretta](../Media/Awakening/Portrait/README.md). 352 su 352, controllo di proiezione e contenuto superato |
| 20 | [c5af52d](https://github.com/Cindrime/Genesis/actions/runs/50995014208) | Compilazione simulatore e telefono, 289 Debug e 285 Release e pacchetto senza strumenti diagnostici superati |
| 20 | [c5af52d, acquisizioni](https://github.com/Cindrime/Genesis/actions/runs/50995014208) | [12 tappe di Awakening](../Media/Awakening/RealityKit/README.md) superate con la vista 3D ridotta su 18.6. [Capitoli](../Media/Awakening/RealityKit/Chapters/README.md) 11, 16, 17 superati. Dei capitoli 12 e 18 salvati sette e due rapporti prima della scadenza dei 60 minuti nelle due sessioni. I capitoli 13, 14, 15 e 19 non erano ancora stati avviati |
| 20 | [b265850](https://github.com/Cindrime/Genesis/actions/runs/51004540430/job/157465426417) | Correzione dell’ordine dei materiali nella muta e luce della riva sincronizzata alla simulazione. Compilazione del telefono e simulatore riuscita, 289 Debug e 285 Release superati su macOS |

## Difetti individuati con le acquisizioni

- Nella [prima esecuzione dei capitoli iniziali](https://github.com/Cindrime/Genesis/actions/runs/50967771853/job/157345471873), il vortice oceanico superava il controllo sull’energia ma attivava una seconda verifica per il Leviatano. Il nome era condiviso. Prima della correzione, cinque immagini del capitolo 1.2 mancavano. Il comando ora esegue solo le verifiche e le transizioni del percorso selezionato.
- Nel [primo gruppo finale](https://github.com/Cindrime/Genesis/actions/runs/50967771853/job/157345472293) il centro della branchia era dentro l’immagine, parte dell’anello era fuori. Il controllo successivo esige un margine intorno al centro proiettato. La distanza della telecamera diagnostica di nuoto con un titano è passata da 10,6 a 12,6. La telecamera di nuoto RealityKit utilizza già una distanza variabile.
- La prima camera dell’albero lasciava il bordo dell’uovo sinistro sotto l’area dei sensori. Ora la geometria BroodMesh condivide la stessa proiezione verticale di 49° fra le due viste. Il test percorre 36 angoli, quattro rapporti d’aspetto e gli estremi del movimento di tutte e tre le uova. Il contatore delle uova in acqua viene azzerato passando alla galleria.
- Nel [test delle cure](https://github.com/Cindrime/Genesis/actions/runs/50968033603/job/157346353940) la conferma di Azzurra rimaneva leggibile passando a Corallina. Il messaggio di acquisto è ora associato al relativo ID del catalogo. I messaggi di ripristino rimangono generali.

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

Sulla configurazione ordinaria RealityKit e Metal occorre ancora verificare la ripetibilità della prima luce, il multitocco, le immagini dei dieci capitoli, lo scatto con ARView.snapshot e il passaggio fra mare e terra. La suite SwiftPM copre la logica dei capitoli, inclusi il ritorno in acqua e i salvataggi. Le registrazioni Swift su CPU non verificano gli shader Metal. Prima di eventuali acquisti reali servono una decisione commerciale e una sessione sandbox Apple autorizzata. La prova della batteria, la temperatura e la misurazione dei fotogrammi richiedono il dispositivo.
