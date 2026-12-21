# Ecologia e discendenza

Il numero di posti nell'habitat rimane fisso per limitare il carico di simulazione. Dopo una morte, quando il corpo scompare e il punto di rientro è lontano dal giocatore, nasce un discendente della stessa specie. In assenza di un genitore idoneo arriva un nuovo fondatore. Una specie può quindi perdere una stirpe locale, mentre il relativo archetipo rimane presente.

## Comportamento

Ogni fondatore riceve audacia e curiosità. L'audacia modifica il raggio di fuga e quello di caccia. La curiosità governa la traiettoria esplorativa. La visibilità dell'habitat, i sensori e il mimetismo agiscono sulla distanza di avvistamento. Le prede ricordano l'ultimo luogo dell'aggressione per 1,2–2,8 secondi anche se il responsabile si allontana. L'assalitore resta aggressivo. I guardiani rientrano nel loro territorio quando si allontanano di oltre quattro unità.

Il nuoto consuma energia. Sotto 38 punti, i predatori non impegnati in un combattimento ravvicinato possono lasciare la caccia per nutrirsi. Sotto 15 rallentano. A zero perdono salute. L'energia consumata influenza anche la probabilità di lasciare discendenti.

## Selezione e contromisure

Sono idonei gli individui vivi della stessa specie con almeno cinque secondi di età e trenta punti energia. Il punteggio combina salute relativa (45%), riserva energetica (35%) e maturità (20%). L'individuo con il punteggio maggiore spende dodici punti energia. Il nuovo organismo conserva la stirpe, eredita il DNA e può variare il temperamento. Le memorie di pericolo si azzerano.

Gli attacchi del giocatore aumentano due indicatori separati che si attenuano con il tempo. Se il giocatore usa ripetutamente scariche, i nuovi nati hanno maggiori probabilità di acquisire un carapace isolante. Ogni grado di isolamento riduce del 35% la componente elettrica del danno e riduce la velocità. Le altre aggressioni favoriscono pinne o mimetismo. Indipendentemente da questi indicatori, esistono anche variazioni spontanee. La selezione è circoscritta a due gradi aggiuntivi per specie e non può rimuovere i tratti di base.

## Riproducibilità

Lo stato della fauna, la pressione di gioco, la memoria dei singoli e il generatore delle variazioni vengono salvati insieme al mondo. Le partite prive dei campi opzionali acquisiscono i temperamenti al primo aggiornamento. Il generatore delle variazioni è separato da quello che determina le posizioni. Le scelte degli organismi cambiano comunque quali risorse vengono consumate e quando.

Le prove automatiche si eseguono dalla radice con `swift test --filter EcologyTests`.
