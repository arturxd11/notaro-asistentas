# D. Įdiegimas naujoje sistemoje

Paleidžiama žodžiais „Notaro asistentas: įdiek programą“ (arba „tęsk įdiegimą“, „patikrink įdiegimą“). Vykdoma **Claude programos skirtuke Code** kompiuteryje, kuriame veiks pašto užduotys. Žmogus, kuris diegia, tampa programos **savininku** (administratoriumi).

`<SKILAS>` – aplankas, kuriame yra šis `SKILL.md` (žinomas, kai skilas įkeliamas). Turėtų būti `%USERPROFILE%\.claude\skills\notaro-asistentas` – užduotys skilo ieško būtent ten (`$env:USERPROFILE` sužinok PowerShell).

Jei žmogus rašo „tęsk įdiegimą“ – eik tiesiai į 6 žingsnį; „patikrink įdiegimą“ – į 6 ir 7, nieko neklausdamas.

## Taisyklės
- Bendraujant kalbėk ta kalba, kuria rašo žmogus. Programos pavadinimai – lietuviškai.
- **Slaptažodžių niekada neįvedinėk ir neprašyk** – juos žmogus įveda pats pašto prijungimo lange.
- Nieko nesiųsk, užduočių nepaleisk (Run now nespausk), užduočių neįjunk – tai daro žmogus.
- Svetimų artefaktų, užduočių ar pašto paskyrų netrink ir nekeisk. Jei kažkas jau yra – pranešk ir praleisk tą žingsnį.
- Šiame režime leidžiama: `mcp__claude-artifacts__*` (publikuoti, deklaruoti, db), `mcp__scheduled-tasks__*`, `mcp__imap__imap_list_accounts`, Read/Write/Edit, PowerShell tik `$env:USERPROFILE`, `Get-Date -Format o` ir failo dydžiui `(Get-Item '<kelias>').Length`.
- 0 žingsnyje papildomai leidžiamos saugyklos `README.md` skyriaus „Instrukcija Claude“ komandos: `git`, `git lfs`, `winget install --id Git.Git` (tik žmogui sutikus), `Test-Path`, `robocopy`. Tai režimo D išimtis iš `SKILL.md` 2 taisyklės; kituose žingsniuose ir režimuose ji negalioja.
- Kiekvieno žingsnio pabaigoje trumpai pasakyk, kas padaryta.

## 0. Atsisiuntimas (tik kai žmogus davė saugyklos nuorodą)
1. Jei skilas jau yra `%USERPROFILE%\.claude\skills\notaro-asistentas` ir žmogus nuorodos nedavė – eik į 1 žingsnį.
2. Kitaip įvykdyk saugyklos `README.md` skyrių „Instrukcija Claude“ (1–5 punktai): Git, atsisiuntimas, pašto archyvo dydis, ar skilas jau yra, kopijavimas.
3. Toliau `<SKILAS>` = `%USERPROFILE%\.claude\skills\notaro-asistentas`, **ne** atsisiųstos saugyklos aplankas. Saugyklos `konfig.md` nepildyk.

## 1. Patikrinimas
1. Perskaityk `<SKILAS>\konfig.md`.
   - Jei `slug` jau užpildytas – programa jau įdiegta. Paklausk žmogaus: tęsti nuo pašto (5 žingsnis) / tik patikrinti (7 žingsnis) / nieko nedaryti. **Antros programos nekurk.**
2. Patikrink, ar yra įrankiai `mcp__claude-artifacts__publish_files`, `declare_capabilities`, `db_write` ir `mcp__scheduled-tasks__create_scheduled_task` (jei atidėti – įkelk per ToolSearch). Jei nėra – sustok ir pasakyk, ko trūksta (artefaktai veikia tik su organizacijos Claude paskyra ir Claude programa kompiuteryje).
3. Patikrink, ar yra failai `<SKILAS>\assets\index.html`, `deklaracija.json`, `biblioteka.json`, `biuro_zmones.json` (jei šio nėra – 3 žingsnio 2 punktą praleisk), `uzduotys\*.md` (4), `pasto_prijungimas\Paleisti.bat`, `pasto_prijungimas\pasto_serveris.zip`. Jei `pasto_serveris.zip` mažesnis nei 1 MB – tai Git LFS nuoroda, o ne failas: pasakyk, kad reikia `git lfs pull` saugykloje ir skilą nukopijuoti iš naujo.

