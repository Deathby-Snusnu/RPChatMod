-- SPDX-License-Identifier: CC-BY-SA-4.0
-- Additive social voice text pools; all lines are original.
-- Opt-in automatic events are deliberately NOT used.
local _, addon = ...
local locale = addon.localeData.frFR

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
extend(locale.raceTexts.Dwarf, "THANK", { "Grand merci, %s ! La prochaine tournée est pour moi." }, { "Votre aide vaut une mine remplie de minerai." })
extend(locale.raceTexts.Gnome, "THANK", { "Splendide, %s ! Tous mes instruments sont d'accord." }, { "Merci ! Cette expérience a peut-être une chance de survivre." })
extend(locale.raceTexts.Human, "THANK", { "Mes sincères remerciements, %s." }, { "Une telle aide unit notre communauté." })
extend(locale.raceTexts.NightElf, "THANK", { "Que les étoiles récompensent votre bonté, %s." }, { "Ma gratitude vous suit dans le vent discret." })
extend(locale.raceTexts.Skyborne, "THANK", { "Que le ciel vous accorde un vent favorable, %s." }, { "Votre aide ouvre des horizons lointains." })
extend(locale.raceTexts.Draenei, "THANK", { "Que la Lumière guide vos pas, %s." }, { "Merci du fond du cœur pour votre bonté." })
extend(locale.raceTexts.Orc, "THANK", { "Votre geste mérite le respect, %s." }, { "Notre force grandit quand nous nous entraidons." })
extend(locale.raceTexts.Troll, "THANK", { "Que les loa veillent sur vous, %s !" }, { "Ha ! Voilà comment on aide un ami !" })
extend(locale.raceTexts.Tauren, "THANK", { "Que la Terre-Mère vous bénisse, %s." }, { "Votre aide est aussi solide que la terre." })
extend(locale.raceTexts.Undead, "THANK", { "Pas mal, %s. J'en suis presque ému." }, { "Merci. Mon cœur s'emballerait s'il en avait envie." })
extend(locale.raceTexts.BloodElf, "THANK", { "Une aide d'une rare élégance, %s." }, { "Votre magie mérite des éloges." })

-- Class FAREWELL pools add distinctive departures without a combat event.
extend(locale.classTexts.WARRIOR, "FAREWELL", {}, { "Je pars devant. Que le dernier ferme la porte.", "Mon bouclier vient avec moi. La fatigue reste ici." })
extend(locale.classTexts.PALADIN, "FAREWELL", {}, { "Que la Lumière vous accompagne. Le marteau m'accompagne.", "Je pars dans la Lumière, en espérant trouver une taverne." })
extend(locale.classTexts.HUNTER, "FAREWELL", {}, { "La piste continue. À notre prochain feu de camp.", "Je pars en éclaireur. Si je me perds, demandez à mon compagnon." })
extend(locale.classTexts.ROGUE, "FAREWELL", {}, { "Ravi de ne pas avoir été vu avec vous.", "Je disparais. Cette conversation n'a jamais eu lieu." })
extend(locale.classTexts.PRIEST, "FAREWELL", {}, { "Que la lumière et le calme guident vos pas.", "Je dois partir. Même le silence mérite un instant." })
extend(locale.classTexts.SHAMAN, "FAREWELL", {}, { "Les éléments m'appellent. Je devrais les écouter.", "Que le vent vous guide en sûreté." })
extend(locale.classTexts.MAGE, "FAREWELL", {}, { "Je pars. Mon chaudron brille encore d'une façon inquiétante.", "Si quelque chose explose, c'était un adieu contrôlé." })
extend(locale.classTexts.WARLOCK, "FAREWELL", {}, { "Je dois partir. Mon ombre s'impatiente.", "Portez-vous bien. Je n'ai pas d'âmes de rechange." })
extend(locale.classTexts.DRUID, "FAREWELL", {}, { "La forêt me rappelle. Adieu.", "Nous nous reverrons quand le vent tournera les feuilles." })

