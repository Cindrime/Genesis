# Stato di ripresa · Genesis

**Versione di lavoro** 0.2.0 Living Abyss. Repository pubblica Cindrime/Genesis, ramo `feature/living-abyss`. Riprendere dal ramo pubblicato, senza reinizializzare il progetto. Il ramo principale è rimasto al commit 15c021f. Nessuna firma, distribuzione o pubblicazione di build.

## Ultimo ciclo

1. Costruite superfici anatomiche deformabili, comportamento ereditario, incontri in profondità, nuove specializzazioni e combattimento caricato. Integrati HUD, laboratorio, diario, fotografia, colonna sonora e profili termici.
2. Compilato con Xcode 16.4. La prima prova nel simulatore di iPhone 14 Pro Max ha rivelato che un predatore poteva coprire il nuovo nato. In 80 aperture su 128 la salute dopo sei secondi era inferiore al massimo.
3. Protetta per un massimo di dieci secondi la scia iniziale. Ripetendo le stesse 128 aperture la salute era piena e la prima mutazione acquistabile in tutte. La seconda sessione nativa, 3e4e84b, ha acquisito sei schermate e il [video della trasformazione](Media/Simulator/FirstMolt.mp4). Verificata la rilettura della partita in pausa.
4. Registrati 27 ritorni alla Culla in 36 tentativi. I 26 sopravvissuti fino al decimo minuto hanno acquisito tutti gli organi. Il confronto continuo con 1.214 ripristini dopo il traguardo non ha rilevato divergenze. Le cinque tabelle prodotte da Tools/regression.sh sono risultate identiche alla prima esecuzione separata su Linux.
5. Introdotta in 178d688 l’impronta del primo organo per differenziare le forme a sedici gradi. Corretto il superamento del limite geometrico delle antenne. Verificati 59 test in Debug e Release su Linux e macOS e compilazione Release senza firma. Controllata la [tavola diagnostica](Media/Impronte.png).
6. In 3972201 aggiunto uno sfondo scuro sotto quota, temperatura e pressione per evitare interferenze con i predatori luminosi. Confermati 59/59 test per configurazione e build senza firma in [Xcode 16.4](https://github.com/Cindrime/Genesis/actions/runs/50724455213). Aggiornata la documentazione e raccolte le evidenze in [TEST_RESULTS.md](TEST_RESULTS.md).

## Prossimo intervento

Ampliare il controllo in simulatore con una partita ripristinata a profondità elevata per osservare titani, HUD e sedicesima mutazione. Separare le prove di inquadratura con stato predisposto dalla registrazione della progressione naturale. Controllare anche la leggibilità con testo ingrandito e l'ordine di composizione delle superfici. Ripetere Tools/check.sh e Tools/regression.sh per ogni variazione sostanziale del nucleo.

## Problemi aperti

La protezione iniziale è stata misurata su una traiettoria. La corazza è ancora dominante per il giocatore automatico. Le statistiche convergono a sedici gradi anche se la sagoma cambia. Il contatto fra le appendici e la preda è approssimato. L'ecosistema segue un unico piano di nuoto alla quota corrente. La cattura nativa precede le impronte e l'ultima modifica di contrasto.

Il computer locale è Linux. Il workflow pubblico offre Xcode e simulatore. Mancano un iPhone 14 Pro Max fisico collegato e la convalida su hardware con Instruments. Restano da misurare fluidità effettiva, memoria, energia, temperatura, gesture simultanee, aptica, audio e continuità dopo chiusura del processo. Nessuna versione da 1.0 a 2.0 è convalidata. Le tappe e i criteri di verifica sono in [ROADMAP.md](ROADMAP.md).
