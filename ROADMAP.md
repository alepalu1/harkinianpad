Mod per la mia build privata di Ship of Harkinian su iPad e Mac (HarkinianPad).
Nel repo ci sono extras/harkinianpad-extras.patch e build.yml. Leggili prima di tutto: contengono le modifiche già fatte e fanno fede loro. Mantienile tutte e non rifarle da zero. Continua anche quello che era già pianificato nelle sessioni precedenti (effetti, particelle, atmosfera, ecc.); se non ne trovi traccia, chiedimelo.

PRIMA COSA: salva questo testo intero in ROADMAP.md nel repo e crea PROGRESS.md (cosa è fatto, decisioni prese, prossimo passo). Da ora lavora leggendo solo la sezione del gruppo corrente di ROADMAP.md e aggiorna PROGRESS.md a fine gruppo. Così posso fare /clear e ripartire senza perdere nulla.

=== RISPARMIO DI TOKEN (regole sempre valide) ===
- Leggi solo i file che servono. Prima cerca (grep/ricerca per nome), poi leggi solo le righe necessarie, non interi file grandi
- Non rileggere file o risultati già visti; usa PROGRESS.md come memoria
- Modifiche mirate con edit, mai file interi riscritti
- Non incollare patch, file o log lunghi in chat: scrivili su file. Nei log e nelle build mostra solo errori e ultime righe (tail/grep)
- Compila solo ciò che è cambiato, quando possibile
- Risposte brevi: niente riassunti passo passo né ripetizioni. Dimmi solo risultato, cosa provare e cosa ti serve
- Piani brevi, a punti. Anteprime grafiche: poche, piccole, 2-3 stili al massimo
- Un gruppo alla volta, poi fermati e aspetta me. A fine gruppo suggeriscimi /clear
- Non esplorare parti del repo che non c'entrano
- Subagenti solo per operazioni lunghe e rumorose (log, build), con il modello più piccolo possibile
- Compiti meccanici (rinomine, ripetizioni, boilerplate, formattazione, traduzioni di stringhe): fallo in modo diretto, senza ragionamenti lunghi

=== LINGUA (regola sempre valida) ===
- Tutto il testo nuovo che aggiungi (menu Extra, tooltip, messaggi, indizi di Navi, UI, boss, difficoltà) deve essere in ITALIANO fin dall'inizio, passando da una tabella di stringhe e non scritto sparso nel codice
- Usa accenti e apostrofi corretti; controlla che il carattere sia disegnato nel font e non appaia come quadratino o punto interrogativo
- Mantieni la possibilità di tornare all'inglese

=== GRUPPI, IN QUEST'ORDINE ===

GRUPPO 0 - MENU "EXTRA"
- Nuova scheda del menu di Ship of Harkinian chiamata "Extra", con tutte le modifiche (fatte e da fare) in sezioni: Movimento, Combattimento, Lock-on, Effetti e particelle, Atmosfera, UI e mappa, Navi, Boss, Difficoltà
- Ogni voce con nome semplice e tooltip breve in italiano
- Un interruttore per disattivare tutto e tornare al gioco originale
- Controlla che tutto funzioni: compilazione, impostazioni salvate e ricaricate, nessun conflitto tra extra, nessun extra attivo di default
- Se trovi extra superflui, doppi, rotti o già presenti in Ship of Harkinian, NON toglierli: fammi una lista con motivo e proposta (tenere, sostituire, eliminare)

GRUPPO 0B - ITALIANIZZAZIONE COMPLETA
Ho già una mod che traduce in italiano i testi del gioco, ma menu e altre parti sono ancora in inglese.
Passo 1, solo indagine (nessuna modifica): scopri come funziona la mia mod italiana e da dove vengono le parti ancora in inglese. Fammi una lista breve divisa per origine:
  a) menu e impostazioni di Ship of Harkinian (stringhe del programma)
  b) testi di gioco non coperti dalla mod (dialoghi, nomi di oggetti, messaggi)
  c) testi disegnati dentro immagini/texture (schermata di pausa, titoli, icone con scritte)
  d) altro (pop-up, notifiche, errori, tooltip)
Dimmi per ogni gruppo quanto lavoro è e cosa è fattibile.
Passo 2, dopo il mio ok:
- a) e d): crea un sistema di traduzione con una tabella di stringhe italiane per tutto il menu, i pop-up e i tooltip di Ship of Harkinian, con scelta della lingua dal menu e ripiego sull'inglese se manca una voce. Controlla che il font mostri le lettere accentate
- b): traduci i testi mancanti, rispettando il tono del gioco, in un pack mod separato (.o2r)
- c): se è fattibile, genera texture nuove con le scritte in italiano in un pack separato; altrimenti dimmelo e lascia l'originale
- Verifica che non ci siano stringhe troncate, che escano dai riquadri o con a capo sbagliati
- Il pack mod con i testi del gioco NON va nel repo (niente file del gioco nel repo): nel repo solo le stringhe dei menu scritte da te. Dimmi dove devo mettere i pack e come attivarli

GRUPPO 1 - LOCK-ON MODERNO STILE ELDEN RING, UNITO ALLO Z-TARGET
- Non sostituire lo Z-target: unisci i due, scelta dal menu tra "Originale (tieni premuto)" e "Moderno"
- Moderno: un tasto attiva/disattiva l'aggancio. Bersaglio iniziale il più vicino alla direzione della camera
- Cambio bersaglio con colpetto laterale dello stick destro
- Camera fluida che segue il bersaglio. L'aggancio si perde se il nemico è troppo lontano, fuori vista o muore, e passa al successivo vicino
- Mirino chiaro con barra vita del nemico agganciato
- Compatibile con parata, capriola, frecce e boomerang
- Tasti scelti per l'iPad cambiabili; dimmi quali hai messo