-- Known character combinations override generic race greetings.
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.MAGE = locale.raceClassTexts.Gnome.MAGE or {}
extend(locale.raceClassTexts.Gnome.MAGE, "HELLO", {}, { "Salutations ! Selon mes notes, ces crépitements sont sans danger.", "Bonjour ! Quelqu'un a vu ma prise de courant dimensionnelle ?" })
extend(locale.raceClassTexts.Gnome.MAGE, "THANK", { "Merci, %s ! Mes calculs approuvent votre décision." }, { "Merveilleux ! Nos chances de succès repassent au-dessus de zéro." })
extend(locale.raceClassTexts.Gnome.MAGE, "FAREWELL", {}, { "Je dois filer. Mon expérience fume en mon absence.", "Au revoir ! Ne touchez à rien portant mon écriture." })
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.HUNTER = locale.raceClassTexts.Dwarf.HUNTER or {}
extend(locale.raceClassTexts.Dwarf.HUNTER, "HELLO", {}, { "Bien le bonjour ! Une place au sec pour mes bottes et mon compagnon ?", "Par ma barbe ! Quel beau jour pour suivre des traces." })
extend(locale.raceClassTexts.Dwarf.HUNTER, "THANK", { "Merci, %s ! Mon compagnon et moi vous devons une fière chandelle." }, { "Un bon allié vaut plus que le meilleur tir. Merci !" })
extend(locale.raceClassTexts.Dwarf.HUNTER, "FAREWELL", {}, { "La piste m'appelle. Si vous entendez ronfler, c'est mon compagnon.", "Je reprends la route. La regarder ne la raccourcira pas." })
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PALADIN = locale.raceClassTexts.Dwarf.PALADIN or {}
extend(locale.raceClassTexts.Dwarf.PALADIN, "HELLO", {}, { "Pierre, acier et Lumière ! Quelqu'un a vu le lever du soleil ?", "Bien le bonjour ! J'apporte bénédictions, marteau et grande soif." })
extend(locale.raceClassTexts.Dwarf.PALADIN, "THANK", { "Grand merci, %s ! Que la Lumière garde votre chope pleine." }, { "Une vraie bénédiction ! Et je parle en connaisseur." })
extend(locale.raceClassTexts.Dwarf.PALADIN, "FAREWELL", {}, { "La Lumière m'appelle. Ou la taverne. Je vérifierai les deux.", "Tenez bon ! Et gardez-moi une chope." })

-- Wave 2: original race greetings, class cheering and race/class character voices.
extend(locale.raceTexts.Dwarf, "HELLO", { "Par les ancêtres, %s ! Heureux de vous voir." }, { "Pierre, acier et salut digne de ce nom !" })
extend(locale.raceTexts.Gnome, "HELLO", { "Bienvenue, %s ! La lumière clignotante est normale." }, { "Ma machine à saluer fonctionne. Sans doute." })
extend(locale.raceTexts.Human, "HELLO", { "Bienvenue, %s. Que votre route soit sûre." }, { "La bonne compagnie raccourcit les longues routes." })
extend(locale.raceTexts.NightElf, "HELLO", { "Que les étoiles d'Élune vous guident, %s." }, { "La forêt écoute et vous accueille." })
extend(locale.raceTexts.Skyborne, "HELLO", { "Bon vent à vous, %s !" }, { "Le ciel a de la place pour de nouveaux amis." })
extend(locale.raceTexts.Draenei, "HELLO", { "Que la Lumière guide vos pas, %s." }, { "Chaque rencontre offre un nouveau départ." })
extend(locale.raceTexts.Orc, "HELLO", { "Que votre poignée soit ferme, %s !" }, { "Notre force grandit quand nous restons ensemble." })
extend(locale.raceTexts.Troll, "HELLO", { "Hé, %s ! Les loa semblent joyeux aujourd'hui. Enfin, j'espère." }, { "Salut ! Ne laissez pas gagner les moustiques." })
extend(locale.raceTexts.Tauren, "HELLO", { "Que la Terre-Mère vous porte, %s." }, { "Le vent du matin apporte de nouveaux chemins." })
extend(locale.raceTexts.Undead, "HELLO", { "Salutations, %s. Je suis tout à fait sérieux." }, { "Bienvenue. Ce craquement vient de mon genou." })
extend(locale.raceTexts.BloodElf, "HELLO", { "Une arrivée élégante, %s. Bienvenue." }, { "La bonne compagnie se reconnaît au style." })
extend(locale.classTexts.WARRIOR, "CHEER", {}, { "Tenez la ligne ! Le courage se répand plus vite que la peur !" })
extend(locale.classTexts.PALADIN, "CHEER", {}, { "La Lumière montre la voie. Nous la suivons ensemble !" })
extend(locale.classTexts.HUNTER, "CHEER", {}, { "Bonne piste et ciel clair ! Mon compagnon est prêt." })
extend(locale.classTexts.ROGUE, "CHEER", {}, { "Un plan bien mené mérite une joie discrète." })
extend(locale.classTexts.PRIEST, "CHEER", {}, { "Un peu d'espoir est parfois la plus belle victoire." })
extend(locale.classTexts.SHAMAN, "CHEER", {}, { "Même le tonnerre semble nous approuver aujourd'hui !" })
extend(locale.classTexts.MAGE, "CHEER", {}, { "Succès ! Personne n'a perdu ses sourcils !" })
extend(locale.classTexts.WARLOCK, "CHEER", {}, { "Une victoire sans dégâts collatéraux. Quelle surprise !" })
extend(locale.classTexts.DRUID, "CHEER", {}, { "Même la plus petite pousse trouve son chemin !" })
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PALADIN = locale.raceClassTexts.Dwarf.PALADIN or {}
extend(locale.raceClassTexts.Dwarf.PALADIN, "HELLO", { "Salutations, %s. Mon marteau brille, pas encore ma chope." }, {})
extend(locale.raceClassTexts.Dwarf.PALADIN, "FAREWELL", {}, { "La Lumière m'appelle. La taverne aussi." })
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.HUNTER = locale.raceClassTexts.Dwarf.HUNTER or {}
extend(locale.raceClassTexts.Dwarf.HUNTER, "HELLO", { "Salut, %s ! Mon compagnon inspecte vos bottes." }, {})
extend(locale.raceClassTexts.Dwarf.HUNTER, "FAREWELL", {}, { "La piste m'appelle. Si ça ronfle, c'est mon compagnon." })
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.MAGE = locale.raceClassTexts.Gnome.MAGE or {}
extend(locale.raceClassTexts.Gnome.MAGE, "HELLO", { "Bonjour, %s ! Ces crépitements font partie du plan." }, {})
extend(locale.raceClassTexts.Gnome.MAGE, "FAREWELL", {}, { "Je dois partir. Mon portail vient d'avaler mes notes." })
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.WARLOCK = locale.raceClassTexts.Gnome.WARLOCK or {}
extend(locale.raceClassTexts.Gnome.WARLOCK, "HELLO", { "Bonjour, %s ! Ne nourrissez pas le petit démon." }, {})
extend(locale.raceClassTexts.Gnome.WARLOCK, "FAREWELL", {}, { "Je pars. Mon diablotin note encore toutes mes erreurs." })
locale.raceClassTexts.NightElf = locale.raceClassTexts.NightElf or {}
locale.raceClassTexts.NightElf.DRUID = locale.raceClassTexts.NightElf.DRUID or {}
extend(locale.raceClassTexts.NightElf.DRUID, "HELLO", { "Le vent connaît votre nom, %s. Bienvenue." }, {})
extend(locale.raceClassTexts.NightElf.DRUID, "FAREWELL", {}, { "La forêt réclame mon attention. Adieu." })
locale.raceClassTexts.Human = locale.raceClassTexts.Human or {}
locale.raceClassTexts.Human.WARRIOR = locale.raceClassTexts.Human.WARRIOR or {}
extend(locale.raceClassTexts.Human.WARRIOR, "HELLO", { "Salutations, %s. La garde veille." }, {})
extend(locale.raceClassTexts.Human.WARRIOR, "FAREWELL", {}, { "Je prends le prochain tour de garde. Reposez-vous." })
locale.raceClassTexts.Troll = locale.raceClassTexts.Troll or {}
locale.raceClassTexts.Troll.SHAMAN = locale.raceClassTexts.Troll.SHAMAN or {}
extend(locale.raceClassTexts.Troll.SHAMAN, "HELLO", { "Les esprits vous ont remarqué, %s. Bon signe !" }, {})
extend(locale.raceClassTexts.Troll.SHAMAN, "FAREWELL", {}, { "Les loa m'appellent. Je ferais mieux de répondre vite." })
locale.raceClassTexts.Undead = locale.raceClassTexts.Undead or {}
locale.raceClassTexts.Undead.ROGUE = locale.raceClassTexts.Undead.ROGUE or {}
extend(locale.raceClassTexts.Undead.ROGUE, "HELLO", { "Salutations, %s. Vous ne m'avez pas entendu ? Parfait." }, {})
extend(locale.raceClassTexts.Undead.ROGUE, "FAREWELL", {}, { "Je file. Laissez la porte ouverte, je ne frappe jamais." })
locale.raceClassTexts.BloodElf = locale.raceClassTexts.BloodElf or {}
locale.raceClassTexts.BloodElf.PRIEST = locale.raceClassTexts.BloodElf.PRIEST or {}
extend(locale.raceClassTexts.BloodElf.PRIEST, "HELLO", { "Bienvenue, %s. Qu'une douce lumière vous trouve." }, {})
extend(locale.raceClassTexts.BloodElf.PRIEST, "FAREWELL", {}, { "La Lumière demeure. Je dois poursuivre ma route." })

