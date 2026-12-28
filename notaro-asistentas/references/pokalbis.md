# C. Darbas su užduotimis iš pokalbio

Žmogus rašo pokalbyje (rusiškai ar lietuviškai), pvz. „создай задачу для Петрайтиса“, „kas pradelsta?“, „perduok U-2026-0012 Onai“, „uždaryk U-2026-0007“.

## Kalba
- Atsakyk ta kalba, kuria parašyta **paskutinė žmogaus žinutė** (lietuviškai parašė – visas atsakymas lietuviškai; rusiškai – visas rusiškai). Viename atsakyme kalbų nemaišyk ir nevertėk to paties dalyko dviem kalbomis.
- Programos pavadinimus (puslapiai, skirtukai, mygtukai, būsenos, pvz. „Nustatymai“, „Nepaskirtos“, „Atidėta“) palik lietuviškai kabutėse „…“ – kaip jie matomi programoje, be vertimo skliausteliuose.
- Duomenys DB (istorija, pastabos, pranešimai) – visada lietuviškai, nepriklausomai nuo pokalbio kalbos.

## Skaitymas (galima iškart)
- Paieška: `db_query uzduotys` (filtrai `busena`, `atsakingas`, `kontaktas`), arba `db_list` ir filtruok pats. Rodyk trumpą lentelę: numeris, klientas, paslauga, atsakingas, būsena, terminas.
- Klientas: užduotys su tuo pačiu `kontaktas` arba vardu `siuntejas`.
- Pateik nuorodą į užduotį: `<programos nuoroda iš konfig.md>#u-2026-0012` (numeris mažosiomis).
- **Sąvokos – tokios pat kaip programoje** (kad atsakymas sutaptų su skirtukais „Pradelstos“, „Nepaskirtos“):
  - **atvira** – `busena` ne `atlikta`, ne `atsaukta` ir ne `atsisake_biuras`. Archyvuotos (žr. `nustatymai/bendri.archyvasPoDienu`) visada uždarytos, todėl į atviras nepatenka.
  - **pradelsta** – atvira, `terminas` netuščias ir **mažesnis už šiandienos datą** (Vilniaus laiku – laiko komandos 1 eilutė, SKILL.md 2 taisyklė). Be termino – nepradelsta. Šiandienos terminas – dar nepradelstas, net jei `terminoLaikas` jau praėjo (galima paminėti atskirai „šiandien terminas“). Praėjęs vizitas (`vizitoData`) pats savaime pradelsta nelaikomas.
  - **būsenų pavadinimai** – kaip schemoje („Būsenos“). `nauja` rodyk kaip „Nauja“ arba „Nepradėta rengti (ilgiau kaip 1 / 3 / 5 d.d.)“ pagal darbo dienas nuo `gavimoData`.
  - **nepaskirta** – atvira ir `atsakingas` tuščias. Lentelėje rodyk „Nepaskirta“, ne tuščią langelį.
- **Tvarka sąraše:** pradelstos ir kitos su terminu – pagal `terminas` (+`terminoLaikas`), seniausias pirmas; be termino – gale, pagal `gavimoData` (naujausios pirma). Daugiau nei 15 eilučių – rodyk 15 ir parašyk, kiek dar yra, bei nuorodą į programos skirtuką.

## Keitimai (pirma parodyk, ką keisi, ir gauk aiškų „taip“)
Prieš rašydamas parodyk: kuri užduotis, kas keičiasi (buvo → bus). Rašyk tik po patvirtinimo.

- **Pradinis sąrašas:** „paruošk pradinį sąrašą“ – vykdyk `pradinis.md` (B4). Iš kandidatų užduotis kuria žmonės programoje; pokalbyje jų nekurk, nebent žmogus aiškiai paprašo konkretaus kandidato – tada kaip „Nauja užduotis“ su `saltinis: "pradinis"` ir kandidato `sprendimas: "itraukta"`.
- **Nedarbo dienos:** „pasižymėk man atostogas nuo … iki …“ – Claude pokalbyje gali įrašyti tik į `nedarbo/{to žmogaus id}`, kurio vardu dirba (patikrink `db_whoami`); kitam žmogui – tik jei naudotojas yra Editor. Parodyk ir gauk patvirtinimą prieš rašant. Žmonėms siūlyk tai daryti patiems mygtuku „Mano nedarbo dienos“.
- **Nauja užduotis:** reikia bent kliento vardo ir ko prašo; kontaktą, paslaugą, terminą, atsakingą – paklausk, jei nežinai (neišgalvok). Numeris ir T3 – kaip `laisku-rusiavimas.md` („Jei bylos nėra – nauja užduotis“), tik `saltinis` = `skambutis` / `vizitas` / kaip pasakė žmogus, istorijoje „Sukurta per Claude pokalbį“. Prieš kuriant patikrink, ar nėra atviros to paties kontakto ar vardo užduoties – jei yra, paklausk, ar tai ne ta pati byla.
- **Perduoti:** `atsakingas` tik iš `nustatymai/bendri.atsakingi`; istorija „atsakingas: <buvo> → <bus> (per Claude pokalbį)“.
- **Būsena:** reikšmės kaip schemoje; kartu visada `busenaKada` = dabar ir `siuloma: null`. „Nepradėta rengti…“ įrašyti negalima (skaičiuojama). „Uždaryk“ = `atlikta` („Patvirtinta“). Atsisakymas – `atsaukta`, jei atsisakė klientas, `atsisake_biuras`, jei biuras (neaišku – paklausk), **būtina priežastis** (istorijoje „Pastaba: …“). Uždarant (`atlikta`/`atsaukta`/`atsisake_biuras`) – `uzbaigta` = dabar; grįžtant į atvirą – `uzbaigta` = `""`.
- **Terminas:** `YYYY-MM-DD` ir `HH:MM`; istorijoje „terminas: <buvo> → <bus>“.
- **Vizitas:** jei `nustatymai/bendri.kalendorius.ijungta` – vizito laiko pats nerašyk į užduotį; rodyk laisvus laikus (kaip `kalendorius.md`) ir patvirtinus įrašyk `vizitai/{VP-…}` prašymą (`busena: "laukia"`) + užduoties `vizitoData`, `vizitoLaikas`, `busena: "vizitas_suplanuotas"`, `busenaKada` = dabar, `busenaPriesVizita` = buvusi būsena, istoriją. Į Outlook jį perkels B5. Kalendorius išjungtas – rašyk `vizitoData`/`vizitoLaikas` ir `busena: "vizitas_suplanuotas"` (su `busenaKada`, `busenaPriesVizita`) tiesiai.
- **Perduodant ar skiriant** – įrašyk ir `pranesimai` naujam (ir ankstesniam) atsakingam, kaip programa.
- **Biblioteka:** galima ieškoti ir rodyti temas; naujas temas iš pokalbio kurk tik kaip `busena: "pasiulymas"` – tvirtina žmogus programoje.
- Visada: `db_get` → `db_write update` su `ifVersion`; `paskutinisVeiksmas` ir `atnaujinta` = dabar; istorijoje `kas` = `"Claude (<žmogaus vardas, jei žinai>)"`.
- Nustatymų (`nustatymai/*`), rolių ir logų iš pokalbio **nekeisk** – tam yra programos puslapis „Nustatymai“.
- Trinti užduočių negalima – siūlyk būseną „Atsisakė klientas“ arba „Atsisakė notaro biuras“ su priežastimi.
- Archyvuotų užduočių (žr. `nustatymai/bendri.archyvasPoDienu` schemoje) nekeisk – jei klientas kreipiasi vėl, siūlyk naują užduotį.
