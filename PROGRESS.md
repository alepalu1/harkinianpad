# PROGRESS (memoria tra sessioni)

Fonte di verità del codice: `extras/harkinianpad-extras.patch` (soh/) + `extras/harkinianpad-lus.patch` (libultraship) + `extras/build.yml` / `extras/mac-build.yml` (copiati in `.github/workflows/`). Piano completo: `ROADMAP.md`.

## Già fatto (prima di ROADMAP.md)
- A-D: Sprint, Roll I-Frames (dodge Souls), Jump Button, Epona Boost+, Better Z-Targeting, Enhanced Lock-On Reticle, Better Sword Trail, More Particles, Terrain Effects, Zone Atmosphere, Charged Attack Effects, Heavy Hits (+camera shake), Navi Hint on Request / Navi quiet, Effects Style.
- G: Boss Rematches (HPRematch.cpp): difficoltà crescente, ricompense, salvataggio protetto.
- Grafica Metal (iPad/Mac): post-processing (ACES, grading, bloom 1/4, CAS, rim light da depth) + acqua animata. CVar `gEnhancements.HPGfx.*`, spenti di default.
- Build: iPad su `macos-15`, Mac su `macos-15` (macos-latest era saturo). Pipeline: patch soh + patch LUS con hash fissati (`EXTRAS_SHA256`, `LUS_SHA256`), test shader con `xcrun metal`.
- Non fatti dal vecchio piano: E (modalità foto/cinema), F (schivata perfetta con slow motion) -> da valutare nel Gruppo 8.

## Dove sono i menu
Tutti i extras sono in `soh/soh/SohGui/SohMenuEnhancements.cpp`, scheda Enhancements > Quality of Life, sezione "HarkinianPad Extras" (testi oggi in inglese, sparsi nel codice).

## Decisioni
- Testo nuovo in italiano via tabella di stringhe (da creare nel Gruppo 0).
- Niente ROM/file di gioco/pack nel repo. Build solo nel repo privato `alepalu1/harkinianpad-private`; branch di lavoro `claude/harkinianpad-mod-pack-virwdb`.
- Rigenerare patch: scratch tree `/tmp/claude-0/-home-user-harkinianpad/63ef9e13-2ea0-5dcc-8ea3-33977b62fc57/scratchpad/src/sw` (può sparire: in tal caso riapplicare le patch su sources/Shipwright).

## Gruppo 0 - FATTO (da provare su iPad)
- Nuova scheda "Extra" (`SohMenuExtra.cpp`), 3 colonne: Generale (lingua, disattiva/riattiva tutti), Movimento, Combattimento, Lock-on | Effetti e particelle, Atmosfera, Navi, Boss | Grafica. Le voci non sono più in Enhancements > Quality of Life.
- Italiano di default, selezionabile (CVar `HPExtra.Lang`, 0=it, 1=en). Tabella in `HPStrings.cpp` (chiave = nome inglese; ripiego inglese). Per nuove voci: aggiungere il widget in SohMenuExtra.cpp + una riga in HPStrings.cpp.
- "Disattiva tutti gli Extra" salva lo stato (`HPExtra.Saved<i>`) e spegne; "Riattiva" ripristina. Lista toggle in `HPExtra.cpp` (aggiungere i nuovi extra lì).
- Sezioni UI e mappa / Difficoltà non esistono ancora (nascono coi Gruppi 3-5).
- Decisione utente: "sostituisci tutto tranne epona" = Z-target/mirino e Navi verranno SOSTITUITI dai Gruppi 1 e 6 quando li facciamo; per ora restano funzionanti. Epona resta.

