# Ruote GTX per Rhinoceros

[![Download](https://img.shields.io/github/downloads/nervino666/RuoteGTX-Rhinoceros/total?label=Download&color=orange)](https://github.com/nervino666/RuoteGTX-Rhinoceros/releases)
[![Ultima versione](https://img.shields.io/github/v/release/nervino666/RuoteGTX-Rhinoceros?label=Versione)](https://github.com/nervino666/RuoteGTX-Rhinoceros/releases/latest)
[![Licenza](https://img.shields.io/github/license/nervino666/RuoteGTX-Rhinoceros?label=Licenza)](LICENSE)

**Pulegge sincrone** e **cinghie dentate** parametriche per Rhinoceros, pronte per la stampa 3D:
profili GT2 2 mm, GT2 3 mm, HTD 5M, GTX o personalizzato; ruote dentate o lisce con flange, mozzo,
grani, sede per cuscinetto e fori di alleggerimento; cinghie chiuse su 2-4 ruote (anche sul
dorso), cinghie in commercio, anelli da stampare in TPU e cingoli con battistrada. Tutto in una
finestra con le schede **Ruota** e **Cinghia** e i pulsanti **Anteprima**, **OK** e **Annulla**,
con **aggiornamento automatico** da GitHub.

Autore: Nervino666 · Licenza: [Apache 2.0](LICENSE) · Compatibile con **Rhino 8 e 9** per Windows.
Esiste anche la versione per SolidCraft: [RuoteGTX-SolidCraft](https://github.com/Nervino666/RuoteGTX-SolidCraft).

![Trasmissione GT2: pulegge da 20 e 40 denti con cinghia da 110 denti](immagini/ruotegtx-trasmissione.png)

| Puleggia con cuscinetto e razze | Tendicinghia sul dorso |
|---|---|
| ![Puleggia da 60 denti con sede per cuscinetto 608 e 12 finestre a settore](immagini/ruotegtx-puleggia.png) | ![Tre ruote: la cinghia appoggia il dorso sul tendicinghia liscio](immagini/ruotegtx-tre-ruote.png) |

| Quattro ruote con battistrada | Cingolo ad anello |
|---|---|
| ![Cinghia da 200 denti su quattro ruote con palette dritte](immagini/ruotegtx-quattro-ruote.png) | ![Anello circolare con palette a freccia, da stampare in TPU](immagini/ruotegtx-cingolo.png) |

*Le immagini mostrano i pezzi che Ruote GTX crea (stessa geometria in Rhino e in SolidCraft).*

---

## Download

Apri la pagina **[Releases](../../releases)** e scarica `RuoteGTX-<versione>.zip` dell'ultima
versione. Lo zip contiene:

| File | Cos'è |
|---|---|
| `ruote-gtx-<versione>-any-any.yak` | Il pacchetto del plug-in. |
| `Installa_Ruote_GTX.bat` | Il programma che lo installa in Rhino. |

Estrai lo zip in una cartella qualsiasi: i due file devono restare **nella stessa cartella**.

## Installazione (con il file .bat)

1. **Salva il lavoro aperto in Rhino.** L'installazione chiude Rhino se è aperto, perché un
   plug-in non si può aggiornare mentre è in uso; se ci sono file non salvati, Rhino chiede se
   salvarli.
2. Fai doppio clic su **`Installa_Ruote_GTX.bat`**. Se Rhino è stato avviato come amministratore,
   esegui il file con il tasto destro › **Esegui come amministratore**.
3. Se Windows mostra l'avviso "Windows ha protetto il PC", premi **Ulteriori informazioni ›
   Esegui comunque**. Il file è uno script di testo leggibile con il Blocco note.
4. Se sul computer ci sono più versioni di Rhino, il programma le elenca e chiede **su quale
   installare**: scrivi il numero e premi Invio. **Rhino 8 e Rhino 9 sono separati**: per averlo in
   tutti e due, esegui il .bat due volte e scegli una versione per volta.
5. Alla fine il programma chiede se avviare Rhino per il **primo avvio**: rispondi `S`. Compare la
   finestra "controllo installazione" con l'elenco dei controlli: chiudila con OK.

Che cosa fa il file .bat:

- trova il pacchetto `ruote-gtx-*.yak` più recente nella sua cartella;
- cerca tutte le installazioni di Rhino (registro di Windows e cartelle abituali);
- rimuove la versione precedente di Ruote GTX e installa la nuova con **Yak**, il gestore dei
  pacchetti di Rhino;
- crea l'avviatore, il menu e la barra degli strumenti **Ruote GTX**.

Se Rhino è in una cartella insolita e non viene trovato, avvia il file da un prompt dei comandi
indicando la cartella `System` di Rhino:

```bat
Installa_Ruote_GTX.bat "D:\Programmi\Rhino 8\System"
```

### Aggiornamento online

Dalla versione 1.24.0 Ruote GTX ti **avvisa quando c'è una nuova versione**:

- **Controllo automatico:** una volta al giorno, all'avvio del comando, Ruote GTX controlla se qui
  è stata pubblicata una versione più recente. Se c'è, compare un avviso "nuovo aggiornamento" che
  chiede se installarla. Senza connessione il controllo viene saltato in silenzio.
- **Controllo manuale:** il pulsante **Aggiorna** nella finestra di Ruote GTX fa lo stesso
  controllo subito.

Se accetti, Ruote GTX scarica il pacchetto `.yak` dell'ultima release, lo installa con Yak e riapre
la finestra con la nuova versione, senza chiudere Rhino. Il controllo legge solo la pagina pubblica
delle release di questo progetto (`api.github.com/repos/Nervino666/RuoteGTX-Rhinoceros/releases/latest`)
e non invia dati personali.

Se hai la 1.23.0 o una versione precedente, installa una volta la nuova versione con il file
`.bat`: da lì in poi si aggiorna da sola. Se l'aggiornamento online non riesce, scarica la nuova
versione dalla pagina **[Releases](../../releases)** e ripeti l'installazione con il `.bat`: la
versione precedente viene rimossa da sola. Se aggiorni con Rhino aperto, il menu nuovo compare dopo
aver chiuso e riaperto Rhino.

### Disinstallare

In Rhino apri **Strumenti › Package Manager**, cerca *ruote-gtx* e premi **Disinstalla**.

---

## Come si usa

Dopo il primo avvio la finestra si apre in tre modi:

- dal menu **Ruote GTX › Ruota dentata GTX...**;
- dal pulsante della barra degli strumenti **Ruote GTX**;
- scrivendo **`GTX`** (oppure `RuotaGTX`) nella riga di comando.

La finestra ha due schede, **Ruota** e **Cinghia**, e i pulsanti:

| Pulsante | Cosa fa |
|---|---|
| **Anteprima** | Disegna il pezzo su un livello temporaneo; sparisce alla chiusura della finestra. |
| **OK** | Crea il pezzo definitivo e chiude la finestra (si annulla con un Ctrl+Z). |
| **Annulla** | Chiude senza creare niente. |
| **Info** e **Manuale** | Versione, licenza e il manuale completo nel browser. |
| **Aggiorna** | Controlla subito se su GitHub c'è una versione nuova e, se vuoi, la installa. |

### Scheda Ruota

| Campo | Significato |
|---|---|
| Profilo cinghia | GT2 2 mm, GT2 3 mm, HTD 5M, GTX (valori da verificare sul datasheet) o Personalizzato: passo, PLD, profondità e raggio della cava. |
| Numero di denti, larghezza, foro | Denti da 6 a 200; larghezza della dentatura (flange escluse); foro passante (0 = nessuno). |
| Flange | Due dischi: spessore e sporgenza oltre il diametro esterno. |
| Mozzo e grani | Mozzo sotto la ruota (altezza 0 = nessuno); da 0 a 4 grani a 90 gradi, con diametro e posizione. |
| Alleggerimento | Cerchio, asola, ovale, rettangolo, triangolo, pentagono, esagono, ottagono o settore (razze); numero e diametro automatici o a scelta; nervatura minima. |
| Ruota liscia e cuscinetto | Ruota senza denti (rullo o tendicinghia); sede per cuscinetto radiale dal 684 al 6201, una per lato se c'è spazio, con 0,1 mm di gioco. |
| Riferimenti | Cerchio primitivo come curva di riferimento. |

### Scheda Cinghia

| Sezione | Cosa si imposta |
|---|---|
| Profilo | Come nella scheda Ruota. |
| Ruote | Da 2 a 4: denti e posizione X/Y, **nell'ordine in cui la cinghia le tocca**. *Dorso*: la cinghia appoggia il dorso su quella ruota (tendicinghia esterno). |
| Cinghia in commercio | *Calcola la lunghezza* (con le cinghie in commercio più vicine e l'interasse per ognuna), oppure una cinghia esistente per **numero di denti** o **lunghezza**: il programma calcola l'interasse. **Applica posizioni** scrive le posizioni calcolate nelle caselle. |
| Disegno | Forma sul percorso delle ruote o **circolare** (anello da stampare in TPU); tipo **percorso**, **fascia** o **cinghia con denti** (solido nero); larghezza e spessore. |
| Battistrada | Palette **dritte**, **inclinate** o **a freccia** sul dorso (cingolo). |
| Ruote dentate | *Crea anche le ruote*: ogni ruota ha i suoi dati (foro, mozzo, grani, flange, liscia, cuscinetto, alleggerimento); le cave vengono allineate ai denti della cinghia. |

**Consiglio:** per un accoppiamento esatto tra denti e cave usa una **cinghia in commercio**
(numero di denti). Con *Calcola la lunghezza* la lunghezza di solito non è un multiplo del passo.

### Livelli

| Livello | Contenuto |
|---|---|
| `Ruote_GTX_Anteprima` | Anteprime (temporanee). |
| `Ruote_GTX_Cinghia` | Cinghie definitive e ruote create insieme alla cinghia. |
| `Ruote_GTX_CerchioPrimitivo` | Cerchi primitivi. |

### Stampa 3D

- Stampa le pulegge appoggiate su una flangia o sul mozzo.
- I fori stampati di solito escono 0,1-0,3 mm più piccoli: prova prima una ruota piccola.
- Le cinghie ad anello si stampano in **TPU**.
- I valori del profilo **GTX** sono di riferimento: controllali sul datasheet della tua cinghia.

---

## Licenza

Apache License 2.0: vedi [LICENSE](LICENSE). Puoi usare, copiare, modificare e ridistribuire
Ruote GTX, anche per scopi commerciali, mantenendo l'avviso di copyright e la licenza e indicando
le modifiche fatte. Il programma è fornito "così com'è", senza garanzia: verifica sempre le quote
prima di produrre o stampare.
