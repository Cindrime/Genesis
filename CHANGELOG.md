# Registro delle modifiche

## 2.1.0 in sviluppo · build 21 · Esodo

- Aggiunte dieci missioni collegate alle azioni di gioco, scheda Missioni, prove degli otto organi e via alternativa alle catture marine.
- Finale terrestre con umidità, due rotte, difesa, colonie curative, diario di vittoria ed esplorazione libera.
- Introdotti lo scambio gratuito di perle, tre pigmenti da conquistare, record locale e anteprima nel negozio. Nessun nuovo prodotto a pagamento.
- Corretto il calcolo del metabolismo nelle colonie. Aggiunti test sulle spese, sull’eredità e sul salvataggio, confronto economico e controlli Apple dedicati.
- Raccolti [sette stati del finale e il primo diario](Media/Exodus/README.md). Corretta l’indicazione del luogo sulla riva e il singolare del saldo. Il materiale di impatto conserva il pigmento al centro della membrana. Il controllo visivo rifiuta fotogrammi identici.

## 2.0.0 candidata · riscontri dei capitoli

- [82 immagini e rapporti delle versioni 1.1–1.9](Media/Awakening/RealityKit/Chapters/README.md). Verificate tutte le scene di genetica, combattimento, catena alimentare e cinema nella vista ridotta di RealityKit.
- Aggiunta l’opzione GENESIS_COMPACT alla prova dei gesti in Release sul simulatore. Controllo sintattico superato. Compilazione Xcode ed esecuzione di questa opzione in attesa di un Mac disponibile.

## 2.0.0 candidata · prima traversata con RealityKit e Metal

- Prima [registrazione dei dodici passaggi](Media/Awakening/RealityKit/README.md) su iOS 18.6, con HUD a risoluzione piena e vista 3D ridotta.
- Raccolta delle immagini dei capitoli 1.1, 1.2, 1.6, 1.7 e 1.8. Esecuzione in sessioni isolate per i capitoli che superano la finestra della prova cumulativa.
- Ordinamento della crisalide e del corpo. Sincronizzazione della luce di emersione con il mondo.

## 2.0.0 candidata · ripresa nativa

- [Dalla cellula all’Apice](Media/Awakening/Portrait/README.md), nove mutazioni in RealityKit e Metal sul simulatore iOS 18.6. Camera del filmato corretta per lasciare spazio alle appendici lunghe di Predominio.
- Preparazione della posa prima dell’ancoraggio alla scena. Creazione delle colonie differita e aggiornamento dei colori solo al cambio di parametri.
- Confronto degli shader su iOS 18.5 e 18.6, acquisizioni isolate, prove con risoluzione ridotta e identificazione del processo di ogni acquisizione. Aggiunto un controllo per le immagini ripetute, vuote o tagliate.

## Verifica della candidata 2.0.0

Pubblicati nel ramo di sviluppo [i confronti delle immagini e 87 rapporti](Media/Awakening/Chapters/README.md), la [prova delle cure](Media/Vivaio/Recupero/README.md), i [289 risultati sul simulatore](Docs/SIMULATOR_TESTS.csv) e le [spedizioni ripetibili](Docs/Regression20/README.md). Provati su simulatore l’acquisto in attesa, il cambio della scheda, il recupero di salute, energia e arti, la persistenza e il rimborso della livrea. La verifica del rendering RealityKit resta aperta.

## Correzioni dopo i primi test del simulatore

Allargata l’inquadratura dell’albero genealogico sui due renderer. Il controllo dell’orbita verifica che le uova stiano al di fuori dell’area dei sensori e del pannello. Nel renderer di riferimento, la prova dei titani ora include il margine attorno all’organo vulnerabile. Separati i due scenari denominati vortex. La richiesta di autorizzazione e la conferma d’acquisto si riferiscono soltanto alla scheda del prodotto interessato.

## Vivaio e scene diagnostiche della candidata 2.0