## 2. Sukurk programą (savo artefaktą)
1. `guide` su `topic: "pages"` (jei šioje sesijoje dar neskaitei).
2. Perskaityk visą `<SKILAS>\assets\index.html` (publikuojamas failas turi būti perskaitytas).
3. `publish_files` **be slug** (naujas artefaktas): `title: "Notaro asistentas"`, `icon: "notary"` (ar kitas trumpas žodis, pvz. `tasks`), `files: [{as: "index.html", path: "<SKILAS>\assets\index.html"}]`. Įsimink grąžintą **slug**, **version** ir **nuorodą** (`https://claude.ai/artifact/...`). Įspėjimas, kad puslapis naudoja nedeklaruotą `sample` ar db, yra normalus – jį ištaiso 4 punktas.
4. `read_declaration` → `declare_capabilities`: `slug`, `base_version` = versija iš `read_declaration`, `capabilities` = `deklaracija.json` objektas tiksliai toks, koks yra (`shared_live` naujam artefaktui nereikia). Po to artefakto versija pasikeičia – to nesaugok, `konfig.md` reikia tik slug ir nuorodos.
   - Jei atmetama dėl `Microsoft 365` (šioje organizacijoje nėra tokio konektoriaus) – kartok be rakto `mcp` ir pasakyk žmogui: Excel išsaugoti į OneDrive neveiks (atsisiųsti Excel veiks), Outlook kalendorius užduotyse neveiks.
5. Įrašyk į `<SKILAS>\konfig.md` (Edit): `slug`, `nuoroda`, `idiegta` (data `Get-Date -Format o`).
   - Jei skilas yra kitame aplanke nei `%USERPROFILE%\.claude\skills\notaro-asistentas` – pasakyk tai žmogui: užduotys ieško skilo būtent ten.

