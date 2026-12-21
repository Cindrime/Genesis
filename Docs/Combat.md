# Combattimento e specializzazioni

Il morso automatico prende il bersaglio più vicino. La carica raggiunge il massimo in 0,82 secondi, riduce la spinta al 58% e usa la direzione del joystick al rilascio, oppure quella della testa se il disco è a riposo. Il cono di attacco ha semiapertura di circa 61°. A carica completa l'affondo aggiunge 0,94 di portata, aumenta la componente fisica del danno del 110%, consuma 8 energia aggiuntiva e prolunga il recupero a 0,83 s. Senza energia sufficiente il colpo non parte. Lo scatto protegge per i primi 160 ms dal danno con impulso. Pressione e calore rimangono attivi.

## Interazioni

| Combinazione | Effetto |
|---|---|
| Tentacoli + elettrociti | Presa di 280 ms con paralisi di 240 ms |
| Carapace + spine | Contraccolpo potenziato del 45% sotto 50 salute |
| Sensori + mimetismo | +35% al danno fisico dell'agguato quando non c'è allarme |
| Rigenerazione + carapace | Ulteriore cura di 0,8 al secondo, con relativo costo energetico |
| Pinne + elettrociti | Propulsione di 450 ms al posto dei consueti 340 ms |
| Tentacoli + spine | Uncini velenosi che infliggono fino a 5,4 danni prima dell'armatura in 1,8 s |
| Elettrociti + mimetismo | Lo scatto lascia un'esca che attira per breve tempo le creature vicine e ritarda il loro attacco |

Una carica elettrica di almeno l'80% può saltare dal primo bersaglio a un organismo al di fuori della scarica che si trovi entro 2,8 unità. Le discendenze esposte alle scariche possono ereditare isolamento e diventare meno agili.

## Lesioni

Con almeno un grado di pinne, un colpo da 7 danni effettivi o più con impulso danneggia la pinna sinistra. Il danno cumulativo è limitato al 100%. La spinta diminuisce fino al 43% e devia lateralmente. Il recupero richiede energia residua superiore a 15 e procede al 3,5% al secondo più 9,5% per grado rigenerativo. La deformazione e la cicatrice seguono il recupero.

Il secondo grado di pinne propone **Getto**, per una spinta di scatto moltiplicata per 1,35, oppure **Vela**, per anticipare le virate. Le due sagome sono differenti e la scelta viene salvata.

## Deriva silenziosa

Con mimetismo e sensori entrambi al grado 2, tenere il disco sotto il 45% di spinta, senza scatto e con più di 15 energia. Si entra in deriva mezzo secondo dopo il recupero del morso. I predatori smettono di seguire il giocatore, ma restano pericolosi a contatto. La cura guadagna 2,4 punti al secondo e consuma energia alle condizioni normali. L'attacco e le manovre rapide interrompono l'effetto.

## Bersaglio e rilascio

Con i tentacoli, il primo bersaglio in ordine di distanza che sopravvive al colpo entro tre volte la taglia viene seguito dalle appendici. Se una seconda preda si avvicina, la presa rimane sulla prima. Il lato di aggancio è fissato al momento del colpo. L’animazione termina quando la trazione scade o la preda muore. Un attacco combinato può colpire altri bersagli con l’elettricità. La deformazione visiva non infligge un secondo danno.

## La scarica dell’Assalitore

Quando trova un bersaglio l’Assalitore rallenta e fissa la mira per 33 passi di simulazione, pari a 550 ms. La corrente continua a spostarne il corpo. Allo scadere, la scarica può colpire organismi validi entro circa 8,1° per lato. Il predatore ha 1,4 secondi di recupero anche se manca la preda. Stordimento e fuga interrompono la preparazione. Una larva priva di armatura perde 16 punti salute nella prova frontale.

Per liberarti dal fascio, muoviti perpendicolarmente alla linea di tiro. Se stai già nuotando di lato, segui la direzione del moto. Invertirla può riportarti sulla linea di tiro. Il nuoto costa meno dello scatto. La distanza, le correnti e gli altri organismi cambiano il tempo utile. Il [confronto dei tempi di risposta](dodge-06.csv) riguarda un bersaglio fermo a 2,6 unità e uno spazio libero.

## Il fianco del Guardiano

Controlla le frecce ambra prima del rilascio. Il contrattacco si attiva quando il tragitto fisico del colpo interseca una fila di spine vicine. Dipende da orientamento, distanza, estensione e grado degli organi. Una scarica che raggiunge la preda solo grazie alla portata elettrica evita il contatto. Una carica più lunga può portarti di nuovo a contatto. Il grado della corazza continua a contare nel calcolo del danno.