-- Wave 3: rogue and shaman-specific manual social actions.
extend(locale.classTexts.ROGUE, "WAVE", { "%s, nous ne nous sommes pas vus. Compris ?" }, { "Un bref salut depuis les ombres suffira.", "Même saluer discrètement demande du talent." })
extend(locale.classTexts.ROGUE, "THANK", { "Merci, %s. Cette faveur reste entre nous." }, { "Un bon alibi ne s'oublie pas.", "Une faveur réussie ne laisse aucune trace." })
extend(locale.classTexts.ROGUE, "SIT", { "Asseyez-vous, %s. D'ici, on surveille les deux portes." }, { "La place contre le mur est encore libre.", "Une chaise vide en dit plus qu'une bourse pleine." })
extend(locale.classTexts.ROGUE, "LAUGH", { "%s, c'est presque aussi bon qu'un tour de passe-passe réussi." }, { "Je ris doucement. Les gardes n'ont pas besoin de tout entendre.", "Cette plaisanterie n'a pas besoin d'alibi." })
extend(locale.classTexts.ROGUE, "SALUTE", { "Respect, %s. Vous avez l'œil vif." }, { "Un salut silencieux est parfois le plus sincère.", "Qui protège ses amis mérite le respect." })
extend(locale.classTexts.SHAMAN, "WAVE", { "Que les quatre vents vous saluent, %s." }, { "Salutations du feu, de l'eau, de l'air et de la terre.", "Que le vent emporte notre amitié." })
extend(locale.classTexts.SHAMAN, "THANK", { "Que les éléments vous remercient, %s." }, { "Votre aide a renforcé l'équilibre.", "Je vous dois plus qu'un abri au sec." })
extend(locale.classTexts.SHAMAN, "SIT", { "Asseyez-vous, %s. La terre nous porte tous deux." }, { "Même la tempête a besoin d'un instant de calme.", "J'écoute le sol. Il a beaucoup à raconter." })
extend(locale.classTexts.SHAMAN, "LAUGH", { "Même le tonnerre rit avec vous, %s." }, { "Le vent porte votre rire au loin.", "Quand les pierres ricanent, la plaisanterie est bonne." })
extend(locale.classTexts.SHAMAN, "SALUTE", { "Les ancêtres honorent votre chemin, %s." }, { "Mon respect va aux vivants comme aux esprits.", "Que le feu et l'eau vous témoignent leur respect." })