## Prossimo passo
Gruppo 0B passo 1 (solo indagine sull'italianizzazione) oppure Gruppo 1: mostrare piano e aspettare ok.

## Gruppi 1, 2, 3, 6, 7 (parziale), F - FATTO (non testato in gioco)
- G1 Aggancio moderno (HPLockMode.Enabled): toggle Z, stick destro cambia bersaglio, auto-switch alla morte, barra vita sempre visibile.
- G2 Parata perfetta (HPParry.Enabled, finestra 4/3/2 frame) + riposta con danno extra.
- G3 Preset Souls (bottoni Applica/Annulla): danni x2, niente cuori/bottino, nemici veloci, vita nemici x1.5, meno i-frame.
- G6 Info di Navi su richiesta (tasto configurabile, default D-pad giu').
- G7 Barra del boss con nome/titolo, rallentatore ai cambi di fase e al colpo finale (solo boss con nome noto).
- F Schivata perfetta con rallentatore (HPDodgeSlow.Enabled).
- NON fatti: G4 UI, G5 mappa dungeon, E modalita' foto, cinematiche per-boss, G0B traduzione di tutti i menu SoH.
Codice: soh/soh/Enhancements/HarkinianPad/HPCombat.cpp/.h

## Aggiornamento: Souls personalizzabile + postura boss
- Rimossa la schivata con rallentatore.
- Souls: ogni parte regolabile (danni, cuori, bottino, nemici/boss veloci, vita nemici, i-frame).
- Postura stile Sekiro (HPPosture.*): parate/colpi riempiono la barra, rotta = stordimento + colpo mortale; barra mostrata nella barra del boss; barre cinema a inizio scontro.
- Ancora NON fatti: G4 UI, G5 mappa dungeon, G0B traduzione completa, modalita' foto, attacchi unici per boss.

## Fix riposta + postura nemici + HUD moderno
- Bug riposta: il filtro colore rosso (0x4000) usato per lo stordimento e' l'invincibilita' di molti nemici -> rimosso.
- Postura anche per i nemici normali (barra sopra la testa, stile Sekiro); servono ~3 parate (nemici) / ~5 (boss), recupera dopo 2 s.
- HUD moderno (HPHud.Style, default Moderno): barra vita/magia/rupie in ImGui, originali nascosti; menu con angoli arrotondati.
- Voci dei menu a tendina tradotte.

## HUD v2 (stile 3DS/TotK) - integrato, non testato in gioco
- Ogni pezzo Originale/Moderno dal menu Extra > HUD: cuori, magia, rupie+chiavi, tasti B/C con icone oggetti; tema menu; scritta parata.
- Disegnato in una finestra ImGui trasparente sopra "Main Game" (prima era dietro al gioco e non si vedeva).
- iPad: i tasti seguono la disposizione touch (HarkinianPad_GetNativeHudButtonCenter). A e C-Su restano originali.
- Parata perfetta: anello + raggi sul punto del colpo, scritta PARATA PERFETTA, lampo.
- Build bloccate: GitHub Actions non parte per problema di pagamento/limite di spesa sull'account.

## Menu riorganizzato + Esperienza moderna (non testato in gioco)
- Menu Extra diviso in schede: Inizio, HUD, Combattimento, Sfida, Movimento, Grafica, Navi.
  Extra e' la prima scheda del menu; titoli e schede del menu SoH tradotti in italiano.
- "Esperienza moderna": un pulsante accende un insieme bilanciato (salva e ripristina i valori).
  Include l'Autosave gia' presente in SoH (ogni 3 minuti), non rifatto.
- Hit-stop leggero sui colpi normali di spada (HPHitStop.Enabled). I colpi pesanti lo avevano gia'.
- HUD: dimensione regolabile (HPHud.Scale) e colori per daltonici (HPHud.Colorblind).
- Non fatto (piu' difficile): ruota degli oggetti, mappa di pausa nuova, prossimo obiettivo,
  traduzione di tutte le singole voci del menu SoH.

## Stamina, capriola con aggancio, barre nemici e boss, Link sulla minimappa

- **Stamina** (`HPStamina.Enabled`, consumo `HPStamina.Drain`): parare costa 24 (boss 34, proiettili 12),
  la parata perfetta restituisce 10, la capriola con aggancio costa 16. Ricarica dopo 0,6 s (più lenta con lo scudo).
  Senza stamina la guardia si rompe: 1/4 di cuore, scudo bloccato 1,5 s, scritta "GUARDIA ROTTA". Anello accanto a Link.
- **Parata perfetta più facile**: finestre 6 / 4 / 3 frame (prima 4 / 3 / 2).
- **Capriola con l'aggancio** (`HPLockRoll.Enabled`): A + sinistra/destra/indietro = capriola (con i-frame della capriola).
- **Barre vita nemici moderne** (`HPEnemyBars.Enabled`): sottili, parte gialla del danno recente, bersaglio + nemici colpiti da poco, postura sotto.
- **Barra del boss stile Elden Ring**: lunga e sottile in basso, nome sopra a sinistra, nomi tradotti, Ganondorf/Ganon,
  mini-boss opzionali (`HPBossBar.MiniBosses`: Link Oscuro, Nocca di Ferro, Mano Morta, Grande Octorok).
- **Minimappa**: con "Link sulla minimappa" il triangolo diventa un indicatore moderno (pallino, punta, cono di visuale), più piccolo sulle mappe piccole.
- Verifiche: build Linux ok, controllo sintassi iOS ok (0 errori), patch si applica, controlli di sicurezza ok. Non provato su iPad.

## IA aggressiva dei nemici e dei boss, guardia rotta, colpi imparabili

- Nuovo modulo `HPEnemyAI` (toggle `HPEnemyAI.Enabled`, nel preset Souls al posto dei "nemici veloci" grezzi).
  Non sono moltiplicatori di velocità: ogni nemico ha decisioni nuove nel suo codice.
  - Stalfos: pause più brevi, passi laterali improvvisi, combo (fendente giù + su, poi salto indietro e fendente in volo),
    fendente in volo a volte imparabile.
  - Nocca di Ferro: passo pesante irregolare, combo orizzontale → verticale, colpo verticale spesso imparabile,
    ascia tolta dal terreno molto prima.
  - Lupos: giri imprevedibili (cambio direzione), affondi anche di fronte, doppio attacco, capriola-attacco a volte imparabile.
  - Gerudo: più attacchi rotanti (a volte imparabili: se pari finisci a terra, niente prigione), doppio fendente.
  - Lucertolo/Dinolfos: pause più brevi, doppio fendente. Moblin: carica più rapida, doppio colpo di clava.
  - Tutti approfittano quando Link è a terra o ha la guardia rotta.
  - Boss (pause che si accorciano al 66% e 33% di vita): Gohma (artiglio imparabile dalla fase 2), Re Dodongo
    (finta: rotola invece di aprire la bocca), Ganondorf Spettro (più cariche, lancio ritardato più spesso),
    Ganondorf (scambi di sfere più lunghi), Ganon (terzo fendente, secondo fendente spesso imparabile).
- Colpi imparabili: rombo rosso con "!" sopra il nemico + suono. Parare (anche perfettamente) butta Link a terra con danno pieno.
- Guardia rotta: Link finisce a terra (animazione di atterramento), scudo bloccato 2,5 s, stamina ferma 1,5 s.
- Stamina per parata in base a danno del colpo e peso del nemico (Nocca di Ferro 1.9x, Moblin 1.6x, Ganon 2.2x, boss 1.4x...).
- Verifiche: build Linux ok, sintassi iOS 0 errori su tutti i file toccati, patch si applica, sicurezza ok. Non provato su iPad.

## HUD in stile Ocarina, postura stile Sekiro, effetti dei colpi moderni

- Barre dei nemici con il **nome** (tabella inglese + italiano in HPStrings), nello stile dell'HUD del
  gioco: bordo nero, cornice crema, riempimento piatto in due toni (`OotBar`). Anche barra del boss,
  magia e stamina usano lo stesso stile.
- **Stamina** spostata nell'HUD: barra dorata sotto i cuori e sopra la magia. Con i cuori originali la
  barra va sotto i cuori del gioco e la magia originale scende di 10 unità (`HPCombat_VanillaStaminaGap`).
  Sopra Link resta solo la scritta "GUARDIA ROTTA".
- **Postura stile Sekiro** in basso al centro: si vede quando agganci un nemico (la sua postura) o
  durante un boss con la postura carica. Si riempie dal centro, giallo → arancio → rosso, gioiello
  centrale che si accende, lampo quando si rompe. Tolte le strisce di postura sopra i nemici e sotto
  la barra del boss.
- **Effetti dei colpi moderni** (`HPFx.ModernImpacts`, spento di default, nel preset Moderno):
  `EffectSsHitMark_Spawn` e `EffectSsDeadDb_Spawn` disegnano particelle procedurali (lampo, stella
  d'impatto, scia del fendente, scintille; esplosione colorata con fumo e braci + suono originale)
  invece degli sprite a bassa risoluzione. Due nuove texture procedurali (stella, fendente).
- Da provare sul dispositivo: posizione della barra della postura rispetto ai tasti touch, leggibilità
  dei nomi, intensità degli effetti.

## IA aggressiva per gli altri boss e nemici

- **Volvagia**: più finte dalle buche, emerge prima, combo artiglio → fuoco (o fuoco → artiglio) prima
  di tornare sotto, artigliata a volte imparabile dalla seconda fase; in volo l'attacco non si alterna
  più in modo fisso e il fuoco durante l'inseguimento è più frequente.
- **Morpha**: i tentacoli si preparano e colpiscono prima, sempre di più con il calare della vita.
- **Barinade** (ultima fase): stordimento dal boomerang più corto, torna su prima, corsa più veloce e
  con sterzate improvvise.
- **Bongo Bongo**: meno battute di tamburo prima di attaccare (a tempo), manata a volte imparabile.
- **Koume e Kotake / Gemelle**: meno attese, attaccano anche fuori dai pilastri; Gemelle unite più rapide.
- **Link Oscuro**: attacca molto più spesso, niente più pietà con poca vita, punisce Link scoperto.
- **Mano Morta**: più veloce, gira prima, sparisce/riappare più spesso, portata maggiore.
- Nemici comuni: Octorok (raffiche, resta fuori), Deku Baba, Tektite, Keese (picchiate più frequenti
  e da più lontano), ReDead/Gibdo (più veloci, urlo da più lontano), Dodongo, Floormaster, Danzatore di
  fuoco, Freezard, Armos, Shell Blade, Wallmaster (ombra più rapida, stesso avviso), Stalchild.

## Barre stile Dark Souls, stordimento leggero, acqua e ombre di contatto

- Barre della vita dei nemici più sottili e squadrate in stile Dark Souls (rosso scuro, cornice bronzo,
  danno recente giallo-ocra); il nome compare solo su boss e mini-boss. Anche la barra del boss è più sottile.
- Nuovo interruttore "Stordimento leggero ai colpi" (spento di default): il nemico colpito con la spada si
  ferma 0,15 s (i boss 1 frame), con una pausa di 12 frame per evitare lo stun-lock.
- Acqua animata v2 (Metal): campo d'onde procedurale con gradienti analitici, rifrazione, linee di luce,
  riflesso del cielo tipo Fresnel e scintille di sole; se lo shader non compila si torna all'acqua normale.
- Nuova opzione "Ombre di contatto (AO)" nel post-processing (spenta di default, 8 letture di profondità) e
  un leggero dithering finale contro le bande di colore.
- Da provare sul dispositivo: aspetto dell'acqua, prestazioni, AO, sensazione dello stordimento.

## Scatto a nuoto, Guida di Navi, magie più utili, texture degli effetti in alta definizione

- "Scatto a nuoto" (spento di default): tenendo un tasto (R di default) Link nuota più veloce in superficie e
  sott'acqua; con la stamina attiva ne consuma un po'.
- "Guida di Navi" (spenta di default, tasto D-Su): consigli vaghi e senza spoiler. Ordine: boss o nemico
  agganciato (punto debole), stanza (torce, interruttori, porte chiuse a chiave o sbarrate, muri sospetti,
  blocchi, forzieri, Skulltula d'oro, letti dagli attori presenti), consiglio generale del dungeon, oppure dove
  andare nella storia (da pietre e medaglioni; nel randomizer non dà indicazioni). Ripremendo si passa al
  consiglio successivo; dopo un giro completo diventano un po' più chiari. Nuvoletta di Navi disegnata in ImGui.
- "Magie più utili" (spento di default): attacco rotante caricato in ~1 s invece di 2; riconoscimento del giro
  della levetta molto più tollerante (3/4 di giro in 0,8 s); senza magia l'attacco caricato parte comunque come
  rotante normale; Fuoco di Din più rapido; Fuoco di Din e Amore di Nayru costano metà.
- Texture degli effetti di HarkinianPad portate da 32x32 a 64x64 con supersampling 4x4 e forme nuove (bagliore
  gaussiano, scintille affusolate, anello netto, fumo a nuvola, foglie con venature, stella d'impatto, fendente
  a mezzaluna). Controllate esportandole in un'immagine.
- Da provare sul dispositivo: tutto quanto sopra.

## Revisione completa (bug, glitch e "jank")

- Link Oscuro usa lo stesso codice di Link: schivata perfetta, capriola con aggancio, stamina della parata,
  rotante facile e cronologia della levetta ora valgono solo per il vero Link (prima Link Oscuro poteva
  consumare la stamina di Link, ottenere/dare invincibilità o reagire agli input del giocatore).
- Rotante senza magia: il limite di carica non lasciava margine al passo di carica di Link, così poteva
  partire il rotante grande senza magia. Ora resta sotto la soglia.
- Stordimento leggero: niente più stordimento sui colpi parati o che rimbalzano (scudi, armature, metallo).
- Fuoco di Din veloce: la tinta rossa dello schermo veniva tagliata di colpo; ora dura quanto il fuoco.
- Ombre di contatto (AO): i pavimenti visti di taglio si sarebbero scuriti; ora il test a coppie riconosce
  le superfici piane e scurisce solo angoli e punti di contatto.
- Guida di Navi: niente consigli senza Navi, da morti o in prima persona; nuvoletta più in basso e più
  stretta per non coprire cuori e pulsanti; gli a capo non fanno più saltare le parole mentre si scrivono.
- Barra della postura con cornice bronzo, coerente con le barre stile Dark Souls.

## Feedback test iPad: nitidezza, barre, rotante, Navi

- **Immagine sgranata su iPad (causa trovata)**: con Metal, SDL/ImGui riportavano lo schermo in "punti"
  (scala 1) invece dei pixel Retina: UI e gioco venivano disegnati a meta' risoluzione e ingranditi.
  Ora il drawable usa i pixel veri (`SDL_GetWindowSizeInPixels`), ImGui riceve la scala giusta e il
  gioco segue (opzione esistente `HPGfx.NativeRes`, attiva di base).
- **Font nitidi**: i glifi vengono rasterizzati alla densita' reale (scala UI x Retina) invece di essere
  ingranditi 4x. Atlante verificato con uno strumento: 4096x4096.
- **Post-processing meno slavato**: saturazione 1.2, bloom 0.15 (soglia 0.88), calore 0.15; FXAA solo sui
  bordi veri (soglia piu' alta), non piu' sui dettagli delle texture.
- **Texture effetti**: colori piu' saturi (meno nucleo bianco), polvere senza grana fine.
- **Barre vita**: piu' sottili (nemici 3-3,5, boss 4,5); la parte del danno recente scende subito anche
  durante le combo. Disegno nuovo in `HPDraw.cpp` (solo ImGui), controllato con anteprima offline.
- **Navi**: riquadro piatto blu notte stile messaggi di Navi, senza bagliori/contatore, triangolo
  "avanti" a fine testo. Nuovo tasto **Navi** mappabile su joystick/tastiera (Controlli > Controller
  Bindings > "Navi (HarkinianPad)"), di base Select/View/Share e N; tasto N64 facoltativo.
- **Colpo rotante facile**: piu' severo (levetta quasi a fondo, ~300 gradi in 0,55 s, niente pause o
  ritorni), per non partire per sbaglio.

## HUD ed effetti con le texture originali

- Le texture AI degli effetti sono state tolte (troppo "AI"). Niente immagini nel repo.
- Cuori, barra della magia, icona rupia e chiave ora usano le **texture originali del gioco**, lette a
  runtime dai dati del giocatore (`HPHudTex.cpp`), con gli stessi colori dell'HUD N64 (rosso 255,70,50,
  doppia difesa con bordo bianco, magia verde 0,200,0 e gialla quando si consuma, colori del portafoglio).
- Tocco moderno: ingrandimento bicubico con bordi netti (nitide su Retina) e ombra morbida.
- Barre dei nemici e dei boss: cornice chiara come la barra magia, rosso vivo con la sfumatura della
  texture originale, danno recente che si svuota in giallo. Boss con cornice dorata.
- Effetti: scintilla, stella d'impatto, polvere e foglia usano gli sprite originali (gEffSpark1Tex,
  gEffHitMark2Tex, gDust3Tex, gWitheredLeafTex) ingranditi in modo morbido; bagliore, anello, scia e
  fendente restano forme semplici procedurali. Se una texture non si carica si usa il disegno vecchio.
- Da provare su iPad: aspetto di cuori/magia/rupie, barre nemici, effetti dei colpi.

## Controllo errori, barre stamina/postura, shader

- Stamina e postura rifatte con la cornice originale della barra magia (stesse texture del gioco) e il
  riempimento con la sfumatura originale. Stamina oro, arancio se bassa, rossa lampeggiante se vuota.
  Postura centrata in basso, si riempie dal centro (giallo -> rosso), lampeggia quando si rompe.
  Tolte le forme vettoriali (piastra esagonale, rombi, gioiello).
- Corretto un errore di tipo (`const ImTextureID` con la macro `void*`) e due avvisi; nessun avviso nei
  file HarkinianPad, controllo iOS a zero errori.
- Shader: il dithering finale ora si aggiunge in spazio gamma (su schermo sRGB faceva grana nelle scene
  scure); riflesso del sole sull'acqua meno puntiforme (sfarfallava pixel per pixel). La compilazione
  vera delle shader la fa Codemagic con `xcrun metal` prima della build dell'app.

## Immagine sgranata su iPad: causa vera

- Lo screenshot dall'iPad era tutto morbido, anche il testo dell'HUD: il frame intero era a meta'
  risoluzione e poi ingrandito. Su iOS la finestra SDL veniva creata senza `SDL_WINDOW_ALLOW_HIGHDPI`,
  quindi UIKit dava un drawable 1x e SDL riportava i "punti" anche come pixel (la correzione Retina
  precedente leggeva quel valore e non cambiava niente).
- Ora su iOS la finestra chiede l'alta risoluzione (opzione `gEnhancements.HPGfx.NativeRes`, attiva di
  default): gioco e interfaccia disegnati ai pixel veri dello schermo, come su Mac Retina.
- Barra magia piu' piccola (1.6 px per unita' invece di 2.2) e stamina piu' sottile.

## Grana delle texture: mipmap (causa trovata dallo screenshot)

- Analisi dello screenshot iPad: i bordi dei poligoni hanno gradini di 1 pixel, quindi la scena ora e'
  a risoluzione piena. La grana veniva dalle texture: il renderer Metal le caricava senza mipmap, cosi'
  pavimenti e muri lontani leggevano pochi texel a caso per pixel (grana che sfarfalla).
- Ora (`gEnhancements.HPGfx.Mipmaps`, attivo): catena di mipmap generata al caricamento
  (`hp_gfx_mips.h`, colore pesato per l'alpha, copertura delle texture ritagliate mantenuta cosi' erba e
  recinzioni non spariscono), filtro trilineare + anisotropico 8x da lontano; da vicino resta il filtro
  a 3 punti del N64 (lo shader lo usa solo quando la texture e' ingrandita). Test shader nuovo
  `hp_threepoint_lod.metal` compilato da Codemagic.
- Stamina con l'HUD originale: ora la disegna il gioco stesso accanto alla barra della magia (stesse
  texture, stessi margini e aggancio ai bordi): prima era calcolata a mano e risultava spostata.
- Parata perfetta: niente scritta grande ne' lampo a tutto schermo. Piccolo lampo a croce e anello sul
  punto del colpo, un solo suono (il "ting" dello scudo un po' piu' acuto). Scritta piccola "Parata"
  facoltativa (spenta di default).

## Immagine sgranata: misura sugli screenshot e fix della risoluzione su iPad

- Misura sugli screenshot IMG_0221, IMG_0222 e IMG_0223 (2360x1640): le differenze tra pixel vicini si alternano
  pari/dispari (circa 1,4:1) sia in orizzontale sia in verticale. È l'impronta di un'immagine disegnata a metà
  risoluzione (1180x820) e poi ingrandita 2x con filtro bilineare. Lo stesso test su un'immagine nitida rimpicciolita
  e ri-ingrandita dà lo stesso schema, con la stessa fase. Le mipmap non c'entravano: tutto il gioco era a 1x.
- Causa: su iPad SDL può riportare la finestra in punti anche con `SDL_WINDOW_ALLOW_HIGHDPI`. Il backend Metal,
  ImGui e la dimensione del framebuffer del gioco si basano tutti su quel valore.
- Fix (`gfx_metal.cpp`, `HPGetWindowPixelSize`): su iOS la dimensione in pixel ora si legge da Core Animation, cioè
  i bounds del layer Metal per il `nativeScale` dello schermo. Il `contentsScale` del layer viene allineato, così
  quando SDL aggiorna il drawable (rotazione, layout) non torna a 1x. Drawable, scala del framebuffer di ImGui e
  framebuffer del gioco usano tutti questo valore.
- Diagnostica: in Extra > Grafica, sotto "Risoluzione Retina nativa", ora c'è la riga
  "Schermo: WxH px / Immagine del gioco: WxH". Se l'immagine è ancora a metà risoluzione la riga lo dice.

## Bottoni A/B/C semitrasparenti

- Non è un bug della mod: la texture originale dello sfondo dei bottoni (`gButtonBackgroundTex`, IA8) ha un alpha
  parziale, quindi nel gioco originale la scena si vede attraverso i bottoni.
- Nuova opzione Extra > HUD > "Bottoni A/B/C pieni" (`HPHud.OpaqueButtons`). È attiva di default perché l'ha
  chiesto l'utente. Ridisegna lo sfondo di B, dei C e di A una seconda volta con lo stesso colore e alpha
  (alpha 1-(1-a)^2), così i bottoni sembrano pieni e spariscono comunque insieme all'HUD.

## Impatto delle parate

- Nuova funzione `HPFx_ParryImpact(play, perfect)` in HPFx.c.
  - Parata normale contro un nemico: scossa breve della camera (5 frame) e vibrazione leggera del controller.
    C'è un limite di una volta ogni 6 frame, così un colpo che dura più frame non fa tremare tutto.
  - Parata perfetta: scossa più forte con un piccolo "pugno" di zoom (10 frame), vibrazione piena del controller
    e 4 frame di rallentatore per i nemici (Link resta normale). Sostituisce la scossa quasi invisibile di prima.
- Slider Extra > Combattimento > "Impatto delle parate" (`HPParry.Impact`): va da 0 a 2x, di default 1x, e 0 spegne
  l'effetto. La vibrazione del controller usa il sistema rumble del gioco, quindi rispetta le impostazioni di SoH.
- Aggiornamento: tolta la vibrazione del controller (l'utente la trovava fastidiosa). Aggiunti i suoni metallici.
  - Parata perfetta: `NA_SE_IT_SHIELD_REFLECT_SW` (x1.12) insieme a un clang `NA_SE_IT_SWORD_STRIKE_HARD` (x1.18).
  - Parata normale contro un nemico: un "tock" più sordo, `NA_SE_IT_SWORD_STRIKE` a frequenza 0.88 e volume 0.75,
    sopra il suono originale dello scudo.

## Ricontrollo grafica: grana del dithering e scalini sui bordi

- **Grana che sfarfalla:** il template Fast3D fa il dithering alpha N64 (`G_AC_DITHER`, usato per oggetti ed erba
  lontani che sfumano, effetti e nemici che spariscono) con rumore casuale a blocchi grandi un pixel N64. Su iPad
  sono circa 7x7 pixel veri, e cambiano a ogni frame.
  - `HPInjectFineDither` (hp_gfx_shaders.h) sostituisce quella riga nel sorgente generato con un pattern ordinato
    4x4 grande un pixel vero e stabile. La copertura è la stessa, ma sul Retina si vede come una trasparenza liscia.
  - CVar `gEnhancements.HPGfx.FineDither`, attivo di default.
- **Nota importante:** su iOS gli shader arrivano da `soh.o2r`, che `generate-port-archive.sh` genera PRIMA che la
  patch venga applicata. Le modifiche ai file `.shader.metal` quindi non arrivano nell'app: vanno fatte come
  iniezione a runtime sul sorgente generato (come per mipmap e acqua).
- Il test shader su Codemagic ora riceve il `default.shader.metal` vero, ne estrae il blocco del dither, ci applica
  l'iniezione e compila il risultato (`hp_alpha_dither.metal`).
- **Scalini sui bordi:** su iPad l'MSAA era spento (default 1). Ora è 4x di default su iOS (interpreter e menu).
  Sui chip Apple la risoluzione MSAA avviene on-tile. Limite noto: con MSAA attivo l'AO e il rim light del
  post-processing si spengono da soli, perché il buffer di profondità multicampione non si può leggere. Per
  riaverli bisognerebbe aggiungere il resolve della profondità.
- Percorso ricontrollato e senza altri problemi:
  - framebuffer del gioco alla risoluzione dello schermo (fix del layer);
  - `ImGui::Image` 1:1;
  - mipmap con filtro trilineare e anisotropico;
  - three-point solo in ingrandimento;
  - dither del post-FX in spazio gamma.

## Capriola invulnerabile e progressione

- **Capriola:** durante la finestra di schivata Link è davvero invulnerabile (timer di invincibilità negativo:
  nessun danno da nessuna fonte, la hurtbox resta per riconoscere la schivata). Nessun cambio di aspetto: i colpi
  semplicemente lo trapassano. Finestra di default 6 frame (massimo 12).
- **Progressione** (`HPProgress.cpp`, CVar `HPProg.Enabled`, **attiva di default** su richiesta): le statistiche si
  leggono dal salvataggio.
  - Stamina massima: bambino 70, adulto 90, +10 per livello di forza, +1,5 per cuore oltre il terzo.
  - Costo delle parate: Deku +30%, Hylia normale (+20% da bambino), Specchio -25% e +1 frame di parata perfetta.
  - Tuniche: Goron -15% danni e -10% costo parate; Zora +25% ricarica.
  - Stivali: ferro (ricarica x0,6, capriola -3 frame e x1,6 costo); volanti +1 frame.
  - Spade: postura x0,85, x1,15 e x1,5.
  - Danni subiti: bambino x1,2, adulto x1,1.
  - Barra della stamina più lunga con la stamina massima (sia nell'HUD moderno sia in quello originale).
- **Banner** dei potenziamenti: quando ottieni un oggetto nuovo compare cosa ti dà. CVar `HPProg.Toasts`.
- L'effetto "fantasma" e la perdita delle rupie alla morte sono stati provati e poi tolti su richiesta.

## Aloni di pixel, bordi ritagliati e Navi con il box del gioco

- **Aloni:** le texture N64 hanno colori casuali (spesso neri) nei texel del tutto trasparenti. Il filtro
  three-point li mescolava nei bordi, e sul Retina compariva un bordino scuro o colorato attorno ad alberi, erba,
  effetti e sprite. Ora, negli shader con alpha, i tre campioni vengono pesati per l'alpha (`HPInjectPremulFilter`).
  CVar `HPGfx.NoHalo`, attivo di default.
- **Bordi ritagliati** (erba, foglie, recinti, capelli): l'MSAA non li leviga, perché usano un alpha test secco.
  - Con l'MSAA attivo, la variante multisample dello shader trasforma l'alpha del bordo in una rampa di un pixel e
    usa l'alpha to coverage (`HPInjectEdgeAA`, function constant 7 nella variante MSAA). Senza MSAA non cambia nulla.
  - Il blending è spento per questi shader: era già inutile, visto che l'alpha valeva 1 oppure il pixel veniva
    scartato.
  - CVar `HPGfx.EdgeAA`, attivo di default.
- **FXAA:** con l'MSAA attivo viene saltato, perché sopra all'MSAA sfocava solo le texture.
- Il test shader su Codemagic compila anche `hp_threepoint_premul.metal` e `hp_alpha_edge.metal`, ricavati dal
  template vero. Controlla anche che le righe cercate esistano davvero.
- **Navi:** il consiglio non usa più una nuvoletta ImGui ma il sistema dei dialoghi del gioco. Un `naviTextId`
  negativo con l'id personalizzato `0x7E5A` fa volare Navi da Link (come i suoi richiami). Il testo arriva tramite
  il hook `OnOpenText` come `CustomMessage` nel box blu originale (`TEXTBOX_TYPE_BLUE`), con font, suoni e
  impaginazione del gioco. Le lettere accentate che il font non ha (ì, ò) diventano lettere semplici.

## Epona agile (stile Torrent)

CVar `HPEpona.Agile`, **attiva di default** su richiesta. Tasto del salto: `HPEpona.JumpBtn`, di default R.
Modifiche in `z_en_horse.c`:

- **Sterzo relativo alla camera:** in `EnHorse_UpdateStick` la levetta viene ruotata da direzione su schermo a
  direzione rispetto al cavallo. Il resto del codice di Epona resta quello originale.
- **Sterzata quasi lineare:** l'originale è cubica, quindi le piccole correzioni quasi non giravano il cavallo.
  Ora il limite è 1,8 volte quello originale.
- **Accelerazione e frenata:** accelera due volte più in fretta e si ferma in fretta quando lasci la levetta.
- **Niente scatti all'indietro:** tirando indietro non frena più sbandando e non va in retromarcia: curva stretta.
  Gira sul posto molto più rapida e non aspetta più 8 frame prima di partire.
- **Salto a comando:** di passo o al trotto il salto basso, al galoppo quello alto. Usa le stesse animazioni,
  suoni e atterraggi dei salti delle staccionate e rispetta `ENHORSE_CANT_JUMP`. In aria si può correggere un po'
  la direzione.

## Fix crash degli shader (bordi lisci)

- **Causa:** la variante dei bordi lisci usava una function constant di Metal. Lo shader normale veniva creato
  senza specializzarla, e Metal rifiuta di costruire una pipeline con una funzione non specializzata. La pipeline
  restava nulla e il gioco crashava al primo disegno di erba, foglie o recinti.
- **Fix:** niente più function constant. Lo switch ora è `constant bool hpA2C = false;`, e la variante MSAA è una
  seconda compilazione con `true` (`HPEdgeAAVariant`).
- **Reti di sicurezza aggiunte:**
  - se la pipeline con alpha to coverage fallisce, si riprova senza;
  - se una qualsiasi modifica HarkinianPad allo shader non compila sul dispositivo, si usa lo shader originale
    (`hpPristine`) invece di crashare.
- Il test shader compila anche `hp_alpha_edge_msaa.metal` e verifica che non ci siano function constant.
- Verificata la sintassi di `CreateAndLoadNewShader` con mock delle classi Metal.

## Fix Skulltula, barre vita e tasto Navi

- **Skulltula e nemici speciali:** postura, colpo mortale, riposta e stordimento ora valgono solo per i colpi che
  fanno danno davvero (niente rimbalzi, parti immuni o `COLTYPE_METAL`, come la faccia della Skulltula). In più
  `HPFx_IsSpecialEnemy` esclude del tutto i nemici con regole proprie (Skulltula, Like Like, Bubble, Beamos,
  Keese, Deku Scrub, Wallmaster, Tektite, Poe e altri): per loro vale solo il danno normale del gioco.
  `HPFx_OnPlayerHit` riceve ora anche `acInfo` da `z_collision_check.c`.
- **Barre vita:** la modalità Souls (vita ×1,5) non aggiornava la vita massima salvata dal gioco, quindi la barra
  restava piena finché il nemico non perdeva il 50% in più, poi crollava di colpo. Ora `SetActorMaximumHealth`
  viene aggiornato. Le barre HarkinianPad usano lo stesso massimo e si azzerano quando un nemico rinasce nello
  stesso posto. La barra del boss usa come massimo la vita più alta vista.
- **Tasto Navi:** nel menu Extra, sotto "Guida di Navi", c'è ora "Assegna tasto": premi e poi premi un tasto del
  joystick o della tastiera (aspetta mezzo secondo, così il tasto usato per cliccare non viene preso). C'è anche
  "Cancella". Resta anche la riga in Configura controller.

## Fix: i nemici non prendevano danno

- **Causa principale:** lo stordimento al colpo, la postura rotta, il rallentatore e l'hit-stop congelano il
  nemico (`freezeTimer`). Ma `Actor_UpdateAll` azzera `colChkInfo.damage` a ogni frame, anche quando il nemico è
  congelato. Così il danno del colpo spariva prima che il nemico potesse applicarlo, e funzionava solo la riposta,
  che toglie la vita direttamente.
- **Fix:** in `z_actor.c` il danno resta in sospeso se il nemico ha saltato l'aggiornamento perché congelato
  (`freezeTimer > 1` prima del decremento), solo con gli extra di combattimento attivi
  (`HPFx_KeepFrozenDamage`). Un danno già usato non viene mai contato due volte.
- **Stato vecchio tra le scene:** stordimenti, postura e barre restavano in memoria al cambio di scena. Un nemico
  nuovo allo stesso indirizzo poteva ereditare uno stordimento lunghissimo o una postura "rotta". Ora:
  - tutto si azzera quando cambia la scena o la partita;
  - stordimento e postura ricordano l'id dell'attore;
  - lo stordimento finisce quando il nemico muore.
- **Altre correzioni:**
  - `COLTYPE_NONE` (molto usato dai nemici) non viene più scambiato per un colpo che rimbalza: solo metallo, legno,
    roccia e alberi;
  - postura, colpo mortale e riposta contano una volta per fendente, anche se il colpo tocca più parti del nemico;
  - l'hit-stop non congela più i nemici su colpi parati o sui nemici speciali.
- Controllo con `-Wall -Wextra` e avvisi extra (non inizializzati, formati, limiti di array) su tutti i file
  HarkinianPad e sui file del gioco modificati: nessun problema serio, solo avvisi innocui.

## Rework della riposta e rifinitura del combattimento

- **Segno del colpo mortale:** un punto rosso pulsante appare al centro del nemico esposto, cioè con la postura
  rotta o appena parato perfettamente (`DrawExecMarks`).
- **Scatto (lunge):** premendo B contro un nemico esposto Link si gira verso di lui e scatta per 7 frame, veloce
  all'inizio e con una frenata, fermandosi alla portata della spada (`ExecUpdate`). Così il colpo arriva sempre.
- **Impatto cinematico** (`ExecImpact`):
  - fermo-immagine di Link e del nemico (il danno non si perde);
  - rallentatore che sfuma;
  - zoom della camera che stringe in fretta e si allarga piano, su ogni frame via `OnGameFrameUpdate`, regolato da
    "Impatto delle parate";
  - Link intoccabile per tutta l'esecuzione;
  - suoni pesanti abbassati di tono;
  - esplosione di particelle sempre visibile (`HPFx_ExecutionBurst`): oro per la riposta, rosso per il colpo
    mortale, con una scia lungo il taglio.
- **A schermo** (`DrawExecutionFx`): lampo di 0,1 s, bordi che si scuriscono, fendente luminoso inclinato che
  attraversa il nemico, anello che esplode.
- **Danni:**
  - colpo mortale: i nemici normali muoiono sul colpo con la loro animazione; i boss perdono il 20% della vita
    massima (regolabile 5–60%). Restituisce il 40% della stamina;
  - riposta: danno pari al 35% della vita (8% per i boss), +30 di postura (+18 per i boss), 25% di stamina
    restituita. La finestra sale a 1,8 s e non vale contro i nemici speciali.
- **Rifinitura:**
  - rallentatore con uscita morbida: nell'ultimo terzo il tempo va a 3/4 di velocità invece di tornare normale di
    colpo;
  - postura come in Sekiro: i nemici feriti la riempiono prima (fino a +30%) e la recuperano più piano (a vita
    bassa circa la metà); il recupero parte dopo 2,25 s;
  - testi del menu e italiano aggiornati.

## Strumenti di lavoro e analisi automatica

- Installati nel container di sviluppo: `ccache` (ricompilazioni più veloci), `cppcheck` e `clang-tidy` (ricerca
  automatica di bug), `universal-ctags` (indice dei simboli: si trova una funzione senza leggere file interi).
- Uno script unico fa la trafila con output minimo: build, controllo iOS dei soli file cambiati, lint, patch,
  hash, controllo di sicurezza, commit e push.
- Prima analisi di tutto il codice HarkinianPad:
  - corretto `HPRematch.cpp` `CanStart`, che usava `play` prima di controllare che non fosse nullo;
  - gli altri avvisi sono falsi allarmi (concatenazione di stringhe nelle macro CVar, `play` già controllato) o
    arrotondamenti innocui.

## Animazioni vive (Link ed Epona)

- Nuovo extra "Living Animations" (`HPAnim.Enabled`, **acceso di base su richiesta**) con intensità regolabile
  0–2x in Extra.
- Link si inclina nelle curve in base a velocità e sterzata, si piega in avanti quando accelera e indietro quando
  frena; contraccolpo quando subisce danno; leggero "schiacciamento" all'atterraggio dopo una caduta; respiro
  visibile quando sta fermo.
- Epona si inclina in curva in modo fluido quando corre, e Link in sella segue l'inclinazione.
- Disattivato in automatico durante filmati, dialoghi, arrampicate, nuoto, salti e prima persona.

## Sangue, riposta cinematica ed effetti grafici

- **Sangue** (Extra > Grafica, spento di base): gocce che volano nella direzione del colpo, si allungano
  cadendo e lasciano macchie a terra che si allargano piano e svaniscono dopo qualche secondo; pozza sotto il
  nemico dopo un colpo mortale. Quantità regolabile (0,25–2x) e macchie disattivabili. Colore per tipo di
  nemico: rosso, rosso scuro (Ganon, Dark Link, Dead Hand), linfa verde (piante, Gohma, meduse, Like Like),
  ectoplasma viola che sale (fantasmi, Wallmaster, Bongo Bongo, Phantom Ganon), polvere d'ossa (Stalfos,
  Stalchild, Skulltula, ReDead), solo scintille (Armos, Iron Knuckle, Beamos), braci (nemici di fuoco),
  schegge di ghiaccio (Freezard), acqua (Morpha). Texture di gocce e macchie generate dal codice.
- **Esecuzioni cinematiche** (con parata o postura attive, acceso di base): Link affonda la spada con le
  stoccate del gioco (la grande stoccata finale della combo per il colpo mortale), il busto si piega in
  avanti; all'impatto una sotto-camera stacca di lato e gira piano per circa 1–1,5 s e torna dolcemente alla
  camera normale; il nemico barcolla all'indietro; Link estrae la lama e fa un passo indietro. Niente camera
  sui boss, in acqua, a cavallo o dove non c'è spazio (controllo con le collisioni); si chiude subito se
  parte un filmato o un'altra camera del gioco.
- **Sigillo dell'esecuzione** ridisegnato (nucleo rosso, punte a rombo, anello a quattro archi che gira,
  onda quando compare) con un segnale sonoro quando il nemico diventa giustiziabile.
- **Vita bassa**: bordi rossi a due strati che pulsano come un battito "tu-tum", più forte e veloce quanto
  meno vita resta.
- **Scia per arma** (con "Scia della spada migliore"): Kokiri verde, Suprema blu, Biggoron oro, Bastone
  Deku arancio, Martello argento.
- **Particelle** (con "Più particelle"): polvere/schizzi sotto gli zoccoli di Epona in base al terreno,
  polvere quando Link rotola, scintille e graffio che resta sul muro quando la spada colpisce una parete
  (schegge sul legno, polvere sul terreno morbido).

## Grande revisione bug e nuova velocità dei nemici (Souls)

- **Velocità nemici e boss** (Souls): al posto delle caselle "2x" ci sono due scelte 1x / 1,25x / 1,5x /
  1,75x / 2x (nuovo `HPSouls.EnemySpeed` e `HPSouls.BossSpeed`; le vecchie caselle accese diventano 2x).
  - Il nemico esegue il proprio aggiornamento una volta in più ogni tanto (a 1,5x un frame sì e uno no): IA,
    tempi, attacchi, eventi delle animazioni e collisioni restano sincronizzati come nel gioco vero.
  - Niente scatti: a schermo il modello viene disegnato dove sarebbe con passi perfettamente regolari
    (posizione, direzione e ogni articolazione dello scheletro spinte avanti della frazione di passo che
    manca). Le collisioni e l'IA usano sempre la posizione vera. Verificato con una simulazione: passi a
    schermo identici a 1,25x, 1,5x, 1,75x e 2x.
  - Mai durante i filmati; rispetta fermo-immagine, stordimenti e rallentatore; Barinade aggiornato in
    ordine come nell'opzione originale; non si somma all'opzione "Hyper" del gioco (Boss Rush, Rivincita).
- **Bug corretti**:
  - il rallentatore (riposte, parate, cambi di fase dei boss, guardia rotta) e il micro fermo-immagine dei
    colpi leggeri non facevano niente: il gioco ignora `freezeTimer = 1`. Ora il rallentatore gira a fine
    frame e ferma un aggiornamento sì e uno no (uscita morbida 3/4); mai in filmati e dialoghi; piattaforme,
    porte, interruttori e forzieri restano a velocità normale;
  - con "Animazioni vive" spente l'inclinazione originale di Epona in curva veniva azzerata;
  - in sella Link si inclinava attorno a sé invece che attorno agli zoccoli di Epona (sembrava scivolare);
  - lo scatto della riposta poteva portare Link oltre un bordo o nel vuoto (nemici volanti) e il passo
    indietro poteva farlo cadere: ora entrambi si fermano davanti a muri, burroni e dislivelli;
  - più schizzi di sangue nello stesso colpo sui nemici con più sfere di collisione;
  - il suono del sigillo dell'esecuzione partiva dal disegno dell'HUD: ora parte dal ciclo di gioco.
- Strumenti usati: build Linux completa, controllo di compilazione iOS dei file toccati, cppcheck,
  clang-tidy (bugprone + analyzer su tutti i file HarkinianPad: solo falsi allarmi rimasti), avvio di prova
  del programma, simulazione numerica della fluidità.

## Rifinitura: foglie, atmosfera, telecamera in acqua, scudi e combattimento più vario
- **Foglie dell'erba**: molte meno (una ogni tanto camminando, 2-3 atterrando), più piccole, ognuna di
  un verde diverso (a volte secca). Non sono più figurine piatte: girano in 3D, ondeggiano come vere
  foglie (scendono piano quando sono di piatto, più in fretta di taglio) e si posano a terra per un attimo.
- **Atmosfera**: circa metà delle particelle (lucciole, foglie, polvere) e più piccole; le foglie che
  cadono dagli alberi sono le stesse foglie 3D e si posano sul terreno vero sotto di loro.
- **Telecamera nuoto fluida** (`HPCamera.Swim`, spenta di base): quando Link si tuffa la telecamera lo
  segue sott'acqua invece di restare bloccata in superficie; l'onda entrando in acqua è più corta e
  morbida; sott'acqua niente tremolio, solo una deriva lenta.
- **Impatto sugli scudi** (`HPGuard.Enabled`, spento di base): quando un nemico para (scudo, armatura,
  spada) lampo grande, stella e scintille verso Link, onda d'urto sul piano dello scudo, clang metallico
  profondo, fermo di 3-4 aggiornamenti, scossa della telecamera e icona a scudo "Bloccato". I nemici in
  guardia fanno brillare lo scudo (più forte quando la alzano) così si capisce prima di colpire.
- **Combattimento più vario** (con "IA aggressiva"):
  - nei gruppi un nemico non agganciato ogni tanto attacca di lato o alle spalle (uno alla volta, poi
    pausa), invece di aspettare il turno: Stalfos, Lucertoli, Lupos, Gerudo;
  - ritmo degli attacchi scelto a caso (Stalfos, Lucertolo): normale, ritardato (carica lenta e colpo
    improvviso) o rapido;
  - Stalfos e Gerudo possono contrattaccare subito dopo aver parato la spada di Link.

## Spin attack, danno attraverso la parata, bilanciamento bambino/adulto
- **Spin attack rinnovato** (`HPSpin.Rework`, spento di base, incluso nel preset Souls):
  - mentre carichi, i colpi leggeri ti fanno danno (con scintille e lampeggio) ma non interrompono la
    carica; la interrompono solo i colpi pesanti: boss, nemici pesanti (Nocca di Ferro, Moblin...),
    fuoco/ghiaccio/elettricità/spinta, danni da 1,5 cuori in su e gli attacchi imparabili;
  - durante la rotazione un'area circolare con la portata della spada (bambino 58, adulto 78, armi a due
    mani 92) colpisce con lo stesso danno e lo stesso tipo della spada: ogni nemico vicino viene colpito.
