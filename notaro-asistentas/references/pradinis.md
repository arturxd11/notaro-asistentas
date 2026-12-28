# B4. Pradinis sąrašas (vieną kartą, pagal prašymą)

Tikslas: surasti biuro pašte **atviras bylas** (neužbaigtas užklausas), kad jos atsirastų programoje. Claude tik **paruošia kandidatų sąrašą**. Užduotis iš jo kuria žmonės programoje (Užduotys › „Pradinis sąrašas“), pažymėdami, kas tikrai atvira.

## Kada vykdoma
- Programoje vadovas paspaudžia „Paprašyti Claude paruošti sąrašą“ → `busena/pradinis` = `{prasymoId, savaites, prasyta, kas, busena: "laukiama"}`.
- Valandinis rūšiavimas (B1, 8a punktas) arba žmogus pokalbyje („paruošk pradinį sąrašą“) vykdo šią instrukciją, **tik jei** `busena/pradinis.busena` = `"laukiama"`. Kitaip nieko nedaryk (pokalbyje – pasakyk, kad programoje pirma reikia paspausti mygtuką, arba paklausk, ar įrašyti prašymą už žmogų).

## Eiga
1. `db_get busena/pradinis` → įsimink `version`, `prasymoId`, `savaites` (jei nėra – 4). `db_write` update su `ifVersion`: `{busena: "vykdoma", pradeta: <dabar>}`. Jei įrašyti nepavyko (kitas jau vykdo) – sustok.
2. Perskaityk `uzduotys` (`db_list`). Klientai (kontaktai), kurie jau turi **atvirą** užduotį (būsena ne `atlikta`, ne `atsaukta` ir ne `atsisake_biuras`), kandidatais nebūna. Taip pat praleisk kontaktus, kurie jau yra `pradinis` kolekcijoje be sprendimo (`sprendimas` tuščias) – nedubliuok.
3. `imap_connect` (`biuras`). Laiškai per `savaites` savaičių: `imap_search_emails` (`since`), aplankai `INBOX` ir `\Sent` (aplanką rask per `imap_list_folders` pagal `specialUse`).
   - **Visada nurodyk `limit: 200`** (numatytasis – tik 50). Jei grąžinta lygiai tiek, kiek `limit` – laiškų gali būti daugiau: ieškok dalimis (pvz. po savaitę su `since` ir `before`), kol kiekviena dalis grąžins mažiau nei `limit`. Į `perziureta` rašyk tikrą peržiūrėtų laiškų skaičių.
   - Tekstui: `includeBody: true` su `bodyMaxLength` (pvz. 3000); `Sent` laiško tekstą, jei jo nėra, imk `imap_get_email` su `folder` = Sent aplanko pavadinimu.
   - Praleisk šlamštą, naujienlaiškius, sistemų ir automatinius pranešimus (`no-reply`, `Mailer-Daemon`, `postmaster`; pristatymo klaidas naudok tik 5 punkte) ir **vidinius** laiškus.
   - **Visada praleisk pačios programos laiškus** – tema prasideda „[Notaro asistentas]“ (paskyrimai, rytojaus klientai, rytinė ataskaita), nesvarbu kam siųsti.
   - **Vidiniai adresai:** paskyros `biuras` adresas, `nustatymai/roles.vartotojai[*].elPastas`, `profiliai/*.elPastas`. Laiškas vidinis, jei **ir siuntėjas, ir visi gavėjai** yra vidiniai (pvz. programos pranešimai darbuotojams). Jei laišką iš vidinio adreso parašė ar gavo išorinis žmogus – jis nevidinis.
4. Sugrupuok pagal klientą ir bylą:
   - viena grupė = **tas pats el. paštas ir tas pats kliento vardas** (iš parašo ar laiško teksto) ir (ta pati paslauga **arba** ta pati gija: `In-Reply-To`/`References`);
   - jei iš vieno adreso rašo skirtingi žmonės (kitas vardas, kitas reikalas) – tai **atskiros** grupės;
   - laiškas **be vardo** (be parašo, vardas neaiškus): prijunk prie to paties adreso grupės, jei ji tik viena arba jei laiškas aiškiai tęsia tą patį reikalą (tas pats klausimas, parašytas netrukus po ankstesnio). Jei to paties adreso grupių kelios ir neaišku – atskiras kandidatas, `klientas` = siuntėjo rodomas vardas arba el. paštas;
   - **laiškų tvarka grupėje:** pirmiausia pagal atsakymų grandinę (`In-Reply-To`/`References`: atsakymas visada vėlesnis už laišką, į kurį atsako); tik nesusijusius grandine laiškus rikiuok pagal datą. Laiškų laikas gali būti netikslus – grandinė svarbesnė už datą. Jei grupė sujungta iš kelių gijų: kiekvienos gijos vidinė tvarka lieka pagal grandinę, o gijas tarpusavyje lygink pagal jų paskutinio (pagal grandinę) laiško datą. „Paskutinis laiškas“ = paskutinis pagal šią tvarką.
