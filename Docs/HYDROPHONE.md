# Idrofono

La colonna sonora conserva le frasi originali in re minore a 80 battiti al minuto. Cinque voci aggiungono un timbro diverso a ogni ambiente. Nella Culla si sente una respirazione armonica, nella Foresta una cascata di note, nelle Fosse i soffi delle sorgenti. L'Abisso alterna silenzio e richiami lunghi. Il Santuario sovrappone quinte e armonici. Una sesta voce di risacca è pronta per l'emersione.

Due accenti separati seguono gli avvenimenti. Il coro acuto accompagna il passaggio delle lanterne e si sposta da sinistra a destra con il banco. Un contrappunto di impulsi più gravi indica la minaccia dominante. La direzione dipende dalle coordinate relative al nuotatore. Un predatore lontano, nascosto o morto non genera l'accento. Il segnale del titano ha precedenza e attenua temporaneamente l'accompagnamento. La riduzione del volume della musica non attenua il segnale di pericolo.

È un panorama stereo a due canali. Non richiede cuffie con sensori di orientamento. Gli avvisi visivi e aptici restano indipendenti.

## Implementazione e limiti

- `Core/Hydrophone.swift` legge il mondo senza cambiare il generatore casuale. Il centro stereo è smussato in prossimità del giocatore. La direzione e i guadagni seguono il tempo trascorso anche cambiando frequenza di aggiornamento.
- Otto loop mono a 22.050 Hz occupano 3.704.400 byte di campioni Float32 a regime, oltre al motore audio, alle tracce preesistenti e ai buffer temporanei. Il sintetizzatore li calcola in un'attività separata dopo la generazione delle tracce principali. Le note avvolgono il rilascio all'inizio del loop.
- `App/Synth.swift` mantiene gli otto nodi collegati, spegne le voci inattive e riusa i campioni. La pausa conserva la posizione delle frasi attive. Cambi di dispositivo e interruzioni fermano l'uscita fino a una nuova azione esplicita. Il volume musica agisce anche sulle voci ambientali.
- Il limite di picco dei campioni prima della conversione di frequenza include tutte le tracce precedenti e gli effetti insieme. Le sei ambientazioni condividono un unico budget di guadagno grazie alla stessa costante di dissolvenza. Servono ancora prove acustiche per bilanciamento, latenza e transizioni su uscite fisiche.

## Ascolto riproducibile

Dalla radice del progetto eseguire

```sh
swiftc -O Core/*.swift Tools/ListenField/main.swift -o /tmp/GenesisListenField
/tmp/GenesisListenField /tmp/Genesis-Hydrophone.wav
swift test --filter HydrophoneTests
```

La traccia WAV di 30 secondi è un montaggio di ascolto sintetizzato in Swift a partire dai suoni del gioco. Usa posizioni e tempi programmati con un guadagno uniforme di 4 volte e un panorama stereo a potenza costante. Non è la registrazione di un dispositivo né una misura dell'uscita di AVAudioEngine.

| Secondi | Passaggio |
| --- | --- |
| 0–6 | Culla, banco in transito e nutrimento |
| 6–11 | Inseguitore da destra verso sinistra nella Foresta |
| 11–16 | Corrente di spore e scatto nelle Fosse |
| 16–20,5 | Buio e allarme con attenuazione della musica |
| 20,5–25 | Muta nel Santuario |
| 25–30 | Anteprima della risacca sulla riva |

Il controllo del simulatore `--chapter-19` include `choirLeft`, `pursuerEast`, `pursuerWest` e `deepHush`. I rapporti indicano il numero di buffer generati, l'intensità, la direzione e le voci attive. L'ascolto su altoparlanti, Bluetooth e cuffie rimane un controllo distinto.
