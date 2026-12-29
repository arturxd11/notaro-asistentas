# Notaro asistentas – Claude skilas su įdiegimu

Viename skile: programa „Notaro asistentas“ (Claude artefaktas su duomenų baze), pašto prijungimas (IMAP) ir 4 Claude užduotys (laiškų rūšiavimas, paskyrimai, rytinė ataskaita, popietės priminimai). Įdiegus kiekviena sistema turi **savo** programą ir savo duomenis.

## Ko reikia
- Windows kompiuteris su **Claude programa** (desktop) ir organizacijos Claude paskyra.
- Biuro pašto dėžutė su IMAP (adresas ir slaptažodis).
- Git ir **Git LFS** (`pasto_serveris.zip` saugomas per LFS). Jei jų nėra, diegiant pagal nuorodą Claude pasiūlys įdiegti.
- Jei saugykla uždara – GitHub paskyra, kuriai suteikta prieiga prie šios saugyklos.

## Įdiegimas pagal nuorodą (paprasčiausia)
Atidarykite Claude › skirtukas **Code** › naujas pokalbis ir parašykite:

> Įdiek programą pagal šios saugyklos README: https://github.com/arturxd11/notaro-asistentas

Claude pats atsisiųs saugyklą, nukopijuos skilą ir pradės įdiegimą. Jums reikės: prisijungti prie GitHub (jei atsidarys langas), atsakyti į du klausimus apie biuro žmones (ar įrašyti žinomus vardus ir ar žinote trūkstamus vardus bei el. paštus), įjungti režimą **Auto**, kai Claude paprašys, ir pačiam įvesti pašto slaptažodį (žr. rankinio įdiegimo 4–5 punktus).

## Instrukcija Claude (kai žmogus prašo įdiegti pagal šią saugyklą)
Kalbėk žmogaus kalba. Komandas vykdyk PowerShell po vieną, iš eilės. Jei komanda nepavyko – sustok ir pasakyk, kas neveikia. Slaptažodžių ir prisijungimo kodų neprašyk ir neįvedinėk.

1. **Git ir Git LFS.** Patikrink:
   ```powershell
   git --version
   git lfs version
   ```
   Jei kurio nors nėra – paklausk žmogaus, ar galima įdiegti Git for Windows (Git LFS yra kartu). Tik gavęs sutikimą:
   ```powershell
   winget install --id Git.Git -e --source winget
   ```
   Jei po įdiegimo `git` vis tiek nerandamas – paprašyk žmogaus uždaryti ir vėl atidaryti Claude ir pakartoti prašymą.
2. **Atsisiųsk saugyklą** (jei ją jau atsisiuntei į kitą aplanką – šį punktą praleisk ir toliau naudok savo aplanko kelią):
   ```powershell
   git lfs install
   git clone https://github.com/arturxd11/notaro-asistentas.git "$env:USERPROFILE\notaro-asistentas-git"
   ```
   - Jei atsidaro GitHub prisijungimo langas – prisijungia žmogus.
   - „Repository not found“ arba 404 – saugykla uždara, o paskyra neturi prieigos: paprašyk žmogaus gauti prieigą iš saugyklos savininko.
   - Jei toks aplankas jau yra – jo netrink; atnaujink: `git -C "$env:USERPROFILE\notaro-asistentas-git" pull`.
3. **Patikrink pašto archyvą** – turi būti daugiau nei 1 MB (apie 77 MB):
   ```powershell
   (Get-Item "$env:USERPROFILE\notaro-asistentas-git\notaro-asistentas\assets\pasto_prijungimas\pasto_serveris.zip").Length
   ```
   Jei mažiau – atsisiųsta tik LFS nuoroda: `git -C "$env:USERPROFILE\notaro-asistentas-git" lfs pull` ir patikrink dar kartą.