-- Distinct race/class combinations, without replacing existing lines.
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.ROGUE = locale.raceClassTexts.Gnome.ROGUE or {}
extend(locale.raceClassTexts.Gnome.ROGUE, "HELLO", { "Bonjour, %s ! Mon crochet est optimisé par l'ingénierie." }, {})
extend(locale.raceClassTexts.Gnome.ROGUE, "THANK", {}, { "Si ça clique, c'est la serrure ou le prototype." })
locale.raceClassTexts.Human = locale.raceClassTexts.Human or {}
locale.raceClassTexts.Human.ROGUE = locale.raceClassTexts.Human.ROGUE or {}
extend(locale.raceClassTexts.Human.ROGUE, "HELLO", { "Bonsoir, %s. Les gardes ne me connaissent pas." }, {})
extend(locale.raceClassTexts.Human.ROGUE, "THANK", {}, { "Certains secrets valent plus que l'argent." })
locale.raceClassTexts.Undead = locale.raceClassTexts.Undead or {}
locale.raceClassTexts.Undead.ROGUE = locale.raceClassTexts.Undead.ROGUE or {}
extend(locale.raceClassTexts.Undead.ROGUE, "HELLO", { "Bonjour, %s. Mes os ne claquent que face au vent." }, {})
extend(locale.raceClassTexts.Undead.ROGUE, "THANK", {}, { "Je disparais sans bruit, si mes articulations coopèrent." })
locale.raceClassTexts.Orc = locale.raceClassTexts.Orc or {}
locale.raceClassTexts.Orc.SHAMAN = locale.raceClassTexts.Orc.SHAMAN or {}
extend(locale.raceClassTexts.Orc.SHAMAN, "HELLO", { "Les ancêtres vous saluent, %s. Entendez-vous les tambours ?" }, {})
extend(locale.raceClassTexts.Orc.SHAMAN, "THANK", {}, { "Le vent porte des voix. J'écoute." })
locale.raceClassTexts.Tauren = locale.raceClassTexts.Tauren or {}
locale.raceClassTexts.Tauren.SHAMAN = locale.raceClassTexts.Tauren.SHAMAN or {}
extend(locale.raceClassTexts.Tauren.SHAMAN, "HELLO", { "Que la Terre-Mère bénisse votre route, %s." }, {})
extend(locale.raceClassTexts.Tauren.SHAMAN, "THANK", {}, { "Même dans le silence, la terre parle." })
locale.raceClassTexts.Troll = locale.raceClassTexts.Troll or {}
locale.raceClassTexts.Troll.SHAMAN = locale.raceClassTexts.Troll.SHAMAN or {}
extend(locale.raceClassTexts.Troll.SHAMAN, "HELLO", { "Les loa vous saluent, %s. J'espère que c'est amical." }, {})
extend(locale.raceClassTexts.Troll.SHAMAN, "THANK", {}, { "Les loa ont parlé. Je préfère éviter les questions." })