- Il riepilogo della dose indica energia, salute e riparazione per lato. L’anteprima successiva tiene conto delle cure appena ricevute.
- Nuovi percorsi XCUITest per completare Corrente senza acquisti, provare la livrea Aurora, verificare un acquisto in attesa e seguire il recupero dopo un riavvio.
- Nella configurazione di prova del simulatore sono visibili le uova nel nido, l’albero genealogico, le traiettorie d’attacco, le tempeste, le lanterne e i cambiamenti delle province. Allargata la visuale diagnostica vicino ai titani per includere la branchia esposta.

## Gameplay e prove della candidata 2.0

Disponibili due [registrazioni di iOS Simulator](Media/Awakening/README.md) con grafica Swift su CPU, [dieci immagini della prima partita](Media/Awakening/Journey/README.md) e il [registro delle 54 suite](Docs/SIMULATOR_TESTS.csv) eseguite su iOS. Ripetuto con successo il controllo del colore della creatura. L’avvio della configurazione RealityKit nel simulatore rimane da convalidare.

## Correzione del colore tra due pasti

Il renderer di prova su CPU mantiene la membrana ciano anche a stomaco vuoto. Il passaggio del cibo illumina la regione centrale e la cicatrice ha un colore distinto. Aggiunta una regressione automatica su dieci pose e aggiornato il replay con audio.

## Collaudo del Vivaio e diagnostica della scena

Tre colture verificate con transazioni StoreKitTest e [schermate del negozio](Media/Vivaio/README.md). Aggiunto un percorso di verifica Swift su CPU attivabile solo nella configurazione esplicita del simulatore. L’app per iPhone usa RealityKit e Metal.

## Correzioni della candidata 2.0

- Il Vivaio mostra energia, salute e riparazione effettivamente ottenibili prima dell’assimilazione. Il lettore permette di provare entrambi i minigiochi usando gli stati esportati da Swift.
- Corretto un identificatore riservato nel materiale dei titani. La verifica del punto di fuoco nel simulatore ora usa coordinate Float. Il genoma immutabile e il mondo salvato dichiarano la conformità a Sendable.
- Aggiunta l’esecuzione dei dieci capitoli con una sola compilazione e installazioni separate. Gli scenari lasciano schermate e rapporti distinti.

## 2.0.0 · build 20 · Awakening

Dopo il ritorno alla Culla in fase Apice, usa Emergi. Cerca i frutti e le pozze della riva. Sviluppa polmoni, arti e scheletro per allontanarti dall’acqua. Sconfiggi l’Alfa e proteggi il nido sotto le due lune. Puoi tornare alla prima pozza per ritrovare la comunità marina. [Regole e requisiti](Docs/AWAKENING.md) · [Locomozione](Docs/LOCOMOZIONE.md).

## 1.9.0 · build 19 · Camera oscura e idrofono

Ruota l’organismo nel menu. In Fotocamera trascina in verticale per inclinare, cambia l’inquadratura e sviluppa una copia dello scatto. La scena sonora segue il bioma, la direzione degli inseguitori e il transito delle larve. [Menu e fotografia](Docs/CINEMA.md) · [Ascolta il montaggio stereo](Media/Awakening/Hydrophone.m4a).

## 1.8.0 · build 18 · Province

Quattro territori ospitano popolazioni locali. Segui nella carta le fioriture e le zone sbiancate. La perdita di una stirpe endemica permane anche se la specie continua a vivere altrove. [Guida alle province](Docs/PROVINCES.md).

## 1.7.0 · build 17 · I patti dei titani

Individua gli organi vulnerabili e interpreta la risposta dei quattro titani. La Madre richiede vicinanza. Gli altri reagiscono ai colpi. Ogni patto conferisce un innesto visibile. [Guida agli incontri](Docs/COVENANT.md).

## 1.6.0 · build 16 · Il nido