GRUPPO 2 - PARATA PERFETTA STILE SEKIRO + RIPOSTA
- Parata premuta appena prima dell'impatto = parata perfetta: scintille, suono, il nemico barcolla, nessun danno
- Dopo una parata perfetta si apre una finestra per la riposta: un attacco subito dopo fa molto più danno o un colpo di grazia
- La parata normale resta com'era. Finestra regolabile (permissiva, normale, difficile)
- Feedback: lampo, micro-fermo, scossa leggera della camera
- Dimmi come si comporta con i vari nemici (attacchi non parabili)

GRUPPO 3 - DIFFICOLTÀ STILE DARK SOULS
- Prima controlla cosa offre già Ship of Harkinian e non duplicarlo
- Preset "Souls" con interruttori singoli: nemici più aggressivi e resistenti, meno cuori dai nemici e dai vasi, meno invincibilità dopo un colpo, danni maggiori
- Nemici più reattivi: attacchi in sequenza, meno prevedibili, attacchi di gruppo
- Capriola e parata come strumenti principali. Difficile ma giusto, non frustrante
- Mostrami i numeri prima di applicarli

GRUPPO 4 - UI PIÙ BELLA E CHIARA
- Barra vita, magia e icone dei tasti ridisegnate, più leggibili
- Menu di pausa e impostazioni più ordinati e leggibili sull'iPad (testo più grande, sezioni)
- Opzione stile originale / nuovo
- Texture e icone nuove generate da te, con anteprima prima di integrarle; testi in italiano

GRUPPO 5 - MAPPA DEI DUNGEON PIÙ CHIARA
- Stanze visitate/non visitate, porte, chiavi, forzieri, nemici rimasti, scale
- Mostra dove sono e da dove sono arrivato. Tema più chiaro e contrasto maggiore
- Niente spoiler: non rivelare cose che non ho ancora trovato

GRUPPO 6 - NAVI PIÙ UTILE
- Su richiesta (un tasto, non automatico) dice a cosa serve quello che ho agganciato, breve e senza spoiler
- Indica quando una stanza è finita o resta qualcosa da fare
- Segnala pericoli vicini senza dire come risolverli
- Indizio "dove devo andare?" solo su richiesta
- Tutti i testi in italiano

GRUPPO 7 - OVERHAUL DEI BOSS, PIÙ CINEMATOGRAFICI
- Per ogni boss: introduzione con camera dedicata, titolo col nome, barra vita grande in basso, transizioni di fase con rallentatore e camera drammatica, colpo finale in slow-motion
- Boss UMANOIDI (stile Sekiro): barra della postura. Le parate perfette di fila la riempiono; quando si rompe il boss resta stordito e posso fare una riposta devastante. Attacchi veloci, combo, finte, attacchi non parabili ben segnalati
- Boss MOSTRI (stile Elden Ring): niente parate. Attacchi pesanti ben segnalati da schivare con la capriola, finestre di attacco dopo ogni combo, fasi con attacchi nuovi, danni extra e stordimento sui punti deboli
- Classificali in umanoidi e mostri SENZA spoiler: parlami solo dei boss che ho già incontrato
- Un boss alla volta, nell'ordine in cui li incontro, con interruttore proprio e comportamento originale sempre disponibile
- Se serve grafica o animazioni che non puoi creare bene, dimmelo e proponi un'alternativa con camera, luci, particelle e ritmo

GRUPPO 8 - RESTO DEL PIANIFICATO
- Tutto ciò che era già pianificato nelle sessioni precedenti e non ancora fatto

=== REGOLE ===
- Ogni extra con interruttore, spento di base (tranne la UI e la lingua italiana, se scelgo io)
- Controlla cosa esiste già in Ship of Harkinian e non duplicarlo
- Prima di toccare il codice di ogni gruppo mostrami piano breve e (se serve) anteprime grafiche, e aspetta il mio ok
- Niente ROM o file del gioco nel repo
- Niente spoiler: gioco per la prima volta
- Dopo ogni gruppo dimmi in poche righe cosa devo provare sull'iPad
- Spiegami tutto in italiano e in modo semplice

=== ALLA FINE (solo quando ti dico che i gruppi sono finiti, o quando te lo chiedo) ===
1. CONTROLLO LINGUA: cerca stringhe rimaste in inglese o non passate dalla tabella, troncamenti e caratteri mancanti
2. REVISIONE DEL CODICE: rivedi solo le modifiche (git diff), non tutto il repo. Cerca bug, crash, accessi fuori limite, dimenticanze di inizializzazione, conflitti tra extra (lock-on, parata, capriola, boss, UI, lingua), impostazioni non salvate, problemi con salvataggi esistenti, differenze tra iPad e Mac. Correggi i bug sicuri e fammi una lista dei dubbi
3. BUILD SU GITHUB: controlla che build.yml compili per iPad (IPA) e aggiungi o sistema il job per Mac se manca. Avvia le build per iPad e Mac, controlla l'esito e, se falliscono, leggi solo gli errori e correggili
4. Dimmi dove scaricare i file finali, dove mettere i pack mod e cosa provare per primo
