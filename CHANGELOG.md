# Changelog

## Aktueller Quellstand: 0.7.9 (unveröffentlicht)

Optionale persönliche Textpriorität pro Charakter/App: `/rc personal chance [0-100]` (ohne Zahl: Status). 100 = persönliche Pools bevorzugen und bisherige Standard-Fallbacks (voreingestellt), 0 = nur Standard, 1–99 = gewichtete Quellenwahl mit Rückfall auf die jeweils andere verfügbare Quelle. Gilt für reguläre persönliche RP-Texte. Vorhandene lokalisierte und ältere persönliche Pools bleiben unverändert; keine Migration, keine Charakternamen, kein neuer Chat-Ausgabeweg. Die Priorität ist keine zusätzliche Chat-Auslösewahrscheinlichkeit.

## Historischer Quellstand: 0.7.8 (unveröffentlicht)

Charaktergebundene RP-Texte: optionales, sprachbezogenes `personalTextsByLocale` in der bestehenden `RPChatMod_CharacterDB` (deDE/enUS/frFR). Gültiger persönlicher Pool der aktuellen RP-Ausgabesprache hat Vorrang, danach vorhandener sprachunabhängiger `personalTexts`-Pool und die reguläre Textauswahl. Keine Migration oder Löschung der alten Daten; fehlende/ungültige neue Pools fallen zurück. Keine automatische Chat-Ausgabe. Editor-Verwaltung und Live-Abnahme folgen separat. Persönliche soziale Sprachzeilen (keine zusätzlichen /me-Zeilen); neue manuelle Schlüssel ohne eingebauten Pool lösen kein natives Emote aus. Klassen-Preview berücksichtigt sprachbezogene persönliche Texte.

## Historischer Quellstand: 0.7.7 (unveröffentlicht)