In acque basse apri Stirpe in pausa, costruisci il nido e deponi fino a tre uova. Nutriti per accelerare la schiusa. Alla morte puoi continuare con un erede maturo e riguardare le generazioni nell’albero tridimensionale. [Guida alla stirpe](Docs/BROOD.md).

## 1.5.0 · build 15 · Rete trofica

Apri l’Atlante in pausa per seguire le diete e i ritorni dei migranti. L’abbondanza di erbivori riduce la scorta di semi. Le popolazioni sottoposte agli stessi attacchi favoriscono difese adatte. [Guida alla rete trofica](Docs/FOOD_WEB.md).

## 1.4.0 · build 14 · Caccia e lesioni

Conserva la mira mentre carichi il morso. Distingui il bersaglio dal cono e schiva di lato per uscire dal corridoio d’imboscata. Le lesioni interessano occhi, mandibole, pinne e difese. I semi aiutano a trattare veleno e febbre. [Guida alla caccia](Docs/Hunt.md).

## 1.3.0 · build 13 · Albero dei tratti

Ogni famiglia di base apre due rami alternativi da tre tratti. Scegli un ramo per famiglia. I livelli richiedono uno, tre e cinque gradi di base. Il terzo richiede anche il secondo grado della famiglia. Specializza elettricità e tentacoli per le fruste, carapace e spine per la corazza a risonanza, velo e antenne per il predatore invisibile, riparazione e tentacoli per la raccolta autonoma, pinne ed elettricità per lo scatto potenziato.

## 1.2.1 · build 12 · Vivaio

In Pausa apri Biomasse. Puoi coltivare Ambra, Azzurra e Corallina con Eco o Corrente. Una coltura permanente opzionale dà la prima dose e aumenta la resa della propria varietà del 50%. Nel menu puoi anche provare la livrea Aurora. [Regole e prezzi simulati](Docs/VIVAIO.md).

## 1.2.0 · build 12 · La Faglia

Sotto le tre volte si apre un canyon. Il Pellegrino lo attraversa in 96 secondi. Segui le larve dorate per recuperare energia e cerca l’occhio delle tempeste di spore. I sensori aiutano nelle insenature buie. Vedi [la Faglia](Docs/TRENCH.md) e [le maree](Docs/PELAGIC.md).

## 1.1.0 · build 11 · Corpi vivi

La membrana respira e il pasto si sposta verso il nucleo. I colpi laterali possono accorciare un tentacolo e lasciare cicatrici. La ricrescita consuma energia e si arresta a 22. In Fotocamera il pannello Fisiologia mostra sforzo, digestione e stato degli arti. I dati restano fuori dallo scatto.

## 1.0.0 candidata · build 10

- Il menu attende la comparsa della creatura. Dopo un’attesa prolungata permette di riprovare o proseguire.
- Aggiunta copia di sicurezza con recupero della muta, isolamento dei file danneggiati e protezione dai formati futuri. La morte viene registrata già al colpo fatale.
- Scrittura periodica su coda seriale, con una sola richiesta in corso. Le transizioni di vita attendono il lavoro precedente.
- Ripristino del comando di profondità ancora premuto e annullamento della carica dopo un’interruzione. Ripresa volontaria dell’audio dopo la perdita delle cuffie.
- Il segnale luminoso segue la posa dei vertici. Un comando Metal coordina la consegna di corpi e particelle a RealityKit. Il controllo delle schermate distingue la membrana iniziale dai nuotatori blu.
- La pelle conserva lo stesso materiale durante l’apertura dei petali. Aggiunti il controllo fotogramma per fotogramma del recupero e la lettura locale dei rapporti di cadenza.
- Aggiunto GenesisDevice per Run e Profile in Release senza LLDB, con verifica della piattaforma iOS nel pacchetto e nel file eseguibile.
- Schemi condivisi Genesis e GenesisJourney, verifica del pacchetto Release e manifesto privacy. Compilazione senza firma, nessuna distribuzione. Collaudo fisico ancora aperto.

