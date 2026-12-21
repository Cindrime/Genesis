# Collaudo su iPhone 14 Pro Max

**Stato della build 10** · in attesa di un dispositivo fisico. Tutte le caselle sono aperte. Le prove del simulatore e quelle su Linux hanno registri separati in TEST_RESULTS.md.

## Preparazione

Usare un Mac con Xcode 16 o successivo, SDK iOS 18 o successivo e un iPhone 14 Pro Max associato. Verificare che il sistema del telefono sia supportato da Xcode. Annotare revisione Git, build, versione iOS, stato della batteria, luminosità, temperatura ambiente e impostazioni di risparmio. Non registrare identificatori personali. Usare il target **Genesis** con firma locale autorizzata e scegliere lo schema **GenesisDevice**. Selezionare come destinazione il telefono associato. Nessun caricamento esterno è necessario.

| Schema | Uso |
|---|---|
| GenesisDevice | **Product → Run** esegue Release senza LLDB. **Product → Profile** apre Instruments in Release, senza ereditare argomenti o variabili di Run. |
| Genesis | Il comando Run usa Debug per lo sviluppo. |
| GenesisJourney | La prova di prima installazione usa il simulatore temporaneo in Release. |

Prima della prova verificare che la destinazione scelta in Xcode sia l’iPhone fisico. Il nome dello schema non vincola la destinazione. Il comando `./Tools/check.sh` compila GenesisDevice per iOS generico senza firma e controlla la destinazione del pacchetto e dell’eseguibile. Non installa l’app e non effettua misure. Il controllo `python3 Tools/Device/scheme.py` altera solo copie temporanee degli schemi per accertare che il verificatore rilevi dieci regressioni di configurazione.

Usare un telefono di prova o preservare prima la partita attuale. Non cancellare l’app per simulare una prima installazione se contiene dati da mantenere. Le prove di danneggiamento sono riservate al simulatore temporaneo di Tools/simulator.sh.

## Prove manuali

- [ ] **Prima nascita**. Avviare in modalità aereo. Osservare la pulsazione e la transizione al nuoto. Registrare anche una sequenza continua di menu, nuoto e anteprima dei tentacoli. Verificare fotogramma per fotogramma la persistenza del corpo e dei semi visibili. Raccogliere quattro semi. Ruotare il telefono in entrambi i versi e controllare i margini presso la Dynamic Island.
- [ ] **Controlli contemporanei**. Nuotare in diagonale, premere immersione e poi risalita. Rilasciare solo la seconda. La quota deve tornare a scendere. Ripetere nell’ordine opposto. Mantenere il joystick e caricare l’attacco, sospendere dal multitasking e rientrare. Verificare pausa, assenza di spinta residua e di colpi involontari.
- [ ] **Mutazioni**. Ruotare l’anteprima, azzerare e ripristinare il cursore. Uscire senza spesa. Acquistare le pinne, interrompere la muta e riaprire l’app. Controllare che biomassa e cronologia registrino un solo acquisto. Eseguire due cicli distinti con Getto e Vela.
- [ ] **Ecosistema**. Visitare le cinque quote, sfuggire a un predatore, attaccare una preda, verificare gli avvisi di contatto, calore e pressione. Registrare un incontro con ogni titano. Raggiungere Apice e tornare in superficie. Controllare il diario e la galleria delle forme raggiunte.
- [ ] **Ciclo di vita**. Bloccare e sbloccare il telefono, riprendere dalla pausa, riaprire dopo un arresto. Verificare la continuità del salvataggio. In una partita sacrificabile chiudere dopo il colpo fatale durante l’animazione. La vecchia vita non deve ricomparire. Con memoria di archiviazione già insufficiente verificare l’avviso e l’integrità dei dati preesistenti.
- [ ] **Audio e aptica**. Provare silenzioso, musica a zero e suoni disattivati con aptica attiva. Provare chiamata, perdita dell’uscita Bluetooth e distacco delle cuffie. Con audio attivo deve apparire la pausa. Nessun suono deve ripartire prima di Riprendi. Verificare la separazione fra richiamo, impatto e pericolo.
- [ ] **Fotocamera ed esportazioni**. Provare Habitat, Profilo, Dettaglio, zoom e griglia. Annullare uno scatto. Esportare un JPEG su File in locale. Riaprirlo, controllare che non contenga i pulsanti. Ripetere con la dimensione testo più grande e con il rapporto di cadenza.

## Prestazioni

In due sessioni Release comparabili, raccogliere almeno dieci minuti effettivi per profilo. Includere nuoto, pasti, caccia, una muta, una zona affollata e la risalita. Se un cambio automatico interrompe il profilo richiesto, annotarlo e separare i segmenti. Registrare una pausa e una sospensione fuori dal tempo attivo. Esportare il [rapporto di cadenza](CADENCE.md) prima di iniziare una nuova partita. Controllare i file localmente con Tools/Device/cadence.py e verificare a parte la provenienza. Per non falsare i consumi fare una prova anche senza registrazione video.

| Misura | Dettaglio alto | Ridotto |
|---|---|---|
| Obiettivo di presentazione | 60 fps se sostenibili | almeno 30 fps stabili |
| Durata attiva e cambi di profilo | da misurare | da misurare |
| Intervalli p50, p95, p99 e ritardi | da misurare | da misurare |
| Fotogrammi presentati e stalli con Metal System Trace | da misurare | da misurare |
| Picco di memoria e crescita dopo tre aperture della galleria | da misurare | da misurare |
| Tempo CPU e GPU, draw call e triangoli nella scena più densa | da misurare | da misurare |
| Energia, variazione di carica e stato termico | da misurare | da misurare |

Usare Instruments con Metal System Trace, Time Profiler, Allocations ed Energy Log nelle configurazioni supportate. Confrontare in particolare i picchi di scrittura periodica, la memoria dei trasferimenti Metal, le nuove geometrie alla muta e il ritorno dal background. Ripetere separatamente i campioni se la strumentazione altera il carico. Il rapporto interno misura i segnali del display link. I fotogrammi presentati richiedono una traccia del dispositivo.

## Esito

Conservare risultati e difetti riproducibili per revisione. Correggere i problemi, ripetere i casi interessati e la regressione completa. Convalidare 1.0 solo dopo il collaudo su dispositivo, poi scegliere il primo intervento della 1.1 in base ai dati misurati. Nessun tag, merge o invio allo store fa parte del collaudo.