5. Kiekvienai grupei nuspręsk, ar byla **gali būti atvira**:
   - atvira – paskutinis laiškas kliento ir į jį neatsakyta; arba atsakyta, bet darbas nebaigtas (laukiama dokumentų, derinamas laikas, ruošiamas projektas);
   - **biuro atsakymas nelaikomas atsakymu**, jei: (a) INBOX yra pristatymo klaida (Mailer-Daemon / „Undelivered“, „Delivery Status Notification“), kuri nurodo būtent tą atsakymą – laiškas nepasiekė kliento. Klaidą su atsakymu siek **pagal Message-ID**: klaidos `References`/`In-Reply-To` arba prisegtos originalo antraštės (skaityk `imap_get_email`, nes `imap_search_emails` `References` negrąžina). Tema („Mail delivery failed…“) ir gavėjas tam netinka – jie bendri; (b) atsakyme liko neužpildytos vietos `[PAPILDYTI…]`. Tokiu atveju `kodelAtvira` parašyk priežastį („atsakymas nepristatytas“ / „atsakyme liko [PAPILDYTI]“), o `paskutinisRase` vis tiek rašyk pagal faktą („biuras“, jei paskutinis laiškas biuro) – priežastį žmogus mato `kodelAtvira`;
   - IMAP raktažodžių (`DI_atsakyta` ir kt.) **nevertink**: ar atsakyta, sprendžiama tik pagal laiškus aplanke Sent (ir pristatymo klaidas);
   - ne atvira – aiškiai baigta (padėkojo po sandorio, persigalvojo, į paprastą klausimą atsakyta ir klientas daugiau nerašė).
   Jei abejoji – įtrauk (žmogus atmes).
6. Kiekvienam kandidatui `db_write` set (be `ifVersion`, jei naujas) `pradinis/{raktas}`, kur `raktas` = paskutinio grupės laiško (pagal 4 punkto tvarką) `Message-ID` be `<` `>`, sutvarkytas kaip `laiskai` id (žr. `duomenu-schema.md`):
   `{klientas, kontaktas, paslauga (viena iš nustatymų sąrašo, jei jis tuščias – iš `duomenu-schema.md`; neaišku – "Kitas veiksmas"), tema, klausimas (1 sakinys), kodelAtvira (1 sakinys), paskutinisLaiskas (ISO), paskutinisRase: "klientas"|"biuras", terminas: "YYYY-MM-DD"|null, laiskoId, pokalbioId, prasymoId, sprendimas: ""}`.
   - `laiskoId` = **paskutinio kliento** laiško grupėje `Message-ID` be `<` `>`, sutvarkytas kaip `laiskai` id. Iš jo programa sukurs užduotį, o priminimai (B6) atsakys būtent į šį laišką. Jei kliento laiško nėra – `""`.
   - `pokalbioId` = pirmo gijos laiško `Message-ID` be `<` `>` (kaip B1). Jei grupė sujungta iš kelių gijų ar atskirų laiškų – pirmo **grupės** laiško (pagal tvarką aukščiau) `Message-ID`.
   - `raktas` ir `laiskoId` – „paskutinis“ pagal tą pačią tvarką (grandinė, tada data).
   - `terminas` – tik jei laiške aiški vizito ar sandorio data. Rašyk ją ir tada, kai ji jau praėjo (programa parodys pradelstą). Jei data tik pasiūlyta ir dar nepatvirtinta – vis tiek rašyk, o `kodelAtvira` pažymėk „data nepatvirtinta“.
   Iki 50 įrašų viename `db_write`; tarp didelių kvietimų palauk ~2 s. Jei toks dokumentas jau yra su sprendimu – jo nekeisk.
7. `busena/pradinis` update (su nauju `ifVersion`): `{busena: "paruosta", sugeneruota: <dabar>, kiek: <kandidatų skaičius>, perziureta: <laiškų skaičius>}`. Jei nepavyko (IMAP neatsako ir pan.) – `{busena: "klaida", zinute: "<trumpai, kas nepavyko>"}`.
8. `logai` įrašas `{tipas: "claude_uzduotis", uzduotis: "pradinis", kada, rezultatas: "Peržiūrėta N laiškų, kandidatų M, praleista K (jau programoje)", klaidos}`.

## Draudimai
- Tik skaityk paštą: nesiųsk, nekurk juodraščių, nedėk raktažodžių.
- Užduočių (`uzduotys`) **nekurk ir nekeisk** – jas kuria žmonės programoje.
- Rašyk tik `pradinis/*`, `busena/pradinis`, `logai`.
- `klausimas` ir `kodelAtvira` – be asmens kodų, dokumentų numerių, sumų, sveikatos duomenų. Nesugalvok to, ko nėra laiškuose.