## 0.9.0 in sviluppo · Profili e movimento

- Ridotto il lavoro della CPU per la deformazione delle creature e la costruzione delle mesh. Le pose confrontate conservano gli stessi vertici, normali, indici e coordinate UV.
- Le creature lontane cedono la geometria dopo un secondo fuori campo. Al rientro la prima posa viene aggiornata subito. Un avviso di memoria elimina le risorse grafiche inattive.
- La fotocamera riusa le pose ferme. Le colonie evitano di reimpostare la visibilità a ogni aggiornamento.
- Aggiunto un rapporto locale in Pausa → Opzioni, con intervalli e ritardi per profilo, indicazione delle sessioni brevi ed esportazione volontaria.
- Aggiunti il confronto binario con la 0.8, i test di rientro e cambio di profilo, le misure accoppiate e una prova autonoma delle entità RealityKit nel simulatore.

## 0.8.0 in sviluppo · Stirpe e risalita

- La galleria 3D del diario ricostruisce le forme da zero fino a sedici gradi, compresi Getto, Vela e la corona.
- La fotocamera offre tre inquadrature, griglia dei terzi, ripristino, annullamento dello scatto e una copia temporanea distinta per ogni foto.
- La freccia accanto alle riserve e i tre petali luminosi identificano un seme nel raggio percettivo. Il suggerimento è disattivabile e rispetta la precedenza delle minacce.
- Aggiunte le misure di visibilità, 272 rotte con e senza guida, la prova degli stati salvati e i controlli fotografici a tre dimensioni del testo.
- La freccia si posiziona in base all’altezza effettiva delle barre. L’avviso dell’Antico ha più spazio per il testo e conserva il conto alla rovescia.
- Il registratore del simulatore attende la conferma di avvio. Il confronto dei salvataggi sincronizza i passi della simulazione e controlla ogni campo del mondo.
- Aggiunte le misure di geometria per i due profili e le prove isolate dei formati di vertice.

## 0.7.0 in sviluppo · Titani

- L’Antico prepara cinque onde complete e contrae il mantello prima di ogni impulso. L’intervallo rosso coincide con la possibilità di subire danni.
- Il sonar mostra anche i bordi dei campi che entrano nel suo raggio. Il conto alla rovescia resta visibile durante gli avvisi di predazione.
- Due segnali sintetizzati accompagnano l’onda e l’affondo. Le sequenze aptiche sono distinte e interrompibili.
- Aggiunte prove di reazione, ripresa durante l’avviso e analisi della risalita dal Santuario.

## 0.6.0 in sviluppo · Predazione

- I mantelli si separano e flettono negli urti. La larva protetta conserva la rotta verso il nutrimento.
- Le spine del Guardiano intercettano il colpo in base all’orientamento. Le frecce ambra avvertono del contrattacco.
- L’Assalitore fissa la mira e lascia 550 ms per reagire. Corretto l’intervallo in cui lo scatto laterale veniva punito anche se iniziato in anticipo.
- Le sorgenti hanno un bordo stabile e due avvisi. La schermata finale mostra la causa del danno fatale e un consiglio.
- Aggiunti scenari ripetibili per misurare contatti, risposta laterale e sopravvivenza dopo il ritorno alla Culla.

## 0.5.0 in sviluppo · Selezione

- L’habitat e il numero di parenti vivi influiscono sulla scelta del genitore. Le mutazioni locali interessano le nascite successive.
- Nella deriva silenziosa prede e predatori usano la stessa soglia di contatto del combattimento.
- Un animale con pinne già al massimo può sviluppare mimetismo quando subisce inseguimenti ripetuti. Il secondo grado di isolamento sostituisce un altro tratto accessorio quando i due spazi sono pieni.
- L’Atlante mostra stirpi viventi, generazione più avanzata, portatori di organi acquisiti e consigli in base alla quota.

## 0.4.0 · Metamorfosi

