# Duomenų schema (artefakto duomenų bazė)

Artefaktas: **Notaro asistentas**, slug – iš skillo failo `konfig.md`.
Įrankiai: `mcp__claude-artifacts__db_get`, `db_list`, `db_query`, `db_write` (visada su šiuo `slug`).

Bendros taisyklės:
- Kiekvienas `db_write` op dokumentui, kuris **jau yra**, turi `ifVersion` (versiją imk iš paskutinio `db_get`/`db_query`/`db_list`). Be jos arba jei dokumentas pasikeitė – visas kvietimas atmetamas: perskaityk iš naujo ir kartok.
- Naujam dokumentui `ifVersion` nerašyk. Jei toks jau yra – kvietimas atmetamas (taip saugomasi nuo dublikatų).
- Siųsk po vieną `db_write`; po kvietimo su daug op – palauk 2 s.
- Laikai – ISO UTC (`2026-12-18T13:05:00Z`). Datos – `YYYY-MM-DD` Vilniaus laiku. Dabartinį laiką sužinok laiko komanda (PowerShell): `Get-Date -Format o; (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')` – 1 eilutė yra Vilniaus laikas (datoms), 2 eilutė – UTC (ISO laukams; perrašyk tiksliai, pats valandų neskaičiuok). Logo id `<YYYYMMDDHHMMSS>` – iš tos pačios UTC eilutės. Nieko neišgalvok.
- Dokumento id leidžiami simboliai: raidės, skaitmenys ir `_ - . ~ : @ +`. Kitus pakeisk `_`, ilgis ≤ 190.
- Viso DB ≤ 25 000 dokumentų – todėl istorija laikoma užduoties viduje, o logai trinami po 90 d.

## `uzduotys/{numeris}` – užduotis
Dokumento id = numeris, pvz. `U-2026-0007` (metai + 4 skaitmenys, iš eilės per metus).

| Laukas | Reikšmė |
|---|---|
| `numeris` | tas pats kaip id |
| `busena` | viena iš raktų lentelėje „Būsenos“ (žemiau) |
| `busenaKada` | ISO laikas, nuo kada galioja būsena: žmogaus pakeitimas – tas momentas; Claude pakeitimas – **laiško** laikas. Senose užduotyse gali nebūti |
| `busenaPriesVizita` | būsena prieš suplanuojant vizitą (programa į ją grįžta, kai vizitas atšaukiamas) arba `""` |
| `siuloma` | Claude pasiūlymas, kurį tvirtina žmogus: `{busena, priezastis, kada}` arba `null`. Programa rodo „Reikia jūsų atsakymo“ su mygtukais |
| `atsakingas` | vardas iš `nustatymai/bendri.atsakingi` arba `""` (nepaskirta) |
| `siuntejas` | klientas su kontaktu: `Jonas Petraitis (jonas@x.lt)` arba tik kontaktas |
| `kontaktas` | el. paštas mažosiomis arba telefonas |
| `laiskoTema` | pirmo laiško tema arba ranka įvesta tema |
| `klausimas` | ko prašo (1–3 sakiniai; be jautrių duomenų) |
| `paslauga` | viena iš `nustatymai/bendri.paslaugos` (jei sąrašo nėra – žr. žemiau) |
| `saltinis` | `el_laiskas` · `skambutis` · `vizitas` · `praleistas_skambutis` · `svetaine` · `pradinis` |
| `gavimoData`, `gavimoLaikas` | `YYYY-MM-DD`, `HH:MM` (Vilniaus laiku) |
| `terminas`, `terminoLaikas` | `YYYY-MM-DD` / `HH:MM` arba `""` |
| `vizitoData`, `vizitoLaikas` | `YYYY-MM-DD` / `HH:MM` arba `""` |
| `sukurta`, `atnaujinta`, `paskutinisVeiksmas` | ISO laikas |
| `uzbaigta` | ISO laikas, kai užduotis tapo uždaryta (`atlikta`/`atsaukta`/`atsisake_biuras`), kitaip `""` |
| `pokalbioId` | pirmo laiško gijos šaknis arba `""` |
| `laiskoId` | pirmo laiško dokumento id `laiskai/…` arba `""` |
| `ankstesne` | ankstesnės užbaigtos to paties kliento užduoties numeris arba `""` |
| `galimasDublikatas` | `true`, jei yra kita atvira užduotis tuo pačiu kliento vardu, bet kitu kontaktu |
| `raktazodziai` | paieškos žodžiai (masyvas) |
| `istorija` | masyvas `{kada, kas, tekstas, atsakymas?}` – **visada pridėk gale, nieko netrink**, daugiausia 300 įrašų |

