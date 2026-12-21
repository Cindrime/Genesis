# Verifiche del prototipo 0.1.0

Ambiente Linux x86_64 Debian 13, Swift 6.1.2. Script Tools/check.sh. La suite XCTest è la stessa nelle due configurazioni. Il messaggio separato di Swift Testing su zero test riguarda un altro runner.

| Verifica | Esito |
|---|---|
| swift test | 14 superati, 0 falliti |
| swift test -c release | 14 superati, 0 falliti |
| swiftc -frontend -parse App/*.swift | Sintassi valida, senza type checking Apple |
| plutil sul project.pbxproj | Sintassi valida |
| Rasterizzatore diagnostico Swift | Eseguito, H.264 1280 × 480, 180 fotogrammi, 6 s. Campioni visivi esaminati |
| Sintesi Swift | 7 segnali distinti per durata, con campioni finiti e ampiezza entro i limiti. WAV mono 44,1 kHz, 8,19 s |
| Xcode, compilatore Metal, simulatore e hardware Apple | Non disponibili |

Geometry verifica indici, deformazione e posa nei nove stati. Interactions copre crescita, normali, velocità, visibilità, fuga, scarica, trazione, spine, corazza e metabolismo. Ocean verifica ripristino ripetibile, alimentazione, caccia, morte, costi e progressione. Endurance esercita cinque seed fino a 1200 passi ciascuno, salvataggi non validi e soglie. Waves controlla potenza media, picchi e estremi dei campioni.

## Difetti trovati

Con la prima economia il bot raggiungeva Apice senza catture. Sono state introdotte soglie e costi crescenti. Due esecuzioni intermedie hanno fallito la progressione con morte prima del traguardo. Sono cambiati sia il comportamento di fuga e la protezione dai colpi sia la strategia del bot con scatti. Nell'ultima prova, seed 2026, il bot ha raggiunto il nono grado all'indice di passo 3974, con otto catture e 100 salute. Il bot conosce tutte le posizioni dei semi. Questa prova non misura la durata o la difficoltà per una persona.

Il primo video mostrava sovrapposizioni e appendici prossime al bordo. Sono stati corretti il piano degli anelli, alcuni punti di innesto e la scala della proiezione diagnostica. Restano da verificare compenetrazione e trasparenza in movimento in RealityKit.

## Protocollo su iPhone 14 Pro Max

- Avviare offline in entrambi i versi orizzontali. Verificare zone sicure, joystick e attacco simultanei, scatto, laboratorio, rotazione e ritorno dal background.
- Verificare salvataggio, ripristino dopo chiusura, preferenze, morte e rinascita. Provare audio in modalità silenziosa e interruzioni. Controllare intensità aptica e segnalazione del danno.
- Acquisire in Release almeno dieci minuti per profilo, inclusi alta densità di animali, elettrociti e mutazioni ad Apice. Registrare versione iOS, stato termico iniziale e finale, intervallo mediano e p95 dei frame, frame persi, CPU/GPU, memoria e consumo con Instruments e Metal System Trace. Confrontare con 16,67 e 33,33 ms. Nessun FPS reale misurato.

## Replay completo

Tools/Replay usa lo stesso World.step del gioco, lo stesso seed e la strategia di testNaturalRun. Il primo abbattimento avviene al fotogramma 215, Predominio al 383 e Apice al 903. Il controllo finale richiede nove avanzamenti e otto catture. Il filmato verificato ha 963 fotogrammi a 20 fps (48,15 secondi), video H.264 960 × 540 e audio AAC. Il frame rate del filmato è una scelta di esportazione e non misura le prestazioni iPhone.