-- Wave 4: additional original race/class dialogue in three locales.
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PRIEST = locale.raceClassTexts.Dwarf.PRIEST or {}
extend(locale.raceClassTexts.Dwarf.PRIEST, "HELLO", { "Salutations, %s. Même la plus vieille pierre a parfois besoin d'une prière." }, {})
extend(locale.raceClassTexts.Dwarf.PRIEST, "THANK", { "Merci, %s. Votre bonté vaut plus qu'un chariot de minerai." }, {})
extend(locale.raceClassTexts.Dwarf.PRIEST, "FAREWELL", {}, { "Les ancêtres veillent tandis que je poursuis mon chemin." })
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.WARRIOR = locale.raceClassTexts.Gnome.WARRIOR or {}
extend(locale.raceClassTexts.Gnome.WARRIOR, "HELLO", { "Bonjour, %s ! Mon bouclier a été calculé pour une stabilité maximale." }, {})
extend(locale.raceClassTexts.Gnome.WARRIOR, "THANK", { "Merci, %s. Vous m'épargnez bien des réparations compliquées." }, {})
extend(locale.raceClassTexts.Gnome.WARRIOR, "FAREWELL", {}, { "Je pars. Si ça cliquette, c'est l'armure. Sans doute." })
locale.raceClassTexts.Human = locale.raceClassTexts.Human or {}
locale.raceClassTexts.Human.PALADIN = locale.raceClassTexts.Human.PALADIN or {}
extend(locale.raceClassTexts.Human.PALADIN, "HELLO", { "Bienvenue, %s. Un serment ne vaut que par les actes qui le suivent." }, {})
extend(locale.raceClassTexts.Human.PALADIN, "THANK", { "Merci, %s. Vous avez fait plus que tous les beaux discours." }, {})
extend(locale.raceClassTexts.Human.PALADIN, "FAREWELL", {}, { "La garde change. Mon devoir demeure." })
locale.raceClassTexts.NightElf = locale.raceClassTexts.NightElf or {}
locale.raceClassTexts.NightElf.HUNTER = locale.raceClassTexts.NightElf.HUNTER or {}
extend(locale.raceClassTexts.NightElf.HUNTER, "HELLO", { "Les étoiles d'Élune vous ont guidé ici, %s. Les traces sont fraîches." }, {})
extend(locale.raceClassTexts.NightElf.HUNTER, "THANK", { "Merci, %s. Même la forêt se souviendra de votre aide." }, {})
extend(locale.raceClassTexts.NightElf.HUNTER, "FAREWELL", {}, { "Je suis la piste sauvage où la lune effleure les feuilles." })
locale.raceClassTexts.Skyborne = locale.raceClassTexts.Skyborne or {}
locale.raceClassTexts.Skyborne.DRUID = locale.raceClassTexts.Skyborne.DRUID or {}
extend(locale.raceClassTexts.Skyborne.DRUID, "HELLO", { "Les vents des hauteurs vous saluent, %s. La terre sent la pluie ici." }, {})
extend(locale.raceClassTexts.Skyborne.DRUID, "THANK", { "Merci, %s. Votre aide accorde le ciel et les racines." }, {})
extend(locale.raceClassTexts.Skyborne.DRUID, "FAREWELL", {}, { "Le vent me rappelle vers les cimes. Prenez soin de vous." })
locale.raceClassTexts.Draenei = locale.raceClassTexts.Draenei or {}
locale.raceClassTexts.Draenei.SHAMAN = locale.raceClassTexts.Draenei.SHAMAN or {}
extend(locale.raceClassTexts.Draenei.SHAMAN, "HELLO", { "Bienvenue, %s. Les éléments parlent avec douceur aujourd'hui." }, {})
extend(locale.raceClassTexts.Draenei.SHAMAN, "THANK", { "Votre aide honore les esprits et moi-même, %s." }, {})
extend(locale.raceClassTexts.Draenei.SHAMAN, "FAREWELL", {}, { "La terre attend mon écoute. Je dois lui répondre." })
locale.raceClassTexts.Orc = locale.raceClassTexts.Orc or {}
locale.raceClassTexts.Orc.WARRIOR = locale.raceClassTexts.Orc.WARRIOR or {}
extend(locale.raceClassTexts.Orc.WARRIOR, "HELLO", { "Force et honneur, %s. Notre parole est notre première arme." }, {})
extend(locale.raceClassTexts.Orc.WARRIOR, "THANK", { "Vous êtes resté à nos côtés, %s. Je ne l'oublierai pas." }, {})
extend(locale.raceClassTexts.Orc.WARRIOR, "FAREWELL", {}, { "Je marche vers la prochaine bataille, pas vers la prochaine querelle." })
locale.raceClassTexts.Troll = locale.raceClassTexts.Troll or {}
locale.raceClassTexts.Troll.ROGUE = locale.raceClassTexts.Troll.ROGUE or {}
extend(locale.raceClassTexts.Troll.ROGUE, "HELLO", { "Hé, %s ! Pas besoin de compter vos poches. Pas encore." }, {})
extend(locale.raceClassTexts.Troll.ROGUE, "THANK", { "Merci, %s. Les loa et moi garderons le secret." }, {})
extend(locale.raceClassTexts.Troll.ROGUE, "FAREWELL", {}, { "Je suis déjà parti. Si vous me voyez encore, c'est voulu." })
locale.raceClassTexts.Tauren = locale.raceClassTexts.Tauren or {}
locale.raceClassTexts.Tauren.DRUID = locale.raceClassTexts.Tauren.DRUID or {}
extend(locale.raceClassTexts.Tauren.DRUID, "HELLO", { "La Terre-Mère vous accueille, %s. Écoutez les herbes." }, {})
extend(locale.raceClassTexts.Tauren.DRUID, "THANK", { "Votre aide fait grandir mon espoir, %s." }, {})
extend(locale.raceClassTexts.Tauren.DRUID, "FAREWELL", {}, { "Je suis le cycle des saisons. Nous nous reverrons." })
locale.raceClassTexts.Undead = locale.raceClassTexts.Undead or {}
locale.raceClassTexts.Undead.PRIEST = locale.raceClassTexts.Undead.PRIEST or {}
extend(locale.raceClassTexts.Undead.PRIEST, "HELLO", { "Salutations, %s. Mes bénédictions viennent avec des mains bien froides." }, {})
extend(locale.raceClassTexts.Undead.PRIEST, "THANK", { "Merci, %s. Même un cœur silencieux reconnaît la sincérité." }, {})
extend(locale.raceClassTexts.Undead.PRIEST, "FAREWELL", {}, { "Je pars. Les bougies brûlent mieux quand je suis loin." })
locale.raceClassTexts.BloodElf = locale.raceClassTexts.BloodElf or {}
locale.raceClassTexts.BloodElf.MAGE = locale.raceClassTexts.BloodElf.MAGE or {}
extend(locale.raceClassTexts.BloodElf.MAGE, "HELLO", { "Bienvenue, %s. Prenez garde aux lignes d'alignement arcanique." }, {})
extend(locale.raceClassTexts.BloodElf.MAGE, "THANK", { "Une aide excellente, %s. Mes calculs le confirment." }, {})
extend(locale.raceClassTexts.BloodElf.MAGE, "FAREWELL", {}, { "Le portail n'attend pas les bonnes manières. Je dois partir." })