4. **Patikrink, ar skilas jau yra:**
   ```powershell
   Test-Path "$env:USERPROFILE\.claude\skills\notaro-asistentas"
   ```
   - `False` – eik toliau.
   - `True` – nieko nekopijuok. Perskaityk ten esantį `konfig.md`. Jei `slug` užpildytas, programa jau įdiegta: pasakyk tai ir paklausk, ar atnaujinti skilą (žr. „Atnaujinimas“). Jei `slug` tuščias arba failo nėra – paklausk, ar galima perrašyti aplanko failus.
5. **Nukopijuok skilą:**
   ```powershell
   robocopy "$env:USERPROFILE\notaro-asistentas-git\notaro-asistentas" "$env:USERPROFILE\.claude\skills\notaro-asistentas" /E /NFL /NDL
   ```
   `robocopy` kodai 0–7 reiškia, kad pavyko (1 = failai nukopijuoti); 8 ir daugiau – klaida.
6. **Tęsk įdiegimą.** Perskaityk `%USERPROFILE%\.claude\skills\notaro-asistentas\SKILL.md` ir `references\diegimas.md` (nukopijuotus, ne saugyklos) ir vykdyk režimą D nuo 1 žingsnio. Claude iš naujo paleisti nereikia.

## Įdiegimas rankiniu būdu
1. Atsisiųskite saugyklą:
   ```powershell
   git lfs install
   git clone <saugyklos adresas> notaro-asistentas-git
   ```
2. Nukopijuokite aplanką `notaro-asistentas` į Claude skilų aplanką:
   ```powershell
   Copy-Item -Recurse -Force .\notaro-asistentas-git\notaro-asistentas "$env:USERPROFILE\.claude\skills\"
   ```
3. Atidarykite Claude › skirtukas **Code** › naujas pokalbis ir parašykite:
   **`Notaro asistentas: įdiek programą`**
4. Claude sukurs jūsų programą, užpildys pradinius duomenis, paklaus, ar įrašyti biuro žmones į registrą (kurių vardo nežinote – bus įrašyta tik rolė), paprašys pokalbyje įjungti leidimų režimą **Auto** ir sukurs 4 užduotis (išjungtas, Auto režimu), tada paprašys prijungti paštą: uždaryti Claude, paleisti `Paleisti.bat`, įvesti paskyrą **`biuras`**, adresą ir slaptažodį (slaptažodį įvedate tik jūs).
5. Vėl atidarykite Claude › Code: **`Notaro asistentas: tęsk įdiegimą`**. Claude patikrins paštą ir parašys, ką daryti toliau (bendrinimas, nustatymai, užduočių įjungimas).

## Kas yra viduje
| Kelias | Kas tai |
|---|---|
| `notaro-asistentas/SKILL.md` | skilo pradžia, režimai A–D |
| `notaro-asistentas/konfig.md` | jūsų programos slug ir nuoroda (užpildo įdiegimas) |
| `notaro-asistentas/references/` | režimų instrukcijos (`diegimas.md` – įdiegimas) |
| `notaro-asistentas/assets/index.html` | programos (artefakto) puslapis |
| `notaro-asistentas/assets/deklaracija.json` | programos galimybės (duomenų bazė, teisės) |
| `notaro-asistentas/assets/biblioteka.json` | atsakymų bibliotekos temos T01–T10 (be atsakymų) |
| `notaro-asistentas/assets/biuro_zmones.json` | biuro žmonės: rolės, vardai, el. paštai (įrašomi diegiant, tik žmogui patvirtinus) |
| `notaro-asistentas/assets/uzduotys/` | 4 Claude užduočių tekstai ir tvarkaraščiai |
| `notaro-asistentas/assets/pasto_prijungimas/` | pašto prijungimo langas + pašto serveris (zip) |