- **Danno attraverso la parata** (`HPBlock.Chip`, spento di base, incluso nel preset Souls): una parata
  normale lascia passare un po' di danno, in base a quanto colpisce forte il nemico e allo scudo (Deku x1,5,
  Hylia x1 / x1,15 da bambino, Specchio x0,65), poi tunica ed età; al massimo mezzo cuore prima dei
  moltiplicatori. Mai con la parata perfetta, mai su proiettili e attacchi da rimandare indietro (noci,
  rocce degli Octorok, sfere di Ganon e Ganondorf spettrale), e non può uccidere.
- **Bambino un po' più facile, adulto un po' più difficile** (Progressione HarkinianPad):
  - danni subiti: bambino -15% (prima +20%), adulto +15% (prima +10%);
  - stamina: bambino 78 con ricarica x1,3, adulto 90 con ricarica x0,95;
  - da bambino +1 frame di parata perfetta e la Spada Kokiri rompe la postura normalmente;
  - con l'IA aggressiva: da bambino pause più lunghe, meno combo/finte/contrattacchi/attacchi ai fianchi,
    simbolo rosso più lungo; da adulto il contrario.

## Ritmo variabile degli attacchi esteso ad altri nemici e boss (IA aggressiva)
- Ritmo scelto a caso a ogni attacco (normale, ritardato con carica lenta e colpo di scatto, rapido;
  da bambino più spesso normale) ora anche per: Lupos (artigliata), Stalchild, Nocca di Ferro (colpo
  d'ascia dall'alto, solo quando non è imparabile così il simbolo rosso resta preciso), Gohma (impennata
  prima dell'affondo), mani di Bongo Bongo (pugno), lanci normali di Ganondorf spettrale (la luce sulla
  lancia dura quanto la carica) e sfere di luce di Ganondorf (trattenute o lanciate prima).