Numatytosios paslaugos (biuro sąrašas nuo 2026-12-28; pavadinimus rašyk **tiksliai** taip):

| Paslauga | Kada rinktis |
|---|---|
| NT pardavimas | nekilnojamojo turto (buto, namo, sklypo, garažo, patalpų) pirkimas–pardavimas |
| NT kitas sandoris | kitas sandoris dėl nekilnojamojo turto: nuoma, mainai, panauda, preliminarioji sutartis |
| Turto padalijimas | bendro turto padalijimas (ne vedybų sutartis ir ne skyrybos) |
| Hipoteka/įkeitimas | hipotekos ar įkeitimo sudarymas |
| Hipotekos kiti prašymai | jau esamos hipotekos ar įkeitimo išregistravimas, pakeitimas, kiti prašymai |
| NT Dovanojimas | nekilnojamojo turto dovanojimas |
| Dovanojimas kitas | kito turto dovanojimas: pinigai, automobilis, akcijos |
| Skyrybos | santuokos nutraukimas |
| Vedybų sutartis | vedybų sutarties sudarymas |
| Testamentas | testamento sudarymas, pakeitimas, panaikinimas |
| Palikimo priėmimas/atsisakymas | kaip pradėti paveldėjimą, priimti palikimą ar jo atsisakyti |
| Paveldėjimo/Nuosavybės liudijimas | paveldėjimo teisės ar nuosavybės teisės liudijimo išdavimas |
| Paveldėjime kitas veiksmas | kitas veiksmas paveldėjimo byloje |
| Įgaliojimas | įgaliojimo išdavimas ar panaikinimas |
| Vekselis | vekselis |
| Vykdomasis įrašas | vykdomojo įrašo atlikimas |
| Nuorašas/parašas | dokumento kopijos (nuorašo) ar parašo tikrumo liudijimas |
| Konsultacija (notaras) | klientas **tiesiogiai prašo** pokalbio ar konsultacijos su notaru, o konkretaus veiksmo nenurodo |
| Konsultacija (padėjėjas) | klientas prašo konsultacijos, konkretaus veiksmo nenurodo ir notaro atskirai neprašo (**numatyta konsultacijoms**) |
| Pakvitavimas/Liudijimas | pakvitavimas apie gautus pinigus, kitas faktų liudijimas |
| Pakeitimai sutarčių | jau sudarytos sutarties pakeitimas, papildymas, nutraukimas |
| Sutikimas | sutikimas (pvz. sutuoktinio, vaiko išvykimui) |
| Kitas veiksmas | neaišku arba netinka joks kitas tipas |

Rinkis pagal veiksmą, kurio klientas nori, o ne pagal klausimo formą: „kokių dokumentų reikia testamentui?“ – `Testamentas`, ne konsultacija. Jei prašoma kelių paslaugų – pagrindinė, kitas paminėk `klausimas`. **Nekonkrečios paslaugos** (pagal jas bylos nesujungiamos): `Kitas veiksmas`, `Konsultacija (notaras)`, `Konsultacija (padėjėjas)`.

### Būsenos (biuro sąrašas nuo 2026-12-28)
DB saugomas **raktas**, žmonėms ir istorijoje rašomas **pavadinimas**.