## Atnaujinimas
Komandas vykdykite aplanke, kuriame yra `notaro-asistentas-git` (diegiant pagal nuorodą – `%USERPROFILE%`): `git -C .\notaro-asistentas-git pull`, tada vėl nukopijuokite aplanką, **bet neperrašykite savo `konfig.md`** (jame jūsų programos adresas):
```powershell
robocopy .\notaro-asistentas-git\notaro-asistentas "$env:USERPROFILE\.claude\skills\notaro-asistentas" /E /XF konfig.md
```
Pakeistą programos puslapį į savo artefaktą įkelia Claude: „Notaro asistentas: atnaujink programą iš assets/index.html“.


# Outlook kalendorius: spalvos ir bendrinimas

Šis vadovas padės:

1. nuspalvinti vizitus skirtingomis spalvomis;
2. leisti kolegoms matyti jūsų kalendorių.

Darykite po vieną žingsnį. Mygtukų pavadinimai parašyti dviem kalbomis: **angliškai** (lietuviškai). Jūsų Outlook lietuviškas pavadinimas gali šiek tiek skirtis.

---

## Ką reiškia žodžiai

| Žodis | Ką reiškia |
|---|---|
| Įvykis | Vienas įrašas kalendoriuje, pavyzdžiui, vizitas |
| Tema | Įvykio pavadinimas |
| Taisyklė | Nurodymas programai: „jei temoje yra šis žodis, nudažyk šia spalva“ |
| Kategorija | Spalvota žymė, kurią uždedate patys |
| Bendrinti | Leisti kitam žmogui matyti jūsų kalendorių |

---

## 1. Kurį Outlook turite?

Yra du Outlook: **klasikinis** ir **naujas**. Mygtukai juose skiriasi.

1. Atidarykite Outlook.
2. Atidarykite kalendorių.
3. Viršuje paspauskite **View** (Peržiūrėti).
4. Pažiūrėkite, kokį mygtuką matote:
   - **View Settings** (Rodinio parametrai) – turite **klasikinį** Outlook;
   - **Calendar settings** (Kalendoriaus parametrai) – turite **naują** Outlook.

| Ką norite padaryti | Klasikinis Outlook | Naujas Outlook |
|---|---|---|
| Spalvos | 2 dalis | 3 dalis |
| Bendrinimas | 5 dalis | 4 dalis |

---

## 2. Spalvos klasikiniame Outlook

Čia Outlook vizitus nudažo **pats**. Jums reikia tik vieną kartą sukurti taisykles.

### Kaip tai veikia

Programa „Notaro asistentas“ vizito temos pradžioje parašo paslaugą. Pavyzdžiui:

> [Testamentas] U-2026-0021 Vardenis Pavardenis

Outlook randa žodį „Testamentas“ ir nudažo vizitą.

### Sukurkite pirmą taisyklę

1. Atidarykite **Calendar** (Kalendorius).
2. Viršuje paspauskite **View** (Peržiūrėti).
3. Paspauskite **View Settings** (Rodinio parametrai).
4. Paspauskite **Conditional Formatting** (Sąlyginis formatavimas).
5. Paspauskite **Add** (Įtraukti).
6. Laukelyje **Name** parašykite pavadinimą: `Paveldėjimas`.
7. Laukelyje **Color** (Spalva) pasirinkite spalvą.
8. Paspauskite **Condition** (Sąlyga). Atsidarys naujas langas.
9. Laukelyje **Search for the word(s)** parašykite: `Testamentas`.
10. Žemiau, laukelyje **In**, turi būti **subject field only**. Tai reiškia „ieškoti tik temoje“.
11. Spauskite **OK** (Gerai), kol užsidarys visi langai.

### Patikrinkite

1. Kalendoriuje sukurkite bandomąjį įvykį.
2. Temoje parašykite: `[Testamentas] bandymas`.
3. Išsaugokite.
4. Ar įvykis nusidažė? Jei taip, viskas veikia. Bandomąjį įvykį ištrinkite.

### Sukurkite kitas taisykles

Paslaugų yra daug, todėl patogiau daryti vieną spalvą **grupei**. Kiekvienai grupei sukurkite atskirą taisyklę. Žodžius rašykite per kablelį.