- Suoni e scosse legati a frame esatti convertiti in controlli che funzionano a qualsiasi velocità.

## Revisione bug (dopo spin, parata e IA)
- Spin attack: il cerchio dello spin colpisce ogni nemico una volta sola per giro (e mai chi è già stato
  colpito dalla spada nello stesso giro). Prima un boss o un nemico senza invincibilità dopo il colpo
  poteva prendere danno a ogni frame.
- Danno attraverso la parata: un colpo che resta a contatto con lo scudo per più frame toglie vita una
  volta sola (prima poteva toglierla a ogni frame di contatto).
- Lucertolo/Dinolfos: il "colpo trattenuto" ora rallenta tutta la carica fino al fendente vero (frame 12),
  non si ferma a metà.
- Controllati: ordine di velocità animazione / controlli sui frame (suoni e scosse non saltano né si
  ripetono), simbolo rosso sempre a tempo, contrattacchi una sola volta, collisori validi.
- Strumenti: build Linux, compilazione iOS di tutti i 16 file toccati, cppcheck, clang-tidy (bugprone +
  analyzer): rimasti solo falsi allarmi già noti.

## Meno "bullshit" nel combattimento, tasto Navi e menu Extra rifatto
- **Tasto Navi**: il tasto stava nei bit alti dell'input e il gioco tagliava la pressione a 16 bit, quindi
  non arrivava mai. Ora la pressione si legge dallo stato del tasto: funziona con qualsiasi tasto
  assegnato (default Select/View/Share e N).
