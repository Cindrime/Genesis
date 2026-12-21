# Stato di ripresa · Genesis

**Versione di lavoro** 0.4.0 Living Abyss, build 4. Repository pubblica Cindrime/Genesis, ramo `feature/living-abyss`. Riprendere da questo ramo senza reinizializzare il progetto. Il ramo principale resta a 15c021f. Nessuna firma o distribuzione.

## Ultimo ciclo · Metamorfosi

1. In 1b93b57 isolata l’anteprima dal salvataggio e dalla spesa. Verificati 72 test per configurazione su Linux. Le sei tabelle di regressione coincidono con la 0.3.
2. In 71d420f aggiunto il cursore per osservare la crescita nel laboratorio. Rivisti l’orientamento della creatura, il cambio di trasparenza e la ripresa della muta dal menu. Al termine viene salvata la forma adulta.
3. In 366a60a preparati due percorsi controllati per filmare Getto e Vela nel simulatore e ripetere la chiusura del processo durante una muta finale.
4. In 6e58120 misurate le due specializzazioni con le stesse condizioni su 24 direzioni. Getto avanza di più nello scatto in tutte le direzioni. Vela raggiunge la soglia di virata in otto passi contro dodici. [Risultati e limiti](TEST_RESULTS.md).
5. Xcode 16.4 ha compilato la revisione 366a60a per iOS senza firma e per simulatore. Su macOS sono passati tutti i 72 test per configurazione. In 4674063 archiviati i [due filmati e le undici schermate](Media/Metamorphosis/README.md). Il riavvio ha conservato la crisalide al 25%. Il controllo automatico distingue il nuovo menu dalla forma adulta anticipata nella 0.3. Verificati anche la riproduzione nel lettore mobile emulato e gli 85 punti del confronto interattivo.

## Prossimo intervento

Per la 0.5 confrontare la selezione delle popolazioni in habitat differenti e misurare la diversità delle stirpi. Controllare anche la risposta dei predatori a una preda in deriva silenziosa e l’effetto dell’isolamento sulle nascite. Conservare i dati iniziali per il confronto e ripetere Tools/check.sh e Tools/regression.sh.

## Problemi aperti

L’aggancio usa un’ellisse per il mantello. Mancano collisioni esatte tra appendici. La corazza prevale nelle prove automatiche e le statistiche convergono al sedicesimo grado. Gli animali condividono un piano di nuoto alla quota corrente. La protezione iniziale è stata misurata su un solo percorso.

Il computer locale è Linux. Il workflow pubblico offre Xcode e simulatore. Manca un iPhone 14 Pro Max fisico collegato. Restano da misurare fluidità effettiva, memoria, energia, temperatura, gesture simultanee, aptica, audio e continuità sul dispositivo. Nessuna versione da 1.0 a 2.0 è convalidata. I criteri sono in [ROADMAP.md](ROADMAP.md).

## Archivio 0.3 · Profondità

1. In 42d805b e 373244a aggiunti i segnali di pericolo, la previsione del moto, la sfumatura del fondale e le pose riproducibili dei quattro colossi. La prima prova nativa ha rivelato un’onda che copriva la creatura, il velo sotto il suggerimento e la selezione delle pinne per tutte le corone.
2. In 34c919c realizzata la presa orientata. Una prima curva attraversava il corpo nelle prese posteriori. Corrette le traiettorie attorno ai fianchi. Verificati 66 test per configurazione in Debug e Release su Linux e macOS, compilazione iOS senza firma e regressione completa del nucleo.
3. In 3bf4f30 modificati il materiale dell’onda, l’inquadratura e la selezione del primo organo nel laboratorio. Aggiunto un controllo con testo ingrandito sul simulatore di iPhone 14 Pro Max.
4. In fcb101e aggiunto il controllo di tutti i 47.385 passaggi fra anatomie base e dei 111 innesti distinti, incluse le corone. Esiti e differenze delle partite salvate in [TEST_RESULTS.md](TEST_RESULTS.md).
5. In a0025cd registrata la [crescita simultanea](Media/Depth/Crowns.mp4). Nella seconda acquisizione del simulatore, i pulsanti sono corretti e leggibili anche con testo ingrandito, ma il corpo scompare nella crisalide.
6. In ef4d129 anticipato il disegno del corpo durante la muta. Ricostruiti gli innesti dalla cronologia. Verificati 68 test per configurazione su Linux e macOS e build iOS senza firma. Il simulatore ha chiuso il processo dopo aver salvato al 26% della muta. Dopo il riavvio la crescita riprende e il corpo resta visibile nei punti di controllo. [Galleria](Media/Depth/README.md). Ripetuta la regressione completa, con sei tabelle identiche.
7. Aggiunti il controllo delle immagini con casi negativi e i costi della logica Swift, misurati esclusivamente su Linux. I risultati sono in [TEST_RESULTS.md](TEST_RESULTS.md).

## Ciclo precedente · Culla e impronte

1. Costruite superfici anatomiche deformabili, comportamento ereditario, incontri in profondità, nuove specializzazioni e combattimento caricato. Integrati HUD, laboratorio, diario, fotografia, colonna sonora e profili termici.
2. Compilato con Xcode 16.4. La prima prova nel simulatore di iPhone 14 Pro Max ha rivelato che un predatore poteva coprire il nuovo nato. In 80 aperture su 128 la salute dopo sei secondi era inferiore al massimo.
3. Protetta per un massimo di dieci secondi la scia iniziale. Ripetendo le stesse 128 aperture la salute era piena e la prima mutazione acquistabile in tutte. La seconda sessione nativa, 3e4e84b, ha acquisito sei schermate e il [video della trasformazione](Media/Simulator/FirstMolt.mp4). Verificata la rilettura della partita in pausa.
4. Registrati 27 ritorni alla Culla in 36 tentativi. I 26 sopravvissuti fino al decimo minuto hanno acquisito tutti gli organi. Il confronto continuo con 1.214 ripristini dopo il traguardo non ha rilevato divergenze. Le cinque tabelle prodotte da Tools/regression.sh sono risultate identiche alla prima esecuzione separata su Linux.
5. Introdotta in 178d688 l’impronta del primo organo per differenziare le forme a sedici gradi. Corretto il superamento del limite geometrico delle antenne. Verificati 59 test in Debug e Release su Linux e macOS e compilazione Release senza firma. Controllata la [tavola diagnostica](Media/Impronte.png).
6. In 3972201 aggiunto uno sfondo scuro sotto quota, temperatura e pressione per evitare interferenze con i predatori luminosi. Confermati 59/59 test per configurazione e build senza firma in [Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50724455213). Aggiornata la documentazione e raccolte le evidenze in [TEST_RESULTS.md](TEST_RESULTS.md).
