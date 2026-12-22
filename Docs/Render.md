# La colonna d’acqua

Il renderer mantiene l’origine locale sul piano di nuoto. Il fondale fisico sta quattro unità sotto al giocatore. La profondità della simulazione cambia flora, tinta, assorbimento e distanza visibile. La camera segue l’eroe, anticipa la direzione di nuoto e allarga l’inquadratura in presenza di un titano. In modalità foto il tempo della simulazione e la posa dei corpi si fermano. Il trascinamento determina l’orbita e l’ingrandimento è limitato a 0,6–2×. Il tempo dei materiali Metal continua a scorrere.

## Geometrie e materiali

- Le colonie, la crisalide e le sagome giganti usano griglie parametriche in Core/Seascape.swift. Due differenze finite in coordinate locali determinano le normali. Gli shader in App/Abyssal.metal deformano i vertici in base all’altezza o alla posizione lungo il corpo.
- La crisalide avvolge la creatura con undici foglie elicoidali. A metà trasformazione le estremità si aprono e le particelle si allontanano dal nucleo. Durante il cambio di anatomia le nuove parti germogliano alla radice.
- Le colonie usano una risorsa condivisa per bioma. In profondità il profilo cambia dai calici ai camini, agli steli filiformi, fino alle coppe. Vengono disabilitate le colonie lontane.
- Il Leviatano ha nove piastre successive e mandibole ricurve. La Madre delle Spore ha una campana ondulata con diciotto filamenti. Il Divoratore è un imbuto a tredici lame. L’Antico porta ventuno cuspidi su un mantello frastagliato. La posizione segue il percorso del simulatore e la tinta varia durante l'impulso. Un anello avverte del pericolo attorno ai titani ostili.
- App/Plume.swift raggruppa i punti luminosi in tre buffer LowLevelMesh riutilizzati, dedicati rispettivamente al particolato, alle risorse e alle reazioni. In modalità ridotta il numero di punti in sospensione scende da 132 a 42, quello della muta da 146 a 66. La scia campiona le posizioni reali del giocatore a circa 30 Hz, con una coda di 18 punti. Il livello di dettaglio delle altre creature usa due soglie distinte in avvicinamento e allontanamento.

## Verifiche

`swift test --filter SeascapeTests` controlla indici, dimensioni, normali, chiusura numerica del dominio UV, assenza di facce degeneri, profili distinti, dimensioni della scia e salto di posizione. Il controllo riguarda la geometria generata sulla CPU prima dei modificatori Metal.

Su iPhone occorre eseguire una discesa in tutti i biomi, controllare la transizione tra profili di dettaglio, l'occlusione del giocatore durante la muta e la corrispondenza tra bordo di pericolo e raggio reale. Provare le estremità dello zoom e la rotazione in modalità foto. Verificare anche la compilazione dei materiali personalizzati, l’ordinamento delle superfici trasparenti, il primo ingresso nei biomi e il costo dei caricamenti dei buffer con Metal System Trace. Non sono disponibili misure di prestazione su dispositivo.

## Segnali e trasformazione

Il piano del bordo d’attacco è largo 2,5 unità prima della scala e lo shader traccia il bordo a distanza 0,4 dal centro UV. Il prodotto coincide con il raggio usato dalla simulazione. La profondità apparente del titano varia indipendentemente dal segnale. La campana si contrae, il corpo del Leviatano ondeggia, le lame del Divoratore si torcono e il mantello dell’Antico pulsa.

Durante la muta il materiale halo riceve un valore negativo per lasciare il centro dell’onda trasparente. Il laboratorio allontana la camera quando la corona è completa. Il controllo finale comprende una ripresa con testo ingrandito.

Nelle prime due acquisizioni della sedicesima muta il corpo risultava invisibile. In ef4d129 la pelle durante la muta usa il passaggio opaco prima delle foglie trasparenti. Il bagliore è ridotto per conservare i colori locali. La trasparenza della pelle torna appena si esce dalla muta. Confrontare in particolare i passaggi tra nuoto e muta, dove il cambio di materiale può essere visibile.

## Ritorno al nuoto · 0.4

Nella coda della muta la fotocamera riporta l’inclinazione verso la visuale di nuoto. Al 90% della trasformazione vengono disabilitati i petali e l’onda. Nella candidata 4607b38 lo stesso materiale trasparente rimane legato alla geometria dall’inizio alla fine. In UV1.x i valori compresi tra 2 e 3 rappresentano l’avanzamento della crescita. Lo shader rende la pelle piena fino al 90% della muta e riporta l’opacità a quella dei singoli tessuti negli ultimi 160 ms. L’intensità del lampo segue una sinusoide continua. L’anteprima parziale nel laboratorio mostra i nuovi tessuti senza petali. Il menu con una muta in sospeso usa la progressione registrata e mantiene la crisalide per la parte della crescita in cui è ancora presente.

## Luce della creatura · candidata 1.0

Nel menu FirstLightProbe attende il primo riscontro di una massa luminosa nel campo del protagonista. La verifica impiega la sola scena 3D, senza titoli o pulsanti. Durante una partita il meccanismo rimane inattivo.

Il materiale per la pelle viene conservato per pigmento. La variazione di luminosità accompagna la posa in UV1.x. In memoria il segnale condivide il passo di 48 byte dei vertici, occupando gli otto byte di allineamento dopo UV0. La posizione, la normale e UV0 restano ai rispettivi offset di 0, 16 e 32 byte. Lungo una stessa animazione cambiano i vertici. I petali si disattivano senza cambiare il materiale della pelle.

PoseLightTests controlla il layout e l’impulso per ogni vertice nei due livelli di dettaglio. Il confronto storico di PoseCheck continua a misurare soltanto geometria e UV0. Il risultato visivo richiede verifica della composizione del materiale e del movimento nel simulatore e su iPhone.

## Consegna della posa a RealityKit

In b265850 l’organismo del giocatore usa una scrittura diretta nella mesh alla ricostruzione e durante la muta, incluso il primo aggiornamento di uscita dalla muta. Gli aggiornamenti ordinari conservano il trasferimento con blit. Nel gruppo di disegno della muta, il corpo precede la crisalide e l’anello. La profondità viene registrata dopo il gruppo. Questo intervento segue l’ispezione del [fotogramma 161 della prima traversata](../Media/Awakening/RealityKit/README.md). La luce dell’emersione segue il tempo del mondo e mantiene il colore fra una posa e la successiva anche su un simulatore lento.

In 339b53f un solo comando Metal per aggiornamento raccoglie le copie di pelle, plancton, semi e scie. La destinazione proviene da `LowLevelMesh.replace(bufferIndex:using:)` per collegare la lettura di RealityKit alla fine del comando. Ogni superficie ha dimensioni fisse per la sua vita. Una mutazione con topologia diversa crea una superficie nuova. Gli indici si caricano solo alla creazione.

Ogni superficie riusa fino a tre sorgenti in memoria condivisa, soltanto dopo il completamento o il fallimento del comando precedente. Se tutte e tre sono occupate, Metal trattiene una copia temporanea fino alla fine del trasferimento. In assenza di memoria per la sorgente o di un encoder rimane disponibile il trasferimento CPU. I dati della simulazione non dipendono da questa scelta.

In Instruments misurare anche il costo delle copie e il picco di memoria nelle transizioni con più organismi vicini. Le tabelle storiche sulla memoria delle pose non includono queste nuove sorgenti Metal.