- **Attacchi imparabili**: rari (opzione Spenti / Rari / Normali). Con "Rari" metà delle volte e almeno
  12 s tra uno e l'altro (18 da bambino). Prima del colpo il nemico si ferma nella posa di carica con il
  simbolo rosso (0,4 s, 0,25 s i boss, di più da bambino): c'è il tempo di vederlo e schivare.
- **Capriola con l'aggancio**: anche in avanti (prima faceva l'attacco in salto; l'attacco in salto resta
  con A e levetta ferma).
- **Invincibilità della capriola**: 10 frame dal primo frame (prima 6 frame che partivano in ritardo),
  regolabile 4-16; stivali di ferro -2 invece di -3.
- **Danno attraverso la parata**: solo per armi da mischia, artigli e pugni (Stalfos, Lucertolo, Gerudo,
  Nocca di Ferro, Moblin, Lupos, Stalchild, Link Oscuro, ReDead...). Mai più teschi di fuoco, Keese e cose
  che vanno parate. Quantità regolabile.
- **Stordimento leggero** tolto: congelava i nemici e li rendeva intoccabili, quindi era inutile.
- **Ritmo dei nemici**: nuova "Aggressività dei nemici" (Calma / Equilibrata, default / Aggressiva =
  quella di prima) per pause, attacchi ai fianchi, colpi rapidi e contrattacchi; nuova "Velocità di carica
  dei nemici" (default 0,85x: più tempo per leggere il colpo, il fendente resta uguale).
