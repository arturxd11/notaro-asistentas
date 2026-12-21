# Notaro asistentas – Claude skilas su įdiegimu

Viename skile: programa „Notaro asistentas“ (Claude artefaktas su duomenų baze), pašto prijungimas (IMAP) ir 4 Claude užduotys (laiškų rūšiavimas, paskyrimai, rytinė ataskaita, popietės priminimai). Įdiegus kiekviena sistema turi **savo** programą ir savo duomenis.

## Ko reikia
- Windows kompiuteris su **Claude programa** (desktop) ir organizacijos Claude paskyra.
- Biuro pašto dėžutė su IMAP (adresas ir slaptažodis).
- Git ir **Git LFS** (`pasto_serveris.zip` saugomas per LFS).

## Įdiegimas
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
4. Claude sukurs jūsų programą, užpildys pradinius duomenis, paprašys pokalbyje įjungti leidimų režimą **Auto** ir sukurs 4 užduotis (išjungtas, Auto režimu), tada paprašys prijungti paštą: uždaryti Claude, paleisti `Paleisti.bat`, įvesti paskyrą **`biuras`**, adresą ir slaptažodį (slaptažodį įvedate tik jūs).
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
| `notaro-asistentas/assets/uzduotys/` | 4 Claude užduočių tekstai ir tvarkaraščiai |
| `notaro-asistentas/assets/pasto_prijungimas/` | pašto prijungimo langas + pašto serveris (zip) |

## Atnaujinimas
`git pull`, tada vėl nukopijuokite aplanką, **bet neperrašykite savo `konfig.md`** (jame jūsų programos adresas):
```powershell
robocopy .\notaro-asistentas-git\notaro-asistentas "$env:USERPROFILE\.claude\skills\notaro-asistentas" /E /XF konfig.md
```
Pakeistą programos puslapį į savo artefaktą įkelia Claude: „Notaro asistentas: atnaujink programą iš assets/index.html“.
