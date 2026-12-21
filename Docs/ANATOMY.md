# Anatomia e cinematica

Il profilo di ogni tessuto viene calcolato una volta in coordinate locali. Il mantello, gli organi interni, gli occhi e le appendici usano sezioni diverse. I dettagli più piccoli hanno meno anelli. Le pinne del secondo grado si distinguono per apertura e spessore in base alla scelta tra Vela e Getto.

La posa applica una deformazione comune lungo la colonna, poi il gesto locale di ogni tessuto. Le branchie si aprono progressivamente, il cuore si contrae anche a riposo e l'ingestione propaga una dilatazione lungo il tubo digerente. L'attacco apre le mandibole e chiude le estremità dei tentacoli verso la linea mediana. La presa meccanica dipende dalla simulazione. La posa non risolve il contatto fra ogni vertice e il corpo della preda.

Le catene flessibili seguono le curve bersaglio con molle a smorzamento critico. Il vincolo di lunghezza viene proiettato a partire dalla radice. Dopo una pausa superiore a 120 ms o durante la muta, la catena riparte dalla curva bersaglio. Le sezioni sono orientate lungo le tangenti deformate e le normali sono ricostruite dalle differenze centrali. La lesione laterale accorcia le pinne sinistre, incide il mantello e si ritira durante la guarigione. Restano superfici sovrapposte alle radici, da esaminare nelle pose estreme.

La prima coordinata UV combina l'indice intero di pigmento con una frazione fra 0 e 0,38 legata alla posizione lungo l'anello. La seconda segue la lunghezza dell'organo. Lagoon.metal usa queste coordinate per una rete vascolare ancorata alla membrana e per le pulsazioni di luce. Il rasterizzatore diagnostico Swift utilizza solo l'indice intero. La composizione trasparente e la leggibilità degli organi interni richiedono una verifica con RealityKit.

Per il controllo mirato eseguire `swift test --filter AnatomicalMotion`. I test controllano le normali nei due livelli di dettaglio, le due specializzazioni delle pinne, le lesioni, il ritardo dei tentacoli, la contrazione cardiaca e la propagazione della dilatazione digestiva. I limiti dei vertici sono controlli di complessità e non misurano il frame rate.

## Controllo delle impronte

Gli otto assetti usano la stessa anatomia a sedici gradi con pinne a Getto per isolare l'effetto del primo organo. L'atlante è una proiezione diagnostica opaca su CPU. Gli shader Apple aggiungono trasparenze e riflessi.

```sh
swiftc -O -whole-module-optimization Core/*.swift Tools/Inspect/main.swift -o /tmp/genesis-inspect
/tmp/genesis-inspect --lineage | ffmpeg -f rawvideo -pix_fmt rgb24 -s 1280x680 -i - -frames:v 1 Impronte.png
```

La matrice di Tools/Morphology analizza le anatomie di base, inclusa la variante finale priva di cronologia. LineageTests controlla separatamente le corone al sedicesimo grado con entrambe le alternative di pinne.

## Presa dei tentacoli

Grasp trasforma il centro della preda nello spazio locale del cacciatore. Il mantello è approssimato da un’ellisse orientata, con semiassi 0,43 e 0,69 moltiplicati per la taglia. La quota relativa segue le oscillazioni dei due animali. La punta di ciascun braccio cerca un punto diverso sull’ellisse. Una curva quadratica mantiene l’innesto sulla spalla e porta il braccio attorno al fianco durante la presa posteriore.

La tensione aumenta in 85 ms, resta massima per 120 ms e si riduce nei 75 ms finali. Oltre 2,5 volte la taglia si attenua fino a zero a tre volte la taglia. La deformazione conserva la topologia. Le collisioni fra tutte le superfici restano da verificare. Il [confronto rallentato](../Media/Depth/Grasp.mp4) mostra il medesimo attacco con e senza aggancio, in tre direzioni.

## Verifica delle transizioni

[Tools/Molts](../Tools/Molts/main.swift) genera i 47.385 passaggi fra le 8.748 anatomie base. Per ogni passaggio rimuove una copia di ciascun tessuto preesistente dal nuovo insieme, controlla che non vi siano perdite e confronta l’elenco residuo con il criterio di germinazione del renderer. La [tabella per grado](molts.csv) esclude dal conteggio degli innesti le corone opzionali, che dipendono dalla cronologia.

Il secondo controllo include anche le corone. Per ciascuno dei 111 innesti distinti, a due livelli di dettaglio, confronta 97 istanti della muta da 0 a 1,6 secondi con lo stesso tessuto adulto animato nella stessa posa. Verifica coincidenza della radice, dimensione del germoglio, posizioni finite, normali unitarie e completamento della crescita dall’80% del tempo. Le 21.534 pose isolate sono separate dalla matrice degli organismi interi.

Il comando `Tools/Inspect/record.sh` riproduce sia la presa sia la germinazione delle corone. In quest’ultima prova tutte le stirpi partono da quindici gradi e completano la rigenerazione. Le ali, le placche e le altre strutture crescono secondo l’ordine delle scelte.

## Muta e orientamento · 0.4

Il volume globale cresce gradualmente nei passaggi di fase ai gradi 1, 5 e 9. L’interpolazione usa la taglia associata al grado precedente e quella corrente. Ogni innesto conserva la propria crescita a partire dalla radice. Il cursore del laboratorio copre il tratto da zero all’80% del tempo della muta, dove termina lo sviluppo geometrico. Alle estremità mostra l’anatomia originale o quella finale a riposo.

La rotazione parte dall’angolo scelto nel laboratorio. Una curva cubica porta il corpo verso la direzione di nuoto includendo una rivoluzione e la correzione angolare più corta. L’oscillazione naturale si attenua durante la rotazione. Il calcolo dell’angolo dipende dall’avanzamento della muta, senza accumulare errori a ogni fotogramma.
