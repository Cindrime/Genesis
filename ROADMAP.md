# Roadmap persistente

## Esodo · 2.1 in verifica

1. Implementati percorso di dieci tappe, otto prove, due rotte di crescita marina, scambi in perle, colonie e trofei. [Risultati dei tre profili economici](Docs/Exodus/README.md).
2. Sette stati di [Esodo](Media/Exodus/README.md) verificati nel simulatore. Aumentare il contrasto fra uovo e appendici e misurare la riconoscibilità del carico in movimento. Verificare su giocatori la comprensione della prima mutazione, della risalita e del ritorno al nido. Confrontare il tutorial con e senza le tre dosi iniziali prima di valutare qualsiasi prezzo.
3. Provare una camera posteriore sulla riva dove la profondità è già leggibile. In mare mantenere la vista inclinata fino a una prova separata di inseguimento verticale e leggibilità degli attacchi. Nessuna modifica alla tecnologia degli asset.

Dal ciclo 1.1 il collaudo fisico è rinviato. Per ogni tappa registrare test Swift, build, prove sul simulatore e difetti aperti. Le versioni indicano obiettivi di sviluppo. Per gli esiti consultare [il registro](PROGRESS.md).

| Fase | Evidenza | Controllo ancora aperto |
|---|---|---|
| 0.1 · Fondamenta | Simulazione seed 2026, 14 test originali, prima registrazione | Conservare la compatibilità dei salvataggi |
| 0.2 · Organismo | 157.464 pose del corpo base, impronte e limiti geometrici verificati in Swift | Illuminazione e trasparenze reali in tutte le pose |
| 0.3 · Abisso | Cinque strati, viaggio a 164 m e schermate native dei quattro incontri | Leggibilità in profondità e fluidità dei cambi di bioma |
| 0.4 · Metamorfosi | Anteprima reversibile, otto corone, 47.385 transizioni, 24 direzioni e [filmati di Getto e Vela](Media/Metamorphosis/README.md) | Verificare il cursore touch e la trasparenza delle corone su GPU del telefono |
| 0.5 · Selezione | Selezione locale, censimento, deriva e 60 prove comparabili a cinque quote | Monitorare la convergenza nel lungo periodo e la sopravvivenza dopo Apice |
| 0.6 · Predazione | [Schivata e contrattacco](Media/Predation/README.md), contatti a cinque quote e 108 spedizioni indipendenti | Altre appendici, equilibrio di Vela e tempi di risposta umani |
| 0.7 · Titani | [Cinque onde dell’Antico](Media/Titans/README.md), avvisi simultanei e 10.944 prove controllate | Distinguibilità dei segnali su telefono, tempi di reazione e aptica |
| 0.8 · Presentazione | [Galleria 3D, inquadrature e guida ai semi](Media/Presentation/README.md), [272 confronti di risalita](TEST_RESULTS.md) | Multitocco, esportazione in File, aptica e interruzioni audio su dispositivo |
| 0.9 · Prestazioni | [2.610 pose identiche](Tools/PoseCheck/README.md), [680 confronti di memoria geometrica](Tools/Budget/README.md) e [rapporto locale](Docs/CADENCE.md) | Instruments, consumo e stabilità sui due profili |
| 1.0 · Convalida | [Build GenesisDevice arm64 senza firma, prove di riavvio, integrità e comandi in Release](TEST_RESULTS.md) | [Prove su iPhone 14 Pro Max](Docs/DEVICE.md) e ripetizione della regressione dopo le correzioni |

## Verso Awakening

Il consuntivo è di 94 tappe native su 99 in più esecuzioni. Restano le tre scene di oscurità del capitolo 1.2, le due di estinzione del capitolo 1.8 e la nuova verifica della visibilità nella muta e sulla riva. Eseguire l’intero percorso dei gesti e la regressione a risoluzione piena prima di considerare convalidata la candidata. [Esiti e limiti](TEST_RESULTS.md).

Confermati su iOS 18.6 i [dodici passaggi della 2.0 con RealityKit](Media/Awakening/RealityKit/README.md). Le [prove degli altri capitoli](Media/Awakening/RealityKit/Chapters/README.md) sono archiviate per singola scena. I video hanno un ritmo di montaggio indipendente dal tempo di calcolo.

Superato il [controllo delle nove mutazioni in RealityKit](Media/Awakening/Portrait/README.md). La regressione della scena con tutti gli organismi e i materiali è tracciata nel [registro Apple](Docs/APPLE_CHECKS.md).

La logica dei capitoli ha superato [289 test in 54 suite sul simulatore iOS](Docs/SIMULATOR_TESTS.csv). La configurazione con rendering diagnostico Swift ha superato [87 tappe dalla 1.1 alla 1.9](Media/Awakening/Chapters/README.md) e [12 tappe di Awakening](Media/Awakening/Simulator/steps.txt) in esecuzioni separate. Sono disponibili [le riprese e la prova di prima partita](Media/Awakening/README.md). Il prossimo passo è la verifica visiva dei capitoli con RealityKit su un simulatore compatibile. Le righe seguenti indicano gli scenari da mantenere nella regressione.

| Tappa | Obiettivo | Verifica prevista |
|---|---|---|
| 1.1 | Respiro, digerente, cicatrici, rigenerazione, tentacoli | Confrontare ferita, ricrescita e contatti |
| 1.2 | Canyon, grotte, giganti, migrazioni e tempeste | Attraversare la volta, misurare energia, luce e spinta |
| Vivaio | [Tre colture](Docs/VIVAIO.md), livrea, anteprima del recupero, Eco e Corrente | [Prove locali](Media/Vivaio/README.md) superate inclusi ripristino, autorizzazione e revoca. Vendite disabilitate. Verificare gli account sandbox prima di un’eventuale attivazione |
| 1.3 | Oltre 50 mutazioni e cinque sinergie | Confrontare corpo e abilità fra rami |
| 1.4 | Danno locale, presa, veleno, infezioni e imboscate | Schivare e contrastare gli attacchi |
| 1.5 | Adattamento e catena alimentare | Riprodurre la pressione sulle popolazioni |
| 1.6 | Nido, uova, eredità, albero 3D | Giocare un discendente e ricaricare |
| 1.7 | Boss, organi vulnerabili e innesti | Affrontare i titani e osservare la ricompensa |
| 1.8 | Territori persistenti, eventi, endemismi ed estinzioni | Confrontare censimento e stato ripristinato |
| 1.9 | Cinema, camera, audio dinamico e foto | Provare menu, eventi e scatti |
| 2.0 | Risalita, polmoni, scheletro, arti, flora, fauna e due lune | Giocare il passaggio a terra, ripetere la regressione e registrare il gameplay |

Per lo stato delle verifiche iOS e i difetti da ritestare consulta il [registro Apple](Docs/APPLE_CHECKS.md).

Nessuna spesa, pubblicazione, distribuzione o integrazione in main.