- Altre punizioni ammorbidite: guardia rotta 1,8 s senza scudo (prima 2,5), invincibilità dopo un colpo
  del preset Souls 14 frame (prima 10, mai sotto 8: niente più colpi a catena in gruppo).
- **Menu Extra** riorganizzato in pagine: Inizio (con una guida "dove trovare le cose"), Combattimento
  (Attacco / Difesa), Schivata e aggancio, Nemici (IA, velocità, postura), Difficoltà (preset Souls,
  progressione, rivincite), Movimento (Link / Epona), HUD, Effetti, Grafica (Immagine / Luce e dettagli),
  Navi. Velocità di nemici e boss ora sempre visibili.

## Parata, attacco in salto, mirini e stamina
- **Stamina che non si ricaricava**: il contatore dei frame del gioco riparte da 0 a ogni cambio di scena;
  "ricarica bloccata fino a" e "guardia rotta fino a" restavano nel futuro e la stamina (e lo scudo)
  restavano bloccati anche per minuti. Ora si azzerano al cambio di scena e nessun blocco dura più di 3 s.
  Ricarica con lo scudo alzato un po' più veloce (1,2 invece di 0,9), da esausto x0,85.
- Stesso tipo di bug sistemato altrove: simboli rossi fantasma e attacchi ai fianchi bloccati dopo un cambio
  di scena (IA), finestra della parata perfetta sempre aperta dopo un cambio di scena, mirino che poteva
  restare a schermo.
