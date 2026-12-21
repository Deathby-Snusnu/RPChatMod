# Readme

## Aktueller Quellstand: 0.7.9 (unveröffentlicht)

Optionale persönliche Textpriorität pro Charakter/App: `/rc personal chance [0-100]` (ohne Zahl: Status). 100 = persönliche Pools bevorzugen und bisherige Standard-Fallbacks (voreingestellt), 0 = nur Standard, 1–99 = gewichtete Quellenwahl mit Rückfall auf die jeweils andere verfügbare Quelle. Gilt für reguläre persönliche RP-Texte. Vorhandene lokalisierte und ältere persönliche Pools bleiben unverändert; keine Migration, keine Charakternamen, kein neuer Chat-Ausgabeweg. Die Priorität ist keine zusätzliche Chat-Auslösewahrscheinlichkeit.

## Historischer Quellstand: 0.7.8 (unveröffentlicht)

Charaktergebundene RP-Texte: optionales, sprachbezogenes `personalTextsByLocale` in der bestehenden `RPChatMod_CharacterDB` (deDE/enUS/frFR). Gültiger persönlicher Pool der aktuellen RP-Ausgabesprache hat Vorrang, danach vorhandener sprachunabhängiger `personalTexts`-Pool und die reguläre Textauswahl. Keine Migration oder Löschung der alten Daten; fehlende/ungültige neue Pools fallen zurück. Keine automatische Chat-Ausgabe. Editor-Verwaltung und Live-Abnahme folgen separat. Persönliche soziale Sprachzeilen (keine zusätzlichen /me-Zeilen); neue manuelle Schlüssel ohne eingebauten Pool lösen kein natives Emote aus. Klassen-Preview berücksichtigt sprachbezogene persönliche Texte.

### Sprachbezogene persönliche Textpools

Bei geschlossenem WoW die charakterbezogene SavedVariables-Datei zunächst sichern. Optionaler zusätzlicher Eintrag innerhalb der vorhandenen DB (Beispiel, keine vollständige Datei):

```lua
personalTextsByLocale = {
    deDE = { HELLO = { "Mein eigener RP-Text." } },
    enUS = { HELLO = { "My own RP line." } },
    frFR = { HELLO = { "Mon texte RP." } },
},
```

Flache Listen oder `ziel`/`gruppe`-Pools; `%s` nur bei erlaubtem Ziel, `%%` für Prozentzeichen. Ungültige Zeilen (Steuerzeichen, Chat-Markup, fehlendes Ziel, leer oder über 255 Bytes) werden bei der neuen Auswahl übersprungen. Alte Pools bleiben sprachunabhängig und unverändert. `list` des jeweiligen AddOns enthält die Schlüssel der aktuellen Ausgabesprache und alte persönliche Schlüssel. Persönliche Ambient-/MusicRP-Poolverwaltung und Ergänzungsmodus folgen später.


## Historischer Quellstand: 0.7.7 (unveröffentlicht)

