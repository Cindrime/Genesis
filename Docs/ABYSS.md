# Immersioni e incontri

La colonia insegue il giocatore lungo una colonna d’acqua profonda 200 m. Il piano di nuoto orizzontale è comune agli animali e al cibo. La quota rappresenta la profondità di questo strato. Le distanze per morsi e collisioni restano sul piano. I colossi attraversano la scena come eventi ambientali, senza barra della salute o ricompensa per l’abbattimento.

Tenere premuto il controllo di immersione o risalita per cambiare quota a 12 m/s. Rilasciare per restare alla profondità raggiunta. Il limite sicuro parte da 42 m. Ogni nuova fase aggiunge 33 m e ogni grado di carapace altri 31 m. Per esplorare il fondale a 200 m in sicurezza servono Apice e due gradi di carapace.

| Profondità | Habitat | Biomassa per seme | Effetto |
| --- | --- | ---: | --- |
| 0–32 m | Culla Primordiale | 1 | Acqua limpida. Nessun colosso. |
| 32–72 m | Foresta Sinaptica | 1 | I semi ruotano intorno alle sorgenti. La Madre delle Spore concentra cibo e restituisce energia. |
| 72–108 m | Fosse Cremisi | 2 | Onde termiche fino a 46 °C. Il Leviatano aspira gli animali nel proprio raggio. |
| 108–156 m | Abisso Silente | 2 | Il campo visivo di base scende al 53%. Il Divoratore Abissale aspetta, poi scatta attraverso il punto previsto. |
| 156–200 m | Santuario dei Titani | 3 | Il freddo consuma energia. L’Antico genera impulsi che respingono e feriscono gli animali vicini. |

Alla profondità di confine si entra nell’habitat inferiore. La pressione segue la regola di gioco di 1 atm ogni 10 m, più l’atmosfera in superficie. Ogni metro oltre il limite sicuro costa 0,047 salute al secondo. Sopra 39 °C ogni grado in eccesso costa altri 0,55 punti al secondo. Il carapace attenua questi danni. Sotto 9 °C ogni grado mancante aumenta invece il metabolismo di 0,31 energia al secondo. I sensori recuperano 18 punti percentuali di visibilità per grado fino alla piena chiarezza.

## Tattica

Fermarsi alla quota scelta per quattro secondi richiama il primo passaggio del colosso locale. Dopo la sua uscita il prossimo passaggio richiede altri 34 secondi. Cambiare fascia interrompe l’incontro. Fermarsi in Foresta prima di una lunga immersione permette di recuperare energia. Nelle Fosse conviene nuotare lateralmente e scattare quando si intensifica l’aspirazione. Nell’Abisso il Divoratore sceglie la traiettoria all’inizio della fase di attesa. Cambiare rotta evita il suo affondo.

## Diagnostica

`swift test --filter AbyssTests` esercita le soglie, la risalita con i comandi del gioco, la pressione, il caldo, il freddo, la raccolta in profondità, i quattro colossi e la ripresa da salvataggio. Il registro degli incontri segue l’ordine della scoperta per la riproducibilità JSON. L’orientamento di ogni gigante usa il seed corrente senza avanzarlo. Restano da verificare su iPhone la leggibilità dei segnali prima dell’affondo, la disposizione dei comandi e il costo delle geometrie giganti.

## Leggere la traiettoria

Il sonar e i punti sospesi seguono la stessa previsione del moto. Per il Leviatano coprono fino a due secondi, per il Divoratore arrivano al 70% del suo passaggio. La traccia ciano indica la direzione prevista. L’anello ambra tratteggiato segnala l’attesa del Divoratore, che termina al 32% del passaggio. L’anello rosso indica l’area in cui si può essere feriti. La distanza è calcolata dal centro della creatura sul piano di nuoto. Le estremità delle pinne possono superare il limite senza conseguenze.

| Colosso | Raggio di danno in unità di gioco |
|---|---:|
| Madre delle Spore | 0 |
| Leviatano | 2,205 |
| Divoratore | 2,2525 |
| L’Antico | 2,883 |

La tinta del fondale sfuma da cinque metri prima a cinque metri dopo ogni confine. Visibilità e incontri seguono le soglie fisiche della simulazione.

## Punto di partenza per la 0.7

Con il codice 37f7859, [il campionamento dei segnali](titan-signals-06.csv) conta quanti passi espongono il bordo rosso e quanti consentono danno al centro di ogni titano. Il test replica la regola di colore in Vistas.swift, senza leggere i pixel. Non stima il danno ricevuto durante una partita.

Il Leviatano può colpire al centro per 900 passi su 900. Il Divoratore per 448 su 659, corrispondenti al tratto dopo la preparazione. La Madre rimane inoffensiva. L’Antico ha sette intervalli attivi per 654 passi su 1.320. Durante gli altri 666 passi il bordo resta rosso anche se l’impulso è inattivo, per un massimo di 111 passi consecutivi. Al primo passo il bersaglio fermo nel centro dell’incontro è già esposto a un impulso debole. Questo rende difficile capire quando entrare e quando uscire.

Per ripetere la misura usa `Tools/Titans/compare.sh` dalla radice del progetto. La procedura compila il rilevatore con `-D LEGACY_RING` e il nucleo 0.6 archiviato in 6e29c17, poi confronta i risultati con la 0.7. La misura del punto fisso usa l’origine della traiettoria, con orientamento zero e nessuna corrente. Il calcolo del tempo procede per incrementi di 1/60 s in Float come nella simulazione.

## Cinque onde complete · 0.7

Il nuovo segnale dell’Antico distingue quiete, preparazione e campo attivo. Il primo impulso si apre circa 3,10 secondi dopo la comparsa. Per ogni onda i 132 passi di avviso precedono 72 passi di campo attivo. La spinta e il danno diminuiscono prima di entrare nella pausa. Il campo verde della Madre delle Spore raggiunge 6,37 unità. Offre energia in funzione della distanza e dell’intensità. Il raggio di danno del Leviatano rimane di 2,205 unità anche quando la corrente si estende oltre.

Il [confronto dei segnali](titan-signals-07.csv) conta gli intervalli del parametro passato a Metal. Il programma parte dal passo uno. Le prove con comandi usano invece lo zero per il primo fotogramma osservato. Per questo il primo impulso è registrato al passo 186 in un file e all’indice 185 nell’altro.
