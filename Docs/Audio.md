# Suono dell'abisso

Il brano usa un basso a due oscillatori leggermente scordati, note liquide con echi e una figura ritmica che entra sotto minaccia. Le tre frasi durano 24, 18 e 12 secondi a 80 bpm. Tornano allo stesso punto dopo 72 secondi. Il rilascio delle note che superano il termine di una frase ricomincia all'inizio del buffer.

Il livello di immersione rinforza i bassi e attenua la melodia. Le fasi evolutive rendono più udibili le note alte. Minacce, ferite e pulsazioni dei titani aumentano gradualmente la tensione. La muta abbassa la musica e sospende il battito. Il cursore musicale regola le tre frasi. Il battito accompagna le segnalazioni di pericolo, con un secondo impulso più debole dopo circa 180 ms. Si possono disabilitare separatamente audio e feedback aptico.

## Implementazione

- Core/Sound.swift e Core/TitanCue.swift generano nove effetti a 44,1 kHz. Gli effetti di turbolenza usano rumore filtrato deterministico. La partitura e il battito usano buffer mono a 22,05 kHz. La sintesi non dipende dal generatore casuale dell'ecosistema.
- App/Synth.swift prepara le frasi su un task separato e assegna i buffer ad AVAudioPlayerNode. I cambi di stato attraversano un filtro temporale. Il controller usa il tempo effettivo del fotogramma, limitato a 100 ms per evitare raffiche al risveglio.
- Tools/Replay/Mix.swift adatta le stesse frasi al replay a 20 fps, interpola a 44,1 kHz e limita i picchi prima dell'esportazione. Il file è mono. Sull'iPhone le parti hanno posizioni stereo separate.

## Avvisi dei titani

- L’Antico produce due rintocchi discendenti con impulsi aptici pesanti distanziati di 380 ms all’inizio di ogni preparazione.
- Il Divoratore produce tre richiami ascendenti con tocchi rigidi a intensità crescente, ogni 130 ms. Il richiamo comincia quando mancano 1,2 s all’affondo.

La simulazione confronta l’età attuale del titano con quella del passo precedente. Riprendendo una partita a metà avviso non viene emesso di nuovo il richiamo. Gli impulsi dipendono dall’orologio del display e rispettano il comando aptico anche a suono spento. Il battito lascia spazio al segnale. La pausa, la morte, l’uscita dalla zona o una notifica di interruzione audio scartano il resto della sequenza.

## Prove

Con Swift 6.1.2 su Linux, i test di SoundscapeTests e Waves verificano ripetibilità dei campioni, volume, bordi dei loop, battito a 30 e 60 aggiornamenti al secondo e comportamento durante morte e mutazione. Con i due nuovi avvisi, il guadagno degli effetti è 0,32. Sommando tutti i massimi in valore assoluto si ottiene un limite superiore di 0,8832 prima del ricampionamento. TitanCueTests controlla le emissioni a 30, 60 e 120 passi al secondo e la corrispondenza tra gli impulsi generati e l’inviluppo dei suoni a 30 e 60 aggiornamenti al secondo. Un controllo temporaneo su 90 fotogrammi ha verificato dimensione, presenza di segnale e limite di ampiezza del mix diagnostico.

Per la verifica su iPhone ascoltare almeno 72 secondi, controllare la continuità fra cicli e la ripresa dopo il laboratorio, alternare modalità silenziosa e cuffie, provare le interruzioni del sistema e controllare il ritardo fra gli impulsi sonori e aptici. AVAudioEngine, altoparlanti, sessione audio e Taptic Engine richiedono hardware Apple.
