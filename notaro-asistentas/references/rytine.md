# B3. Rytinė ataskaita ir valymas (darbo dienomis ~8:10)

Ataskaita rodoma programoje (puslapis „Ataskaita“), **išsiunčiama el. paštu vadovams** (notarui ir administratoriams) ir parodoma jų **„Naujienose“**. Klientams ir darbuotojams nieko nesiunčia.

## Eiga
Ataskaitoje (jei rašoma) pridėk eilutę „Šiandien nedirba: …“ pagal `nedarbo` kolekciją (vardas, iki kada) ir pažymėk, kurios atviros jų užduotys turi terminą per jų nedarbo dienas.

0. Laiko komanda (SKILL.md 2 taisyklė); šiandienos data Vilniaus laiku. Jei savaitgalis ar Lietuvos šventė (01-01, 02-16, 03-11, 05-01, 06-24, 07-06, 08-15, 11-01, 11-02, 12-24, 12-25, 12-26, antroji Velykų diena, `nustatymai/bendri.nedarbo`) – ataskaitos nerašyk, tik 3–4 punktai.
1. Surink iš `uzduotys` (visos atviros):
   - **Pradelstos:** `terminas` < šiandien.
   - **Šiandien:** `terminas` arba `vizitoData` = šiandien (su laiku).
   - **Nepaskirtos:** `atsakingas` tuščias.
   - **Nepradėta rengti:** `busena` = `nauja`, darbo dienos nuo `gavimoData` (kaip `duomenu-schema.md` „Būsenos“): kiek ilgiau kaip 1, kiek ilgiau kaip 3, kiek ilgiau kaip 5 d. d. (kiekviena užduotis tik vienoje – didžiausioje – grupėje).
   - **Po vizito neatsakyta:** `busena` = `vizitas_suplanuotas` ir `vizitoData` < šiandien (žmogus dar nepaspaudė „Patvirtinta“ ar „Neatvyko“).
   - **Be veiksmo ≥ 3 darbo dienas:** nuo `paskutinisVeiksmas` (darbo dienos be savaitgalių ir švenčių).
   - **Vakar gauta / vakar užbaigta** (skaičiai).
2. Ataskaitos tekstas (lietuviškai, trumpai, sąrašai po atsakingus, su numeriais, be jautrių duomenų), pvz.:
   ```
   Rytinė ataskaita 2026-12-18 (penktadienis)
   Vakar gauta 4, užbaigta 3. Atvirų 27, nepaskirtų 2.

   Pradelstos (3):
   - Ona: U-2026-0012 Paveldėjimas (terminas 12-15) …
   Šiandien (2): …
   Nepradėta rengti: ilgiau kaip 1 d. d. – 3, ilgiau kaip 3 d. d. – 2, ilgiau kaip 5 d. d. – 1 (numeriai)
   Po vizito neatsakyta (1): …
   Be veiksmo ≥3 d. d. (4): …
   ```
   Įrašyk `busena/rytine` (merge) `{paskutinis, ataskaita, rezultatas: "<1 sakinys>", klaidos, ijungta: true}`.
   Ataskaitoje dar: „Šiandien vizitai“ (užduotys su `vizitoData` = šiandien, laikas, atsakingas) ir „Vizitai, kurių nepavyko įrašyti į Outlook“ (`vizitai` su `busena` = `nepavyko` per 7 d.).
2a. **Ataskaita vadovams el. paštu** (tik kai ataskaita parašyta – ne savaitgalį ar šventę):
   - Gavėjai: visi vartotojai, kurių `nustatymai/roles.vartotojai[id].role` = `notaras` arba `administratorius`; el. paštas – `roles.vartotojai[id].elPastas`, kitaip `profiliai/{id}.elPastas`. Kiekvienam – **atskiras** laiškas (vienas gavėjas).
   - Tema: `[Notaro asistentas] Rytinė ataskaita <YYYY-MM-DD>`.
   - Tekstas: „Laba diena,“, tuščia eilutė, ataskaitos tekstas (tas pats kaip `busena/rytine.ataskaita`), tuščia eilutė, „Programa „Notaro asistentas“: <programos nuoroda iš konfig.md>#ataskaita“, „Tai automatinis pranešimas.“ Be jautrių duomenų.
   - **Siuntimas:** `imap_send_email`, paskyra `biuras`, be kopijų ir priedų. Prieš siųsdamas patikrink `\Sent`: jei šiandien tam gavėjui laiškas su ta pačia tema jau išsiųstas – nesiųsk. Nepavyko – nekartok, parašyk į klaidas.
   - Vadovas be el. pašto arba su neteisingu el. paštu → jam nieko (užrašyk į `klaidos`: „<vardas>: nėra el. pašto“). Jei nė vienam vadovui išsiųsti negalima – nieko nesiųsk, `klaidos` = „Ataskaita neišsiųsta: vadovų el. paštų programoje nėra (Nustatymai › Vartotojai)“.
   - Kiekvienam laiškui `logai` + `{tipas: "issiustas_laiskas", kada, kas: "claude", vardas: "Claude", gavejas, tema, uzduotis_nr: "", kaip: "siusta"|"juodrastis"}`.
