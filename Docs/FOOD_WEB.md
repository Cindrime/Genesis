# 1.5 · Rete trofica

In pausa apri **Atlante**. Tocca una popolazione per leggere la sua dieta, l’ultima perdita e i segnali ereditari. Ogni barra conta i vivi rispetto ai posti di quella specie. Le righe più urgenti appaiono per prime. Una breve notifica durante il nuoto segnala migrazioni e nuove difese quando non ci sono avvisi urgenti.

## Come intervenire

- Scarseggiano i semi se Filtratori e Frecce hanno pochi nemici. Risparmia i Cacciatori e i Sifoni o riduci la pressione sui semi catturando qualche erbivoro.
- Quando calano gli erbivori ogni seme rende più energia. I predatori rimasti senza le loro prede preferite consumano più energia e cercano cibo prima. Anche i semi possono diventare zone di caccia.
- Se sparisce una specie, attendi il ritorno e risparmia il primo migrante. Gli arrivi sono distanziati e avvengono lontano dal giocatore. La previsione nell’Atlante è in secondi di simulazione.
- Le percentuali misurano la pressione recente dei tuoi attacchi sulla specie colpita. I conteggi di isolamento e schivata riguardano i portatori vivi. Un carapace acquisito altrove può essere privo d’isolamento.

| Tattica dominante | Risposta della discendenza | Come adattarsi |
|---|---|---|
| Scarica | Isolamento, meno danni elettrici e stordimento, velocità ridotta | Colpisci con il danno fisico |
| Affondo caricato almeno al 65% | Pinne e schivata laterale durante la carica | Correggi la mira dopo la finta |
| Morso | Pinne o mimetismo | Anticipa la curva o sviluppa sensori |

## Simulazione

Il Cacciatore privilegia il Filtratore, il Sifone la Freccia, il Guardiano il Cacciatore e l’Assalitore il Guardiano. A parità di visibilità la distanza della preda preferita pesa il 68%. Gli altri bersagli rimangono validi. Per una frazione mancante `f` di prede preferite, il consumo del predatore cresce di `1,6 × f` al secondo e la soglia di fame passa da 38 a `38 + 18 × f`. La fame non ferma una cattura già ravvicinata.

Una cattura diretta o un contrattacco del giocatore apre una finestra di nove secondi prima del primo ricambio. Le perdite naturali isolate restano rapide. Ogni primo arrivo può richiedere fino a cinque secondi aggiuntivi per scarsità di prede. La scomparsa locale comporta invece diciotto secondi di pausa. Segue un fondatore senza antenati locali e poi un arrivo ogni tre–otto secondi fino al ripristino. La morte conserva il suo secondo di animazione, poi il posto resta invisibile. Il rientro sicuro oltre sette unità dal giocatore può ritardare la previsione.

Ogni quarto di secondo matura o si assopisce al massimo un seme. Ogni coppia erbivoro–predatore sottrae al massimo il 18% dei posti, in proporzione alla frazione di erbivori presenti e di predatori assenti. Quattro posti germinali e i semi entro cinque unità dal giocatore sono protetti dall’assopimento. Le due specie erbivore mancanti possono aggiungere fino a otto punti energetici per seme. La guida, il sonar, i Titani, la raccolta, l’IA e il rendering usano la stessa porzione attiva. Le posizioni dormienti continuano a seguire le correnti.

Ogni vittima di un colpo diretto registra la tecnica, dando priorità all’affondo carico. Un arco secondario conta come scarica. Le pressioni competono e calano di 0,014 al secondo. Sopra 0,35 la tecnica dominante può orientare il nuovo tratto. Da 0,75 l’orientamento è certo per un discendente con genitore idoneo. La selezione favorisce moderatamente i genitori che già resistono a quella tecnica. Restano il limite di due gradi aggiuntivi e le difese innate. L’isolamento assorbe il 35% della componente elettrica e della durata dello stordimento per grado, fino al 70%. La schivata richiede pinne, almeno 20 energia, una carica visibile nel settore di minaccia e libertà di movimento. Costa sei energia e si ricarica in 1,8 secondi.

## Interfacce e verifiche

- `Ecology.web` è opzionale nei salvataggi precedenti. Il primo evento crea un censimento dei posti. Gli indicatori globali rimangono leggibili. La nuova pressione è distinta per specie.
- `ecology?.web?[.dart]` restituisce un `SpeciesStock` con presenze, capienza, perdite, catture dirette, arrivi, scomparse, tempo di rientro e pressioni. Un cambio completo di comunità deve trasferire insieme la relativa ecologia, i residenti e le posizioni del cibo.
- `World.activeFood` mantiene gli indici dell’array originale. `World.seedEnergy` include il profilo genetico del giocatore. `World.foodWebSurvey` calcola il dettaglio su richiesta in pausa.
- `swift test --filter FoodWebTests` esercita colpi reali, selezione, metabolismo, ricambio, scarsità, guida ai semi e continuità del salvataggio.
- In DEBUG sul simulatore, `--chapter-15` prepara dieci scene deterministiche. `webHunt` controlla la scelta della preda. `webCollapse`, `webScarcity`, `webReturn` e `webBloom` controllano perdita, risorse e immigrazione. `webPulse`, `webShell`, `webLunge`, `webSlide` e `webBite` confrontano selezione e difese. I confronti ravvicinati riposizionano la prima generazione e il genitore. Il banco di prova ripristina il recupero fra i morsi. La verifica del modello Swift non certifica la resa di RealityKit.
