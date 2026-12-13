-- SPDX-License-Identifier: CC-BY-SA-4.0
-- Additive social voice text pools; all lines are original.
-- Opt-in automatic events are deliberately NOT used.
local _, addon = ...
local locale = addon.localeData.deDE

local function append(pool, lines)
    if type(pool) ~= "table" then return end
    for _, line in ipairs(lines) do
        local exists = false
        for _, old in ipairs(pool) do if old == line then exists = true; break end end
        if not exists then pool[#pool + 1] = line end
    end
end
local function extend(parent, key, ziel, gruppe)
    if type(parent) ~= "table" then return end
    parent[key] = parent[key] or { ziel = {}, gruppe = {} }
    append(parent[key].ziel, ziel)
    append(parent[key].gruppe, gruppe)
end

-- An existing race-specific THANK pool is reachable via /rc thank.
extend(locale.raceTexts.Dwarf, "THANK", { "Habt Dank, %s! Der nächste Krug geht auf mich." }, { "Eure Hilfe ist mehr wert als ein ganzer Stollen voller Erz." })
extend(locale.raceTexts.Gnome, "THANK", { "Prächtig, %s! Alle Messgeräte sind begeistert." }, { "Danke! Das Experiment hat jetzt eine Überlebenschance." })
extend(locale.raceTexts.Human, "THANK", { "Meinen aufrichtigen Dank, %s." }, { "Solche Hilfe hält unsere Gemeinschaft zusammen." })
extend(locale.raceTexts.NightElf, "THANK", { "Mögen die Sterne Eure Güte erwidern, %s." }, { "Mein Dank folgt Euch wie ein leiser Wind." })
extend(locale.raceTexts.Skyborne, "THANK", { "Der Himmel schenke Euch Rückenwind, %s." }, { "Mit Eurer Hilfe reicht der Blick weiter als der Horizont." })
extend(locale.raceTexts.Draenei, "THANK", { "Das Licht möge Eure Wege erhellen, %s." }, { "Für Eure Güte danke ich von Herzen." })
extend(locale.raceTexts.Orc, "THANK", { "Eure Tat verdient Respekt, %s." }, { "Stärke wächst, wenn wir einander beistehen." })
extend(locale.raceTexts.Troll, "THANK", { "Die Loa mögen auf Euch achten, %s!" }, { "Ha! So hilft man einem Freund!" })
extend(locale.raceTexts.Tauren, "THANK", { "Die Erdenmutter segne Euch, %s." }, { "Eure Hilfe trägt wie fester Boden." })
extend(locale.raceTexts.Undead, "THANK", { "Nicht übel, %s. Ich bin beinahe gerührt." }, { "Danke. Mein Herz würde höher schlagen, hätte es Lust dazu." })
extend(locale.raceTexts.BloodElf, "THANK", { "Eine ausgesprochen elegante Hilfe, %s." }, { "Eure Magie verdient Anerkennung." })

-- Class FAREWELL pools add distinctive departures without a combat event.
extend(locale.classTexts.WARRIOR, "FAREWELL", {}, { "Ich gehe vor. Wer nicht mitkommt, möge die Tür schließen.", "Der Schild kommt mit. Die Müdigkeit bleibt hier." })
extend(locale.classTexts.PALADIN, "FAREWELL", {}, { "Das Licht begleite Euch. Der Hammer begleitet mich.", "Ich verabschiede mich im Licht und hoffe auf eine volle Schenke." })
extend(locale.classTexts.HUNTER, "FAREWELL", {}, { "Die Spur führt weiter. Wir sehen uns am nächsten Lagerfeuer.", "Ich gehe voraus. Falls ich mich verlaufe, fragt meinen Begleiter." })
extend(locale.classTexts.ROGUE, "FAREWELL", {}, { "War schön, Euch nicht gesehen zu haben.", "Ich bin dann fort. Diese Unterhaltung hat nie stattgefunden." })
extend(locale.classTexts.PRIEST, "FAREWELL", {}, { "Mögen Licht und Ruhe Eure Schritte begleiten.", "Ich muss weiter. Auch die Stille verdient einen Augenblick." })
extend(locale.classTexts.SHAMAN, "FAREWELL", {}, { "Die Elemente rufen. Ich sollte besser zuhören.", "Möge der Wind Euch sicher geleiten." })
extend(locale.classTexts.MAGE, "FAREWELL", {}, { "Ich muss fort. Der Kessel beginnt wieder verdächtig zu leuchten.", "Falls es gleich knallt: Das war ein kontrollierter Abschied." })
extend(locale.classTexts.WARLOCK, "FAREWELL", {}, { "Ich muss gehen. Mein Schatten wird ungeduldig.", "Bleibt gesund. Ich habe heute keine Ersatzseelen dabei." })
extend(locale.classTexts.DRUID, "FAREWELL", {}, { "Der Wald ruft mich zurück. Lebt wohl.", "Wir begegnen uns wieder, wenn der Wind die Blätter wendet." })

-- Known character combinations override generic race greetings.
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.MAGE = locale.raceClassTexts.Gnome.MAGE or {}
extend(locale.raceClassTexts.Gnome.MAGE, "HELLO", {}, { "Seid gegrüßt! Das Knistern ist laut Messprotokoll vollkommen harmlos.", "Guten Tag! Hat jemand meine dimensionsstabile Steckdose gesehen?" })
extend(locale.raceClassTexts.Gnome.MAGE, "THANK", { "Danke, %s! Meine Berechnungen sagen: ausgezeichnete Entscheidung." }, { "Wunderbar! Die Erfolgswahrscheinlichkeit liegt wieder über null." })
extend(locale.raceClassTexts.Gnome.MAGE, "FAREWELL", {}, { "Ich muss los. Die Versuchsanordnung qualmt schon in meiner Abwesenheit.", "Auf Wiedersehen! Bitte nichts anfassen, das meine Handschrift trägt." })
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.HUNTER = locale.raceClassTexts.Dwarf.HUNTER or {}
extend(locale.raceClassTexts.Dwarf.HUNTER, "HELLO", {}, { "Grüß Euch! Wer hat einen trockenen Platz für Stiefel und Begleiter?", "Bei meinem Bart! Ein guter Tag für frische Fährten." })
extend(locale.raceClassTexts.Dwarf.HUNTER, "THANK", { "Habt Dank, %s! Mein Begleiter und ich stehen in Eurer Schuld." }, { "Ein guter Gefährte ist mehr wert als der beste Schuss. Danke!" })
extend(locale.raceClassTexts.Dwarf.HUNTER, "FAREWELL", {}, { "Die Fährte ruft. Wenn Ihr Schnarchen hört, war's mein Begleiter.", "Ich ziehe weiter. Der Weg wird nicht kürzer, wenn man ihn anstarrt." })
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PALADIN = locale.raceClassTexts.Dwarf.PALADIN or {}
extend(locale.raceClassTexts.Dwarf.PALADIN, "HELLO", { "Stein, Stahl und Licht! Hat jemand den Morgen gesehen?", "Grüßt Euch! Ich bringe Segen, Hammer und mächtigen Durst." }, { "Stein, Stahl und Licht! Hat jemand den Morgen gesehen?", "Grüßt Euch! Ich bringe Segen, Hammer und mächtigen Durst." })
extend(locale.raceClassTexts.Dwarf.PALADIN, "THANK", { "Habt Dank, %s! Möge das Licht Euren Krug niemals leeren." }, { "Das war ein wahrer Segen. Und das sage ich als Fachmann!" })
extend(locale.raceClassTexts.Dwarf.PALADIN, "FAREWELL", {}, { "Das Licht ruft. Oder die Schenke. Ich prüfe beides.", "Bleibt standhaft! Und lasst mir noch einen Humpen übrig." })

-- Wave 2: original race greetings, class cheering and race/class character voices.
extend(locale.raceTexts.Dwarf, "HELLO", { "Bei meinen Ahnen, %s! Gut, Euch zu sehen." }, { "Stein, Stahl und eine ordentliche Begrüßung!" })
extend(locale.raceTexts.Gnome, "HELLO", { "Willkommen, %s! Das Blinklicht ist völlig normal." }, { "Meine Begrüßungsmaschine funktioniert. Vermutlich." })
extend(locale.raceTexts.Human, "HELLO", { "Seid willkommen, %s. Möge Euer Weg sicher sein." }, { "Gute Gesellschaft macht den langen Weg kürzer." })
extend(locale.raceTexts.NightElf, "HELLO", { "Elunes Sterne mögen Euch leiten, %s." }, { "Der Wald lauscht und grüßt Euch." })
extend(locale.raceTexts.Skyborne, "HELLO", { "Guten Wind für Euch, %s!" }, { "Am Himmel ist Platz für neue Gefährten." })
extend(locale.raceTexts.Draenei, "HELLO", { "Das Licht begleite Eure Schritte, %s." }, { "Eine Begegnung ist stets ein neuer Anfang." })
extend(locale.raceTexts.Orc, "HELLO", { "Fest sei Euer Handschlag, %s!" }, { "Stärke wächst, wenn wir zusammenstehen." })
extend(locale.raceTexts.Troll, "HELLO", { "He, %s! Die Loa sind heute guter Dinge. Hoffentlich." }, { "Grüße! Lasst den Mücken keine Gelegenheit." })
extend(locale.raceTexts.Tauren, "HELLO", { "Die Erdenmutter trage Euch, %s." }, { "Der Morgenwind bringt neue Wege und Gäste." })
extend(locale.raceTexts.Undead, "HELLO", { "Seid gegrüßt, %s. Das meine ich sogar ernst." }, { "Willkommen. Das Knacken war nur mein Knie." })
extend(locale.raceTexts.BloodElf, "HELLO", { "Ein eleganter Auftritt, %s. Willkommen." }, { "Gute Gesellschaft erkennt man am Stil." })
extend(locale.classTexts.WARRIOR, "CHEER", {}, { "Haltet die Linie! Mut ist ansteckender als Furcht!" })
extend(locale.classTexts.PALADIN, "CHEER", {}, { "Das Licht weist den Weg. Wir gehen ihn gemeinsam!" })
extend(locale.classTexts.HUNTER, "CHEER", {}, { "Gute Fährte, klare Sicht! Mein Begleiter ist bereit." })
extend(locale.classTexts.ROGUE, "CHEER", {}, { "Ein sauberer Plan verdient einen leisen Jubel." })
extend(locale.classTexts.PRIEST, "CHEER", {}, { "Ein wenig Hoffnung ist manchmal der größte Sieg." })
extend(locale.classTexts.SHAMAN, "CHEER", {}, { "Selbst der Donner klingt heute wie Zustimmung!" })
extend(locale.classTexts.MAGE, "CHEER", {}, { "Erfolg! Und alle Augenbrauen sind noch da!" })
extend(locale.classTexts.WARLOCK, "CHEER", {}, { "Ein Erfolg ohne Kollateralschaden. Wie unerwartet!" })
extend(locale.classTexts.DRUID, "CHEER", {}, { "Seht nur, selbst der kleinste Keim findet seinen Weg!" })
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PALADIN = locale.raceClassTexts.Dwarf.PALADIN or {}
extend(locale.raceClassTexts.Dwarf.PALADIN, "HELLO", { "Seid gegrüßt, %s. Mein Hammer ist geputzt, der Krug noch nicht." }, {})
extend(locale.raceClassTexts.Dwarf.PALADIN, "FAREWELL", {}, { "Das Licht ruft. Der Stammtisch ebenfalls." })
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.HUNTER = locale.raceClassTexts.Dwarf.HUNTER or {}
extend(locale.raceClassTexts.Dwarf.HUNTER, "HELLO", { "Grüß Euch, %s! Mein Begleiter prüft noch Eure Stiefel." }, {})
extend(locale.raceClassTexts.Dwarf.HUNTER, "FAREWELL", {}, { "Die Fährte ruft. Wenn es schnarcht, ist es mein Begleiter." })
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.MAGE = locale.raceClassTexts.Gnome.MAGE or {}
extend(locale.raceClassTexts.Gnome.MAGE, "HELLO", { "Grüßt Euch, %s! Das Knistern ist Teil des Plans." }, {})
extend(locale.raceClassTexts.Gnome.MAGE, "FAREWELL", {}, { "Ich muss weiter. Mein Portal hat gerade die Notizen verschluckt." })
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.WARLOCK = locale.raceClassTexts.Gnome.WARLOCK or {}
extend(locale.raceClassTexts.Gnome.WARLOCK, "HELLO", { "Hallo, %s! Bitte den kleinen Dämon nicht füttern." }, {})
extend(locale.raceClassTexts.Gnome.WARLOCK, "FAREWELL", {}, { "Ich muss fort. Mein Wichtel führt schon wieder Buch über Fehler." })
locale.raceClassTexts.NightElf = locale.raceClassTexts.NightElf or {}
locale.raceClassTexts.NightElf.DRUID = locale.raceClassTexts.NightElf.DRUID or {}
extend(locale.raceClassTexts.NightElf.DRUID, "HELLO", { "Der Wind kennt Euren Namen, %s. Willkommen." }, {})
extend(locale.raceClassTexts.NightElf.DRUID, "FAREWELL", {}, { "Der Wald verlangt meine Aufmerksamkeit. Lebt wohl." })
locale.raceClassTexts.Human = locale.raceClassTexts.Human or {}
locale.raceClassTexts.Human.WARRIOR = locale.raceClassTexts.Human.WARRIOR or {}
extend(locale.raceClassTexts.Human.WARRIOR, "HELLO", { "Seid gegrüßt, %s. Die Wache ist aufmerksam." }, {})
extend(locale.raceClassTexts.Human.WARRIOR, "FAREWELL", {}, { "Ich übernehme die nächste Wache. Ruht Euch aus." })
locale.raceClassTexts.Troll = locale.raceClassTexts.Troll or {}
locale.raceClassTexts.Troll.SHAMAN = locale.raceClassTexts.Troll.SHAMAN or {}
extend(locale.raceClassTexts.Troll.SHAMAN, "HELLO", { "Die Geister haben Euch bemerkt, %s. Ein gutes Zeichen!" }, {})
extend(locale.raceClassTexts.Troll.SHAMAN, "FAREWELL", {}, { "Die Loa rufen. Diesmal antworte ich lieber gleich." })
locale.raceClassTexts.Undead = locale.raceClassTexts.Undead or {}
locale.raceClassTexts.Undead.ROGUE = locale.raceClassTexts.Undead.ROGUE or {}
extend(locale.raceClassTexts.Undead.ROGUE, "HELLO", { "Seid gegrüßt, %s. Ihr habt mich nicht kommen hören? Gut." }, {})
extend(locale.raceClassTexts.Undead.ROGUE, "FAREWELL", {}, { "Ich bin dann weg. Lasst die Tür offen, ich klopfe ohnehin nicht." })
locale.raceClassTexts.BloodElf = locale.raceClassTexts.BloodElf or {}
locale.raceClassTexts.BloodElf.PRIEST = locale.raceClassTexts.BloodElf.PRIEST or {}
extend(locale.raceClassTexts.BloodElf.PRIEST, "HELLO", { "Seid willkommen, %s. Möge ein sanftes Licht Euch finden." }, {})
extend(locale.raceClassTexts.BloodElf.PRIEST, "FAREWELL", {}, { "Das Licht bleibt. Ich muss weiter." })

-- Wave 3: rogue and shaman-specific manual social actions.
extend(locale.classTexts.ROGUE, "WAVE", { "%s, wir haben uns nicht gesehen. Verstanden?" }, { "Ein kurzer Gruß aus dem Schatten genügt.", "Unauffällig winken ist auch eine Kunst." })
extend(locale.classTexts.ROGUE, "THANK", { "Danke, %s. Diese Gefälligkeit bleibt unter uns." }, { "Ich vergesse kein gutes Alibi.", "Ein guter Gefallen hinterlässt keine Spuren." })
extend(locale.classTexts.ROGUE, "SIT", { "Setzt Euch, %s. Von hier sieht man beide Ausgänge." }, { "Der Platz an der Wand ist noch frei.", "Ein leerer Stuhl verrät mehr als ein voller Geldbeutel." })
extend(locale.classTexts.ROGUE, "LAUGH", { "%s, das ist fast so gut wie ein gelungener Taschenspielertrick." }, { "Ich lache leise. Die Wachen müssen nicht alles hören.", "Dieser Witz braucht kein Alibi." })
extend(locale.classTexts.ROGUE, "SALUTE", { "Respekt, %s. Ihr habt gute Augen." }, { "Ein lautloser Gruß ist manchmal der ehrlichste.", "Wer seine Freunde schützt, verdient Anerkennung." })
extend(locale.classTexts.SHAMAN, "WAVE", { "Die vier Winde grüßen Euch, %s." }, { "Ein Gruß von Feuer, Wasser, Luft und Erde.", "Möge der Wind die Freundschaft weitertragen." })
extend(locale.classTexts.SHAMAN, "THANK", { "Die Elemente mögen Euch danken, %s." }, { "Eure Hilfe hat das Gleichgewicht gestärkt.", "Ich schulde Euch mehr als einen trockenen Unterschlupf." })
extend(locale.classTexts.SHAMAN, "SIT", { "Setzt Euch, %s. Die Erde trägt uns beide." }, { "Auch der Sturm braucht einen ruhigen Augenblick.", "Ich lausche dem Boden. Er hat viel zu erzählen." })
extend(locale.classTexts.SHAMAN, "LAUGH", { "Selbst der Donner lacht mit Euch, %s." }, { "Der Wind bringt Euer Lachen weit.", "Wenn die Steine kichern, war der Witz gut." })
extend(locale.classTexts.SHAMAN, "SALUTE", { "Die Ahnen achten Euren Weg, %s." }, { "Mein Gruß gilt den Lebenden und den Geistern.", "Mögen Feuer und Wasser Euch gleichermaßen achten." })

-- Distinct race/class combinations, without replacing existing lines.
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.ROGUE = locale.raceClassTexts.Gnome.ROGUE or {}
extend(locale.raceClassTexts.Gnome.ROGUE, "HELLO", { "Seid gegrüßt, %s! Mein Dietrich ist ingenieurtechnisch optimiert." }, {})
extend(locale.raceClassTexts.Gnome.ROGUE, "THANK", {}, { "Wenn's klickt, war's entweder das Schloss oder der Prototyp." })
locale.raceClassTexts.Human = locale.raceClassTexts.Human or {}
locale.raceClassTexts.Human.ROGUE = locale.raceClassTexts.Human.ROGUE or {}
extend(locale.raceClassTexts.Human.ROGUE, "HELLO", { "Guten Abend, %s. Bei der Wache kennt man mich nicht." }, {})
extend(locale.raceClassTexts.Human.ROGUE, "THANK", {}, { "Manche Informationen sind wertvoller als Silber." })
locale.raceClassTexts.Undead = locale.raceClassTexts.Undead or {}
locale.raceClassTexts.Undead.ROGUE = locale.raceClassTexts.Undead.ROGUE or {}
extend(locale.raceClassTexts.Undead.ROGUE, "HELLO", { "Hallo, %s. Die Knochen klappern nur bei Gegenwind." }, {})
extend(locale.raceClassTexts.Undead.ROGUE, "THANK", {}, { "Ich verschwinde geräuschlos, sofern die Gelenke mitspielen." })
locale.raceClassTexts.Orc = locale.raceClassTexts.Orc or {}
locale.raceClassTexts.Orc.SHAMAN = locale.raceClassTexts.Orc.SHAMAN or {}
extend(locale.raceClassTexts.Orc.SHAMAN, "HELLO", { "Die Ahnen grüßen Euch, %s. Hört Ihr die Trommeln?" }, {})
extend(locale.raceClassTexts.Orc.SHAMAN, "THANK", {}, { "Der Wind trägt Stimmen. Ich lausche." })
locale.raceClassTexts.Tauren = locale.raceClassTexts.Tauren or {}
locale.raceClassTexts.Tauren.SHAMAN = locale.raceClassTexts.Tauren.SHAMAN or {}
extend(locale.raceClassTexts.Tauren.SHAMAN, "HELLO", { "Die Erdenmutter segne Euren Pfad, %s." }, {})
extend(locale.raceClassTexts.Tauren.SHAMAN, "THANK", {}, { "Selbst in der Stille spricht die Erde." })
locale.raceClassTexts.Troll = locale.raceClassTexts.Troll or {}
locale.raceClassTexts.Troll.SHAMAN = locale.raceClassTexts.Troll.SHAMAN or {}
extend(locale.raceClassTexts.Troll.SHAMAN, "HELLO", { "Die Loa grüßen Euch, %s. Ich hoffe, das war freundlich." }, {})
extend(locale.raceClassTexts.Troll.SHAMAN, "THANK", {}, { "Die Loa haben gesprochen. Ich stelle lieber keine Rückfragen." })

-- Wave 4: additional original race/class dialogue in three locales.
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PRIEST = locale.raceClassTexts.Dwarf.PRIEST or {}
extend(locale.raceClassTexts.Dwarf.PRIEST, "HELLO", { "Seid gegrüßt, %s. Selbst der älteste Fels braucht manchmal ein Gebet." }, {})
extend(locale.raceClassTexts.Dwarf.PRIEST, "THANK", { "Habt Dank, %s. Eure Güte wiegt schwerer als jeder Erzklumpen." }, {})
extend(locale.raceClassTexts.Dwarf.PRIEST, "FAREWELL", {}, { "Die Ahnen wachen, und ich gehe den nächsten Schritt." })
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.WARRIOR = locale.raceClassTexts.Gnome.WARRIOR or {}
extend(locale.raceClassTexts.Gnome.WARRIOR, "HELLO", { "Grüßt Euch, %s! Mein Schild wurde auf maximale Stabilität berechnet." }, {})
extend(locale.raceClassTexts.Gnome.WARRIOR, "THANK", { "Danke, %s. Das rettet mir ein paar aufwendige Reparaturen." }, {})
extend(locale.raceClassTexts.Gnome.WARRIOR, "FAREWELL", {}, { "Ich ziehe weiter. Falls etwas klappert, ist es die Rüstung. Vermutlich." })
locale.raceClassTexts.Human = locale.raceClassTexts.Human or {}
locale.raceClassTexts.Human.PALADIN = locale.raceClassTexts.Human.PALADIN or {}
extend(locale.raceClassTexts.Human.PALADIN, "HELLO", { "Seid willkommen, %s. Ein Eid ist nur so stark wie die Tat dahinter." }, {})
extend(locale.raceClassTexts.Human.PALADIN, "THANK", { "Mein Dank, %s. Ihr habt mehr getan als jede schöne Rede." }, {})
extend(locale.raceClassTexts.Human.PALADIN, "FAREWELL", {}, { "Die Wache wechselt. Meine Pflicht nicht." })
locale.raceClassTexts.NightElf = locale.raceClassTexts.NightElf or {}
locale.raceClassTexts.NightElf.HUNTER = locale.raceClassTexts.NightElf.HUNTER or {}
extend(locale.raceClassTexts.NightElf.HUNTER, "HELLO", { "Elunes Sterne führen Euch hierher, %s. Die Spuren sind noch frisch." }, {})
extend(locale.raceClassTexts.NightElf.HUNTER, "THANK", { "Habt Dank, %s. Selbst der Wald vergisst solche Hilfe nicht." }, {})
extend(locale.raceClassTexts.NightElf.HUNTER, "FAREWELL", {}, { "Ich folge dem Wildpfad, wo das Mondlicht die Blätter streift." })
locale.raceClassTexts.Skyborne = locale.raceClassTexts.Skyborne or {}
locale.raceClassTexts.Skyborne.DRUID = locale.raceClassTexts.Skyborne.DRUID or {}
extend(locale.raceClassTexts.Skyborne.DRUID, "HELLO", { "Die hohen Winde grüßen Euch, %s. Hier unten riecht die Erde nach Regen." }, {})
extend(locale.raceClassTexts.Skyborne.DRUID, "THANK", { "Danke, %s. Mit Eurer Hilfe stimmen Himmel und Wurzeln überein." }, {})
extend(locale.raceClassTexts.Skyborne.DRUID, "FAREWELL", {}, { "Der Wind ruft mich zu den Wipfeln zurück. Bleibt behütet." })
locale.raceClassTexts.Draenei = locale.raceClassTexts.Draenei or {}
locale.raceClassTexts.Draenei.SHAMAN = locale.raceClassTexts.Draenei.SHAMAN or {}
extend(locale.raceClassTexts.Draenei.SHAMAN, "HELLO", { "Seid willkommen, %s. Die Elemente sprechen heute freundlich." }, {})
extend(locale.raceClassTexts.Draenei.SHAMAN, "THANK", { "Euer Beistand ehrt die Geister und mich, %s." }, {})
extend(locale.raceClassTexts.Draenei.SHAMAN, "FAREWELL", {}, { "Die Erde wartet auf mein Gehör. Ich muss ihr antworten." })
locale.raceClassTexts.Orc = locale.raceClassTexts.Orc or {}
locale.raceClassTexts.Orc.WARRIOR = locale.raceClassTexts.Orc.WARRIOR or {}
extend(locale.raceClassTexts.Orc.WARRIOR, "HELLO", { "Stärke und Ehre, %s. Unser Wort ist unsere erste Waffe." }, {})
extend(locale.raceClassTexts.Orc.WARRIOR, "THANK", { "Ihr habt fest zu uns gestanden, %s. Das vergesse ich nicht." }, {})
extend(locale.raceClassTexts.Orc.WARRIOR, "FAREWELL", {}, { "Ich gehe zum nächsten Kampf, nicht zum nächsten Streit." })
locale.raceClassTexts.Troll = locale.raceClassTexts.Troll or {}
locale.raceClassTexts.Troll.ROGUE = locale.raceClassTexts.Troll.ROGUE or {}
extend(locale.raceClassTexts.Troll.ROGUE, "HELLO", { "He, %s! Kein Grund, die Taschen zu zählen. Noch nicht." }, {})
extend(locale.raceClassTexts.Troll.ROGUE, "THANK", { "Danke, %s. Die Loa und ich behalten das für uns." }, {})
extend(locale.raceClassTexts.Troll.ROGUE, "FAREWELL", {}, { "Ich bin schon weg. Wenn Ihr mich noch seht, war es Absicht." })
locale.raceClassTexts.Tauren = locale.raceClassTexts.Tauren or {}
locale.raceClassTexts.Tauren.DRUID = locale.raceClassTexts.Tauren.DRUID or {}
extend(locale.raceClassTexts.Tauren.DRUID, "HELLO", { "Die Erdenmutter begrüßt Euch, %s. Lauscht den Gräsern." }, {})
extend(locale.raceClassTexts.Tauren.DRUID, "THANK", { "Eure Hilfe lässt meine Hoffnung wachsen, %s." }, {})
extend(locale.raceClassTexts.Tauren.DRUID, "FAREWELL", {}, { "Ich folge dem Lauf der Jahreszeiten. Wir begegnen uns wieder." })
locale.raceClassTexts.Undead = locale.raceClassTexts.Undead or {}
locale.raceClassTexts.Undead.PRIEST = locale.raceClassTexts.Undead.PRIEST or {}
extend(locale.raceClassTexts.Undead.PRIEST, "HELLO", { "Seid gegrüßt, %s. Meine Segenswünsche kommen mit ungewöhnlich kalten Händen." }, {})
extend(locale.raceClassTexts.Undead.PRIEST, "THANK", { "Danke, %s. Sogar ein stilles Herz erkennt Aufrichtigkeit." }, {})
extend(locale.raceClassTexts.Undead.PRIEST, "FAREWELL", {}, { "Ich gehe. Die Kerzen brennen besser, wenn ich nicht danebenstehe." })
locale.raceClassTexts.BloodElf = locale.raceClassTexts.BloodElf or {}
locale.raceClassTexts.BloodElf.MAGE = locale.raceClassTexts.BloodElf.MAGE or {}
extend(locale.raceClassTexts.BloodElf.MAGE, "HELLO", { "Willkommen, %s. Bitte achtet auf die arkane Linienführung." }, {})
extend(locale.raceClassTexts.BloodElf.MAGE, "THANK", { "Eine hervorragende Hilfe, %s. Meine Berechnungen bestätigen es." }, {})
extend(locale.raceClassTexts.BloodElf.MAGE, "FAREWELL", {}, { "Das Portal wartet nicht auf gutes Benehmen. Ich muss fort." })

-- Wave 5: spoken social dialogue only; no new native actions or automatic chat.
extend(locale.generalTexts, "HELLO", {"Willkommen, %s. Was hat Euch auf diesen Weg geführt?"}, {"Neue Gesichter, neue Geschichten. Kommt näher!"})
extend(locale.generalTexts, "FAREWELL", {"Möge uns der nächste Weg wieder zusammenführen, %s."}, {"Ich nehme die Geschichten mit und lasse das Feuer für Euch brennen."})
extend(locale.generalTexts, "THANK", {"Eure Hilfe kam genau im richtigen Augenblick, %s. Habt Dank."}, {"Das war eine feine Geste. Ich hoffe, ich kann mich revanchieren."})
extend(locale.generalTexts, "COMFORT", {"%s, Ihr müsst jetzt nichts erklären. Ich bleibe eine Weile."}, {"Auch wenn uns die Worte fehlen, können wir einander Gesellschaft leisten."})
extend(locale.generalTexts, "MOURN", {"Wir werden uns an die guten Geschichten erinnern, %s."}, {"Ein stiller Augenblick für jene, die heute fehlen."})
extend(locale.generalTexts, "SORRY", {"Ich habe Euch Unrecht getan, %s. Dafür möchte ich mich entschuldigen."}, {"Das hätte anders laufen sollen. Ich übernehme meinen Teil der Verantwortung."})
extend(locale.generalTexts, "PRAISE", {"Das habt Ihr mit bemerkenswerter Sorgfalt erledigt, %s."}, {"Gutes Handwerk verdient Anerkennung, auch wenn niemand zuschaut."})
extend(locale.generalTexts, "CONGRATS", {"Auf diesen Erfolg dürft Ihr stolz sein, %s."}, {"Ein neuer Meilenstein! Lasst uns den Augenblick genießen."})
extend(locale.generalTexts, "FLIRT", {"Eure Gesellschaft ist mir ausgesprochen angenehm, %s. Darf ich Euch einen Platz anbieten?"}, {"Manche Begegnungen machen selbst den längsten Weg ein wenig kürzer."})
extend(locale.generalTexts, "INSULT", {"%s, Eure Selbstüberschätzung hat offenbar einen eigenen Sattel."}, {"So viel Meinung auf so wenig Grundlage. Beeindruckend."})
extend(locale.generalTexts, "TEASE", {"%s, diese Geschichte wird mit jeder Wiederholung heroischer."}, {"Die Hälfte der Geschichte glaube ich. Welche Hälfte, entscheide ich später."})
extend(locale.generalTexts, "CHEERS", {"Auf Eure Gesundheit, %s, und auf die Heimkehr aller Gefährten!"}, {"Auf gute Geschichten, offene Türen und einen freien Platz am Feuer."})
extend(locale.generalTexts, "DRINK", {"Eine kleine Pause, %s? Der Weg wartet auch noch einen Augenblick."}, {"Erst ein Schluck, dann die nächste Weltrettung."})
extend(locale.generalTexts, "EAT", {"Teilt meinen Proviant, %s. Ich habe genug dabei."}, {"Mit leerem Magen klingen selbst gute Pläne verdächtig."})
extend(locale.generalTexts, "SIT", {"Hier ist noch Platz, %s. Erzählt mir, woher Ihr kommt."}, {"Meine Stiefel stimmen einstimmig für eine Pause."})
extend(locale.generalTexts, "LISTEN", {"Erzählt weiter, %s. Ich höre Euch zu."}, {"Manchmal lohnt es sich, die eigene Geschichte für später aufzuheben."})
extend(locale.generalTexts, "DANCE", {"Darf ich bitten, %s? Die Musik ist heute auf unserer Seite."}, {"Die Welt darf einen Moment warten. Jetzt gehört der Takt uns."})
extend(locale.generalTexts, "LAUGH", {"%s, den Witz muss ich mir für die nächste Nachtwache merken."}, {"Das war besser als jede Heldengeschichte, die ich heute gehört habe."})
extend(locale.raceTexts.Dwarf, "COMFORT", {"%s, selbst der festeste Fels braucht manchmal eine Stütze. Setzt Euch zu mir."}, {"Die Berge laufen nicht fort. Wir haben Zeit."})
extend(locale.raceTexts.Dwarf, "CHEERS", {"Auf Euch, %s! Mögen Eure Geschichten länger sein als Eure Rechnungen."}, {"Auf festen Boden und auf jene, die ihn mit uns teilen!"})
extend(locale.raceTexts.Gnome, "COMFORT", {"%s, dafür gibt es keine Reparaturanleitung. Aber ich kann zuhören."}, {"Heute muss nichts optimiert werden. Wir können einfach hier sein."})
extend(locale.raceTexts.Gnome, "CHEERS", {"Auf Euch, %s! Die Messreihe ergibt eindeutig gute Gesellschaft."}, {"Auf die Neugier und die erstaunlich hohe Zahl unbeschädigter Gläser!"})
extend(locale.raceTexts.Human, "COMFORT", {"%s, auch die stärksten Mauern haben Türen. Ihr dürft bei uns eintreten."}, {"Niemand muss die Nacht allein durchstehen."})
extend(locale.raceTexts.Human, "CHEERS", {"Auf Eure Rückkehr, %s. Schön, dass Ihr wieder hier seid."}, {"Auf die Menschen, die uns erwarten, und die Freunde, die uns begleiten!"})
extend(locale.raceTexts.NightElf, "COMFORT", {"%s, möge die Nacht Euch einen Augenblick Ruhe schenken."}, {"Der Wald verlangt keine Antwort. Wir können in Stille verweilen."})
extend(locale.raceTexts.NightElf, "CHEERS", {"Auf Euch, %s. Mögen wir unter vielen weiteren Monden zusammentreffen."}, {"Auf die Wurzeln, die uns halten, und die Sterne, die uns leiten."})
extend(locale.raceTexts.Skyborne, "COMFORT", {"%s, auch der Wind legt sich manchmal. Ruht Euch aus."}, {"Heute müssen wir keinen Horizont erreichen."})
extend(locale.raceTexts.Skyborne, "CHEERS", {"Auf Euch, %s. Möge die nächste Brise uns wieder zusammenführen."}, {"Auf weite Himmel und vertraute Gesichter darunter!"})
extend(locale.raceTexts.Draenei, "COMFORT", {"%s, auch auf langen Reisen darf man eine Weile stillstehen."}, {"Die Hoffnung muss heute nicht hell leuchten. Ein Funke genügt."})
extend(locale.raceTexts.Draenei, "CHEERS", {"Auf Euch, %s. Eure Gesellschaft ist ein Geschenk auf diesem langen Weg."}, {"Auf die Heimat, die wir einander schenken können."})
extend(locale.raceTexts.Orc, "COMFORT", {"%s, eine Last zu teilen ist keine Schwäche. Ich höre Euch zu."}, {"Die Sippe steht auch dann zusammen, wenn keiner ein Wort findet."})
extend(locale.raceTexts.Orc, "CHEERS", {"Auf Eure Tat, %s, und auf das Wort, das Ihr gehalten habt!"}, {"Auf die Sippe und auf jene, die an unserer Seite stehen!"})
extend(locale.raceTexts.Troll, "COMFORT", {"%s, selbst die Trommeln machen manchmal eine Pause. Ich bleibe hier."}, {"Die Loa dürfen heute zuhören, ohne dass wir etwas erzählen."})
extend(locale.raceTexts.Troll, "CHEERS", {"Auf Euch, %s! Mögen die Loa unsere nächste Geschichte mögen."}, {"Auf die Geschichten, die den Trommeln noch fehlen!"})
extend(locale.raceTexts.Tauren, "COMFORT", {"%s, der Boden trägt Euch auch dann, wenn Euch die Kraft fehlt."}, {"Wir können hier rasten, bis wir wieder den Wind hören."})
extend(locale.raceTexts.Tauren, "CHEERS", {"Auf Euch, %s. Mögen unsere Wege stets zum Kreis zurückführen."}, {"Auf die Erdenmutter und den Frieden am gemeinsamen Feuer."})
extend(locale.raceTexts.Undead, "COMFORT", {"%s, ich kann Euch keinen warmen Händedruck versprechen. Gesellschaft schon."}, {"Manchmal sind die richtigen Worte schon lange begraben. Ich bleibe trotzdem."})
extend(locale.raceTexts.Undead, "CHEERS", {"Auf Euch, %s. Auf möglichst viele Tage über der Erde."}, {"Auf die Lebenden, die Untoten und die erstaunlich tolerante Tischordnung!"})
extend(locale.raceTexts.BloodElf, "COMFORT", {"%s, Ihr müsst heute keine Haltung bewahren. Hier dürft Ihr ausruhen."}, {"Auch eine zerbrochene Erinnerung verdient einen würdigen Platz."})
extend(locale.raceTexts.BloodElf, "CHEERS", {"Auf Euch, %s. Möge diese Stunde eine schöne Erinnerung werden."}, {"Auf die Kunst, gute Gesellschaft zu erkennen und zu bewahren."})
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.WARRIOR = locale.raceClassTexts.Dwarf.WARRIOR or {}
extend(locale.raceClassTexts.Dwarf.WARRIOR, "HELLO", {"Gut, Euch zu sehen, %s. Die Rüstung ist geflickt, der Durst noch nicht gestillt."}, {})
extend(locale.raceClassTexts.Dwarf.WARRIOR, "THANK", {}, {"Der nächste Krug geht auf mich. Gute Hilfe ist Gold wert."})
extend(locale.raceClassTexts.Dwarf.WARRIOR, "FAREWELL", {}, {"Ich zieh weiter. Lasst die Tür offen und das Feuer an."})
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PRIEST = locale.raceClassTexts.Dwarf.PRIEST or {}
extend(locale.raceClassTexts.Dwarf.PRIEST, "HELLO", {"Habt einen friedlichen Augenblick, %s. Selbst ein Berg braucht Ruhe."}, {})
extend(locale.raceClassTexts.Dwarf.PRIEST, "THANK", {}, {"Eure Hilfe tut gut. Mögen die Ahnen Euch dafür einen guten Weg schenken."})
extend(locale.raceClassTexts.Dwarf.PRIEST, "FAREWELL", {}, {"Mögen eure Wege fest sein und eure Herzen leicht."})
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.WARLOCK = locale.raceClassTexts.Gnome.WARLOCK or {}
extend(locale.raceClassTexts.Gnome.WARLOCK, "HELLO", {"Willkommen, %s. Bitte nicht über den Beschwörungskreis stolpern."}, {})
extend(locale.raceClassTexts.Gnome.WARLOCK, "THANK", {}, {"Danke! Die dämonische Schadensbilanz sieht gleich freundlicher aus."})
extend(locale.raceClassTexts.Gnome.WARLOCK, "FAREWELL", {}, {"Ich muss weiter. Der Wichtel hat eine Beschwerde in dreifacher Ausfertigung eingereicht."})
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.MAGE = locale.raceClassTexts.Gnome.MAGE or {}
extend(locale.raceClassTexts.Gnome.MAGE, "HELLO", {"Gut, Euch zu sehen, %s. Alle anwesenden Dimensionen wurden geprüft."}, {})
extend(locale.raceClassTexts.Gnome.MAGE, "THANK", {}, {"Danke! Ich werde Eure Hilfe als positiven Einflussfaktor dokumentieren."})
extend(locale.raceClassTexts.Gnome.MAGE, "FAREWELL", {}, {"Das Portal ist stabil. Meine Zeitplanung weniger."})
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.HUNTER = locale.raceClassTexts.Dwarf.HUNTER or {}
extend(locale.raceClassTexts.Dwarf.HUNTER, "HELLO", {"Kommt ans Feuer, %s. Mein Begleiter und ich haben Geschichten dabei."}, {})
extend(locale.raceClassTexts.Dwarf.HUNTER, "THANK", {}, {"Danke! Wir vergessen niemanden, der uns auf der Fährte beisteht."})
extend(locale.raceClassTexts.Dwarf.HUNTER, "FAREWELL", {}, {"Wir ziehen weiter. Mögen Eure Stiefel trocken bleiben."})
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PALADIN = locale.raceClassTexts.Dwarf.PALADIN or {}
extend(locale.raceClassTexts.Dwarf.PALADIN, "HELLO", {"Seid willkommen, %s. Das Licht hat mir den Weg gezeigt, der Durst den Rest."}, {})
extend(locale.raceClassTexts.Dwarf.PALADIN, "THANK", {}, {"Ein Segen für den Tag und ein Dank für Eure Güte."})
extend(locale.raceClassTexts.Dwarf.PALADIN, "FAREWELL", {}, {"Das Licht begleite Euch. Mein nächster Weg führt erst mal zur Schenke."})
locale.raceClassTexts.NightElf = locale.raceClassTexts.NightElf or {}
locale.raceClassTexts.NightElf.DRUID = locale.raceClassTexts.NightElf.DRUID or {}
extend(locale.raceClassTexts.NightElf.DRUID, "HELLO", {"%s, unter den Wipfeln ist Platz für Eure Geschichte."}, {})
extend(locale.raceClassTexts.NightElf.DRUID, "THANK", {}, {"Habt Dank. Möge Eure Güte an einem anderen Ort Wurzeln schlagen."})
extend(locale.raceClassTexts.NightElf.DRUID, "FAREWELL", {}, {"Ich gehe dorthin, wo der Wald meine Schritte noch kennt."})
locale.raceClassTexts.Troll = locale.raceClassTexts.Troll or {}
locale.raceClassTexts.Troll.SHAMAN = locale.raceClassTexts.Troll.SHAMAN or {}
extend(locale.raceClassTexts.Troll.SHAMAN, "HELLO", {"Hört den Wind, %s. Heute trägt er gute Nachrichten."}, {})
extend(locale.raceClassTexts.Troll.SHAMAN, "THANK", {}, {"Danke! Für so eine Hilfe stimmen sogar die Geister einen freundlichen Takt an."})
extend(locale.raceClassTexts.Troll.SHAMAN, "FAREWELL", {}, {"Ich folge den Geistern. Hoffentlich kennen sie den kürzesten Weg."})
locale.raceClassTexts.Undead = locale.raceClassTexts.Undead or {}
locale.raceClassTexts.Undead.ROGUE = locale.raceClassTexts.Undead.ROGUE or {}
extend(locale.raceClassTexts.Undead.ROGUE, "HELLO", {"%s, wenn Ihr mich kommen hört, muss ich an meiner Technik arbeiten."}, {})
extend(locale.raceClassTexts.Undead.ROGUE, "THANK", {}, {"Danke. Ein guter Gefallen ist selbst nach dem Tod noch etwas wert."})
extend(locale.raceClassTexts.Undead.ROGUE, "FAREWELL", {}, {"Ich verabschiede mich leise. Die Gelenke haben hoffentlich nichts dagegen."})