| Raktas | Pavadinimas | Kada atsiranda |
|---|---|---|
| `nauja` | Nauja | užduotis sukurta |
| `vykdoma` | Pradėta rengti darbuotojo | darbuotojas pasiėmė, įrašė pastabą, atsakė klientui arba paspaudė „Pradėti rengti“ |
| `atideta` | Atidėta | klientas prašo atidėti be naujos datos (jei vizitas dar bus – Claude tik siūlo, nes vizitą reikia nuimti programoje); klientas neatvyko |
| `atsaukta` | Atsisakė klientas | **uždaryta**; Claude tik siūlo, tvirtina žmogus |
| `atsisake_biuras` | Atsisakė notaro biuras | **uždaryta**; Claude tik siūlo, tvirtina žmogus |
| `laukiama_kliento` | Laukiama dokumentų iš kliento | biuras laiške paprašė dokumentų ar duomenų |
| `parengta` | Parengta pasirašymui | biuras laiške parašė, kad dokumentai parengti, arba paspaustas mygtukas |
| `vizitas_suplanuotas` | Paskirtas vizitas | programoje parinktas vizito laikas |
| `atlikta` | Patvirtinta | **uždaryta**; po vizito dienos žmogus paspaudžia „Patvirtinta“ |

**„Nepradėta rengti (ilgiau kaip 1 / 3 / 5 d.d.)“** – ne atskiras raktas ir į DB **nerašoma**. Tai `busena` = `nauja`, kai nuo `gavimoData` praėjo **daugiau kaip** 1 / 3 / 5 darbo dienos (gavimo diena neskaičiuojama, šiandiena skaičiuojama; be savaitgalių, Lietuvos švenčių ir `nustatymai/bendri.nedarbo`). Pvz. gauta antradienį: ketvirtadienį jau 2 d. d. → „ilgiau kaip 1 d.d.“. Rašydamas žmogui (pokalbis, ataskaita) naudok šį pavadinimą vietoj „Nauja“.

Uždaryta užduotis = `busena` yra `atlikta`, `atsaukta` arba `atsisake_biuras`. Atvira užduotis = visos kitos.
Keisdamas `busena` visada kartu keisk `busenaKada` ir įrašyk `siuloma: null`; istorijoje „būsena: <buvęs pavadinimas> → <naujas pavadinimas> (<priežastis>)“.

## `laiskai/{id}` – apdorotas laiškas
Id = `Message-ID` be `<>`, netinkami simboliai → `_` (žr. aukščiau).

`messageId` (originalas be `<>`), `pokalbioId`, `gauta` (ISO), `siuntejoVardas`, `siuntejoAdresas` (mažosiomis), `klientoVardas` (arba `""`), `tema`, `tekstas` (≤ 3000 simb.), `kategorija` (`atsakyta` · `papildyti` · `darbuotojams` · `praleista`), `temaKodas` (`T02` arba `""`), `santrauka` (1 sakinys), `raktazodziai` (masyvas), `paslauga`, `terminas`, `vizitasAtsauktas` (bool), `dialogoSantrauka`, `minimiLaikai` (`[{data, laikas, aprasymas}]`), `juodrascioTekstas` (arba `""`), `juodrascioNuoroda` (https nuoroda arba `""`), `pagrindimas`, `uzduotis` (numeris arba `""`), `apdorota` (ISO).

## `issiusti/{id}` – jau apdoroti išsiųsti atsakymai
Id kaip laiškų. Laukai: `kada` (ISO), `gavejai`, `tema`, `uzduotis` (numeris arba `""`). Tik tam, kad to paties laiško nekeltum du kartus. Senesnius nei 90 d. trina rytinė užduotis.

## `nustatymai/bendri` (rašo tik savininkas / Redaktorius)
`atsakingi` (registro vardai), `paslaugos`, `nedarbo` (papildomos nedarbo dienos), `onedrive` (`{driveId, itemId, name, webUrl}`), `kalendorius` (`{ijungta, savininkas, nuo, iki, trukme, savaitgaliai}` – žr. kalendorius.md). `archyvasPoDienu` (skaičius 7–3650 arba `null`): uždaryta užduotis (`atlikta`/`atsaukta`/`atsisake_biuras`), kurios `uzbaigta` senesnė nei tiek dienų, laikoma **archyvuota** – programoje rodoma tik skirtuke „Archyvas“ ir tik peržiūrai. Laukas `archyvuota` nesaugomas – skaičiuojama.

