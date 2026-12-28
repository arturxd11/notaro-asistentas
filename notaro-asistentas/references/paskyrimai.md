# B2. Pranešimai apie paskyrimus (darbo dienomis kas valandą)

Tikslas: kai užduočiai paskiriamas (ar pakeičiamas) atsakingas, išsiųsti jam trumpą laišką. Klientams – niekada nieko.

## Eiga
0. Laiko komanda (SKILL.md 2 taisyklė).
1. `db_get busena/paskyrimai` → `zinoma` (`{numeris: atsakingas}`). Jei dokumento ar lauko nėra – **pirmas paleidimas**: įrašyk `zinoma` = visų atvirų užduočių dabartiniai atsakingi, nieko nesiųsk (kad nebūtų pranešimų lavinos), pereik į 6.
2. `db_query uzduotys` (`where busena not-in ["atlikta","atsaukta","atsisake_biuras"]`, puslapiais). Paskyrimas = užduotis, kurios `atsakingas` netuščias ir skiriasi nuo `zinoma[numeris]`.
3. Kiekvienam paskyrimui:
   - **Pats pasiėmė?** Paskutinis istorijos įrašas apie `atsakingas` padarytas paties to žmogaus → nesiųsk, tik atnaujink `zinoma`. „Pats“ yra tik du atvejai: istorijos `kas` = jo profilio `vardas` arba jo registro vardas (pakeitė programoje), arba `kas` = `Claude (<jo vardas>)` (jis pats paprašė Claude pokalbyje). `kas` = `Claude` (automatinis paskyrimas) arba `Claude (<kito žmogaus vardas>)` arba kito žmogaus vardas – tai NE „pats“, pranešimą siųsk.
   - Gavėjas: `nustatymai/roles.vartotojai` įrašas su `registroVardas` = atsakingas → jo `elPastas` (įrašė administratorius); jei jo nėra – `profiliai/{id}.elPastas`. Jei toks yra ir atrodo kaip teisingas el. paštas – **siųsti**. Kitaip – **juodraštis** vadovams: visų vartotojų su role `notaras` ir `administratorius` el. paštai (tokia pat tvarka: `roles.vartotojai[id].elPastas`, kitaip `profiliai/{id}.elPastas`).
   - Tema: `[Notaro asistentas] Jums paskirta užduotis <numeris> (<paslauga>)` (kliento temos į temą nedėk).
   - Tekstas (lietuviškai, be jautrių duomenų):
     ```
     Laba diena,

     Jums paskirta užduotis <numeris>.
     Klientas: <siuntejas>
     Paslauga: <paslauga>
     Ko prašo: <klausimas, iki 300 simb.>
     Terminas: <terminas terminoLaikas arba „nenurodytas“>

     Atidarykite programą „Notaro asistentas“: <programos nuoroda iš konfig.md>#<numeris mažosiomis>

     Tai automatinis pranešimas.
     ```
     Juodraščio tekstas prasideda eilute „Darbuotojo „<atsakingas>“ el. pašto programoje nėra – persiųskite jam patys arba įrašykite el. paštą (Nustatymai › Vartotojai).“
   - **Siuntimas:** tik `imap_send_email`, paskyra `biuras`, vienas gavėjas, tema ir tekstas tiksliai kaip aukščiau, be kopijų ir priedų. Prieš siųsdamas patikrink `\Sent` aplanką – jei toks laiškas tam gavėjui su ta tema jau yra, antrą kartą nesiųsk. Nepavyko – nekartok, parašyk į klaidas.
   - **Juodraštis:** `imap_save_draft` su vadovų adresais.
   - Užduočiai (`db_get` → `update` su `ifVersion`) `istorija` + `{kada, kas: "Claude", tekstas: "Išsiųstas pranešimas apie paskyrimą: <atsakingas>"}` (arba „Sukurtas juodraštis vadovams apie paskyrimą: <atsakingas>“).
   - `logai` + `{tipas: "issiustas_laiskas", kada, kas: "claude", vardas: "Claude", gavejas, tema, uzduotis_nr: <numeris>, kaip: "siusta"|"juodrastis"}`.
   - `zinoma[numeris]` = atsakingas.
   - **Ankstesnis atsakingas** (jei `zinoma[numeris]` buvo netuščias ir skiriasi): jam toks pat laiškas (tos pačios siuntimo / juodraščio taisyklės), tema `[Notaro asistentas] Užduotis <numeris> perduota`, tekste vietoj „Jums paskirta užduotis“ – „Užduotis <numeris> perduota: <naujas atsakingas>. Jums jos nebereikia vykdyti.“ Jei perdavė jis pats – nesiųsk.
   - **Pranešimai programoje** (`pranesimai`): programa juos rašo pati, kai žmogus keičia atsakingą. Tu rašyk tik tada, kai paskyrimą padarė ne žmogus programoje (paskutinis istorijos įrašas apie atsakingą – `kas` = „Claude“) ir to paskyrimo pranešimo dar nėra (`db_query pranesimai where uzduotis == <numeris>`, tas pats `kam` per paskutines 2 val.): `{kam: <vartotojo id>, tekstas: "Jums paskirta užduotis <numeris> (<klientas>, <paslauga>).", uzduotis, kada, kas: "Claude", perskaityta: false}`.
4. Iš `zinoma` išmesk užduotis, kurios jau užbaigtos arba nebeegzistuoja.
5. Užduotims, kurių atsakingas tapo tuščias – `zinoma` įrašą ištrink (be pranešimo).
6. `busena/paskyrimai` (merge, su `ifVersion` jei yra) `{paskutinis, rezultatas, klaidos, ijungta: true, zinoma}`; `logai` + `{tipas: "claude_uzduotis", uzduotis: "paskyrimai", kada, kas: "claude", vardas: "Claude", rezultatas, laisku: <išsiųsta+juodraščių>, klaidos}`.
7. **Kalendorius:** po to atlik [kalendorius.md](kalendorius.md) (B5) – tame pačiame paleidime. Jo klaida neturi sugadinti paskyrimų rezultato (jie jau įrašyti).
8. Trumpai parašyk: kiek išsiųsta ir kam, kiek juodraščių, kiek praleista ir kodėl; kalendoriaus rezultatas.

## Draudimai
- Siųsti galima **tik** šiuos pranešimus darbuotojams. Jokių kitų laiškų, atsakymų, persiuntimų.
- Klientams nieko nesiųsk ir juodraščių nekurk.
- Užduočių laukų, išskyrus `istorija`, nekeisk (kalendoriaus daliai – žr. kalendorius.md).