2b. **Pranešimas „Naujienose“ vadovams** (tik kai ataskaita parašyta): kiekvienam vartotojui su role `notaras` arba `administratorius` (ir be el. pašto) – `db_write set pranesimai/p-<YYYYMMDD>-rytine-<vartotojo id>` (be `ifVersion`; jei toks dokumentas jau yra – praleisk, kad nesidubliuotų):
   `{kam: <vartotojo id>, tekstas: "Rytinė ataskaita <YYYY-MM-DD>: pradelstų P, šiandien Š (vizitų V), nepaskirtų N, be veiksmo ≥3 d. d. B.", uzduotis: "", nuoroda: "ataskaita", kada: <dabar>, kas: "Claude", perskaityta: false}`. Tik skaičiai, be klientų vardų.
3. **Valymas:** `db_query logai` su `where kada < <prieš 90 d. ISO>` (puslapiais) → `db_write delete` (iki 50 op vienu kvietimu, su `ifVersion`, tarp kvietimų 2 s). Tas pats su `issiusti` (`kada` < 90 d.), `pranesimai` (`kada` < 90 d.) ir `vizitai` (`sukurta` < 90 d. ir `busena` ≠ `laukia`).
3a. **Bibliotekos pasiūlymai** – tik pirmadieniais (ar pirmą darbo dieną po savaitgalio): žr. skyrių žemiau.
4. `logai` + `{tipas: "claude_uzduotis", uzduotis: "rytine", kada, kas: "claude", vardas: "Claude", rezultatas: "<ataskaita parašyta / šventė>; išsiųsta vadovams V; pranešimų Naujienose R; ištrinta logų N, issiusti M, pranešimų K; pasiūlymų P", laisku: <išsiųstų vadovams laiškų skaičius V>, klaidos}`.

## Bibliotekos pasiūlymai (3a)
Tikslas – pasiūlyti žmonėms naujas atsakymų bibliotekos temas. **Claude jų netvirtina** – tik žmogus programoje („Biblioteka › Claude pasiūlymai“).
1. `db_query laiskai` per 30 d. su `kategorija` ∈ {`darbuotojams`, `papildyti`} ir tuščiu `temaKodas`. `db_list biblioteka` – esamos temos (visos būsenos).
2. Sugrupuok pagal tą patį procedūrinį klausimą (dokumentai, kaina / mokėjimas, laikas, registracija, kontaktai). Grupė tinka, jei ≥ 3 laiškai iš ≥ 2 skirtingų siuntėjų ir panašios temos bibliotekoje dar nėra (taip pat tarp pasiūlymų).
3. Ne daugiau kaip 3 nauji pasiūlymai per savaitę; iš viso laukiančių pasiūlymų ≤ 10.
4. `db_write set biblioteka/P-<YYYYMMDD>-<n>` (be `ifVersion`, jei dokumento nėra): `{kodas: <tas pats id>, pavadinimas, raktazodziai (klausimų pavyzdžiai, be vardų), atsakymas (procedūrinis juodraštis; kintamos vietos [PAPILDYTI: …]; jokių teisinių išvadų), papildyti, nuoroda: "", patvirtino: "", data: "", busena: "pasiulymas", siule: "Claude", pagrindimas: "<N laiškų per 30 d., pvz. temos …>", atnaujinta: <dabar>, kas: "Claude"}`.
5. Asmens duomenų (vardų, adresų, telefonų, asmens kodų, sumų iš konkrečių laiškų) į pasiūlymą nedėk.

## Draudimai
- Siųsti galima **tik** 2a punkto ataskaitą vadovams (notarui, administratoriams); „Naujienų“ pranešimus (2b) – tik vadovams. Klientams ir darbuotojams nieko nesiųsk. Užduočių nekeisk. Trink tik `logai`, `issiusti`, `pranesimai` ir užbaigtus `vizitai` įrašus, senesnius nei 90 dienų.
- Bibliotekoje kurk tik `busena: "pasiulymas"`; patvirtintų / žmonių temų nekeisk ir netrink.