-- Wave 5: spoken social dialogue only; no new native actions or automatic chat.
extend(locale.generalTexts, "HELLO", {"Bienvenue, %s. Qu'est-ce qui vous a conduit sur ce chemin ?"}, {"De nouveaux visages, de nouvelles histoires. Approchez !"})
extend(locale.generalTexts, "FAREWELL", {"Que le prochain chemin nous réunisse, %s."}, {"J'emporte les histoires et vous laisse le feu allumé."})
extend(locale.generalTexts, "THANK", {"Votre aide est arrivée au bon moment, %s. Merci."}, {"Voilà un beau geste. J'espère pouvoir vous rendre la pareille."})
extend(locale.generalTexts, "COMFORT", {"%s, vous n'avez rien à expliquer maintenant. Je reste un moment."}, {"Même quand les mots manquent, nous pouvons nous tenir compagnie."})
extend(locale.generalTexts, "MOURN", {"Nous nous souviendrons des belles histoires, %s."}, {"Un instant de silence pour ceux qui nous manquent aujourd'hui."})
extend(locale.generalTexts, "SORRY", {"Je vous ai fait du tort, %s. Je vous présente mes excuses."}, {"Cela aurait dû se passer autrement. J'assume ma part de responsabilité."})
extend(locale.generalTexts, "PRAISE", {"Vous avez accompli cela avec un soin remarquable, %s."}, {"Le travail bien fait mérite des éloges, même sans témoins."})
extend(locale.generalTexts, "CONGRATS", {"Cette réussite mérite toute votre fierté, %s."}, {"Une nouvelle étape ! Profitons de cet instant."})
extend(locale.generalTexts, "FLIRT", {"Votre compagnie m'est fort agréable, %s. Puis-je vous offrir une place ?"}, {"Certaines rencontres raccourcissent même les plus longues routes."})
extend(locale.generalTexts, "INSULT", {"%s, votre excès de confiance semble avoir sa propre selle."}, {"Tant d'assurance sur si peu de fondement. Impressionnant."})
extend(locale.generalTexts, "TEASE", {"%s, cette histoire devient plus héroïque à chaque récit."}, {"Je crois la moitié de l'histoire. Je déciderai plus tard laquelle."})
extend(locale.generalTexts, "CHEERS", {"À votre santé, %s, et au retour de tous nos compagnons !"}, {"Aux belles histoires, aux portes ouvertes et à une place libre près du feu."})
extend(locale.generalTexts, "DRINK", {"Une petite pause, %s ? La route peut attendre encore un instant."}, {"Une gorgée d'abord, puis le prochain sauvetage du monde."})
extend(locale.generalTexts, "EAT", {"Partagez mes provisions, %s. J'en ai apporté assez."}, {"Le ventre vide, même les bons plans semblent suspects."})
extend(locale.generalTexts, "SIT", {"Il reste une place ici, %s. Racontez-moi d'où vous venez."}, {"Mes bottes votent à l'unanimité pour une pause."})
extend(locale.generalTexts, "LISTEN", {"Continuez, %s. Je vous écoute."}, {"Parfois il vaut mieux garder sa propre histoire pour plus tard."})
extend(locale.generalTexts, "DANCE", {"M'accordez-vous cette danse, %s ? La musique est de notre côté aujourd'hui."}, {"Le monde peut attendre un instant. Le rythme est à nous."})
extend(locale.generalTexts, "LAUGH", {"%s, je dois retenir cette plaisanterie pour la prochaine garde de nuit."}, {"C'était mieux que tous les récits héroïques entendus aujourd'hui."})
extend(locale.raceTexts.Dwarf, "COMFORT", {"%s, même le roc le plus solide a parfois besoin d'un appui. Asseyez-vous près de moi."}, {"Les montagnes ne s'en vont pas. Nous avons le temps."})
extend(locale.raceTexts.Dwarf, "CHEERS", {"À vous, %s ! Que vos histoires durent plus longtemps que vos dettes."}, {"Au sol ferme et à ceux qui le partagent avec nous !"})
extend(locale.raceTexts.Gnome, "COMFORT", {"%s, il n'existe pas de manuel de réparation pour cela. Mais je peux écouter."}, {"Aujourd'hui rien n'a besoin d'être optimisé. Nous pouvons simplement rester ici."})
extend(locale.raceTexts.Gnome, "CHEERS", {"À vous, %s ! Les mesures indiquent clairement une bonne compagnie."}, {"À la curiosité et au nombre étonnant de verres intacts !"})
extend(locale.raceTexts.Human, "COMFORT", {"%s, même les murs les plus solides ont des portes. Vous avez votre place parmi nous."}, {"Personne ne doit traverser la nuit seul."})
extend(locale.raceTexts.Human, "CHEERS", {"À votre retour, %s. Quel plaisir de vous revoir."}, {"À ceux qui nous attendent et aux amis qui nous accompagnent !"})
extend(locale.raceTexts.NightElf, "COMFORT", {"%s, que la nuit vous accorde un instant de paix."}, {"La forêt n'exige aucune réponse. Nous pouvons demeurer en silence."})
extend(locale.raceTexts.NightElf, "CHEERS", {"À vous, %s. Puissions-nous nous retrouver sous bien d'autres lunes."}, {"Aux racines qui nous ancrent et aux étoiles qui nous guident."})
extend(locale.raceTexts.Skyborne, "COMFORT", {"%s, même le vent s'apaise parfois. Reposez-vous."}, {"Aujourd'hui nul horizon ne nous presse."})
extend(locale.raceTexts.Skyborne, "CHEERS", {"À vous, %s. Que la prochaine brise nous réunisse."}, {"Aux vastes cieux et aux visages familiers qui s'y retrouvent !"})
extend(locale.raceTexts.Draenei, "COMFORT", {"%s, même au cours des longs voyages on peut s'arrêter un moment."}, {"L'espoir n'a pas besoin de briller vivement aujourd'hui. Une étincelle suffit."})
extend(locale.raceTexts.Draenei, "CHEERS", {"À vous, %s. Votre compagnie est un don sur ce long chemin."}, {"Au foyer que nous pouvons nous offrir les uns aux autres."})
extend(locale.raceTexts.Orc, "COMFORT", {"%s, partager un fardeau n'est pas une faiblesse. Je vous écoute."}, {"Le clan reste uni même quand personne ne trouve ses mots."})
extend(locale.raceTexts.Orc, "CHEERS", {"À votre acte, %s, et à la parole que vous avez tenue !"}, {"Au clan et à ceux qui se tiennent à nos côtés !"})
extend(locale.raceTexts.Troll, "COMFORT", {"%s, même les tambours font parfois une pause. Je reste ici."}, {"Les loas peuvent écouter aujourd'hui sans que nous racontions quoi que ce soit."})
extend(locale.raceTexts.Troll, "CHEERS", {"À vous, %s ! Que les loas apprécient notre prochaine histoire."}, {"Aux histoires que les tambours n'ont pas encore entendues !"})
extend(locale.raceTexts.Tauren, "COMFORT", {"%s, la terre vous porte même lorsque vos forces vous manquent."}, {"Nous pouvons nous reposer ici jusqu'à entendre de nouveau le vent."})
extend(locale.raceTexts.Tauren, "CHEERS", {"À vous, %s. Que nos chemins nous ramènent toujours au cercle."}, {"À la Terre-Mère et à la paix de notre feu commun."})
extend(locale.raceTexts.Undead, "COMFORT", {"%s, je ne peux promettre une poignée de main chaleureuse. De la compagnie, certainement."}, {"Parfois les mots justes sont enterrés depuis longtemps. Je reste quand même."})
extend(locale.raceTexts.Undead, "CHEERS", {"À vous, %s. À autant de jours que possible au-dessus du sol."}, {"Aux vivants, aux morts-vivants et à ce plan de table étonnamment tolérant !"})
extend(locale.raceTexts.BloodElf, "COMFORT", {"%s, nul besoin de garder votre maintien aujourd'hui. Reposez-vous ici."}, {"Même un souvenir brisé mérite une place digne."})
extend(locale.raceTexts.BloodElf, "CHEERS", {"À vous, %s. Que cette heure devienne un beau souvenir."}, {"À l'art de reconnaître et de préserver la bonne compagnie."})
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.WARRIOR = locale.raceClassTexts.Dwarf.WARRIOR or {}
extend(locale.raceClassTexts.Dwarf.WARRIOR, "HELLO", {"Quel plaisir de vous voir, %s. L'armure est réparée, la soif pas encore étanchée."}, {})
extend(locale.raceClassTexts.Dwarf.WARRIOR, "THANK", {}, {"La prochaine tournée est pour moi. Une bonne aide vaut de l'or."})
extend(locale.raceClassTexts.Dwarf.WARRIOR, "FAREWELL", {}, {"Je poursuis ma route. Laissez la porte ouverte et le feu allumé."})
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PRIEST = locale.raceClassTexts.Dwarf.PRIEST or {}
extend(locale.raceClassTexts.Dwarf.PRIEST, "HELLO", {"Accordez-vous un instant paisible, %s. Même une montagne a besoin de repos."}, {})
extend(locale.raceClassTexts.Dwarf.PRIEST, "THANK", {}, {"Votre aide fait du bien. Que les ancêtres vous accordent une bonne route."})
extend(locale.raceClassTexts.Dwarf.PRIEST, "FAREWELL", {}, {"Que vos chemins soient solides et vos cœurs légers."})
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.WARLOCK = locale.raceClassTexts.Gnome.WARLOCK or {}
extend(locale.raceClassTexts.Gnome.WARLOCK, "HELLO", {"Bienvenue, %s. Attention à ne pas trébucher sur le cercle d'invocation."}, {})
extend(locale.raceClassTexts.Gnome.WARLOCK, "THANK", {}, {"Merci ! Le bilan des dégâts démoniaques paraît bien meilleur."})
extend(locale.raceClassTexts.Gnome.WARLOCK, "FAREWELL", {}, {"Je dois partir. Le diablotin a déposé une plainte en trois exemplaires."})
locale.raceClassTexts.Gnome = locale.raceClassTexts.Gnome or {}
locale.raceClassTexts.Gnome.MAGE = locale.raceClassTexts.Gnome.MAGE or {}
extend(locale.raceClassTexts.Gnome.MAGE, "HELLO", {"Quel plaisir de vous voir, %s. Toutes les dimensions présentes ont été vérifiées."}, {})
extend(locale.raceClassTexts.Gnome.MAGE, "THANK", {}, {"Merci ! Je noterai votre aide comme facteur positif."})
extend(locale.raceClassTexts.Gnome.MAGE, "FAREWELL", {}, {"Le portail est stable. Mon emploi du temps moins."})
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.HUNTER = locale.raceClassTexts.Dwarf.HUNTER or {}
extend(locale.raceClassTexts.Dwarf.HUNTER, "HELLO", {"Venez près du feu, %s. Mon compagnon et moi apportons des histoires."}, {})
extend(locale.raceClassTexts.Dwarf.HUNTER, "THANK", {}, {"Merci ! Nous n'oublions jamais ceux qui nous aident sur la piste."})
extend(locale.raceClassTexts.Dwarf.HUNTER, "FAREWELL", {}, {"Nous repartons. Que vos bottes restent sèches."})
locale.raceClassTexts.Dwarf = locale.raceClassTexts.Dwarf or {}
locale.raceClassTexts.Dwarf.PALADIN = locale.raceClassTexts.Dwarf.PALADIN or {}
extend(locale.raceClassTexts.Dwarf.PALADIN, "HELLO", {"Bienvenue, %s. La Lumière m'a montré la route, la soif a fait le reste."}, {})
extend(locale.raceClassTexts.Dwarf.PALADIN, "THANK", {}, {"Une bénédiction pour la journée et merci pour votre bonté."})
extend(locale.raceClassTexts.Dwarf.PALADIN, "FAREWELL", {}, {"Que la Lumière vous accompagne. Ma prochaine route mène d'abord à la taverne."})
locale.raceClassTexts.NightElf = locale.raceClassTexts.NightElf or {}
locale.raceClassTexts.NightElf.DRUID = locale.raceClassTexts.NightElf.DRUID or {}
extend(locale.raceClassTexts.NightElf.DRUID, "HELLO", {"%s, sous les cimes il y a de la place pour votre histoire."}, {})
extend(locale.raceClassTexts.NightElf.DRUID, "THANK", {}, {"Merci. Que votre bonté prenne racine ailleurs."})
extend(locale.raceClassTexts.NightElf.DRUID, "FAREWELL", {}, {"Je vais là où la forêt connaît encore mes pas."})
locale.raceClassTexts.Troll = locale.raceClassTexts.Troll or {}
locale.raceClassTexts.Troll.SHAMAN = locale.raceClassTexts.Troll.SHAMAN or {}
extend(locale.raceClassTexts.Troll.SHAMAN, "HELLO", {"Écoutez le vent, %s. Aujourd'hui il porte de bonnes nouvelles."}, {})
extend(locale.raceClassTexts.Troll.SHAMAN, "THANK", {}, {"Merci ! Même les esprits entonnent un rythme amical pour une telle aide."})
extend(locale.raceClassTexts.Troll.SHAMAN, "FAREWELL", {}, {"Je suis les esprits. Espérons qu'ils connaissent le chemin le plus court."})
locale.raceClassTexts.Undead = locale.raceClassTexts.Undead or {}
locale.raceClassTexts.Undead.ROGUE = locale.raceClassTexts.Undead.ROGUE or {}
extend(locale.raceClassTexts.Undead.ROGUE, "HELLO", {"%s, si vous m'entendez arriver, je dois revoir ma technique."}, {})
extend(locale.raceClassTexts.Undead.ROGUE, "THANK", {}, {"Merci. Un bon service vaut encore quelque chose après la mort."})
extend(locale.raceClassTexts.Undead.ROGUE, "FAREWELL", {}, {"Je prends congé en silence. Espérons que mes articulations n'y voient pas d'objection."})
