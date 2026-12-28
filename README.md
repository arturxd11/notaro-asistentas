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