- **Scudo permissivo** (nuovo, acceso di base): con lo scudo alzato un colpo da davanti (fino a ~80 gradi di
  lato) è parato anche se non tocca il quadrato dello scudo. L'arma del nemico rimbalza come in una parata
  vera. Esclusi chi afferra (Wallmaster, Floormaster, Like Like, Mano Morta, Bongo Bongo) e gli imparabili.
- **Parata perfetta**: finestra Permissiva 8 / Normale 6 / Difficile 4 frame (prima 6 / 4 / 3).
- **Attacco in salto assistito** (nuovo, acceso di base): salto + B in aria fa sempre l'attacco in salto;
  il balzo si gira verso il nemico agganciato o il più vicino davanti e copre la distanza giusta; zona di
  colpo più larga davanti a Link mentre la lama scende (ogni nemico colpito una volta per attacco).
- **Mirini**: il mirino di arco/fionda/rampino scorre fluido verso il punto (prima saltava a 20 Hz e
  tornava al centro di colpo), appare e sparisce in dissolvenza, diventa rosso gradualmente sui nemici,
  niente pulsazione. Mirino del lock-on senza pulsazione a scatti, alone più discreto, freccia che fluttua
  piano.

## Seconda revisione (scudo permissivo, ritmo, filtro colpi)
- Scudo permissivo: para solo i tipi di colpo che lo scudo vero può parare (stessi tipi di danno del suo
  collisore), mai senza scudo equipaggiato, solo armi nemiche; escluso anche Morpha (i tentacoli afferrano).
