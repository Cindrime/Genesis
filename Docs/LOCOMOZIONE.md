# Anatomia anfibia e cammino

## Trasformazione

Sulla riva, i tessuti generati dal genoma acquatico rimangono alla base
del corpo. Lo stadio terrestre aggiunge elementi al modello e cambia la
postura. Tornando in acqua il modello torna alla sua forma acquatica.
Il progresso terrestre è custodito nella riva salvata.

| Stadio | Aspetto e movimento |
| --- | --- |
| Emersione | Il ventre avanza con un’onda longitudinale. Le pinne si ripiegano. |
| Polmoni | Due sacche corrugate si dilatano. Corsa e ossigeno scarso accelerano il respiro. |
| Arti | Quattro zampe si estendono dai rispettivi cingoli e il corpo si solleva. Le dita si aprono durante l’appoggio. |
| Scheletro e pelle | Sette vertebre, cinque paia di coste mobili e una cresta dorsale sostengono una pelle più opaca con scaglie luminose. |

Filtratori e Frecce hanno due dita per piede e proporzioni differenti.
Cacciatori, Guardiani e Alfa possiedono tre dita ricurve. Il Guardiano
ha una base larga, l’Alfa una cresta pronunciata.

## Comportamento tecnico

- `DNA.landAnatomy` aggiunge i tessuti senza riscrivere il genoma. Il tipo
  `LandPart` collega ciascun tessuto alla sua funzione e alla muta di origine.
  `World.landBuds` distingue le mute terrestri dalle specializzazioni del laboratorio.
- `Gait` conserva la posizione di ogni piede nello spazio del mondo. La distanza
  percorsa e la rotazione determinano la fase. Le coppie diagonali si alternano.
  Un arto in volo termina la falcata anche quando ci si arresta.
- `LegPose` risolve il ginocchio usando due segmenti e un orientamento esterno.
  Una curva quadratica raccorda coscia, gamba e caviglia. La pelle li avvolge
  con una sola superficie. Ogni dito parte all’interno del cuscinetto.
- `Shore.ground` fornisce la quota della caviglia e delle singole punte.
  `World.bodyY` sincronizza il dislivello del corpo con telecamera e prese.
  L’ombra è una proiezione ellittica approssimata sotto ogni organismo visibile.
- Il respiro integra una fase continua. Il segnale raggiunge Metal attraverso
  lo stesso buffer usato per la posa. I pigmenti da 21 a 25 distinguono
  polmoni, arti, dita, ossa e cresta. Rimane disponibile il dettaglio ridotto.
- Le impronte di appoggio appartengono alla posa. Dopo un caricamento o
  un cambio di dettaglio il primo fotogramma riparte dall’appoggio neutro.

## Verifiche

`swift test --filter AmphibianTests` controlla la progressione della geometria,
l’onda ventrale, le normali, la frequenza respiratoria, la rotazione, l’arresto,
la quota delle dita e gli appoggi a passi sintetici di 1/30 e 1/60 s.
La configurazione debug esercita anche l’intero tragitto del pilota di prova.
Queste frequenze di campionamento non sono misurazioni del frame rate del renderer.

Nel simulatore controllare la continuità fra le tre mute, il profilo dei piedi
sulle sponde e la leggibilità delle sagome viste dalla camera di gioco.
Su dispositivo restano da misurare fluidità, consumi e temperatura.
