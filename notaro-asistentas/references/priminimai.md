# B6. Popietės priminimai – rytojaus klientai (darbo dienomis ~12:10)

Tikslas: kiekvienam darbuotojui **išsiųsti** jo kitos darbo dienos klientų sąrašą (ir parodyti jį programoje „Naujienos“), o kiekvienam klientui paruošti **priminimo JUODRAŠTĮ** biuro pašto dėžutėje. **Klientams niekada nieko nesiunčiama** – juodraštį peržiūri ir išsiunčia darbuotojas.

## Eiga
0. Laiko komanda (SKILL.md 2 taisyklė); šiandiena Vilniaus laiku. Jei šiandien savaitgalis ar nedarbo diena (Lietuvos šventės: 01-01, 02-16, 03-11, 05-01, 06-24, 07-06, 08-15, 11-01, 11-02, 12-24, 12-25, 12-26, Velykos ir antroji Velykų diena; taip pat `nustatymai/bendri.nedarbo`) – nieko nekurk ir nesiųsk, pereik į 7 su rezultatu „Šiandien nedarbo diena“.
1. **Vizitų diena D** = kita darbo diena po šiandienos (praleisk savaitgalius ir aukščiau išvardytas nedarbo dienas). Pvz. penktadienį D = pirmadienis.
   Jei `nustatymai/bendri.kalendorius.savaitgaliai` = `true`, imk **visas dienas nuo rytojaus iki D imtinai** (pvz. penktadienį – šeštadienio, sekmadienio ir pirmadienio vizitus). Toliau „D“ reiškia šį dienų intervalą; sąraše prie kiekvieno vizito rašyk datą.
2. **Vizitai iš programos:** `db_query uzduotys` (atviros: `busena` ne `atlikta`/`atsaukta`/`atsisake_biuras`) su `vizitoData` = D (arba D intervale). Kiekvienam: `numeris`, `vizitoData`, `vizitoLaikas`, `atsakingas`, `siuntejas`, `kontaktas`, `paslauga`, `laiskoId`, `laiskoTema`.
3. **Vizitai iš Outlook (tik skaityti):** jei `nustatymai/bendri.kalendorius.ijungta` = `true` ir `savininkas` netuščias – `outlook_calendar_search` (`calendarOwnerEmail` = `savininkas`, jei tai ne tavo kalendorius; query `*`, D 00:00–23:59). Praleisk visos dienos ir atšauktus. Susitikimas jau yra 2 punkte, jei jo temoje / aprašyme (`Užduotis: U-…`) yra to vizito numeris. Kitiems susitikimams sudaryk **papildomą vizitą** (be užduoties): laikas = pradžia (HH:MM), klientas = aprašymo eilutė `Klientas:` arba tema, kliento el. paštas = iš eilutės `Klientas: <vardas> <el. paštas>`, kitaip – dalyvis ne iš biuro domeno, kitaip – nėra; atsakingas = pagal eilutę `Atsakingas:` arba `Darbuotojo el. paštas:`, kitaip – nėra.
4. **Kliento priminimo JUODRAŠTIS** (po vieną kiekvienam klientui ir laikui):
   - Kliento el. paštas: `kontaktas`, jei tai el. paštas, kitaip el. paštas iš `siuntejas` „Vardas (el@paštas)“. Nėra – juodraščio nekurk; darbuotojo sąraše prie vizito parašyk „el. pašto nėra – priminkite telefonu<, kontaktas>“.
   - Dublikatas: `imap_list_folders` → aplankas su `\Drafts`; `imap_search_emails` (tas aplankas, `to` = kliento el. paštas, `body` = „primename apie Jūsų vizitą“). Jei jau yra juodraštis su ta pačia data ir laiku – naujo nekurk.
   - Tekstas (tiksliai, į `{vardas}` – kliento vardas iš `siuntejas` be el. pašto; jei vardo nėra – pirma eilutė „Laba diena,“):
     ```
     Laba diena, {vardas},

     primename apie Jūsų vizitą notaro biure {data} {laikas} val.
     Adresas: [PAPILDYTI: biuro adresas]
     Atvykdami turėkite asmens dokumentą (pasą arba asmens tapatybės kortelę).

     Jei negalite atvykti, prašome pranešti atsakant į šį laišką.

     Pagarbiai
     [PAPILDYTI: darbuotojo vardas]
     ```
   - Jei užduotis turi `laiskoId` – **atsakymo juodraštis** `imap_save_draft`: `to` = kliento el. paštas, `inReplyTo` ir `references` = `<laiskoId>`, `subject` = „Re: <laiskoTema>“ (jei jau prasideda „Re:“ – nekartok). Kitaip (ar nepavyko) – paprastas juodraštis, tema „Priminimas apie vizitą {data} {laikas}“.
   - Užduočiai (jei vizitas iš programos): `db_get` → `update` su `ifVersion`: `istorija` + `{kada, kas: "Claude", tekstas: "Paruoštas priminimo juodraštis klientui (vizitas <data> <laikas>)"}`. Kitų laukų nekeisk.