| Grupė | Spalva (pavyzdys) | Ką rašyti į „Search for the word(s)“ |
|---|---|---|
| Paveldėjimas | Violetinė | `[Testamentas], [Palikimo], [Paveldėjim]` |
| Šeima | Rožinė | `[Skyrybos], [Vedybų sutartis], [Turto padalijimas]` |
| Turtas | Mėlyna | `[NT pardavimas], [NT kitas], [Dovanojimas], [Hipotek]` |
| Įgaliojimai | Žalia | `[Įgaliojimas], [Sutikimas]` |
| Konsultacijos | Geltona | `[Konsultacija]` |
| Kiti dokumentai | Oranžinė | `[Vekselis], [Vykdomasis], [Nuorašas], [Pakvitavimas], [Pakeitimai sutarčių]` |

Kai kurie žodžiai parašyti ne iki galo, pavyzdžiui, `Paveldėjim`. Taip ir turi būti: tada tinka ir „Paveldėjimo“, ir „Paveldėjime“.

Paslaugos „Kitas veiksmas“ lentelėje nėra. Tokie vizitai liks įprastos spalvos.

> **Dėmesio.** Nerašykite vien `NT`. Šios raidės yra ir varduose, pavyzdžiui, „A**nt**anas“. Tada nusidažys ne tie vizitai.

### Kaip pakeisti arba ištrinti taisyklę

1. Vėl atidarykite **View → View Settings → Conditional Formatting**.
2. Paspauskite ant taisyklės.
3. Pakeiskite spalvą arba žodžius. Jei taisyklės nebereikia, paspauskite **Delete** (Naikinti).
4. Spauskite **OK** (Gerai).

---

## 3. Spalvos naujame Outlook

Naujame Outlook automatinių spalvų gali dar nebūti. „Microsoft“ šią funkciją planavo pridėti 2026 metais.

**Pirmiausia pažiūrėkite, ar ji jau yra:** atidarykite **Settings** (Parametrai) → **Calendar** (Kalendorius) ir ieškokite **Conditional formatting** (Sąlyginis formatavimas).

Jei jos nėra, spalvą uždėkite patys:

1. Atidarykite **Calendar** (Kalendorius).
2. Ant vizito paspauskite **dešinį** pelės mygtuką.
3. Pasirinkite **Categorize** (Skirstyti pagal kategorijas).
4. Pasirinkite spalvą.

Taip reikia padaryti kiekvienam vizitui. Claude spalvotų kategorijų uždėti negali.

### Kaip pervadinti spalvą

1. Atidarykite **Settings** (Parametrai) → **Accounts** (Paskyros) → **Categories** (Kategorijos).
2. Prie spalvos paspauskite pieštuką.
3. Parašykite naują pavadinimą, pavyzdžiui, `Paveldėjimas`.
4. Išsaugokite.

---

## 4. Bendrinimas naujame Outlook ir naršyklėje

1. Atidarykite **Calendar** (Kalendorius).
2. Viršuje pasirinkite **Home** (Pagrindinis).
3. Paspauskite **Share calendar** (Bendrinti kalendorių).
4. Jei turite kelis kalendorius, pasirinkite reikiamą.
5. Parašykite kolegos vardą arba el. pašto adresą.
6. Šalia vardo pasirinkite, ką kolega galės matyti (žr. 6 dalį).
7. Paspauskite **Share** (Bendrinti).

Kolega gaus laišką su kvietimu.

### Kaip nutraukti bendrinimą

1. Vėl paspauskite **Share calendar** (Bendrinti kalendorių).
2. Raskite kolegos vardą.
3. Paspauskite šiukšliadėžę – **Remove** (Šalinti).

---

## 5. Bendrinimas klasikiniame Outlook