## `nustatymai/roles`
`vartotojai`: `{ <vartotojo id>: {role: "notaras"|"administratorius"|"padejeja"|"sekretore"|"darbuotojas", registroVardas: "<vardas iš atsakingi>", elPastas?: "<el. paštas, jei įrašė administratorius>"} }`.
- `padejeja` = „Notaro padėjėja“, `sekretore` = „Sekretorė“: teisės ir taisyklės tokios pat kaip `darbuotojas`, skiriasi tik rodomas pavadinimas. Vadovai – tik `notaras` ir `administratorius`.
- Id **`laukia-<n>`** – biuro žmogus, kuris programos dar neatidarė (įrašo įdiegimas, D režimas). Jo `role`, `registroVardas` ir `elPastas` naudok kaip visų kitų (laiškams apie paskyrimus, priminimams, ataskaitai, kalendoriui). `registroVardas: ""` – žinoma tik rolė: praleisk. **`pranesimai` (Naujienos) tokiam id nerašyk** – jų niekas neperskaitytų. Kai žmogus prisijungia ir administratorius išsaugo roles, programa įrašą perkelia į tikrą vartotojo id. Claude šių įrašų (išskyrus įdiegimą) nekeičia.

## `profiliai/{vartotojo id}`
`vardas`, `elPastas`, `pirmas`. Kiekvienas žmogus įrašo save pats, kai atidaro programą.
Darbuotojo el. paštas: rask `roles.vartotojai` įrašą su `registroVardas` = atsakingas → jo `elPastas` (įrašė administratorius, svarbesnis); jei jo nėra – `profiliai/{id}.elPastas`.

## `busena/{rusiavimas|paskyrimai|kalendorius|rytine|priminimai}` (rašo Claude)
`paskutinis` (ISO), `rezultatas`, `klaidos` (arba `null`), `ijungta` (`true`). Papildomai:
- `busena/paskyrimai.zinoma` – `{ "<numeris>": "<atsakingas>" }` (žinomi paskyrimai);
- `busena/rytine.ataskaita` – rytinės ataskaitos tekstas;
- `busena/priminimai.data` – kurios dienos vizitams paruošti priminimai.

## `logai/{auto id}` – techniniai logai
Visi: `tipas`, `kada` (ISO), `kas` (Claude rašo `"claude"`), `vardas` (`"Claude"`).
- `claude_uzduotis`: `uzduotis` (`rusiavimas`|`paskyrimai`|`kalendorius`|`rytine`|`priminimai`|`pradinis`), `rezultatas`, `laisku` (skaičius), `klaidos`.
- `issiustas_laiskas`: `gavejas`, `tema`, `uzduotis_nr`, `kaip` (`siusta`|`juodrastis`).
- `klaida`: `kur`, `zinute` (rašo programa).
- `prisijungimas`: `role` (rašo programa).
- `veiksmas`: `tekstas` (nustatymų pakeitimai; rašo programa).

Naujo logo id: `c-<YYYYMMDDHHMMSS>-<3 atsitiktiniai skaitmenys>`.

## `nedarbo/{vartotojo id}`
Kiekvieno žmogaus nedarbo dienos (atostogos, laisva diena, liga). Žmogus pats jas pasižymi puslapyje „Mano nedarbo dienos“ (`#nedarbo`). Laukai: `vardas`, `atnaujinta`, `dienos: [{id, nuo: "YYYY-MM-DD", iki: "YYYY-MM-DD" (imtinai), priezastis, irase}]`.
Kam priklauso: `nedarbo/{id}` → `nustatymai/roles.vartotojai[id].registroVardas`. Žmogus **nedirba** dieną D, jei yra įrašas su `nuo <= D <= iki`.
Rašyti gali tik pats žmogus (savo dokumentą) ir Editor lygio vartotojai. Claude užduotys šios kolekcijos nekeičia.