- Ganondorf spettrale: la luce sulla lancia dura esattamente quanto la carica, anche con la nuova velocità
  di carica dei nemici (prima poteva spegnersi prima del lancio). Con l'IA spenta resta come nell'originale.
- Filtro dei colpi (spin e attacco in salto): esce subito per tutto ciò che non è di Link, così non pesa
  sulle collisioni di ogni frame.
- Controlli: build Linux, compilazione iOS, cppcheck, clang-tidy (bugprone + analyzer): solo avvisi già noti.

## Build Mac facile da installare
- Nuovo workflow Codemagic `mac-build` (stesse patch/hash dell'iPad, Xcode 16.4, M2). Resta anche quello GitHub.
- `scripts/package-mac.sh`: dal DMG di cpack crea `HarkinianPad-Mac.dmg` con `HarkinianPad.app`, link ad Applications,
  `LEGGIMI.txt` (`extras/LEGGIMI-Mac.txt`); firma ad-hoc verificata (`codesign --strict`), controllo librerie
  (solo dentro l'app o di sistema), arm64, nessuna ROM. Target macOS 13.0 per SDL/SDL_net/gioco.
- Controllo sintassi del percorso macOS da Linux: `$P/macchk/run.sh <file>` (stub Apple + metal-cpp vero). 77 file modificati: 0 errori.
- Build locale sul Mac dell'utente: `scripts/build-mac-local.sh [--install]` (Homebrew + strumenti Xcode; SDL in
  `~/Library/Caches/harkinianpad-build`, build in `build-mac/`, uscita `dist/HarkinianPad-Mac.dmg`; rilanciabile).

## Build Windows (portatile)
- `.github/workflows/windows-build.yml` (sorgente `extras/windows-build.yml`, copiato da hp.sh ship): job Linux con verifica
  completa dei sorgenti, poi windows-2025 + Visual Studio + vcpkg automatico di Shipwright; `_CL_=/WX-` (avvisi MSVC non fatali).
  Uscita: Artifact `HarkinianPad-Windows-N` (cartella con soh.exe, soh.o2r, LEGGIMI). Salvataggi accanto a soh.exe (portatile).
- Correzioni per MSVC: `__attribute__` -> `ALIGNED8` in HPFx.c, variabile `near` (macro di windows.h) -> `nearby`, cast
  double/float espliciti. Bug trovato: alpha delle scintille nello stile "molto luminoso" superava 255 -> `HPFx_A8` con clamp.
- Controllo approssimato degli avvisi MSVC da Linux: `$P/winchk/run.sh <file>` (solo righe aggiunte).
- Il post-processing Metal (Extra > Grafica) non esiste su DirectX/OpenGL.
- Build locale sul PC dell'utente: `scripts/build-windows-local.ps1` (PowerShell; VS Build Tools + Git; corregge da solo i
  fine riga CRLF; build in `build-windows/`, uscita `dist\HarkinianPad\soh.exe` + collegamento sul Desktop; rilanciabile,
  non tocca Save/json/mods/oot.o2r). Sintassi verificata con pwsh 7.4.
- `scripts/import-ipad.ps1`: porta Save/mods/impostazioni/oot.o2r dallo ZIP dell'iPad accanto a soh.exe (trova ZIP e
  sottocartella, copia di sicurezza in `dist\backup-DATA`). Provato con pwsh 7 su Linux, non su Windows.

## Crash nella Caverna di Ghiaccio (Freezard)
- Il preset Souls alza la vita dei nemici (6 -> 9): `EnFz_Draw` calcolava l'indice del modello come `(6 - vita) >> 1` = -2 e
  leggeva fuori dalla tabella -> crash appena un Freezard veniva disegnato. Ora usa la vita in proporzione al massimo, sempre
  fra 0 e 2. Cercati altri nemici che usano la vita come indice: solo Flare Dancer, gia' limitato nel codice originale.