1. Atidarykite **Calendar** (Kalendorius).
2. Viršuje pasirinkite **Home** (Pagrindinis).
3. Paspauskite **Share Calendar** (Bendrinti kalendorių).
4. Pasirinkite savo kalendorių. Atsidarys langas.
5. Paspauskite **Add** (Pridėti).
6. Pasirinkite kolegą arba parašykite jo el. pašto adresą. Paspauskite **OK** (Gerai).
7. Paspauskite ant kolegos vardo ir pasirinkite, ką jis galės matyti (žr. 6 dalį).
8. Paspauskite **OK** (Gerai).

Kolega gaus laišką. Laiške jis turi paspausti **Accept** (Priimti).

### Kaip nutraukti bendrinimą

1. Atidarykite **Calendar** (Kalendorius).
2. Viršuje pasirinkite **Folder** (Aplankas).
3. Paspauskite **Calendar Properties** (Kalendoriaus ypatybės).
4. Atidarykite **Permissions** (Teisės).
5. Paspauskite ant kolegos vardo.
6. Paspauskite **Remove** (Pašalinti), tada **OK** (Gerai).

---

## 6. Ką leisti matyti?

| Pasirinkimas | Ką mato kolega |
|---|---|
| **Can view when I'm busy** (Gali peržiūrėti, kai esu užsiėmęs) | Tik kada esate užsiėmę |
| **Can view titles and locations** (Gali peržiūrėti antraštes ir vietas) | Laiką, temą ir vietą |
| **Can view all details** (Gali peržiūrėti visą informaciją) | Viską, bet pakeisti negali |
| **Can edit** (Gali redaguoti) | Viską ir gali keisti įvykius |

**Kaip pasirinkti:**

- Kolegai reikia žinoti tik laisvą laiką → pirmas pasirinkimas.
- Kolega dirba su šiais klientais → antras arba trečias pasirinkimas.
- **Can edit** (Gali redaguoti) geriau neduoti. Kodėl, parašyta 7 dalyje.

---

## 7. Svarbu žinoti

- **Klientų duomenys.** Temoje yra kliento vardas, o aprašyme – jo kontaktai. Rodykite juos tik tiems, kam tikrai reikia.
- **Vizitus keiskite programoje, ne Outlook.** Jei vizitą perkelsite tiesiai Outlook kalendoriuje, programoje „Notaro asistentas“ liks sena data.
- **Žmonės iš kitos įmonės.** Jiems negalima duoti teisės keisti jūsų kalendoriaus. Peržiūrą gali būti uždraudęs jūsų administratorius.
- **Kolegos paštas ne „Microsoft“.** Kvietimui priimti jam gali reikėti „Microsoft 365“ arba „Outlook.com“ paskyros.
- **Spalvos.** Taisyklės galioja jūsų Outlook. Kolega jūsų spalvų greičiausiai nematys. Tokias pačias taisykles jis gali susikurti pas save.

---

## 8. Jei kas nors neveikia

| Problema | Ką daryti |
|---|---|
| Vizitas nenusidažė | Patikrinkite, ar žodis taisyklėje parašytas taip pat kaip temoje, su lietuviškomis raidėmis |
| Veikia tik pirmas žodis iš kelių | Kiekvienam žodžiui sukurkite atskirą taisyklę ta pačia spalva |
| Taisyklė teisinga, bet spalva kita | Gal vizitas turi kategoriją. Ji gali būti svarbesnė už taisyklę. Nuimkite kategoriją |
| Nusidažė ne tas vizitas | Taisyklės žodis per trumpas. Parašykite ilgesnį |
| Nerandate **View Settings** | Greičiausiai turite naują Outlook. Žr. 3 dalį |
| Kolega nemato kalendoriaus | Paklauskite, ar jis gavo laišką ir priėmė kvietimą. Tegul patikrina ir šlamšto (Junk) aplanką |
| Negalite bendrinti | Kreipkitės į administratorių. Bendrinimas gali būti išjungtas |

---