5. **Sąrašas darbuotojui** – kiekvienam `atsakingas`, kuris turi vizitų D:
   - Gavėjas: kaip `paskyrimai.md` (`nustatymai/roles.vartotojai[id].elPastas`, kitaip `profiliai/{id}.elPastas` vartotojo, kurio `registroVardas` = atsakingas).
   - Tema: `[Notaro asistentas] Rytojaus klientai <D>: <vizitų skaičius>`.
   - Tekstas (lietuviškai, be jautrių duomenų):
     ```
     Laba diena,

     <atsakingas>, kitą darbo dieną (<D>, <savaitės diena>) pas notarą ateina:
     - <laikas> <klientas> – <paslauga> (<numeris>)
     …

     Kiekvienam klientui biuro pašto dėžutės aplanke „Juodraščiai“ paruoštas priminimo juodraštis. Peržiūrėkite, užpildykite [PAPILDYTI] vietas ir išsiųskite.

     Programa „Notaro asistentas“: <programos nuoroda iš konfig.md>#kalendorius

     Tai automatinis pranešimas.
     ```
   - **Siuntimas:** `imap_send_email`, paskyra `biuras`, vienas gavėjas, be kopijų ir priedų. Prieš siųsdamas patikrink `\Sent`: jei šiandien tam gavėjui jau išsiųstas laiškas su ta pačia tema – antrą kartą nesiųsk. Nepavyko – nekartok, parašyk į klaidas.
   - Gavėjo nėra arba el. paštas neteisingas → **juodraštis** (`imap_save_draft`) vadovams (`notaras` ir `administratorius` el. paštai, tokia pat tvarka), tekstas prasideda „NEIŠSIŲSTA: darbuotojo „<atsakingas>“ el. pašto programoje nėra – persiųskite patys arba įrašykite el. paštą (Nustatymai › Vartotojai).“
   - `pranesimai` kiekvienam vartotojui su tuo `registroVardas`: `{kam: <id>, tekstas: "Rytoj (<D>) jūsų klientai: <N> – <laikai ir klientai trumpai>.", uzduotis: "", kada, kas: "Claude", perskaityta: false}`. Jei šiandien toks pranešimas tam žmogui jau yra – nekurk.
   - `logai` + `{tipas: "issiustas_laiskas", kada, kas: "claude", vardas: "Claude", gavejas, tema, uzduotis_nr: "", kaip: "siusta"|"juodrastis"}`.
6. **Vizitai be atsakingo** (nepaskirti ar iš Outlook be darbuotojo): vienas sąrašas vadovams (`notaras` ir `administratorius`) – siųsk kiekvienam atskirai tomis pačiomis taisyklėmis, tema `[Notaro asistentas] Rytojaus klientai be atsakingo <D>: <N>`; `pranesimai` jiems.
7. `busena/priminimai` (merge, su `ifVersion`, jei yra) `{paskutinis, data: <D>, rezultatas, klaidos, ijungta: true}`; `logai` + `{tipas: "claude_uzduotis", uzduotis: "priminimai", kada, kas: "claude", vardas: "Claude", rezultatas: "Vizitų <D>: N; klientų juodraščių K (praleista P – jau buvo / be el. pašto); išsiųsta sąrašų S, juodraščių vadovams J", laisku: <K+S+J>, klaidos}`. Jei vizitų nėra – rezultatas „Vizitų <D> nėra“, nieko nesiųsk.
8. Trumpai parašyk rezultatą.

## Draudimai
- **Klientams nieko nesiųsk** – tik juodraščiai (`imap_save_draft`).
- Siųsti galima **tik** 5–6 punktų sąrašus darbuotojams / vadovams su nurodyta tema. Jokių kitų laiškų, atsakymų, persiuntimų.
- Kalendorių tik skaityk – susitikimų nekurk, nekeisk, netrink.
- Priminimo tekste nieko neišgalvok (adreso, kainų) – tik šablonas; `[PAPILDYTI]` vietas palik.
- Užduočių laukų, išskyrus `istorija`, nekeisk. Esamų laiškų ir juodraščių nekeisk ir netrink.
