# Ecologia e discendenza

Dalla versione 1.5, [Rete trofica](FOOD_WEB.md) aggiorna i tempi di ripopolamento, i legami tra specie e le risposte adattative della versione 0.5 descritta qui sotto.

Il numero di posti nell'habitat rimane fisso per limitare il carico di simulazione. Dopo una morte, quando il corpo scompare e il punto di rientro è lontano dal giocatore, nasce un discendente della stessa specie. In assenza di un genitore idoneo arriva un nuovo fondatore. Una specie può quindi perdere una stirpe locale, mentre il relativo archetipo rimane presente.

## Comportamento

Ogni fondatore riceve audacia e curiosità. L'audacia modifica il raggio di fuga e quello di caccia. La curiosità governa la traiettoria esplorativa. La visibilità dell'habitat, i sensori e il mimetismo agiscono sulla distanza di avvistamento. Le prede ricordano l'ultimo luogo dell'aggressione per 1,2–2,8 secondi anche se il responsabile si allontana. L'assalitore resta aggressivo. I guardiani rientrano nel loro territorio quando si allontanano di oltre quattro unità.

Il nuoto consuma energia. Sotto 38 punti, i predatori non impegnati in un combattimento ravvicinato possono lasciare la caccia per nutrirsi. Sotto 15 rallentano. A zero perdono salute. L'energia consumata influenza anche la probabilità di lasciare discendenti.

## Selezione e contromisure

Sono idonei gli individui vivi della stessa specie con almeno cinque secondi di età e trenta punti energia. Il punteggio combina salute relativa (45%), riserva energetica (35%) e maturità (20%). Al punteggio si aggiungono 0,22 diviso per il numero di parenti vivi della specie, incluso il candidato, e 0,03 per grado acquisito del tratto favorito dall’habitat. Contano anche i parenti troppo giovani per riprodursi. A parità di punteggio vince il primo candidato nell’ordine della simulazione. Il vincitore spende dodici punti energia. Il nuovo organismo conserva la stirpe, eredita il DNA e può variare il temperamento. Le memorie di pericolo si azzerano.

Gli attacchi del giocatore aumentano due indicatori separati che si attenuano con il tempo. Se il giocatore usa ripetutamente scariche, i nuovi nati hanno maggiori probabilità di acquisire un carapace isolante. Ogni grado di isolamento riduce del 35% la componente elettrica del danno e riduce la velocità. Le altre aggressioni favoriscono pinne o mimetismo. Quando le pinne sono al massimo, la risposta all’inseguimento può sviluppare il mimetismo e viceversa. Se le pressioni di caccia non determinano il tratto, il discendente ha il 12% di probabilità di sviluppare l’organo locale quando c’è spazio per un altro grado di quell’organo. Se questo tentativo non si applica o fallisce, resta il 25% di probabilità di estrarre una variazione spontanea fra quattro organi, compresi quelli già al massimo. La selezione è circoscritta a due gradi aggiuntivi per specie e non può rimuovere i tratti di base.

## Riproducibilità

Lo stato della fauna, la pressione di gioco, la memoria dei singoli e il generatore delle variazioni vengono salvati insieme al mondo. Le partite prive dei campi opzionali acquisiscono i temperamenti al primo aggiornamento. Il generatore delle variazioni è separato da quello che determina le posizioni. Le scelte degli organismi cambiano comunque quali risorse vengono consumate e quando.

Le prove automatiche si eseguono dalla radice con `swift test --filter EcologyTests`.

## Ambienti e mutazioni

| Ambiente | Vantaggio locale | Conseguenza |
|---|---|---|
| Culla Primordiale | Nessun tratto preferito | Restano attive la competizione tra parenti e le risposte agli attacchi |
| Foresta Sinaptica | Mimetismo | Distanza di rilevamento ridotta |
| Fosse Cremisi | Carapace | Minore danno subito |
| Abisso Silente | Sensori | Caccia a distanze maggiori anche con poca luce |
| Santuario dei Titani | Pinne | Più velocità e agilità |

Il cambiamento di quota mantiene la comunità in vita. La selezione usa la quota al momento della nascita. I posti disponibili restano 32 e i fondatori immigrati partono dal DNA della specie. Un carapace acquisito nelle Fosse può assorbire danni senza avere l’isolamento specifico che si sviluppa dopo le scariche.

La deriva silenziosa impedisce a una preda di fuggire solo perché sei vicino e a un predatore di sceglierti come bersaglio. Entrambi possono avvertirti entro l’82% della somma delle taglie. La memoria di un’aggressione resta attiva fino alla sua scadenza. La soglia è radiale.

Per ripetere i test mirati usare anche `swift test --filter SelectionTests` e `swift test --filter CensusTests`.

## Distanza tra organismi

La simulazione separa i mantelli in base alla sagoma e alla taglia. Code e pinne flessibili possono ancora sovrapporsi. Un organismo respinto cambia traiettoria e può perdere il cibo a favore di un altro. Le scariche dell’Assalitore possono mancare la preda e colpire un altro bersaglio valido. Questo modifica anche le linee che sopravvivono nelle generazioni seguenti. I censimenti archiviati della 0.5 restano riferiti al codice della 0.5.