## 3. Pradiniai duomenys
1. `db_list` `biblioteka` – jei tuščia, įrašyk iš `biblioteka.json` (vienas `db_write`, 10 `set` op, be `ifVersion`): `biblioteka/<kodas>` = `{kodas, pavadinimas, raktazodziai, atsakymas: "", papildyti: "", nuoroda: "", patvirtino: "", data: "", busena: "juodrastis", siule: "", kas: "Claude (įdiegimas)", atnaujinta: <ta pati `Get-Date -Format o` reikšmė kaip 2.5>}`. Tai tik temos be atsakymų – atsakymus įrašo ir patvirtina notaras programoje (Biblioteka).
2. **Biuro žmonės** (vardai registre, rolės, el. paštai) – iš `<SKILAS>\assets\biuro_zmones.json`:
   1. `db_get` `nustatymai/bendri` ir `nustatymai/roles`. Jei `bendri.atsakingi` arba `roles.vartotojai` jau netuščias – **nieko nerašyk ir neklausk**, tik pranešk, kad žmonės jau įrašyti.
   2. **1 klausimas.** Parodyk lentele visus failo žmones, kurių `vardas` netuščias (rolė – laukas `pareigos`, vardas, el. paštas), ir paklausk: „Ar įrašyti šiuos žmones į programos registrą?“ Lauk atsakymo. Žmogus gali kurį nors pataisyti arba išbraukti.
   3. **2 klausimas** (visada, ir kai į pirmą atsakyta „ne“). Parodyk lentele failo eilutes be vardo (`pareigos`, el. paštas iš failo arba „—“) ir paklausk: „Ar žinote šių žmonių vardus ir el. paštus? Jei el. paštas lentelėje teisingas, pakanka parašyti vardą.“ Lauk atsakymo. Jei eilutės turi vienodą rolę ir neaišku, kuriai skirtas vardas – patikslink.
   4. Kiekvienai failo eilutei paruošk įrašą `<raktas>` (`laukia-1` … `laukia-8`):
      - vardas patvirtintas arba žmogaus pasakytas → `{role, registroVardas: "<vardas>", elPastas: "<el. paštas>"}`. El. paštas – žmogaus pasakytas, kitaip iš failo; jei nėra nė vieno – lauko `elPastas` nerašyk;
      - vardo nėra („ne“, „nežinau“, praleista) arba žmogus nesutiko įrašyti failo vardo → **tik rolė**: `{role, registroVardas: ""}`, be vardo ir be el. pašto, net jei jie yra faile;
      - žmogus sako, kad tokio darbuotojo ar pareigų biure nebėra → eilutės visai nerašyk. Jei neaišku, ar pareigos lieka – paklausk.
      Vardus rašyk tiksliai (su lietuviškomis raidėmis), nieko neišgalvok; jei tas pats vardas pasakytas dviem eilutėms – paklausk, kuri teisinga. El. paštas turi būti `vardas@sritis.xx` formos – kitaip paklausk iš naujo. Atsakymai „tas pats“ arba trumpinys, aiškiai atitinkantis tos eilutės adresą faile (pvz. „info5“), reiškia failo adresą.
   5. Vienas `db_write` (naujam dokumentui – `set` be `ifVersion`): `nustatymai/roles` = `{vartotojai: {<raktas>: <įrašas>, …}, atnaujinta}` ir, jei yra bent vienas vardas, `nustatymai/bendri` = `{atsakingi: [<vardai failo eilės tvarka>], atnaujinta}` (`atnaujinta` – `Get-Date -Format o` reikšmė). Jei kuris dokumentas jau yra (tik be žmonių) – `update` su `ifVersion`, kitų laukų nekeisk.
   6. Perskaityk abu dokumentus ir parodyk žmogui, kas įrašyta: rolė, vardas, el. paštas; kur vardo nėra – „tik rolė“.
   Rolės faile: `administratorius`, `notaras`, `padejeja` (Notaro padėjėja), `sekretore` (Sekretorė) – paskutinių dviejų teisės tokios pat kaip darbuotojo.
3. Daugiau nieko nerašyk: užduotys, laiškai ir kiti nustatymai – tušti; juos įveda žmonės programoje („⚙️ Nustatymai“). Savininkas be įrašo rolėse = administratorius.

## 4. Claude užduotys (4, IŠJUNGTOS, leidimų režimas Auto)
Užduotis išsaugoma tokiu leidimų režimu, kokiu veikia šis pokalbis. Kad užduotys veiktų be klausimų „leisti?“, jos turi būti **Auto** režimu.
0. Prieš kurdamas užduotis paprašyk žmogaus: pokalbio laukelio apačioje esančiame leidimų režimo pasirinkime (permission mode) pasirinkti **Auto** ir atsakyti „gerai“. Pats režimo nekeisk. Lauk atsakymo.
1. `list_scheduled_tasks`. Kiekvienam failui `<SKILAS>\assets\uzduotys\<raktas>.md` (rusiavimas, paskyrimai, rytine, priminimai):
   - Jei `taskId` iš failo viršaus jau yra – nekurk, nekeisk, nekurk kopijų; tik pranešk.
   - Kitaip `create_scheduled_task`: `taskId`, `title`, `description` – iš failo viršaus; `cronExpression` = `cron` reikšmė be kabučių; `model` = `claude-sonnet-5-6` (jei atmetama – Sonnet id iš klaidoje pateikto sąrašo); `prompt` = **tekstas po antrosios `---` eilutės, be tuščių eilučių pradžioje ir gale, kitaip nieko nekeičiant**. Raktų `name` ir `modelis` nenaudok.
   - Užduotis sukuriama **įjungta**, todėl **kitas kvietimas po kiekvieno sukūrimo** – `update_scheduled_task` su `enabled: false`. Tik tada kurk kitą užduotį.
   - Perskaityk `create_scheduled_task` atsakymą: ar užduotis išsaugota Auto režimu. Jei ne (pvz. pokalbis ne Auto) – užduoties netrink; įsimink ir 7 žingsnyje pasakyk žmogui: Code › Scheduled › užduotis › **Edit** › leidimų režimas **Auto** › Save.
