# A. Programos (artefakto) kūrimas ir keitimas

## Kur kas yra
- Šaltinis: `assets/index.html` šio skillo aplanke – vienas failas, paprastas JavaScript be bibliotekų (Excel biblioteka SheetJS įkeliama tik paspaudus mygtuką).
- Artefaktas: slug – iš skillo failo `konfig.md`, nuoroda <programos nuoroda iš konfig.md>
- Artefaktas privatus savininkui; dalinasi tik savininkas pats (Share meniu). Pats nedalink ir nesiūlyk viešos nuorodos.

## Eiga keičiant
1. Perskaityk `guide` temas `pages` ir `design` (jei šioje sesijoje dar neskaitei) ir `references/duomenu-schema.md`.
2. Keisk vietinį `index.html` (Edit). Laikykis esamo stiliaus: žalia juosta `#00463c`, Inter Tight / Inter, lentelės su klase `stack`, `esc()` visoms reikšmėms iš DB (niekada neįdėk duomenų kaip HTML).
3. Patikrink sintaksę: ištrauk pagrindinį `<script>` į laikiną failą scratchpad aplanke ir paleisk `node --check` (tai vienintelė vieta, kur leidžiama Node – tik programuotojo kompiuteryje, ne tvarkaraščio užduotyse).
4. `get_artifact` → `version`; `publish_files` su `slug`, `base_version`, failu `index.html`. Pavadinimo ir ikonos nekeisk.
5. Jei pridedi naują galimybę (capability) – pirma `read_declaration`, tada `declare_capabilities` su **visa** deklaracija, tada publikuok kodą.
6. Atidaryk artefaktą vidinėje naršyklėje ir patikrink pakeistą puslapį (konsolė be klaidų).

## Dabartinė deklaracija
```json
{"db":{"rules":[{"path":"nustatymai","read":"view","write":"admin"},{"path":"busena","read":"view","write":"admin"},{"path":"profiliai","read":"view","write":"owner"},{"path":"profiliai/{self}","read":"view","write":"interact"},{"path":"nedarbo","read":"view","write":"admin"},{"path":"nedarbo/{self}","read":"view","write":"interact"},{"path":"pradinis","read":"view","write":"admin"},{"path":"kalendorius","read":"view","write":"admin"},{"path":"biblioteka","read":"view","write":"admin"}]},
 "user":{"scopes":["profile","email"]},
 "mcp":{"servers":[{"server":"Microsoft 365","tools":["sharepoint_folder_search","sharepoint_upload_file"]}]},
 "downloads":true,"sample":{},"ui":{"claims":"all"}}
```

## Teisės (kas ką gali)
- Savininkas ir „Editor“ (admin lygis) – viską, įskaitant `nustatymai`, `busena`. Notarui ir administratoriui duok „Editor“.
- „Contributor“ (interact) – užduotis, laiškus, logus, savo profilį. Visiems kitiems (padėjėjoms, sekretorėms, darbuotojams) duok „Contributor“.
- Programos rolės (`ROLES`: notaras / administratorius / padejeja „Notaro padėjėja“ / sekretore „Sekretorė“ / darbuotojas) – `nustatymai/roles`, keičiamos puslapyje „Nustatymai“. Vadovų teises (`vadovas()`) turi tik notaras ir administratorius, visi kiti – darbuotojo. Savininkas be įrašo = administratorius.
- Dar neprisijungę biuro žmonės – tame pačiame dokumente su raktu `laukia-<n>` (`laukiantys()`), lentelėje „Vartotojai ir rolės“ pažymėti „Dar neprisijungė“. Prisijungusį žmogų `atpazintas(id)` tik pasiūlo pagal el. paštą ar vardą; susieja administratorius mygtuku „Išsaugoti roles“.

## Puslapiai (hash maršrutai)
`#uzduotys`, `#u-2026-0001` (kortelė), `#nauja`, `#laiskai`, `#klientai`, `#klientas`, `#paieska`, `#ataskaita`, `#zurnalas`, `#logai`, `#nustatymai`, `#pradinis` (Pradinis sąrašas – mygtukas puslapyje Užduotys, tik vadovams), `#nustatymai` (mygtukas „⚙️ Nustatymai“ antraštėje, kairiau nuo vartotojo vardo; meniu juostoje jo nėra), `#nedarbo` (Mano nedarbo dienos – mygtukas antraštėje, mato visi; vadovai ten mato ir visų sąrašą), `#naujienos` (pranešimai – mygtukas antraštėje), `#kalendorius` (savaitės vizitai + Outlook užimtumas, mato visi), `#biblioteka` (atsakymų biblioteka, mato visi, keičia tik Editor). `#ataskaita`, `#zurnalas`, `#logai`, `#nustatymai`, `#pradinis` – tik notarui ir administratoriui.

Užduočių lentelės (`uzdLentele`, visur): rikiavimas paspaudus antraštes Nr. / Gauta / Terminas (numatyta – Gauta mažėjančia, įsimenama `localStorage` „notaro_rikiavimas“); kas gali keisti užduotį (`galiKeisti`), tam lentelėje atsakingas, būsena (be „Atsisakė klientas“ ir „Atsisakė notaro biuras“ – jos tik kortelėje, su priežastimi) ir terminas keičiami tiesiogiai – istorijoje „… (lentelėje)“, pranešimai kaip kortelėje.

Būsenos: raktai – `BUSENOS`, rodomas sąrašas – `VISOS_BUSENOS`; „Nepradėta rengti…“ skaičiuoja `rodomaBusena(u)`. `irasytiUzduoti` pati įrašo `busenaKada` ir išvalo `siuloma`, kai būsena pasikeičia. Blokas „Reikia jūsų atsakymo“ (`vReikiaAtsakymo`, sąrašo viršuje ir kortelėje): po vizito dienos klausia „Patvirtinta / Neatvyko“, rodo Claude pasiūlymus (`siuloma`).

Ataskaita (`#ataskaita`, tik vadovams): laikotarpis `S.f.aNuo`–`S.f.aIki` (Šiandien / Ši savaitė / Šis mėnuo / ‹ › / nuo–iki; numatyta – šis mėnuo). Naujos užduotys pagal paslaugą (6 savaitės arba 6 mėnesiai), būsenos pagal darbuotoją (dabar ir per laikotarpį), kiekvienos patvirtintos užduoties atlikimo laikas (nuo gavimo ir nuo paskyrimo), suvestinės pagal atsakingą ir paslaugą. Būsenų ir atsakingų keitimų datos skaičiuojamos funkcija `eiga(u)` iš `istorija` tekstų „būsena: X → Y“ ir „atsakingas: X → Y“ – todėl **šių formuluočių istorijoje nekeisk**; kitaip parašytas keitimas į ataskaitą „Per laikotarpį“ nepateks.

Paieška: mygtukas „Klausti DI“ – `sample` (modelTier quick) su puslapio įrankiais `ieskoti_uzduociu`, `uzduoties_informacija`, `ieskoti_laisku`, `biblioteka`; atsako tik pagal programos duomenis, be teisinių patarimų; ribos – žiūrovo Claude paskyros. Mygtukas paslepiamas, jei `sample` = null.

Vizitai: užduoties kortelėje blokas „Vizitas“ (kai Nustatymai › Kalendorius įjungtas) – laisvi laikai pagal darbo valandas, nedarbo dienas, `kalendorius/nuotrauka` ir kitų užduočių vizitus; pasirinkus rašomas `vizitai/{id}` prašymas.

## Ko dar nėra (kiti etapai)
Automatizacijos jungikliai (Claude užduotys įjungiamos Code skirtuke).