Sprachharmonisierung (RPAddOns #30): weitere lokale Emote-/Chat-Fehler sowie SpellProbe-, ChatProbe-, Resolver- und Dispatcher-Diagnosen DE/EN/FR. Die lokalen Cooldown- und Chance-Meldungen bei Emotes bleiben vorerst auf Deutsch. Technische IDs, Statuscodes, Preview-Text und fest definierter OOC-Testpayload bleiben unverändert. Keine Änderung an RP-Texten, Chatversand, Sicherheitsprüfungen, Makros oder SavedVariables. Quiet Login unverändert. Live-Abnahme offen.

## Historischer Quellstand: 0.7.6 (unveröffentlicht)

Quiet Login: optionaler, charakterbezogener Modus über RPChatMod; nur Login-Zeilen fremder Klassen werden unterdrückt. Ohne kompatibles RPChatMod, bei unbekannter Klasse oder deaktivierter Einstellung bleibt die Meldung sichtbar. Warnungen und Fehler bleiben immer sichtbar. Einstellung standardmäßig aus; /rc quietlogin on|off|status, wirksam beim nächsten Login oder /reload. Lokale Befehlsmeldungen in DE/EN/FR. Keine Änderungen an RP-Texten, Chatversand oder Makros. Live-Abnahme offen.

## Historischer Quellstand: 0.7.5 (unveröffentlicht)

Einheitliche lokale Lade-, Hilfe- und Statusmeldungen (RPAddOns #30). Eine Login-Zeile mit TOC-Version (moderne/Legacy-API, sonst ?), Klassenfarbe, geladen/inaktiv und tatsächlichem Hilfebefehl. DE/EN/FR für Login und gemeinsame Status-/Debug-Texte nach Client-Sprache; RP-Ausgabesprache unabhängig. Standalone-Helfer, keine neue Abhängigkeit oder Änderung an Chatversand, RP-Texten, SavedVariables oder Makros. Ältere individuelle Diagnose-/Fehlermeldungen bleiben in ihrer bisherigen Sprache. Prüfen im Live-Client steht aus.

## RP Chat Mod

## Historischer Quellstand: Version `0.7.4`

`RECKLESS_SWINGS` (1329555), aktives rangloses Furor-Talent mit dreisprachigen Textpools in KriegerRP 0.2.1, registriert. Der ausgelöste Effekt 1329554 und das passive Tactical Mastery (1310185) bleiben ausgeschlossen. Krieger: 42 Familien / 117 IDs; Gesamtregister: 1.517 IDs, 460 Klassenfamilien und vier Berufs-/Volksfamilien. Priester-Zuordnungen unverändert. Quelle: <https://db.icy-veins.com/wow-forever/spells/1329555> (Datensatz, keine Live-Cast-Bestätigung). Keine Änderungen an Chat-Automatik, Events, SavedVariables oder bestehenden Makros; Ingame-Abnahme offen.

## Historischer Quellstand: Version `0.7.3`

Sieben zusätzliche belegte Zauber-IDs und fünf neue MAGE-RP-Familien: ARCANE_WRATH (1326079–1326082, Rang 1–4), COMPREHEND_SCROLL (1296017), POLYMORPH_COW (28270), CONJURE_WATER Rang 8 (468766). Bereits registrierte Varianten 28272 und 28271 werden jetzt getrennt als POLYMORPH_PIG bzw. POLYMORPH_TURTLE aufgelöst (ohne Rang; MagierRP 0.2.1 erforderlich). Schaf-Ränge unverändert. Magier 61 Familien / 198 IDs; Gesamtregister 1.516 IDs (459 Klassenfamilien und vier Berufs-/Volksfamilien). Erlernbarkeit von Kuh und Wasserrang 8 im Live-Client nicht verifiziert. FROST_BLAST (entfernt), DETECT_MAGIC (entfernt), FELFIRE (Lernweg unklar), PORTAL_DALARAN und interne Scroll-Verarbeitungszauber bleiben ohne Registry-Eintrag. Quellen: <https://talentsforever.com/mage>, <https://talentsforever.com/hotfixes/2026-11-02>, <https://wow-forever.gg/db/spells/1326079-arcane-wrath/>, <https://db.icy-veins.com/wow-forever/spells/1296017>, <https://db.icy-veins.com/wow-forever/spells/28270>, <https://bindonforever.com/spell/28272>, <https://bindonforever.com/spell/28271>, <https://wow-forever.gg/db/spells/468766-conjure-water/> (geprüft 2026-12-17). Keine neue Chat-Automatik, keine Änderung an bestehenden Makros oder SavedVariables. Gesamtintegration benötigt MagierRP 0.2.1 und aktualisierte Registry-Verträge; Live-Abnahme offen.

## Historischer Quellstand: Version `0.7.2`

Elf zusätzliche Zauber-IDs für die sechs in DruidenRP 0.5.1 gemergten Textfamilien: COWER (8998/9000/9892, Rang 1–3), RAVAGE (6785/6787/9866/9867, Rang 1–4), TELEPORT_MOONGLADE (18960), BERSERK (417141), SHIFTING_POWER (1322605), TRACK_HUMANOIDS (5225), die letzten vier ohne Rang. Druide 58 Familien / 208 IDs; Gesamtregister 1.509 eindeutige IDs (454 Klassenfamilien und vier Berufs-/Volksfamilien). Quellen: <https://questing.wiki/wow-forever/spells/druid/> (numerische Zuordnung) und <https://topbuilds.gg/wow-forever/druid/spellbook/> (Ranganzahl, Build 1.60.1.71346), geprüft 2026-12-15. Keine Lernstufen oder lokalisierten Zaubernamen behauptet. Soziales COWER und Jäger-Begleiter-Cower bleiben getrennt. Keine neuen Events, Chat-Automatik oder Änderungen der bestehenden Textauswahl. Makros bleiben primär. Live-Client-Abnahme offen; Gesamtintegration benötigt mindestens HexerRP 0.7.0 und DruidenRP 0.5.1 sowie aktualisierte exakte Registry-Verträge.

## Historischer Quellstand: Version `0.7.1`

Drei weitere belegte Spielerzauber-IDs für die in HexerRP 0.7.0 gemergten Textpools: DEMON_SKIN (687/696, Rang 1/2), AMPLIFY_CURSE (18288, ranglos). Hexenmeister 52 Familien / 170 IDs; Gesamtregister 1.498 eindeutige IDs (448 Klassenfamilien und vier Berufs-/Volksfamilien). Quelle: <https://questing.wiki/wow-forever/spells/warlock/> (Beta 1.60.1.70170, 2026-10-03, CC BY 4.0), wie in Katalogwelle 2 dokumentiert. Keine Zuordnung von Dämonenaktionen oder Summon Incubus ohne eigenen Textpool. Makros bleiben primär; keine neuen Events oder automatischen Chat-Ausgaben. Live-Client-Abnahme offen. Gesamtintegration muss HexerRP mindestens 0.7.0 pinnen und die exakten Registry-Verträge in RPAddOns/RPTextStudio aktualisieren.

## Historischer Quellstand: Version `0.7.0`

Soziale Inhaltswelle: 18 vorhandene allgemeine Aktionen, COMFORT und CHEERS für elf vorhandene Volksprofile sowie HELLO, THANK und FAREWELL für neun Rasse/Klasse-Profile in DE/EN/FR. 321 neue Originalzeilen; Dankesvarianten der neun Profile funktionieren auch ohne ausgewähltes Ziel. Neue Zwergen-Krieger-Stimme; keine fest codierten Charakternamen. Nur gesprochene Texte, keine zusätzlichen /me-Zeilen, neuen Emote-Schlüssel, automatischen Ausgaben oder neuen Spell-IDs. Native Emotes, persönliche Einstellungen, Registry (1495 IDs) und BuffThanks-Logik bleiben unverändert. Ingame-Abnahme offen.

## Historischer Quellstand: Version `0.6.19` (Katalogwelle 6)

278 zusätzliche IDs; Schurke 32 RP-Schlüssel / 98 IDs, Schamane 55 RP-Schlüssel / 180 IDs; Registry insgesamt 1495 IDs. Quellen: <https://questing.wiki/wow-forever/spells/rogue/> und <https://questing.wiki/wow-forever/spells/shaman/> (Build 1.60.1.70170, 2026-10-03, CC BY 4.0). Aktive Spielerzauber mit vorhandenen dreisprachigen RP-Schlüsseln; Rangangaben beziehen sich auf diese Beta-Referenz. Gifthandwerk, Schlossknacken, passive Fähigkeiten und nicht belegte neuere IDs bleiben manuell. Reincarnation (20608) bleibt passiv, TOTEMIC_CALL ohne separat belegte ID. Dispatcher erkennt beide Addons und deren Großbuchstaben-Rassenschlüssel inklusive Himmelsgeborene. Keine Änderung an Chatversand, Makros oder Events.

### Vorherige Katalogwelle 5

156 zusätzliche IDs; Priester 55 aktive RP-Schlüssel / 235 IDs (vorher 17 / 79), Registry insgesamt 1217 IDs. 232 von 238 Einträgen der Questing.wiki / Talents Forever Referenz (Build 1.60.1.70170, 2026-10-03, CC BY 4.0) sind zugeordnet; die sechs Ränge von Binding Heal (401937, 1240770–1240774) benötigen einen eigenen dreisprachigen RP-Textpool. Drei Lichtbrunnen-Ränge (724, 27870, 27871) aus einem neueren Build ergänzt: <https://db.icy-veins.com/wow-forever/spells/talent/priest/holy/>. Lightwell Renew (z. B. 7001, 27874) bleibt als ausgelöster Effekt ohne Cast-Routing. Zauberbuchübersicht <https://topbuilds.gg/wow-forever/priest/spellbook/> (Build 1.60.1.71346, 2026-12-09) gegengeprüft. Klassenabhängige Volkszauber bleiben PRIEST, allgemeine Volksfähigkeiten separat. Rangangaben beziehen sich auf die numerische Referenz, nicht auf live verifizierte Ränge. Passive und allgemeine Aktionen bleiben ausgeschlossen. Keine Änderungen an Chatversand, Makros oder Events.

### Vorherige Katalogwelle 4

63 zusätzliche IDs; Krieger 41 aktive RP-Schlüssel / 116 IDs (vorher 17 / 53), Registry insgesamt 1061 IDs. Alle 116 aktiven Einträge der älteren Questing.wiki / Talents Forever Referenz (Build 1.60.1.70170, 2026-10-03, CC BY 4.0) sind zugeordnet; neuere Zauberbuchübersicht <https://topbuilds.gg/wow-forever/warrior/spellbook/> (Build 1.60.1.71346, 2026-12-09) gegengeprüft. Tactical Mastery (1310185) ist passiv und bleibt ohne Cast-Routing (<https://db.icy-veins.com/wow-forever/spells/1310185>). Reckless Swings (1329555) bleibt bis zu einem eigenen dreisprachigen RP-Textpool offen; 1329554 ist ein ausgelöster Effekt, kein Spielerzauber (<https://db.icy-veins.com/wow-forever/spells/1329555>). Devastate und allgemeine Aktionen werden nicht spekulativ registriert. Vorhandene Textpools bleiben erhalten. Keine Änderung an Chatversand, Makros oder Events; keine Behauptung vollständiger Live-Abdeckung.

### Vorherige Katalogwelle 3

124 zusätzliche IDs; Druide 52 RP-Schlüssel / 197 IDs (vorher 17 / 73), Registry insgesamt 998 IDs. IDs aus Questing.wiki / Talents Forever (Build 1.60.1.70170, 2026-10-03, CC BY 4.0); Gegenprüfung des Zauberbuchs mit <https://topbuilds.gg/wow-forever/druid/spellbook/> (Build 1.60.1.71346, 2026-12-09). Bär und Terrorbär nutzen BEAR ohne Rang. Bei LACERATE, FEROCIOUS_BITE und PRIMAL_BITE werden wegen abweichender Ranglisten keine numerischen Ränge behauptet. Neuere nicht belegte IDs sowie fehlende Textschlüssel (z. B. Cower, Ravage, Teleport: Moonglade, Berserk, Shifting Power, Track Humanoids) bleiben offen. Passive Fähigkeiten und generische Aktionen werden nicht ergänzt; historische RP-Textpools bleiben erhalten. Keine Änderung an Chatversand, Makros oder Events.

### Vorherige Katalogwelle 2

85 zusätzliche IDs, 874 insgesamt; Magier 56 RP-Schlüssel / 191 IDs, Hexenmeister 50 RP-Schlüssel / 167 IDs. Quelle: Questing.wiki / Talents Forever (2026-10-03, Build 1.60.1.70170, CC BY 4.0). Die Varianten Schwein und Schildkröte verwenden `POLYMORPH` ohne Rang. `OMEN_AGONY` ist der Einzelzielzauber; `CURSE_AGONY` bleibt separat. Offen: Amplify Curse (18288), Demon Skin (687/696), Summon Incubus (713) ohne eigene vorhandene RP-Schlüssel. Nicht belegte neuere Fähigkeiten bleiben offen. Dämonen-Aktions-IDs (z. B. Spell Lock, Firebolt) sind keine Spielerzauber. Keine Live-Vollständigkeitsbehauptung.

### Vorherige Katalogwelle 1

Makros bleiben der primäre Ausgabeweg; die experimentelle automatische Ausgabe aus PR #19 wird nicht übernommen. Die passive Registry wird für den zukünftigen RPTextStudio-Makrogenerator ausgebaut. 789 eindeutige IDs insgesamt. Paladin 48/52 und Jäger 57/58 vorhandene Spellbook-RP-Schlüssel zugeordnet. Quelle: Questing.wiki / Talents Forever Export (2026-10-03, Beta-Build 1.60.1.70170, CC BY 4.0), numerische Fakten aus den Klassenreferenzen. Die Sollkataloge der Klassen stammen aus dem neueren Clientstand 1.60.1.70790. Fehlende Paladin-IDs (HAMMER_OF_THE_RIGHTEOUS, OATH_OF_LIGHT, SUMMON_WARHORSE, SUMMON_CHARGER) und BEAST_TRAINING bleiben explizit offen; keine Vermutungen zu IDs. Begleiter-Aktions-IDs werden nicht als Spielerfähigkeiten registriert. Keine Änderung der Versandlogik, keine Live-Vollständigkeitsbehauptung.

## Historischer Quellstand: Version `0.6.13` (experimentell)

ChatProbe ist eine separate, standardmäßig inaktive, nicht persistente Diagnose. Nur in einer ausdrücklich abgesprochenen Testgruppe und außerhalb des Kampfes testen. `/rc chatprobe send SAY confirm` (auch YELL, EMOTE, PARTY, RAID, INSTANCE_CHAT) versucht eine feste OOC-Testnachricht unmittelbar im Slash-Handler. `/rc spellprobe on` und `/rc chatprobe arm PARTY confirm` (alternativ RAID oder INSTANCE_CHAT) erlauben einen einzigen Versuch beim nächsten lesbaren eigenen Zauber innerhalb von 15 Sekunden. Automatisches SAY/YELL/EMOTE bleibt verboten. `/rc chatprobe status` zeigt den letzten Versuch; `/rc chatprobe off`, spellprobe off/clear und Reload verwerfen die Freigabe. Lockdown, unlesbarer Status, Kampf (automatisch), falscher Gruppenkanal und geänderte Gruppengröße verhindern den Versuch. Keine Identitätsprüfung der Gruppenmitglieder; nur in stabiler, informierter Testgruppe einsetzen. Mindestabstand 5 Sekunden, kein Fallback, kein Retry, keine neuen Events oder Timer, keine Änderungen an SavedVariables. Der API-Aufruf bestätigt keine Zustellung; durch Mitspieler und Chatfenster prüfen. Bei blockierten Interface-Aktionen abbrechen und reloaden. Keine automatische RP-Ausgabe. Ingame-Abnahme ausstehend.

API-Referenzen: <https://warcraft.wiki.gg/wiki/Patch_1.60.1/API_changes/notes> und <https://warcraft.wiki.gg/wiki/API_C_ChatInfo.SendChatMessage>.

## Historischer Quellstand: Version `0.6.12` (experimentell)

Live-Abgleich 2026-12-08: Zauber-ID 5697 (Unendlicher Atem / Unending Breath) wird dem vorhandenen HexerRP-Schlüssel `UNENDING_BREATH` zugeordnet. 645 IDs insgesamt. Die drei bestehenden Sprachpools werden unverändert verwendet. Kein neuer Versandpfad. Erneute Ingame-Abnahme ausstehend.

## Historischer Quellstand: Version `0.6.11` (experimentell)

RPDispatcher ordnet eine bereits erkannte Zauber-ID dem geladenen, initialisierten Klassen-Addon zu. Es gibt keine automatische Weiterleitung an TryText, keine neue Ereignisregistrierung und keinen Chatversand. Die Diagnose verwendet die letzte lesbare ID, auch nach off; clear und erneutes on leeren die Historie.

- `/rc spellprobe dispatch`: Routing für die letzte lesbare ID prüfen.
- `/rc spellprobe preview`: eine lokale, zielneutrale Textprobe aus den vorhandenen Klassenpools anzeigen.
- Beide Befehle akzeptieren optional eine numerische ID, z.B. `/rc spellprobe preview 1454`. Das ist eine manuelle Abfrage, kein Nachweis eines gewirkten Zaubers.

Die Vorschau bevorzugt persönliche Texte, dann MusicRP und volkstypische Texte gemäß deren Chance, danach Standardtexte (DE-Fallback). Sie liest ausschließlich Datenpools und bildet die normale Klassenauswahl bewusst nicht exakt nach. Strukturierte ziel-Pools, ungelöste Platzhalter, unzulässige Steuerzeichen und Chat-Markup werden verworfen. Keine aktuelle Ziel-/Begleiterabfrage, kein Zugriff auf den tatsächlichen Zauberempfänger. Hartkodierte Namen in eigenen Texten werden nicht interpretiert. Emotes sind lokal als EMOTE gekennzeichnet; SPEECH ist noch kein Kanal. Kein Verbrauch von Textchance oder Cooldown, keine Änderung von SavedVariables/Ambient-Vormerkung; Zufallsauswahl nur beim manuellen Preview. Kein Versand, keine Sendeschlange, keine Tastenbelegung. Ingame-Abnahme ausstehend.

## Historischer Quellstand: Version `0.6.10` (experimentell)

Live-Test Hexenmeisterin (2026-12-05): Aderlass korrekt zugeordnet; vier bislang unbekannte IDs ergänzt: 697 SUMMON_VOIDWALKER, 755 LIFE_FUNNEL (Rang 1, weitere sechs Ränge anhand der Forever-Referenz ergänzt), 2383 FIND_HERBS und 20589 ESCAPE_ARTIST. Volksfähigkeiten erhalten die eigene Kategorie RACIAL, ohne Klassenrouting oder automatische Ausgabe. 644 IDs insgesamt; weitere Ingame-Abnahme ausstehend.

## Historischer Quellstand: Version `0.6.9` (experimentell)

SpellResolver ordnet explizite Zauber-IDs und Ränge den vorhandenen RP-Schlüsseln aller sieben Klassen zu. Initialer Teilkatalog aus den Forever-Klassenreferenzen (Beta-Build 1.60.1.70170), siehe `core/SpellRegistry.lua`; kein Anspruch auf vollständige Live-Zauberbuchabdeckung. Berufsaktivitäten bleiben separat, fremde Klassen und unbekannte IDs werden nicht an Klassen-Addons weitergeleitet. Lokalisierte Namen werden nur bei einer bewussten Diagnose aus `C_Spell.GetSpellName` / `C_Spell.GetSpellInfo` gelesen, wenn verfügbar und nicht geschützt. Kein Namensraten, kein RP-Dispatcher und kein automatischer Versand.

Zusätzlich zu den bisherigen Spellprobe-Befehlen:

- `/rc spellprobe last`: letzte lesbare ID mit Name, Rang (wenn im Katalog) und RP-Schlüssel.
- `/rc spellprobe list`: bis zu 64 unterschiedliche beobachtete IDs mit Häufigkeit; weitere Ereignisse separat gezählt.
- `/rc spellprobe unknown`: nur nicht zugeordnete bzw. nicht zur Klasse passende IDs.
- `/rc spellprobe registry`: Umfang des Katalogs je Klasse.
- `/rc spellprobe resolve 1460`: einzelne ID prüfen, auch ohne aktiven Beobachter.

Die Statistik bleibt sitzungsbezogen und wird beim erneuten Einschalten oder clear geleert. Event-Handler verarbeitet weiterhin nur bereits lesbare Zahlen und ruft weder Zaubernamen-API noch Chat auf. Ingame-Abnahme des Resolvers steht aus.

## Historischer Quellstand: Version `0.6.8` (experimentell)

Passiver, standardmäßig inaktiver Zauberbeobachter für Forever 1.60.1. Kein Zauber- oder Chatversand, keine Hooks, keine Timer, keine Änderungen an SavedVariables. Aktivierung gilt nur bis zum Reload/Logout; ein erneutes Aktivieren startet mit leerer Statistik.

- `/rc spellprobe on`: bewusst einschalten; registriert nur UNIT_SPELLCAST_SUCCEEDED.
- `/rc spellprobe status`: lokal lesbare, geschützte und ungültige Ereigniswerte sowie andere Units zählen; maximal zwölf letzte lesbare eigene Zauber-IDs anzeigen.
- `/rc spellprobe off`: Event abmelden; Statistik bleibt bis clear bzw. Neustart lesbar.
- `/rc spellprobe clear`: Statistik zurücksetzen.

Geschützte Werte werden niemals verglichen, formatiert oder gespeichert; ohne issecretvalue wird nicht aktiviert. Cast-GUID, Ziel und weitere Eventdaten werden nicht ausgewertet. Ein lesbarer Zauber beweist noch keinen zulässigen Chatversand. Ingame-Abnahme ausstehend.

## 0.6.6: Elf neue Volk-Klassen-Profile (Textwelle 4, Entwurf)

Dieser Entwicklungsstand setzt die sprachliche Individualisierung **aller elf vorhandenen Völker und aller neun klassischen Klassen** fort. Elf zusätzliche *ausgewählte* Volk-Klassen-Kombinationen erhalten je einen neuen persönlichen Begrüßungs- und Dankessatz (`%s`) sowie einen neutralen Abschied in **deDE, enUS und frFR**:

| Volk | Klasse |
| --- | --- |
| Zwerg | Priester |
| Gnom | Krieger |
| Mensch | Paladin |
| Nachtelf | Jäger |
| Himmelsgeborene | Druide |
| Draenei | Schamane |
| Ork | Krieger |
| Troll | Schurke |
| Tauren | Druide |
| Untoter | Priester |
| Blutelf | Magier |

Die Sätze werden mit dem vorhandenen `extend`-Helfer an die **bestehenden** Pools in `locales/<Sprache>/SocialVoices.lua` angehängt. Es wird keine bestehende Formulierung gelöscht. `/rc hello`, `/rc thank` und `/rc farewell` bleiben manuelle Auslöser. Zusätzliche Volk/Klassen-Profile haben in der bisherigen Auswahl Vorrang vor den allgemeineren Rassen- und Klassenpools.

Die elf Profile sind **keine Behauptung**, dass jede denkbare Kombination aus allen elf Völkern und allen neun Klassen im Forever-Client spielbar ist. Für andere Kombinationen greifen weiterhin die vorhandenen, viel umfangreicheren Rasse-, Klassen- und allgemeinen Pools. Die Validierung der im Client tatsächlich spielbaren Volk/Klassen-Kombinationen sowie die Integration zukünftiger eigenständiger Schurken- und Schamanen-AddOns bleiben Teil des folgenden Fahrplans.

Der neue Test `tests/test_race_class_wave4.py` sichert alle drei Sprachversionen, das Schlüssel- und Zielplatzhalterformat, die Ladeeinträge und die maximale Nachrichtenlänge ab. Keine automatische Chat-Ausgabe, keine Veränderung an geschützten WoW-APIs und keine Aktivierung des deaktivierten Buff-Listeners. Das Update soll erst nach erfolgreicher CI, Review und Ingame-Test veröffentlicht werden.

## RPChatMod 0.6.5: Schurken und Schamanen (Textwelle 3, Entwurf)

Bis eigene Repositories `SchurkenRP` und `SchamanenRP` angelegt und mit Zauberereignissen abgesichert sind, verbessert diese Stufe die **manuellen sozialen Texte** in RPChatMod, ohne zusätzliche Fähigkeiten abzufangen.

- Je Klasse (`ROGUE` und `SHAMAN`) neue Sprachpools für `WAVE`, `THANK`, `SIT`, `LAUGH` und `SALUTE`. Die zielgerichteten Varianten verwenden ausschließlich `%s`, die Gruppensätze nie.
- Sechs zusätzliche Völker/Klassen-Profile mit individuellen `HELLO`- und `THANK`-Texten: Gnom/Schurke, Mensch/Schurke, Untoter/Schurke, Ork/Schamane, Tauren/Schamane und Troll/Schamane.
- Alle neuen Texte sind eigenständig verfasst und in `deDE`, `enUS` und `frFR` vorhanden.
- Bestehende Textvarianten und die bisherigen `SocialVoices.lua`-Einträge bleiben erhalten. Die Erweiterungen werden über den bestehenden `extend`-Helfer angehängt.
- Kein neues Event-Hooking, kein automatisches Zauber-RP, keine zusätzlichen `/me`-Duplikate und keine Wiederaktivierung des deaktivierten Buff-Listeners.
- Der Test `tests/test_rogue_shaman_voices.py` sichert Schlüssel, Zielplatzhalter, drei Sprachen, Race/Class-Kombinationen und Ladeeintrag ab.

**Fahrplan für eigenständige Klassen-AddOns:** Als Nächstes sollen `SchurkenRP` und `SchamanenRP` ihre eigenen Repositories und die aus anderen Klassen-AddOns bekannte Architektur erhalten. Historischer Hinweis: Beide Repositories wurden inzwischen als eigenständige Addons angelegt. Zauberkeys, Clientkompatibilität, RPTextStudio-Erkennung und sichere Eventbehandlung müssen vor einem Ingame-Release separat geprüft werden.

## 0.6.4: Alle 11 Völker und alle neun klassischen Klassen (zweite Textwelle)

Die drei bestehenden `SocialVoices.lua`-Dateien wurden *additiv* erweitert, ohne vorhandene persönliche Texte, Einstellungen, Cooldowns oder die native Emote-Ausgabe zu verändern.

- `/rc hello`: für **alle 11 Völker** je eine zusätzliche adressierte und eine allgemeine gesprochene Begrüßung pro Sprache.
- `/rc cheer`: für **alle neun klassischen Klassen** je eine neue charakteristische, gesprochene Jubelvariante pro Sprache. Das Spiel führt sein natives Cheer-Emote weiterhin aus, ohne automatisch eine zweite `/me`-Zeile zu erzeugen.
- Neun charakteristische Volk/Klassen-Kombinationen erhalten zusätzliche `HELLO`- und `FAREWELL`-Zeilen: Zwerg/Paladin, Zwerg/Jäger, Gnom/Magier, Gnom/Hexer, Nachtelf/Druide, Mensch/Krieger, Troll/Schamane, Untoter/Schurke und Blutelf/Priester.
- Drei Sprachen: `deDE`, `enUS` und `frFR`. Kein Liedtext übernommen. Für weitere Kombinationen bleiben die bisherigen Rasse-, Klassen- und generischen Texte verfügbar.
- Die automatische Buff-Bedankung bleibt **deaktiviert**; kein neues Kampflog-Ereignis, keine automatische Chatnachricht und kein Eingriff in geschützte UI-Funktionen.

Die Quellversion der TOC ist `0.6.4`, ein Update ist erst nach CI, Review und Merge verfügbar. Der sichere Installer in RPTextStudio muss die veränderten Locale-Dateien übernehmen. Die Ingame-Freigabe erfolgt mit `/rc hello`, `/rc cheer`, `/rc farewell` und `/rc thank` auf mehreren Völkern und Klassen.

## 0.6.3: Sozialer Sprachschatz für alle Völker und Klassen

Neue, rein **manuell** ausgelöste Begrüßungs-, Dankes- und Abschiedstexte in `deDE`, `enUS` und `frFR`:

- `/rc thank`: 11 volksspezifische Erweiterungen mit Zielsatz und allgemeinem Gruppensatz.
- `/rc farewell`: 9 klassenspezifische Abschiedspools, jeweils mit zwei gesprochenen Varianten.
- Besonderer Stil für **Gnom/Magier (Knisperix)**, **Zwerg/Jäger (Biergar)** und **Zwerg/Paladin (Bromli)** bei `/rc hello`, `/rc thank` und `/rc farewell`.
- Die `SocialVoices.lua`-Ergänzungen werden *nach* den jeweiligen Basistexttabellen geladen und hängen neue Sätze an, ohne vorhandene Einträge zu ersetzen. Die drei Sprachdateien enthalten identische Schlüsselabdeckung.
- Die Auswahl folgt weiterhin der bestehenden Priorität **Volk+Klasse, Volk, Klasse, Allgemein**. Deshalb bekommen die drei ausgewählten Charakterkombinationen einen besonders markanten Stil; für alle anderen greifen die ergänzten Volks-/Klassenpools.
- Beim bestehenden nativen Emote-Verhalten werden nur **gesprochene** Zusatzzeilen ausgegeben, keine weiteren `/me`-Zeilen. Die Ausgabechance und der Cooldown ändern sich nicht.
- **Keinerlei automatisches Chatten, kein neuer Event-Listener, keine geschützten API-Aufrufe.** Automatische Buff-Bedankungen bleiben weiterhin deaktiviert.

Die musikalischen Einflüsse dienen als Inspiration für eigenständige Texte; es sind keine Liedtextzitate enthalten. Die neuen Erweiterungen sind im Quellcode in `locales/<Sprache>/SocialVoices.lua` organisiert. Die automatische Erkennung dieser neuen additiven Lua-Dateiform durch RPTextStudio ist **nicht nachgewiesen**; der sichere AddOn-Updater muss sie anhand der TOC übernehmen. Vor einem Release sind die GitHub-CI-Prüfungen und ein Ingame-Test nötig.

## Sicherheitshinweis: Buff-Dank derzeit deaktiviert

Auf WoW Forever kann die Registrierung von `COMBAT_LOG_EVENT_UNFILTERED` durch Drittanbieter-AddOns als geschützte Aktion geblockt werden. Daher startet RPChatMod **keinen automatischen Buff-Listener** mehr. Vorher aktivierte `buffThanksEnabled`-Einstellungen werden beim Login deaktiviert und `/rc buffthanks on` schaltet sie nicht wieder ein. Das verhindert die bekannte Listener-Registrierung beim Login, solange keine unterstützte und regelkonforme API bestätigt ist. Normale manuelle `/rc`-RP-Texte und Emotes bleiben erhalten. Für Buff-Dank kann stattdessen `/rc thank` manuell verwendet werden.

Der nachfolgend beschriebene automatische Buff-Dank bleibt als nicht einsatzfähiger Prototyp dokumentiert; er ist **kein verfügbares Feature** auf dem betroffenen Client.

## Charakterabhängiger Buff-Dank (Erweiterung von 0.6.2)

Die optionale automatische Bedankung wählt ihre gesprochenen RP-Texte jetzt aus drei Stilen: **Volk (45 %)**, **Klasse (bis 35 %)** und allgemeine Texte. Wenn es für eine Rasse oder Klasse noch keine Spezialtexte gibt, greift die Auswahl automatisch auf verfügbare Texte zurück.

Individuelle Textstile sind zunächst für **Menschen, Zwerge, Gnome, Nachtelfen, Himmelsgeborene, Draenei, Orks, Trolle, Tauren, Untote und Blutelfen** sowie **Paladine, Jäger, Magier, Hexenmeister, Druiden, Priester, Krieger, Schurken und Schamanen** in `deDE`, `enUS` und `frFR` enthalten. Quelle für die Stilwahl sind stets Volk und Klasse **des eigenen Charakters**, nicht des Buffgebers. Der Buffgeber wird mit Namen angesprochen. Alle Texte sind neu formuliert und ergänzen die bisherigen generischen Dankeszeilen.

Die bisherigen Einstellungen, Sperrzeiten, Chatkanäle und gespeicherten Charakterdaten bleiben unverändert. Die Erweiterung ändert ausschließlich die Textauswahl, nicht die Combat-Log-Erkennung. Ein Ingame-Test auf WoW Forever ist weiterhin erforderlich.

## RPChatMod 0.6.2: Automatischer Buff-Dank (opt-in)

RPChatMod kann optional auf **neu angewendete hilfreiche Buffs** reagieren, die ein anderer Spieler auf den eigenen Charakter wirkt. Dabei wird `COMBAT_LOG_EVENT_UNFILTERED` mit `SPELL_AURA_APPLIED` und dem Aura-Typ `BUFF` ausgewertet. Nur wenn die Ziel-GUID dem eigenen Spieler entspricht und die Quelle eine andere Spieler-GUID hat, kann ein Dank ausgelöst werden. **Der Forever-Client muss diese API wie erwartet bereitstellen; ein Ingame-Test steht noch aus.**

```text
/rc buffthanks on
/rc buffthanks chance 35
/rc buffthanks status
/rc buffthanks off
```

- **Voreinstellung: aus**, Chance nach Aktivierung 35 %, pro Charakter gespeichert.
- **Kein Selbst-Dank**, keine gegnerischen Debuffs, kein Dank bei bloßer Buff-Aktualisierung (`SPELL_AURA_REFRESH`) und nicht während des Kampfes (falls `InCombatLockdown` verfügbar ist).
- **Anti-Spam:** frühestens alle 90 Sekunden insgesamt, frühestens alle 300 Sekunden je Buffgeber, zusätzlich der bestehende RPChatMod-Text-Cooldown.
- Drei Sprachvarianten (`deDE`, `enUS`, `frFR`), zufällige gesprochene Sätze, Anrede mit dem Namen des Buffgebers. Die Ausgabe folgt dem eingestellten RPChatMod-Chatkanal. Keine automatische Emote-Animation und keine doppelten `/me`-Zeilen.
- **Bewusste Grenzen:** Es wird nicht auf eine bestimmte Liste von Buff-Zaubern eingeschränkt. Ein durch den Client als Buff gemeldeter Spielereffekt kann die Bedankung auslösen. Die Erkennung setzt die korrekte Quelle und Ziel-GUID in der Combat-Log-API voraus. Der Code führt keinen Buff durch und kann den erfolgreichen Cast nicht anderweitig bestätigen.

### Ingame-Test vor der Veröffentlichung

1. Mit `/rc buffthanks on` und `/rc buffthanks chance 100` aktivieren, `/rc channel say` einstellen. Einen zweiten Spieler außerhalb des Kampfes einen neuen Buff wirken lassen; **genau ein** Dank ist möglich.
2. Eigene Buffs, eine Erneuerung (`SPELL_AURA_REFRESH`) und einen Debuff prüfen: **kein** Dank.
3. Zweiten Buff innerhalb von 90 Sekunden und erneuten Buff vom gleichen Spieler innerhalb von 300 Sekunden prüfen: **kein** zusätzlicher Dank.
4. Nach Ende der Sperre mit verschiedenen Charakteren (Zwerg, Gnom, Nachtelf) und den drei Sprachen testen, dass Name, RP-Text und Sprach-/Chatkanal korrekt sind.
5. Einstellung deaktivieren und mit `/reload` erneut laden: der gespeicherte Zustand muss erhalten bleiben.
6. Auf dem WoW-Forever-Client kontrollieren, ob `CombatLogGetCurrentEventInfo` die erwartete Event-Signatur liefert. Falls sie abweicht, darf das Feature nicht freigeschaltet werden, bevor die Erkennung angepasst wurde.

## RPChatMod 0.6.1: Sprache für klassische WoW-Emotes

**210 klassische Emote-Befehlsnamen** und **drei zusätzliche historische
Kurzformen** werden über **194 individuelle RP-Textschlüssel** und Aliasse
abgedeckt. Davon wurden **174
zusätzliche Schlüssel** in Deutsch, Englisch und Französisch eingeführt.
Für jede neue Aktion gibt es zwei allgemeine gesprochene Varianten und
zwei Varianten mit ausgewähltem Ziel. Bereits vorhandene rassen-, klassen-
und volk/klassenspezifische Texte bleiben unangetastet.

**Abgleich mit der Chefkoch-Liste:** Die 175 vom Benutzer gesammelten
Emote-Befehle sind berücksichtigt. Die bisher fehlenden Varianten
`/rc curt`, `/rc shiv` und `/rc yay` verwenden die vorhandenen
Sprechpools `CURTSEY`, `SHIVER` und `HAPPY`. Für das native
Spiel-Emote werden deren übliche Kommandonamen verwendet.
Das betrifft nur die Kurzform im AddOn; ob der WoW-Forever-Client alle
drei Gesten ausführt, muss im Spiel geprüft werden.

Beispiele: `/rc hello`, `/rc agree`, `/rc angry`,
`/rc incoming`, `/rc fear`, `/rc pray`, `/rc cheer`,
`/rc drink`, `/rc salute`, `/rc surrender`,
`/rc laugh`.

**Wichtig: keine doppelten /me-Emotes.** Das Spiel selbst gibt bei
`DoEmote` die Standardhandlung aus. RPChatMod versucht dazu ausschließlich
einen **gesprochenen Satz**, abhängig von Textchance und Cooldown.
Ältere `*...*`-Beschreibungen in den Textdaten werden bei der
RPChatMod-Textauswahl übersprungen; das gilt für allgemeine, Volks-,
Klassen- und kombinierte Texte.

Der **neue Standard** lautet `/rc native on`, sodass `/rc wave`
sowohl das normale WoW-Winken als auch gegebenenfalls eine zusätzliche
Sprechzeile auslöst. Zuvor gespeichertes `nativeEmotes = false` bleibt
erhalten. Falls nach einem Update keine Animation erscheint, einmal
`/rc native on` verwenden.

**Nicht automatisch:** `/wave` allein wird weiterhin vom Spiel
verarbeitet und löst keine zusätzliche RPChatMod-Nachricht aus.
Für die Kombination aus WoW-Emote und zufälligem RP-Satz `/rc wave`
verwenden oder diesen Befehl auf eine Aktionsleiste legen.

### Textauswahl und Grenzen

- Das WoW-Emote beziehungsweise die Animation ist unabhängig von
  Textchance und Cooldown. Ein unterdrückter RP-Satz verhindert die
  Spielanimation nicht.
- Bei RPChatMod werden nur gesprochene Zeilen an den konfigurierten
  SAY-, YELL- oder Gruppenkanal gesendet; **kein automatisches EMOTE**.
- Der erste verwendbare Spezialtext gewinnt: Rasse + Klasse, Rasse,
  Klasse, allgemeiner Text. Reine ältere `/me`-Pools werden übersprungen,
  damit die allgemeine Sprachvariante einspringen kann.
- Texte ohne Ziel verwenden den allgemeinen Pool. Mit Ziel stehen
  zwei zusätzliche, adressierte Varianten zur Verfügung.
- Die Dateien `SpokenEmotes01.lua` bis `SpokenEmotes05.lua` enthalten
  voll qualifizierte `addon.localeData.<Sprache>.generalTexts.<SCHLUESSEL>`-
  Tabellen. **RPTextStudio** kann diese als normale Textlisten unter
  **Alle Textarten** erkennen und bearbeiten, ohne eine Änderung am
  bestehenden Editor oder den persönlichen SavedVariables.
- Welche nativen Emotes der **WoW-Forever-Client** tatsächlich als
  Animation oder Standardtext unterstützt, hängt von seiner
  Implementierung und Version ab. Der Katalog deckt die gelisteten
  klassischen Befehlsnamen ab, nicht sämtliche später hinzugefügten
  Retail-Emotes.

## Beschreibung

RP Chat Mod ergänzt klassische WoW-Emotes um zufällig ausgewählte **gesprochene** Rollenspieltexte.
Die Ausgabe kann Deutsch, Englisch oder Französisch sein; die Auswahl
berücksichtigt Rasse, Klasse und ein anvisiertes Ziel. Das Add-on ist
eigenständig und benötigt keine gemeinsame Abhängigkeit mit anderen Add-ons.

Die Animation wird auch dann geplant, wenn Chance, Cooldown oder ein fehlender
Textpool die Textausgabe verhindern. Sie startet standardmäßig nach 0,3 Sekunden.

## Dokumentation

[Sammlungsübersicht](https://github.com/Deathby-Snusnu/RPAddOns/blob/main/README.md) · [Changelog](CHANGELOG.md) ·
[Texteditor und Handbuch](https://github.com/Deathby-Snusnu/RPAddOns/blob/main/docs/RPTextStudio/HANDBUCH.md) ·
[Verpackung und gemeinsame Tests](https://github.com/Deathby-Snusnu/RPAddOns/blob/main/docs/VERPACKUNG.md)

Die gemeinsamen Anleitungen können über die obigen Links direkt geöffnet
werden; ein vollständiger Sammlungs-Checkout ist nicht erforderlich.

## Installation

Kopiere den Ordner `RPChatMod` in das Add-on-Verzeichnis deines WoW-Clients:

```text
<WoW-Installationsordner>\<Client>\Interface\AddOns\RPChatMod
```

Aktiviere das Add-on im Charakter-Auswahlbildschirm beziehungsweise lade es
mit `/reload` neu. Die [TOC](RPChatMod.toc) bestimmt die Ladefolge.
Das Installations-ZIP enthält Laufzeitdateien und Lizenz-/Rechtehinweise,
aber keine Entwicklungsdokumentation, Tests, Git- oder Editor-Dateien.

## Schnellstart

```text
/rc hello
/rc wave
/rc chance 50
/rc cooldown 15
/rc channel group
```

Standardmäßig beträgt die Textchance 30 %, der Cooldown 20 Sekunden und der
Chatkanal `SAY`. Die Einstellungen für Chance, Cooldown und Kanal werden pro
Charakter gespeichert.

## Befehle

| Befehl | Funktion |
| --- | --- |
| `/rc` oder `/rc help` | Zeigt die Hilfe. |
| `/rc list` | Listet für den Charakter verwendbare Emote-Textschlüssel auf. |
| `/rc list racial` | Listet die Schlüssel des aktuellen Volks auf. |
| `/rc list all` | Listet Rassen- und klassenspezifische Schlüssel mit Herkunft auf. |
| `/rc status` | Zeigt die aktuellen Einstellungen. |
| `/rc hello`, `/rc wave`, `/rc salute`, `/rc bow`, `/rc laugh` | Plant die entsprechende Animation und versucht einen RP-Text. |
| `/rc dance`, `/rc sit`, `/rc sleep`, `/rc thank`, `/rc flirt` | Plant die entsprechende Animation und versucht einen RP-Text. |
| `/rc chance <0-100>` | Textchance als ganze Zahl setzen. |
| `/rc cooldown <0-3600>` | Cooldown in ganzen Sekunden setzen. |
| `/rc channel` | Aktuellen Kanal anzeigen. |
| `/rc channel say\|yell\|group\|party\|raid\|instance\|auto` | Kanalmodus speichern. |
| `/rc language [deDE\|enUS\|frFR]` | RP-Ausgabesprache anzeigen oder setzen. |
| `/rc native on\|off` | WoW-Animation/Standard-Emote bei `/rc` aktivieren oder deaktivieren. Standard bei neuen Charakteren: `on`. |
| `/rc racelanguage [auto\|on\|off]` | Volkssprache für SAY/YELL anzeigen oder steuern. |
| `/rc grouplanguage on\|off` | In Gruppen für RP-SAY/YELL die Fraktionssprache verwenden oder abschalten. |
| `/rc languagestatus` | Effektive Sprach-ID, Gruppenzustand und Chatkanal anzeigen. |
| `/rc racelangdebug` | Erkannte Rasse, erwartete Sprach-ID und verfügbare Clientsprachen anzeigen. |
| `/rc langdebug` | Diagnose der geladenen Sprachdaten anzeigen. |

Die Herkunfts- und Fallback-Regeln der drei Listenvarianten stehen im
[Listen-Handbuch](../../docs/LISTEN-HANDBUCH.md).

Befehle und Emote-Namen unterscheiden nicht zwischen Groß- und Kleinschreibung.
Unbekannte Befehle werden als Emote-Namen behandelt. Ungültige Zahlen,
Dezimalwerte und zusätzliche Argumente werden abgelehnt, nicht begrenzt.

### Kanäle

- `say`: immer `SAY`.
- `yell`: immer `YELL`.
- `group`: zuerst Instanzgruppe, dann Schlachtzug, dann Gruppe.
- `party`: gezielt `PARTY`.
- `raid`: gezielt `RAID`.
- `instance` oder `instance_chat`: gezielt `INSTANCE_CHAT`.
- `auto`: zuerst Instanzgruppe, dann Schlachtzug, dann Gruppe; andernfalls `SAY`.

Ein nicht verfügbarer expliziter Gruppenkanal, auch `group` ohne Gruppe,
bricht die zusätzliche Textausgabe mit einer Meldung ab. Nur `auto` darf auf SAY
zurückfallen. Bei aktivem Native-Modus wird die WoW-Emote-Aktion trotzdem geplant.

## Einstellungen

Die Standardwerte stehen in [config/Settings.lua](config/Settings.lua) unter
`addon.defaults`. `RPChatMod_CharacterDB` bleibt die Charakter-SavedVariable
und ist die Laufzeitquelle für Chance, Cooldown und Kanal.
Initialisiert wird bei `PLAYER_LOGIN`. Gültige gespeicherte Werte bleiben
erhalten; beschädigte Werte werden mit einer Meldung repariert.

| Einstellung | Standard | Beschreibung |
| --- | ---: | --- |
| `outputLanguage` | `deDE` | RP-Textdaten: `deDE`, `enUS` oder `frFR`; fehlende Pools fallen auf Deutsch zurück. |
| `racialLanguageMode` | `auto` | `auto`: nur erkannte Volkssprache; `on`: bekannte Rassen-Sprach-ID erzwingen; `off`: Standardsprache. |
| `groupLanguageMode` | `on` | In Gruppen RP-SAY/YELL auf Fraktionssprache umstellen; allein Volkssprache verwenden. |
| `textChance` | `30` | Ganze Zahl 0–100; 0 verhindert Text, 100 versucht bei jedem bereiten Emote einen Text. |
| `cooldown` | `20` | Ganze Zahl 0–3600 Sekunden; 0 deaktiviert die Wartezeit. |
| `emoteDelay` | `0.3` | Verzögerung bis zur Animation. |
| `chatChannel` | `SAY` | SAY, YELL, GROUP, PARTY, RAID, INSTANCE_CHAT oder AUTO. |
| `nativeEmotes` | `true` | Native WoW-Emote-Aktion bei `/rc`; bestehende gespeicherte `false`-Werte bleiben unverändert. |

`/rc language` zeigt die aktive RP-Ausgabesprache, ein Argument wechselt sie.
Fehlende Pools einer Sprache fallen auf Deutsch zurück. Die Volkssprache für
SAY/YELL bleibt davon getrennt.

Die Volkssprache wird mit `/rc racelanguage` gesteuert. `auto` verwendet die
Rassensprache nur, wenn der Client sie als gelernt/verfügbar meldet. `on`
verwendet die bekannte Sprach-ID der Rasse auch dann, wenn die Forever-API sie
nicht sauber in der Sprachliste meldet. `off` sendet ohne erzwungene
Volkssprache. `/rc racelangdebug` zeigt die Erkennung im laufenden Client.

Cooldown wird vor Chance und Textauswahl geprüft. Der erste Text ist sofort
möglich. Nach einem erfolgreichen Chat-API-Aufruf beginnt der Cooldown;
eine serverseitige Zustellung wird nicht bestätigt. Chancefehlschlag,
fehlender Pool, nicht verfügbarer Kanal oder abgelehnter Text starten
keinen Cooldown.

## Eigene Texte

Bearbeite die passenden Dateien unter `locales/<locale>/`, zum Beispiel
`General.lua`, `Races.lua`, `Classes.lua` oder `RaceClass.lua`. Es gibt keinen
Ingame-Texteditor.

Die Suche verwendet den ersten vorhandenen Emote-Pool in dieser Reihenfolge:

1. Rasse und Klasse
2. Rasse
3. Klasse
4. allgemeine Texte

Zuerst wird die gewählte Ausgabesprache durchsucht, bei fehlendem Pool Deutsch.
Innerhalb eines strukturierten Pools wird bei vorhandenem Zielnamen zuerst
`ziel`, danach `gruppe` versucht. Danach können auch zielunabhängige Einträge
aus `ziel` verwendet werden. Ohne Namen werden Einträge mit `%s`
ausgeschlossen. Gruppentexte benötigen keine Gruppe. Ein vorhandener, aber
unbrauchbarer höher priorisierter Pool führt nicht zur Suche in einem
niedriger priorisierten Pool.

`%s` wird literal durch den Zielnamen ersetzt; andere Prozentzeichen bleiben
unverändert. Ohne Ziel werden Texte mit `%s` nicht ausgegeben.
Nach der Ersetzung gelten maximal 255 Bytes, keine Zeilenumbrüche und
keine `|`-Chatmarkierungen.
Nach Änderungen an Quelldateien ist `/reload` erforderlich.

## Projektstruktur

```text
RPChatMod/
├── RPChatMod.toc
├── RPChatMod.lua
├── config/Settings.lua
├── locales/
│   ├── Init.lua
│   ├── deDE/ (General.lua, SpokenEmotes01..05.lua, Races.lua, Classes.lua, RaceClass.lua)
│   ├── enUS/ (General.lua, SpokenEmotes01..05.lua, Races.lua, Classes.lua, RaceClass.lua)
│   ├── frFR/ (General.lua, SpokenEmotes01..05.lua, Races.lua, Classes.lua, RaceClass.lua)
│   └── Finalize.lua
├── core/
│   ├── Database.lua
│   ├── Text.lua
│   ├── Chat.lua
│   ├── Cooldown.lua
│   ├── Commands.lua
│   ├── Emotes.lua
│   └── Random.lua
├── tests/test_addon.lua
├── CHANGELOG.md
├── README.md
└── LICENSE
```

Die Module erhalten über `local _, addon = ...` die private Addon-Tabelle.
Die Hauptdatei registriert `/rc`, exportiert die öffentliche API und
initialisiert die DB beim Login. Textbestände und Auswahlprioritäten bleiben
AddOn-spezifisch.
Die parallel vorhandenen Dateien unter `data/` sind nicht in der TOC-
Ladefolge enthalten; die Laufzeittexte liegen in den Locale-Dateien.
Die TOC lädt außerdem `Expansion.lua` je Sprache mit zusätzlichen Texten;
diese Dateien werden nicht von RP Text Studio bearbeitet.
Die gemeinsamen Kernfunktionen heißen `BuildText`, `SendText`,
`CooldownReady` und `StartCooldown`. `GetText` und `UpdateCooldown` bleiben
als interne Aliase erhalten; die dokumentierten globalen
`RPChatMod_*`-Integrationswrapper bleiben unverändert.

### Bestehende Integrationsschnittstellen

Die globalen Funktionen bleiben als dünne Wrapper erhalten:

- `RPChatMod_GetChatChannel()`
- `RPChatMod_SendText(text)`
- `RPChatMod_CooldownReady()`
- `RPChatMod_GetRemainingCooldown()`
- `RPChatMod_UpdateCooldown()`
- `RPChatMod_PlayEmote(emote)`
- `RPChatMod_GetRandom(list)`

Kanalabfragen liefern einen String oder bei Ablehnung `nil`, der Versand
liefert `true` nach einem erfolgreichen Chat-API-Aufruf, sonst `false`.
Cooldown-Prüfung, Restzeit und Zufallsauswahl behalten ihre bisherigen
Rückgabetypen. Cooldown-Aktualisierung und Animationsplanung liefern `nil`.

Die öffentliche API `RPChatMod.TryText(emote)` beziehungsweise
`RPChatMod.DoEmote(emote)` plant die Animation und versucht die Textausgabe.
Sie liefert `true` nach dem Chat-API-Aufruf, sonst `false`, und lehnt Aufrufe
vor dem Login sicher ab. Beispiel:

```text
/run RPChatMod.TryText("HELLO")
```

`RPChatMod_Settings` und die vier globalen Texttabellen entfallen.
Interne Module nutzen die AddOn-Tabelle; gespeicherte Charakterwerte bleiben
unter demselben Datenbanknamen erhalten.

## Tests

Die [Regressionstests](tests/test_addon.lua) laden die Lua-Dateien anhand der
TOC in einer isolierten Mock-Umgebung. Aus dem Add-on-Verzeichnis:

```text
lua tests\test_addon.lua
```

Alternativ kann ein absoluter Pfad zur Testdatei und als erstes Argument der
Addon-Ordner angegeben werden. Die Namen der Interpreter hängen von deiner
Installation ab.

Die Tests sind **source-only**, stehen nicht in der TOC und werden nicht von
WoW geladen und fehlen im Installations-ZIP. Sie prüfen DB-Erhaltung,
Defaults, Wrapper, Kanalverfügbarkeit, Poolpriorität, Zieltexte, Chancen,
Cooldown, unabhängige Animation, strikte Befehlsgrammatik und Fehlerfälle.

Mock-Tests ersetzen keinen Test im WoW-Client.

## Kompatibilität

- Die TOC weist `Interface: 16001` und Version `0.5.0` aus. Das ist keine
  Zusicherung für andere Clientversionen.
- Der Add-on-Code bleibt Lua-5.1-kompatibel; der Testloader unterstützt auch
  5.4.
- Versand verwendet `C_ChatInfo.SendChatMessage`, ohne Legacy-Fallback.
- Sprachwahl erfolgt über sprachunabhängige IDs bekannter Volkssprachen.
- WoWs Rassentoken `Scourge` wird auf die vorhandenen `Undead`-Textdaten
  normalisiert.
- Texte sind nicht auf Paladine beschränkt.
- Aufrufe vor `PLAYER_LOGIN` werden sicher mit einer Meldung abgelehnt.

## Lizenz

Dieses AddOn verwendet eine **geteilte Lizenzierung nach Dateityp**:

- Programmcode: **Mozilla Public License 2.0 (MPL-2.0)**, siehe [LICENSE](./LICENSE).
- RP-Dialoge, Emote-/Ambient-Texte und Übersetzungen: **CC BY-SA 4.0**, siehe [LICENSE-TEXTS](./LICENSE-TEXTS).
- Die verbindliche Zuordnung einer Lua-Datei steht in ihrem `SPDX-License-Identifier`.

Weitere Hinweise und der Markenhinweis stehen in [NOTICE](./NOTICE).

## Rassenspezifische soziale Interaktionen

RPChatMod priorisiert **Rasse+Klasse -> Rasse -> Klasse -> Allgemein**.
Die sozialen Interaktionen `HELLO`, `WAVE`, `SALUTE`, `BOW`, `LAUGH`, `DANCE`,
`SIT`, `SLEEP`, `THANK` und `FLIRT` besitzen Rassenpools. Unterstützt werden
Menschen, Zwerge, Gnome, Nachtelfen, Himmelsgeborene, Draenei, Orcs, Trolle,
Tauren, Untote und Blutelfen.

Die konfigurierbare RP-Ausgabesprache (deDE/enUS/frFR) ist von der
**Volkssprache** getrennt. Bei `SAY` und `YELL` nutzt das Add-on die dem Volk
zugeordnete und auf dem Charakter verfügbare Sprache; Gruppenkanäle erhalten
keine erzwungene Sprach-ID.

### Automatische Volkssprache und Gruppensprache (ab 0.3.3)

Bei `/rc grouplanguage on` wird für jede von RPChatMod gesendete
`/say`- oder `/yell`-Nachricht der aktuelle Gruppenstatus geprüft.
Allein wird die Volkssprache nach `/rc racelanguage auto|on|off` verwendet,
in Gruppen Gemeinsprache (Allianz, ID 7) oder Orkisch (Horde, ID 1).
Beim Verlassen einer Gruppe wird die nächste RP-Nachricht wieder in
Volkssprache gesendet. `/rc grouplanguage off` deaktiviert die Gruppenregel.
`/rc languagestatus` zeigt die aktuelle Auswahl.

**Grenze:** Die WoW-Standardsprache des normalen Chat-Eingabefelds wird
nicht umgeschaltet; die Regel betrifft ausschließlich RPChatMod-Ausgaben.
Automatisch ausgewählte RPChatMod-Zeilen verwenden keine zusätzliche `/me`/EMOTE-Ausgabe.
`/rc language deDE|enUS|frFR` wählt die Textvorlagen-Sprache,
nicht die Volkssprache im WoW-Chat.