- Il laboratorio mostra la forma prevista per ciascun organo. Il cursore percorre la crescita e le due frecce alternano originale e risultato.
- La selezione delle pinne modifica il modello prima della spesa. La forma al sedicesimo grado include la corona quando la cronologia è completa.
- La taglia cambia progressivamente ai passaggi di fase. La rotazione parte dall’angolo del laboratorio e si raccorda alla direzione di nuoto. Il mantello recupera gradualmente la trasparenza alla fine della muta.
- Il menu ricostruisce la crescita interrotta. Il salvataggio al termine della muta evita di ripetere una trasformazione già conclusa.
- Aggiunti test sulle proiezioni, prove di scatto e virata e una sequenza dedicata nel simulatore.

## 0.3.0 in sviluppo · Profondità

- Ricostruzione delle parti in crescita dalla cronologia dopo il riavvio. Il corpo viene disegnato prima delle superfici trasparenti della muta.
- I titani hanno movimenti distinti e segnali di pericolo che seguono il raggio del colpo. Il sonar indica le traiettorie. Il fondale cambia colore gradualmente.
- I tentacoli cercano il mantello della preda, lo seguono e rilasciano la presa. Lo stato sopravvive al salvataggio.
- La prova del laboratorio ha portato a modificare l’inquadratura delle corone, la selezione iniziale a evoluzione completa e la trasparenza dell’onda.
- Aggiunti test su raggio, preavviso, colore, animazione e ripristino. Nuove acquisizioni per il simulatore e confronto su CPU in tre direzioni.
- Aggiunti confronti locali dei costi della simulazione, della posa e del salvataggio in memoria.

## 0.2.0 in sviluppo · Impronte

- Rafforzato il contrasto di pressione, profondità e avvisi dopo la verifica della registrazione.
- Aggiunte otto corone generate dal primo organo, visibili al sedicesimo grado. Il laboratorio anticipa la scelta e il diario ne conserva il significato.
- Aggiunte prove di continuità in modalità libera, controllo dei limiti geometrici e tavola comparativa Swift.

## 0.2.0 in sviluppo · Seconda prova della Culla

- Protetta la scia iniziale di semi per un massimo di dieci secondi in superficie. Aggiunto un controllo automatico su 128 mondi.
- Corretto il suggerimento della sinergia del secondo grado nel laboratorio. Estesa la sfumatura del menu all’altezza dello schermo.
- Esteso il controllo Debug del simulatore alla prima mutazione e alla lettura del salvataggio in pausa.

## Living Abyss · Prima integrazione

- Sostituito il modello del corpo con membrane, occhi e organi animati. Le pinne possono specializzarsi in Getto o Vela. Le ferite modificano geometria e traiettoria.
- Integrati cinque biomi fino a 200 m e quattro titani. La comunità consuma risorse, ricorda le minacce e genera discendenti.
- Aggiunti colpo caricato, veleno, presa, rimbalzo elettrico e deriva silenziosa. Nuova condizione di ritorno alla Culla con prosecuzione libera.
- Aggiunti musica adattiva, diario della stirpe e atlante, controlli per la profondità, fotocamera e adeguamento al profilo termico.
- Validazione iOS automatizzata sul ramo dedicato. Replay e tabella delle strategie disponibili in Media e Docs.

## 0.1.0 · Prototipo locale non distribuito

- Introdotti organismo parametrico, animazione delle superfici, otto famiglie a due gradi e quattro fasi.
- Aggiunti ecosistema riproducibile, combattimento, correnti, sorgenti e salvataggi locali.
- Predisposti target iPhone, interfaccia orizzontale, sonar, shader e sintesi sonora.
- Corretti costo degli avanzamenti, reazioni ai colpi, crescita degli organi e geometria alle estremità.
- Aggiunti diagnostica video e audio, icona procedurale, suite XCTest e script di verifica.
- Aggiunto il replay della partita automatica con HUD diagnostico e audio.