## `pradinis/{raktas}` ir `busena/pradinis`
Pradinio sąrašo kandidatai (B4, `pradinis.md`): `klientas, kontaktas, paslauga, tema, klausimas, kodelAtvira, paskutinisLaiskas, paskutinisRase, terminas, laiskoId, pokalbioId, prasymoId, sprendimas` (`""` | `itraukta` | `atmesta`), `kas`, `kada`, `uzduotis` (sukurtos užduoties numeris). Sprendimus įrašo programa. Iš kandidato sukurtos užduoties `saltinis` = `"pradinis"`. Kandidato `laiskoId` = paskutinio **kliento** laiško Message-ID (sutvarkytas kaip `laiskai` id), programa jį perkelia į užduotį.
`busena/pradinis`: `{prasymoId, savaites, prasyta, kas, busena: laukiama|vykdoma|paruosta|klaida|"", pradeta, sugeneruota, kiek, perziureta, zinute}`.

## `kalendorius/nuotrauka` (rašo Claude, B5)
`{sukurta, nuo, iki, ivykiai: [{id, pradzia, pabaiga, tema, uzduotis}], uzimtumas: {"<el. paštas>": [{pradzia, pabaiga, ivykioId}]}, klaidos}`. Laikai Vilniaus `YYYY-MM-DDTHH:MM`. Programa iš jo skaičiuoja laisvus laikus; senesnė nei 3 val. – rodomas įspėjimas.

## `vizitai/{id}` – vizitų prašymai Outlook kalendoriui
Id `VP-<numeris>-<laikas36>`. Rašo programa (žmogus pasirinko laiką), vykdo Claude (B5).
`uzduotis, tipas (sukurti|perkelti|atsaukti), data, laikas, trukme, ivykioId, klientas, kontaktas, paslauga, atsakingas, darbuotojoEl, notaras, busena (laukia|suplanuota|nepavyko|atsaukta|pakeista), priezastis, kas, sukurta, ivykdyta`. `pakeista` = žmogus spėjo pasirinkti kitą laiką – nevykdyk.
Užduotyje: `vizitoData`, `vizitoLaikas` (nustato programa), `kalendoriausIvykioId` (nustato Claude).

## `pranesimai/{auto id}` – pranešimai programoje („Naujienos“)
`{kam: <vartotojo id>, tekstas, uzduotis, nuoroda?, kada, kas, perskaityta, perskaityta_kada}`. `nuoroda` – programos puslapis be „#“ (pvz. `ataskaita`), rodomas kaip „Atidaryti“, kai `uzduotis` tuščia. Programa rašo, kai žmogus paskiria / perduoda užduotį (naujam ir ankstesniam atsakingam, ne sau). Claude rašo T3 ir kitiems automatiniams paskyrimams, būsenos pasiūlymams (B1, laukas `siuloma`), popietės priminimams (B6: „Rytoj … jūsų klientai“), rytinei ataskaitai vadovams (B3: „Rytinė ataskaita …“, id `p-<YYYYMMDD>-rytine-<id>`) bei nepavykusiems vizitams. Senesnius nei 90 d. trina rytinė užduotis.

## `biblioteka/{kodas}` – atsakymų biblioteka
`{kodas (T01…), pavadinimas, raktazodziai, atsakymas, papildyti, nuoroda, patvirtino, data, busena (patvirtinta|juodrastis|pasiulymas), siule, pagrindimas, atnaujinta, kas}`. Rašo tik Redaktorius (admin) ir Claude. **Claude naudoja tik temas su netuščiu `patvirtino` ir `busena` ≠ `pasiulymas`.** Claude kuria tik pasiūlymus (`biblioteka/P-<YYYYMMDD>-<n>`, `busena: "pasiulymas"`); patvirtinus programa perkelia juos į naują `T..` kodą. Naudojimas skaičiuojamas pagal `laiskai.temaKodas`.

## `skaitikliai/uzduotys`
Tik programos „spyna“ numeriui parinkti. Claude jo neliečia.