2. Pasakyk: užduotys veikia tik kai kompiuteris įjungtas ir Claude programa atidaryta.

## 5. Paštas (žmogus tai daro pats)
Pašto serveris – IMAP (tinka bet kuri pašto dėžutė su IMAP). Prijungimo langas įrašo paskyrą Claude konektoriui `imap`. Paskyros vardas **turi būti `biuras`** – ją naudoja visos užduotys.

Pasakyk žmogui tiksliai, žingsnis po žingsnio:
1. Uždarykite Claude programą visiškai (ir sistemos dėkle prie laikrodžio – Quit). Langas neveikia, kol Claude atidarytas.
2. Atidarykite aplanką `<SKILAS>\assets\pasto_prijungimas` ir du kartus spustelėkite `Paleisti.bat`.
3. Lange: paskyros vardas `biuras`, biuro pašto adresas ir slaptažodis. Serverį langas suranda pats. Išsaugokite ir palaukite, kol langas parodys, kad prisijungti pavyko (eilutė neturi likti raudona).
4. Vėl atidarykite Claude › Code ir parašykite: „Notaro asistentas: tęsk įdiegimą“.

Čia sustok ir lauk.

## 6. Tęsinys po pašto prijungimo
(Ateini čia, kai `konfig.md` slug jau yra ir žmogus prašo tęsti ar patikrinti.)
1. Patikrink, ar yra 4 užduotys (`list_scheduled_tasks`); trūkstamas sukurk pagal 4 žingsnį.
2. `mcp__imap__imap_list_accounts` (įkelk per ToolSearch). Turi būti paskyra `biuras` (kitos paskyros nesvarbios – jų nekeisk). Jei įrankio nėra arba `biuras` nėra – paprašyk pakartoti 5 žingsnį; jei vėl nepavyksta – paleisti `pasto_prijungimas\Diagnostika.bat` ir atsiųsti ataskaitą iš Darbalaukio administratoriui (slaptažodžių joje nėra).
3. Biuro žmonės: jei yra `biuro_zmones.json`, o `nustatymai/roles` ir `nustatymai/bendri.atsakingi` tušti – atlik 3 žingsnio 2 punktą (kai prašoma tik „patikrink įdiegimą“ – neklausk, tik parašyk ataskaitoje).

## 7. Galutinė ataskaita žmogui
Trumpai ir aiškiai:
- Programos nuoroda (iš `konfig.md`) – atidaryti ir prisijungti pirmam (savininkas).
- **Bendrinimas** (Share, programos viršuje): notarui ir administratoriams – **Editor**, visiems kitiems (padėjėjoms, sekretorėms, darbuotojams) – **Contributor**. Visi turi turėti tos pačios organizacijos Claude paskyras.
- Biuro žmonės: kas įrašyta (rolė, vardas, el. paštas) ir kuriose eilutėse yra tik rolė. Trūkstamą vardą ir el. paštą administratorius įrašo programoje: „⚙️ Nustatymai“ › „Vartotojai ir rolės“ › eilutė „Dar neprisijungė“ › „Išsaugoti roles“.
- Kai žmogus pirmą kartą atidaro programą, administratorius ten pat patikrina jo eilutę (vardą registre, rolę) ir spaudžia „Išsaugoti roles“ – iki tol žmogus turi tik darbuotojo teises ir nemato „savo“ užduočių.
- Programoje „⚙️ Nustatymai“: jei reikia – kalendorių ir OneDrive aplanką.
- Bibliotekoje: įrašyti atsakymus T01–T10 ir patvirtinti.
- Užduotys sukurtos išjungtos, leidimų režimas Auto (arba – kurių nepavyko – kaip pakeisti per Edit). Pirmą kartą kiekvienai Code › Scheduled › **Run now**, patikrinti puslapyje „Logai“, tada įjungti (Enabled). Jei vis tiek paklausia leidimo – „Always allow“.
- Kas nepavyko ar praleista (jei kas).