Sprachharmonisierung (RPAddOns #30): verbleibende lokale Emote-/Chat-Fehler, SpellProbe-, ChatProbe-, Resolver- und Dispatcher-Diagnosen DE/EN/FR. Technische IDs, Statuscodes, Preview-Text und fest definierter OOC-Testpayload bleiben unverändert. Keine Änderung an RP-Texten, Chatversand, Sicherheitsprüfungen, Makros oder SavedVariables. Quiet Login unverändert. Live-Abnahme offen.

## Historischer Quellstand: 0.7.6 (unveröffentlicht)

Quiet Login: optionaler, charakterbezogener Modus über RPChatMod; nur Login-Zeilen fremder Klassen werden unterdrückt. Ohne kompatibles RPChatMod, bei unbekannter Klasse oder deaktivierter Einstellung bleibt die Meldung sichtbar. Warnungen und Fehler bleiben immer sichtbar. Einstellung standardmäßig aus; /rc quietlogin on|off|status, wirksam beim nächsten Login oder /reload. Lokale Befehlsmeldungen in DE/EN/FR. Keine Änderungen an RP-Texten, Chatversand oder Makros. Live-Abnahme offen.

## Historischer Quellstand: 0.7.5 (unveröffentlicht)

Einheitliche lokale Lade-, Hilfe- und Statusmeldungen (RPAddOns #30). Eine Login-Zeile mit TOC-Version (moderne/Legacy-API, sonst ?), Klassenfarbe, geladen/inaktiv und tatsächlichem Hilfebefehl. DE/EN/FR für Login und gemeinsame Status-/Debug-Texte nach Client-Sprache; RP-Ausgabesprache unabhängig. Standalone-Helfer, keine neue Abhängigkeit oder Änderung an Chatversand, RP-Texten, SavedVariables oder Makros. Ältere individuelle Diagnose-/Fehlermeldungen bleiben in ihrer bisherigen Sprache. Prüfen im Live-Client steht aus.

## Historischer Quellstand: 0.7.4 (unveröffentlicht)

- `RECKLESS_SWINGS` (1329555), aktives rangloses Furor-Talent mit dreisprachigen Textpools in KriegerRP 0.2.1, registriert. Der ausgelöste Effekt 1329554 und das passive Tactical Mastery (1310185) bleiben ausgeschlossen. Krieger: 42 Familien / 117 IDs; Gesamtregister: 1.517 IDs, 460 Klassenfamilien und vier Berufs-/Volksfamilien. Priester-Zuordnungen unverändert. Quelle: <https://db.icy-veins.com/wow-forever/spells/1329555> (Datensatz, keine Live-Cast-Bestätigung). Keine Änderungen an Chat-Automatik, Events, SavedVariables oder bestehenden Makros; Ingame-Abnahme offen.
- Regressionen prüfen ID, Klassentrennung, Ausschluss des ausgelösten Effekts und exakte Katalogzahlen.

## Historischer Quellstand: 0.7.3 (unveröffentlicht)

- Sieben zusätzliche belegte Zauber-IDs und fünf neue MAGE-RP-Familien: ARCANE_WRATH (1326079–1326082, Rang 1–4), COMPREHEND_SCROLL (1296017), POLYMORPH_COW (28270), CONJURE_WATER Rang 8 (468766). Bereits registrierte Varianten 28272 und 28271 werden jetzt getrennt als POLYMORPH_PIG bzw. POLYMORPH_TURTLE aufgelöst (ohne Rang; MagierRP 0.2.1 erforderlich). Schaf-Ränge unverändert. Magier 61 Familien / 198 IDs; Gesamtregister 1.516 IDs (459 Klassenfamilien und vier Berufs-/Volksfamilien). Erlernbarkeit von Kuh und Wasserrang 8 im Live-Client nicht verifiziert. FROST_BLAST (entfernt), DETECT_MAGIC (entfernt), FELFIRE (Lernweg unklar), PORTAL_DALARAN und interne Scroll-Verarbeitungszauber bleiben ohne Registry-Eintrag. Quellen: <https://talentsforever.com/mage>, <https://talentsforever.com/hotfixes/2026-11-02>, <https://wow-forever.gg/db/spells/1326079-arcane-wrath/>, <https://db.icy-veins.com/wow-forever/spells/1296017>, <https://db.icy-veins.com/wow-forever/spells/28270>, <https://bindonforever.com/spell/28272>, <https://bindonforever.com/spell/28271>, <https://wow-forever.gg/db/spells/468766-conjure-water/> (geprüft 2026-12-17). Keine neue Chat-Automatik, keine Änderung an bestehenden Makros oder SavedVariables. Gesamtintegration benötigt MagierRP 0.2.1 und aktualisierte Registry-Verträge; Live-Abnahme offen.

## Historischer Quellstand: 0.7.2 (unveröffentlicht)

- Elf zusätzliche Zauber-IDs für die sechs in DruidenRP 0.5.1 gemergten Textfamilien: COWER (8998/9000/9892, Rang 1–3), RAVAGE (6785/6787/9866/9867, Rang 1–4), TELEPORT_MOONGLADE (18960), BERSERK (417141), SHIFTING_POWER (1322605), TRACK_HUMANOIDS (5225), die letzten vier ohne Rang. Druide 58 Familien / 208 IDs; Gesamtregister 1.509 eindeutige IDs (454 Klassenfamilien und vier Berufs-/Volksfamilien). Quellen: <https://questing.wiki/wow-forever/spells/druid/> (numerische Zuordnung) und <https://topbuilds.gg/wow-forever/druid/spellbook/> (Ranganzahl, Build 1.60.1.71346), geprüft 2026-12-15. Keine Lernstufen oder lokalisierten Zaubernamen behauptet. Soziales COWER und Jäger-Begleiter-Cower bleiben getrennt. Keine neuen Events, Chat-Automatik oder Änderungen der bestehenden Textauswahl. Makros bleiben primär. Live-Client-Abnahme offen; Gesamtintegration benötigt mindestens HexerRP 0.7.0 und DruidenRP 0.5.1 sowie aktualisierte exakte Registry-Verträge.
- Regressionen für Ränge, Klassenisolation, Ausschluss von Begleiter-IDs und exakte Katalogzahlen aktualisiert.

## Historischer Quellstand: 0.7.1 (unveröffentlicht)

- Drei weitere belegte Spielerzauber-IDs für die in HexerRP 0.7.0 gemergten Textpools: DEMON_SKIN (687/696, Rang 1/2), AMPLIFY_CURSE (18288, ranglos). Hexenmeister 52 Familien / 170 IDs; Gesamtregister 1.498 eindeutige IDs (448 Klassenfamilien und vier Berufs-/Volksfamilien). Quelle: <https://questing.wiki/wow-forever/spells/warlock/> (Beta 1.60.1.70170, 2026-10-03, CC BY 4.0), wie in Katalogwelle 2 dokumentiert. Keine Zuordnung von Dämonenaktionen oder Summon Incubus ohne eigenen Textpool. Makros bleiben primär; keine neuen Events oder automatischen Chat-Ausgaben. Live-Client-Abnahme offen. Gesamtintegration muss HexerRP mindestens 0.7.0 pinnen und die exakten Registry-Verträge in RPAddOns/RPTextStudio aktualisieren.
- Regressionen für Ränge, Klassentrennung, Ausschluss von Begleiter-IDs und exakte Katalogzahlen aktualisiert.

## Historischer Quellstand: 0.7.0 (unveröffentlicht)

- 18 allgemeine soziale Aktionen und zwei Kulturaktionen (COMFORT, CHEERS) in elf vorhandenen Volksprofilen vertieft; neun Rasse/Klasse-Profile mit individuellen Begrüßungen, Abschieden und zielunabhängigen Dankeszeilen erweitert. 321 neue Originalzeilen in drei Sprachen.
- Ausschließlich gesprochene Texte; keine Änderung an nativen Emotes, Aliasen, Cooldown, Chatversand, BuffThanks, Registry oder SavedVariables.

## Historischer Quellstand: 0.6.19 (unveröffentlicht)

Version `0.6.19` entspricht der TOC.

- Katalogwelle 6: 278 zusätzliche IDs; Schurke 32 RP-Schlüssel / 98 IDs, Schamane 55 RP-Schlüssel / 180 IDs; Registry insgesamt 1495 IDs. Quellen: <https://questing.wiki/wow-forever/spells/rogue/> und <https://questing.wiki/wow-forever/spells/shaman/> (Build 1.60.1.70170, 2026-10-03, CC BY 4.0). Aktive Spielerzauber mit vorhandenen dreisprachigen RP-Schlüsseln; Rangangaben beziehen sich auf diese Beta-Referenz. Gifthandwerk, Schlossknacken, passive Fähigkeiten und nicht belegte neuere IDs bleiben manuell. Reincarnation (20608) bleibt passiv, TOTEMIC_CALL ohne separat belegte ID. Dispatcher erkennt beide Addons und deren Großbuchstaben-Rassenschlüssel inklusive Himmelsgeborene. Keine Änderung an Chatversand, Makros oder Events.

## Historischer Quellstand: 0.6.18 (unveröffentlicht)

Version `0.6.18` entspricht der TOC.

- Katalogwelle 5: 156 zusätzliche IDs; Priester 55 aktive RP-Schlüssel / 235 IDs (vorher 17 / 79), Registry insgesamt 1217 IDs. 232 von 238 Einträgen der Questing.wiki / Talents Forever Referenz (Build 1.60.1.70170, 2026-10-03, CC BY 4.0) sind zugeordnet; die sechs Ränge von Binding Heal (401937, 1240770–1240774) benötigen einen eigenen dreisprachigen RP-Textpool. Drei Lichtbrunnen-Ränge (724, 27870, 27871) aus einem neueren Build ergänzt: <https://db.icy-veins.com/wow-forever/spells/talent/priest/holy/>. Lightwell Renew (z. B. 7001, 27874) bleibt als ausgelöster Effekt ohne Cast-Routing. Zauberbuchübersicht <https://topbuilds.gg/wow-forever/priest/spellbook/> (Build 1.60.1.71346, 2026-12-09) gegengeprüft. Klassenabhängige Volkszauber bleiben PRIEST, allgemeine Volksfähigkeiten separat. Rangangaben beziehen sich auf die numerische Referenz, nicht auf live verifizierte Ränge. Passive und allgemeine Aktionen bleiben ausgeschlossen. Keine Änderungen an Chatversand, Makros oder Events.

## Historischer Quellstand: 0.6.17 (unveröffentlicht)

Version `0.6.17` entspricht der TOC.

- Katalogwelle 4: 63 zusätzliche IDs; Krieger 41 aktive RP-Schlüssel / 116 IDs (vorher 17 / 53), Registry insgesamt 1061 IDs. Alle 116 aktiven Einträge der älteren Questing.wiki / Talents Forever Referenz (Build 1.60.1.70170, 2026-10-03, CC BY 4.0) sind zugeordnet; neuere Zauberbuchübersicht <https://topbuilds.gg/wow-forever/warrior/spellbook/> (Build 1.60.1.71346, 2026-12-09) gegengeprüft. Tactical Mastery (1310185) ist passiv und bleibt ohne Cast-Routing (<https://db.icy-veins.com/wow-forever/spells/1310185>). Reckless Swings (1329555) bleibt bis zu einem eigenen dreisprachigen RP-Textpool offen; 1329554 ist ein ausgelöster Effekt, kein Spielerzauber (<https://db.icy-veins.com/wow-forever/spells/1329555>). Devastate und allgemeine Aktionen werden nicht spekulativ registriert. Vorhandene Textpools bleiben erhalten. Keine Änderung an Chatversand, Makros oder Events; keine Behauptung vollständiger Live-Abdeckung.

## Historischer Quellstand: 0.6.16 (unveröffentlicht)

Version `0.6.16` entspricht der TOC.

- Katalogwelle 3: 124 zusätzliche IDs; Druide 52 RP-Schlüssel / 197 IDs (vorher 17 / 73), Registry insgesamt 998 IDs. IDs aus Questing.wiki / Talents Forever (Build 1.60.1.70170, 2026-10-03, CC BY 4.0); Gegenprüfung des Zauberbuchs mit <https://topbuilds.gg/wow-forever/druid/spellbook/> (Build 1.60.1.71346, 2026-12-09). Bär und Terrorbär nutzen BEAR ohne Rang. Bei LACERATE, FEROCIOUS_BITE und PRIMAL_BITE werden wegen abweichender Ranglisten keine numerischen Ränge behauptet. Neuere nicht belegte IDs sowie fehlende Textschlüssel (z. B. Cower, Ravage, Teleport: Moonglade, Berserk, Shifting Power, Track Humanoids) bleiben offen. Passive Fähigkeiten und generische Aktionen werden nicht ergänzt; historische RP-Textpools bleiben erhalten. Keine Änderung an Chatversand, Makros oder Events.

## Historischer Quellstand: 0.6.15 (unveröffentlicht)

Version `0.6.15` entspricht der TOC.

- Katalogwelle 2: 85 zusätzliche IDs, 874 insgesamt; Magier 56 RP-Schlüssel / 191 IDs, Hexenmeister 50 RP-Schlüssel / 167 IDs. Verwandlung Schwein/Schildkröte als ranglose Varianten. Bestehende RP-Schlüssel in deDE/enUS/frFR. Offen: Amplify Curse (18288), Demon Skin (687/696), Summon Incubus (713) ohne eigene vorhandene RP-Schlüssel. Nicht belegte neuere Fähigkeiten bleiben offen. Dämonen-Aktions-IDs (z. B. Spell Lock, Firebolt) sind keine Spielerzauber. Keine Änderung an Chatversand, Makros oder Events.

## Historischer Quellstand: 0.6.14 (unveröffentlicht)

Version `0.6.14` entspricht der TOC.

- Katalogwelle 1: Paladin und Jäger mit 144 zusätzlichen dokumentierten IDs; 789 IDs insgesamt. Rang- und Klassenfilter-Regressionen. Kein OutputController und keine Änderung am Chatversand; PR #19 wurde ungemergt geschlossen.

## Historischer Quellstand: 0.6.13 (unveröffentlicht)

Version `0.6.13` entspricht der TOC.

- Experimenteller ChatProbe: explizite einmalige manuelle oder auf verfügbare Gruppenkanäle begrenzte Ereignisdiagnose, 15s Verfall, Lockdown-/Kampf-/Gruppenprüfung, kein Retry oder Fallback.
- Standardmäßig aus, keine zusätzliche Event-Registrierung, keine Timer oder SavedVariables. Keine automatische RP-Ausgabe; Zustellung und Taint-Freiheit noch nicht im Spiel bestätigt.

## Historischer Quellstand: 0.6.12 (unveröffentlicht)

Version `0.6.12` entspricht der TOC.

- Live beobachtete Zauber-ID 5697 als `WARLOCK:UNENDING_BREATH` registriert; Quelle: <https://db.icy-veins.com/wow-forever/spells/5697>.
- Regression für Routing, lokale Vorschau, unknown-Liste und Klassenfilter. Keine Änderungen an Textpools oder Versandlogik.

## Historischer Quellstand: 0.6.11 (unveröffentlicht)

Version `0.6.11` entspricht der TOC.

- Zentraler RPDispatcher für alle sieben Klassen, nur lesende Routing-Diagnose und manuelle zielneutrale Vorschau.
- Verwendet vorhandene persönliche, MusicRP-, Rassen- und Standardpools; keine Aufrufe der regulären Klassen-Text-/Versandpfade. Keine Ziel-/Begleiterabfrage, keine Cooldown- oder Ambient-Änderung.
- Unbekannte, fremde, Berufs- und Volksfähigkeiten bleiben ohne Klassenrouting. Fehlende/nicht bereite AddOns werden gemeldet.
- Ingame-Abnahme ausstehend; kein automatischer Chatversand.

## Historischer Quellstand: 0.6.10 (unveröffentlicht)

Version `0.6.10` entspricht der TOC.

- Live beobachtete Zauber 697, 755, 2383 und 20589 zugeordnet; Lebenslinie mit sieben referenzierten Rängen.
- Volksfähigkeiten separat als RACIAL klassifiziert, ohne Klassenrouting.
- Regression reproduziert die beobachtete Hexer-Sitzung. Kein neuer Event-Listener, keine Textausgabe, kein Dispatcher.

## Historischer Quellstand: 0.6.9 (unveröffentlicht)

Version `0.6.9` entspricht der TOC.

- Expliziter initialer SpellRegistry-Katalog mit Rängen und Klassenfiltern, getrennte Berufsaktivitäten, keine Namensheuristik.
- SpellResolver-Diagnose mit last/list/unknown/registry/resolve ID; begrenzte sitzungsbezogene Häufigkeitsstatistik.
- Geschützte API-Werte werden nicht gelesen oder formatiert; keine Client-Lookups aus Events, kein Versand oder Dispatcher. Lua-Regressionen ergänzt, Ingame-Abnahme ausstehend.

## Historischer Quellstand: 0.6.8 (unveröffentlicht)

Version `0.6.8` entspricht der TOC.

- Opt-in Spellprobe: ausschließlich passive Sitzungserkennung von UNIT_SPELLCAST_SUCCEEDED, Secret-Value-Filter, begrenzte ID-Statistik und lokale Abfrage. Keine automatische RP-Ausgabe.
- Tests für deaktivierten Start, An-/Abmeldung, geschützte Werte, ungültige IDs, fremde Units und fehlende API. Ingame-Abnahme ausstehend.

## Historischer Quellstand: 0.6.7 (unveröffentlicht)

- Native Emotes werden unmittelbar beim Aufruf ausgeführt, nicht in einem Timer. Ungültige Eingaben oder fehlende Emote-API werden ignoriert. RP-Textchance und Cooldown bleiben unabhängig von der Animation.
- Der nicht unterstützte Buff-Dank-Listener ist auch bei direktem Aufruf inaktiv und registriert kein geschütztes Kampflog-Ereignis. Vorhandene Dankestexte bleiben erhalten.
- Regressionstests und TOC-Versionsverträge aktualisiert; Ingame-Abnahme ausstehend.

Aenderungen an RPChatMod. Fuer nicht dokumentierte Zwischenversionen
werden keine Eintraege oder Datierungen rekonstruiert.

## Historischer Quellstand: 0.6.1 (unveröffentlicht)

- Chefkoch-Emote-Liste (175 Einträge) abgeglichen: 172 zuvor abgedeckt, die
  Kurzformen `CURT`, `SHIV` und `YAY` als zusätzliche Aliasse ergänzt.
- Diese drei Abkürzungen benutzen `CURTSEY`, `SHIVER` und `HAPPY`
  als native WoW-Emote-Tokens und deren vorhandene gesprochene Texte.
  Die Zahl von 194 eigenständigen RP-Textpools bleibt unverändert.
- Abgleichs- und Laufzeittests für alle 175 Einträge, Aliasauflösung,
  Native-Emotes ohne doppeltes /me sowie Versionsangaben ergänzt.
- Persönliche Texte, bisherige Emote-Daten und gespeicherte
  `nativeEmotes`-Einstellungen bleiben erhalten.

## Historischer Quellstand: 0.6.0 (unveröffentlicht)

- Breite klassische WoW-Emote-Abdeckung: **210 dokumentierte Emote-Befehlsnamen** mit **194 unterschiedlichen RP-Pools** und Aliasnamen; **174 neue Emote-Schlüssel** in Deutsch, Englisch und Französisch.
- Je neuem Schlüssel zwei eigenständige allgemeine Sprechzeilen und zwei adressierte Zielvarianten. Alte Volks-, Klassen-, Volks/Klassen- und allgemeine Textsammlungen bleiben gespeichert.
- WoW übernimmt die native Emote-/Animationsausgabe. RPChatMod erzeugt für `/rc` nur noch einen möglichen gesprochenen Satz; alte `*...*`-Beschreibungen werden bei der Textauswahl übersprungen, damit keine doppelten /me-Zeilen entstehen.
- Neue Standardoption `nativeEmotes=true`. Charaktere mit bestehendem `nativeEmotes=false` behalten diese Einstellung und können `/rc native on` verwenden.
- Sprach-Fallback auf den nächsten geeigneten Pool, wenn ein höherpriorisierter älterer Pool ausschließlich beschreibende Emotes enthält.
- Regressionstests für 194 Textpools, 210 klassische Emote-Befehlsnamen, alle drei Sprachen, No-/me-Verhalten, Aliasse, gespeicherte Einstellungen und native Auslösung in Lua 5.1/5.4.

## Historischer Quellstand: 0.5.0 (unveröffentlicht)

- Zehn zusätzliche soziale Textschlüssel in DE/EN/FR ergänzt: Applaus, Entschuldigung, Jubeln, Warten, Schulterzucken, Deuten, Anstoßen, Trösten, Umarmen und Knien.
- Jeder neue Schlüssel enthält gesprochene Texte, /me-Emotes und eine zielbezogene Variante. Bisherige zehn Grundaktionen bleiben erhalten, jetzt 20 allgemeine RP-Emotes.
- CI-Regressionstest für Sprachparität und Versionsgleichheit ergänzt. Bestehende Rassen-, Klassen- und persönliche Texte bleiben unberührt.

## Historischer Quellstand: 0.4.1 (unveröffentlicht)

- Versionsangabe aktualisiert und gemeinsame Dokumentationslinks fuer
  einzelne AddOn-Checkouts erlaeutert.

## [0.4.0] - 2026-10-26

### Dokumentation

- Widerspruechliche Poolprioritaet und veraltete TOC-Angabe korrigiert.
- Ziel-/Gruppen-Fallback, Locale-Erweiterungen und gemeinsame Anleitungen
  dokumentiert, ohne Laufzeitverhalten zu aendern.

### Hinzugefuegt

- Dynamische Schluessellisten mit `/rc list`, `/rc list racial` und
  `/rc list all` ergaenzt.
- Weitere Begruessungstexte fuer Himmelsgeborene in Englisch und
  Franzoesisch ergaenzt.

## [0.3.3] - 2026-10-20

### Hinzugefuegt und behoben

- `/rc grouplanguage on|off`: Bei Gruppenmitgliedschaft fuer RP-SAY/YELL Gemeinsprache (Allianz) oder Orkisch (Horde) verwenden.
- Nach Verlassen der Gruppe wieder Volkssprache fuer die naechste RP-Nachricht; Sprache wird bei jedem Versand neu bestimmt.
- `/rc languagestatus`: Diagnose fuer Gruppenzustand, Chatkanal und effektive Sprach-ID.
- Standardwert `groupLanguageMode = "on"` mit Validierung gespeicherter Einstellungen.
- Die im WoW-Chatfenster manuell eingestellte Sprache wird nicht umgeschaltet.

## [0.3.2] - 2026-10-17

### Geaendert

- Volkssprache fuer SAY/YELL ist jetzt mit `/rc racelanguage auto|on|off` konfigurierbar.
- `auto` nutzt nur vom Client gemeldete Sprachen; `on` kann die bekannte Rassen-Sprach-ID erzwingen.
- `/rc racelangdebug` zeigt Rassentoken, erwartete Sprach-ID und die vom Client gemeldeten Sprachen.
- `/rc status` zeigt Volkssprachenmodus und erkannte Sprache.
- README-Poolprioritaet auf Rasse+Klasse -> Rasse -> Klasse -> Allgemein korrigiert.

## [0.3.1] - 2026-10-15

### Behoben

- Regression behoben: Mit `*...*` markierte RP-Aktionen werden wieder ueber EMOTE (`/me`) statt ueber SAY/YELL/Gruppenchat gesendet.
- Sternchen werden vor der Ausgabe entfernt.
- Fehlerhafte oder leere Emote-Markierungen werden abgefangen.

## [0.3.0] - 2026-10-14

### Geaendert – Priorisierung

- Vereinheitlichte Textprioritaet: Rasse+Klasse -> Rasse -> Klasse -> Allgemein.
- Robuster ziel/gruppen-Fallback.
- Erweiterter DE/EN/FR-Social-Textvorrat.

## [2026-10-11] Sprachwahl

### Hinzugefuegt – Sprachwahl

- RP-Ausgabesprache pro Charakter: `deDE`, `enUS` oder `frFR`.
- Sprachdateien unter `locales/<locale>/`; Deutsch dient fuer fehlende
  aeltere Textpools als Fallback.
- Befehle `language` und `lang` zur Auswahl der RP-Ausgabesprache.

### Geaendert – Sprachwahl

- Locale-Tabellen werden robust einzeln initialisiert.
- Eine Sprache kann nur aktiviert werden, wenn ihre Dateien geladen wurden.
- Die Volkssprache bleibt von der RP-Ausgabesprache getrennt.

## [0.2.0] Rassenspezifische soziale Interaktionen

### Hinzugefuegt – Rassenspezifische Interaktionen

- `FLIRT` fuer alle unterstuetzten Voelker in Deutsch, Englisch und
  Franzoesisch.
- Vollstaendige RPChat-Rassenpools fuer Tauren und Draenei.
- `YELL` als konfigurierbarer RPChat-Kanal.

### Geaendert – Rassenspezifische Interaktionen

- Gnomische Flirts sind technisch-verspielt statt zwergisch formuliert.
- Volkssprache bleibt fuer SAY/YELL aktiv und ist von der RP-Ausgabesprache
  getrennt.

## Ausgangsstand – TOC-Version 0.1.0

### Hinzugefuegt im Ausgangsstand

- Dokumentation der vorhandenen Add-on-Funktionen.
- `/rc`-Emotes `wave`, `salute`, `bow`, `laugh`, `dance`, `sit`, `sleep`,
  `thank` und `hello`.
- Rassen-, Klassen-, Rassen-/Klassen- und allgemeine Textpools mit
  zielabhaengigen Varianten. Fuer die neun aufgefuehrten Emotes bestanden
  Textdaten fuer die damals dokumentierten fuenf Rassen.
- Charaktereinstellungen fuer Textchance, Cooldown, Animationsverzoegerung
  und Chatkanal; SAY war der Standardkanal.
