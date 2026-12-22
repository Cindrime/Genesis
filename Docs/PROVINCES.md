# Le quattro colonie

Apri **Pausa → Zone**. La mappa mostra la tua posizione in bianco, le sorgenti in arancio e il numero di esemplari endemici in ogni territorio. Seleziona un territorio sotto la carta per vedere la rotta, le visite, il bilancio delle nascite e la causa dell'ultima perdita in caso di estinzione.

| Territorio | Centro X, Z | Varietà locale | Tratto ereditario |
| --- | --- | --- | --- |
| Ambra | 4, 14 | Filtratore aureo | Sensori |
| Iride | −15, −1 | Freccia velata | Mimetismo |
| Cobalto | 6, −14 | Cacciatore blu | Carapace |
| Aurora | 15, −4 | Guardiano alato | Pinne |

Le colonie occupano colonne d'acqua di raggio 4,3. L'immersione in altri biomi mantiene la stessa comunità. La rosetta luminosa sul fondale fiorisce quando il passaggio delle lanterne e il tempo di riposo ripristinano la riserva. All'interno di una fioritura ogni animale riceve 1,85 unità di energia al secondo prima dei costi ordinari. Le tempeste di spore e le morti consumano la riserva. Una rosetta sbiancata vira all'arancio e assorbe 0,95 unità al secondo. Ad Ambra i filtratori si confondono tra gli stami e sfuggono ai predatori selvatici finché la rosetta è sana. Durante lo sbiancamento diventano prede facili. Un residente nella propria colonia riceve anche 1,1 unità al secondo.

Ogni territorio inizia con due fondatori. Il loro colore, l'organo caratteristico e il ritorno verso il nido distinguono la forma endemica dall'archetipo comune. Un superstite maturo può generare un erede dopo il periodo di attesa della rete alimentare se ha almeno 30 unità di energia e ti trovi a più di sette unità dal sito di nascita. Il tratto locale occupa uno dei due spazi di adattamento. La discendenza conserva la possibilità di adattarsi alla caccia.

Alla morte dell'ultimo residente la rosetta lascia solo un'impronta minerale. La varietà locale è perduta per quella partita. Il ritorno di migranti della stessa specie non ripristina il ceppo. La successione tramite uovo conserva il registro del territorio. Una partita nuova apre un registro nuovo.

## Dati e verifiche

I campi opzionali `World.regions` e `Animal.province` conservano stato, cause, riserva e parentela locale nel formato di archivio esistente. Su un mondo precedente già in corso i fondatori ricevono una casa e tornano nuotando senza essere teletrasportati. Il censimento non richiede altri numeri casuali. Il ripristino controlla la corrispondenza tra residenti e registro, specie, organi, nidi, età delle voci e soglie di stato.

Eseguire `swift test --filter ProvinceTests`. In Debug sul simulatore, `--chapter-18` prepara la fioritura di Ambra, lo sbiancamento dopo una tempesta, un attacco elettrico e la pagina Zone dopo il ripristino. Le condizioni sono riproducibili. Il banco di prova fa avanzare il campo nutritivo mantenendo fermi i nuotatori prima dell'attacco. Le prove Swift sul modulo di simulazione non convalidano shader o fotogrammi.
