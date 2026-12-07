# Duomenų bazės schema

Duomenų bazė realizuota pagal ataskaitos duomenų bazės schemą (4.2 pav.), gautą transformuojant dalykinės srities esybių klasių diagramą ([2.32 pav.](reikalavimai.md#23-dalykinės-srities-esybių-klasės)). SQL scenarijus – [`database/schema.sql`](../database/schema.sql), DBVS – MySQL 8.4, koduotė `utf8mb4`, rikiavimas pagal lietuvių kalbos taisykles (`utf8mb4_lt_0900_ai_ci`). Iš viso 12 lentelių.

Transformavimo taisyklės:

- kiekviena «Entity» klasė tampa lentele «table», pavadinta daugiskaita (mažosiomis raidėmis, žodžiai skiriami `_`): *Klientas* → `klientai`, *Užsakymas* → `uzsakymai`;
- kiekviena lentelė gauna pirminį raktą «PK» `id`;
- asociacija 1 : 0..\* ar 1 : 0..1 tampa išoriniu raktu «FK» `<esybė>_id` „daugelio“ pusėje; ryšiui 1 : 0..1 papildomai nustatomas `UNIQUE` apribojimas;
- paveldėjimas *Darbuotojas ← Laboratorijos specialistas* realizuotas lentele kiekvienai konkrečiai klasei (*table per concrete class*): ir `darbuotojai`, ir `laboratorijos_specialistai` turi visus darbuotojo laukus. Atributas `role` nurodo rolę: 1 – administratorius, 2 – laboratorijos specialistas. Identifikatorius sistema skiria bendrai abiem lentelėms, todėl jis nesikartoja;
- išvardijimo tipas *GyvunoTipas* realizuotas lentele `gyvuno_tipai`, į kurią rodo `augintiniai.tipas`;
- UML tipai atvaizduojami taip: `String` → `VARCHAR(255)`, `int` → `INT` (asmens kodas – `BIGINT`), `float` → `DOUBLE`, `boolean` → `BOOLEAN`, `date` → `DATE`.

Ataskaitos schemoje raktai vadinami `id_<Esybė>` ir `fk_<Esybė>`, o realizacijoje – `id` ir `<esybė>_id`. Tai tik pavadinimų konvencija, ryšiai tie patys.

## Schema

```mermaid
erDiagram
    klientai ||--o{ augintiniai : turi
    gyvuno_tipai ||--o{ augintiniai : "tipas"
    augintiniai ||--o{ dokumentai : priklauso
    augintiniai ||--o| uzsakymai : "užsakomas klonuoti"
    augintiniai ||--o| dnr_pavyzdziai : "paimtas iš"
    uzsakymai ||--o| pranesimai : generuoja
    uzsakymai ||--o| klonavimai : inicijuoja
    dnr_pavyzdziai ||--o| klonavimai : panaudoja
    laboratorijos_specialistai |o--o{ klonavimai : vykdo
    inkubatoriai |o--o{ klonavimai : priskiriamas
    inkubatoriai ||--o{ inkubatoriaus_matavimai : fiksuoja

    klientai {
        int id PK
        varchar vardas "NOT NULL"
        varchar pavarde "NOT NULL"
        varchar el_pastas UK "NOT NULL"
        varchar telefono_numeris "NOT NULL"
        bigint asmens_kodas UK "NOT NULL"
        varchar slaptazodis "NOT NULL"
        varchar istorijos_busena "NOT NULL"
        date patikrinimo_data "NULL"
    }
    gyvuno_tipai {
        int id PK
        varchar name UK "NOT NULL"
    }
    augintiniai {
        int id PK
        varchar vardas "NOT NULL"
        varchar veisle "NOT NULL"
        int amzius "NOT NULL"
        varchar lytis "NOT NULL"
        double svoris "NOT NULL"
        varchar mikroschemos_numeris UK "NOT NULL"
        int tipas FK "NOT NULL"
        int klientas_id FK "NOT NULL"
    }
    dokumentai {
        int id PK
        varchar failo_pavadinimas "NOT NULL"
        varchar dokumento_tipas "NOT NULL"
        date ikelimo_data "NOT NULL"
        varchar failo_formatas "NOT NULL"
        date galiojimo_data "NOT NULL"
        varchar pavadinimas "NOT NULL"
        int augintinis_id FK "NOT NULL"
    }
    uzsakymai {
        int id PK
        double kaina "NOT NULL"
        date sukurimo_data "NOT NULL"
        boolean busena "NOT NULL"
        date patvirtinimo_data "NULL"
        int augintinis_id FK,UK "NOT NULL"
    }
    pranesimai {
        int id PK
        varchar tekstas "NOT NULL"
        date siuntimo_data "NOT NULL"
        boolean busena "NOT NULL"
        int uzsakymas_id FK,UK "NOT NULL"
    }
    dnr_pavyzdziai {
        int id PK
        date paemimo_data "NOT NULL"
        double saugojimo_temperatura "NOT NULL"
        double dnr_koncentracija "NOT NULL"
        double tirpalo_turis "NOT NULL"
        double baltymu_tarsa "NOT NULL"
        double din_verte "NOT NULL"
        double lasteliu_gyvybingumas "NOT NULL"
        int augintinis_id FK,UK "NOT NULL"
    }
    klonavimai {
        int id PK
        date pradzios_data "NULL"
        date pabaigos_data "NULL"
        varchar rezultatas "NOT NULL"
        boolean specialisto_patvirtinimas "NOT NULL"
        boolean busena "NOT NULL"
        int uzsakymas_id FK,UK "NOT NULL"
        int dnr_pavyzdys_id FK,UK "NOT NULL"
        int laboratorijos_specialistas_id FK "NULL"
        int inkubatorius_id FK "NULL"
    }
    inkubatoriai {
        int id PK
        varchar modelis "NOT NULL"
        varchar serijinis_numeris UK "NOT NULL"
        double tiksline_temperatura "NOT NULL"
        double talpa "NOT NULL"
        double co2_procentas "NOT NULL"
        boolean busena "NOT NULL"
        double ph_lygis "NOT NULL"
        double o2_procentas "NOT NULL"
    }
    inkubatoriaus_matavimai {
        int id PK
        date matavimo_data "NOT NULL"
        double temperatura "NOT NULL"
        double dregme "NOT NULL"
        int inkubatorius_id FK "NOT NULL"
    }
    darbuotojai {
        int id PK
        varchar vardas "NOT NULL"
        varchar pavarde "NOT NULL"
        varchar telefono_numeris "NOT NULL"
        varchar el_pastas UK "NOT NULL"
        double etatas "NOT NULL"
        double role "NOT NULL"
        varchar slaptazodis "NOT NULL"
    }
    laboratorijos_specialistai {
        int id PK
        varchar vardas "NOT NULL"
        varchar pavarde "NOT NULL"
        varchar telefono_numeris "NOT NULL"
        varchar el_pastas UK "NOT NULL"
        double etatas "NOT NULL"
        double role "NOT NULL"
        varchar slaptazodis "NOT NULL"
        boolean busena "NOT NULL"
        varchar licencijos_numeris UK "NOT NULL"
    }
```

### Spalvinė legenda

Lentelės priskirtos komandos nariams taip pat, kaip esybės esybių klasių diagramoje:

| Spalva | Komandos narys | Lentelės |
|---|---|---|
| 🟩 žalia | Vytautė Pratkevičiūtė | `uzsakymai`, `pranesimai` |
| 🟥 rausva | Evelina Riukaitė | `dnr_pavyzdziai`, `klonavimai` |
| 🟪 violetinė | Pijus Buknys | `inkubatoriai`, `inkubatoriaus_matavimai` |
| 🟦 mėlyna | Ugnė Čiauškaitė | `darbuotojai`, `laboratorijos_specialistai` |
| 🟨 geltona | Miglė Cirtautaitė | `klientai`, `gyvuno_tipai`, `augintiniai`, `dokumentai` |

Žymėjimai: **PK** – pirminis raktas, **FK** – išorinis raktas, **UK** – unikalus laukas; `NOT NULL` – privalomas laukas, `NULL` – neprivalomas.

## Lentelių aprašymas

Visi tekstiniai laukai yra `VARCHAR(255)`.

### `klientai`

Sistemos naudotojai – klientai, užsakantys augintinių klonavimą.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Kliento identifikatorius |
| `vardas` | `VARCHAR` | | taip | Vardas |
| `pavarde` | `VARCHAR` | | taip | Pavardė |
| `el_pastas` | `VARCHAR` | UK | taip | El. paštas, naudojamas prisijungti |
| `telefono_numeris` | `VARCHAR` | | taip | Telefono numeris |
| `asmens_kodas` | `BIGINT` | UK | taip | 11 skaitmenų asmens kodas (į `INT` netelpa) |
| `slaptazodis` | `VARCHAR` | | taip | Slaptažodžio maiša (PBKDF2), ne pats slaptažodis |
| `istorijos_busena` | `VARCHAR` | | taip | `Nepatikrintas`, `Patikrintas` arba `Netinkamas` (rasta teistumo įrašų) |
| `patikrinimo_data` | `DATE` | | ne | Paskutinio CourtListener patikrinimo data; naujai užsiregistravusio kliento – tuščia |

### `gyvuno_tipai`

Išvardijimo tipas *GyvunoTipas*. Lentelė užpildoma kuriant schemą.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | 1–7 |
| `name` | `VARCHAR` | UK | taip | `Šuo`, `Katė`, `Triušis`, `Žirgas`, `Avis`, `Kiaulė`, `Papūga` |

### `augintiniai`

Klientų augintiniai, kuriuos norima klonuoti.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Augintinio identifikatorius |
| `vardas` | `VARCHAR` | | taip | Augintinio vardas |
| `veisle` | `VARCHAR` | | taip | Veislė |
| `amzius` | `INT` | | taip | Amžius metais (0–100) |
| `lytis` | `VARCHAR` | | taip | `Patinas` arba `Patelė` |
| `svoris` | `DOUBLE` | | taip | Svoris kilogramais (> 0) |
| `mikroschemos_numeris` | `VARCHAR` | UK | taip | 15 skaitmenų mikroschemos numeris (ISO 11784) |
| `tipas` | `INT` | FK → `gyvuno_tipai` | taip | Gyvūno tipas |
| `klientas_id` | `INT` | FK → `klientai` | taip | Savininkas; ištrynus klientą ištrinami ir jo augintiniai |

### `dokumentai`

Augintinio dokumentai (kilmės sertifikatai, sutartys, veterinariniai pasai). Pats failas saugomas failų saugykloje, pavadintas įrašo `id`.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Dokumento identifikatorius |
| `failo_pavadinimas` | `VARCHAR` | | taip | Įkelto failo pavadinimas |
| `dokumento_tipas` | `VARCHAR` | | taip | `Kilmės sertifikatas`, `Sutartis`, `Veterinarinis pasas` arba `Kita` |
| `ikelimo_data` | `DATE` | | taip | Įkėlimo data |
| `failo_formatas` | `VARCHAR` | | taip | `PDF`, `JPG` arba `PNG` |
| `galiojimo_data` | `DATE` | | taip | Galiojimo pabaigos data |
| `pavadinimas` | `VARCHAR` | | taip | Kliento nurodytas dokumento pavadinimas |
| `augintinis_id` | `INT` | FK → `augintiniai` | taip | Augintinis, kuriam priklauso dokumentas |

### `uzsakymai`

Klonavimo užsakymai. Augintinis gali turėti ne daugiau kaip vieną užsakymą.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Užsakymo identifikatorius (rodomas kaip `UZ-0001`) |
| `kaina` | `DOUBLE` | | taip | Kaina eurais, nustatoma pagal gyvūno tipą |
| `sukurimo_data` | `DATE` | | taip | Sukūrimo data |
| `busena` | `BOOLEAN` | | taip | `FALSE` – nepatvirtintas, `TRUE` – patvirtintas |
| `patvirtinimo_data` | `DATE` | | ne | Užpildoma, kai klientas patvirtina užsakymą |
| `augintinis_id` | `INT` | FK → `augintiniai`, UK | taip | Klonuojamas augintinis |

### `pranesimai`

Klientui išsiųsti pranešimai apie užsakymo patvirtinimą.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Pranešimo identifikatorius |
| `tekstas` | `VARCHAR` | | taip | Pagal laiško šabloną suformuotas tekstas (iki 255 simbolių) |
| `siuntimo_data` | `DATE` | | taip | Siuntimo data |
| `busena` | `BOOLEAN` | | taip | `TRUE` – išsiųstas, `FALSE` – neišsiųstas |
| `uzsakymas_id` | `INT` | FK → `uzsakymai`, UK | taip | Užsakymas, apie kurio patvirtinimą pranešama |

### `dnr_pavyzdziai`

Iš augintinio paimti DNR pavyzdžiai ir jų analizės rezultatai. Rezultatai įvedami kuriant pavyzdį. Tinkamumas nesaugomas: jį kiekvieną kartą pagal rezultatus nustato DNR tinkamumo analizė (2.20 pav.).

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Pavyzdžio identifikatorius (rodomas kaip `DNR-0001`) |
| `paemimo_data` | `DATE` | | taip | Paėmimo data |
| `saugojimo_temperatura` | `DOUBLE` | | taip | Saugojimo temperatūra, °C (norma ≤ −20) |
| `dnr_koncentracija` | `DOUBLE` | | taip | ng/µl (norma ≥ 50) |
| `tirpalo_turis` | `DOUBLE` | | taip | ml (norma ≥ 0,02) |
| `baltymu_tarsa` | `DOUBLE` | | taip | A260/280 santykis (norma 1,8–2,0) |
| `din_verte` | `DOUBLE` | | taip | DNR vientisumo skaičius (norma ≥ 7) |
| `lasteliu_gyvybingumas` | `DOUBLE` | | taip | % (norma ≥ 80) |
| `augintinis_id` | `INT` | FK → `augintiniai`, UK | taip | Augintinis, iš kurio paimtas pavyzdys |

### `klonavimai`

Klonavimo procesai, pradedami priskyrus inkubatorių tinkamam DNR pavyzdžiui.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Klonavimo identifikatorius (rodomas kaip `KL-0001`) |
| `pradzios_data` | `DATE` | | ne | Pradžios data |
| `pabaigos_data` | `DATE` | | ne | Numatoma pabaigos data; kol datų nėra, trukmė krūvio analizėje laikoma 0 d. |
| `rezultatas` | `VARCHAR` | | taip | Rezultato aprašymas |
| `specialisto_patvirtinimas` | `BOOLEAN` | | taip | Ar specialistas patvirtino rezultatą |
| `busena` | `BOOLEAN` | | taip | `TRUE` – aktyvus, `FALSE` – baigtas |
| `uzsakymas_id` | `INT` | FK → `uzsakymai`, UK | taip | Vykdomas užsakymas; kol yra klonavimas, užsakymo ištrinti negalima |
| `dnr_pavyzdys_id` | `INT` | FK → `dnr_pavyzdziai`, UK | taip | Naudojamas DNR pavyzdys; kol yra klonavimas, pavyzdžio ištrinti negalima |
| `laboratorijos_specialistas_id` | `INT` | FK → `laboratorijos_specialistai` | ne | Vykdantis specialistas; ištrynus specialistą – `NULL` |
| `inkubatorius_id` | `INT` | FK → `inkubatoriai` | ne | Priskirtas inkubatorius; ištrynus inkubatorių – `NULL` |

### `inkubatoriai`

Laboratorijos inkubatoriai ir jų techniniai parametrai.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Inkubatoriaus identifikatorius |
| `modelis` | `VARCHAR` | | taip | Gamintojas ir modelis |
| `serijinis_numeris` | `VARCHAR` | UK | taip | Serijinis numeris |
| `tiksline_temperatura` | `DOUBLE` | | taip | °C (20–45) |
| `talpa` | `DOUBLE` | | taip | Talpa litrais |
| `co2_procentas` | `DOUBLE` | | taip | CO₂ koncentracija, % (0–20) |
| `busena` | `BOOLEAN` | | taip | `FALSE` – laisvas, `TRUE` – užimtas |
| `ph_lygis` | `DOUBLE` | | taip | pH (6–8,5) |
| `o2_procentas` | `DOUBLE` | | taip | O₂ koncentracija, % (1–21) |

### `inkubatoriaus_matavimai`

Inkubatoriaus temperatūros ir drėgmės matavimai.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Matavimo identifikatorius |
| `matavimo_data` | `DATE` | | taip | Matavimo data |
| `temperatura` | `DOUBLE` | | taip | Išmatuota temperatūra, °C |
| `dregme` | `DOUBLE` | | taip | Santykinė drėgmė, % |
| `inkubatorius_id` | `INT` | FK → `inkubatoriai` | taip | Inkubatorius; ištrynus jį ištrinami ir matavimai |

### `darbuotojai`

Administratoriai (`role = 1`).

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` | `INT` | PK | taip | Darbuotojo identifikatorius, bendras su `laboratorijos_specialistai` |
| `vardas` | `VARCHAR` | | taip | Vardas |
| `pavarde` | `VARCHAR` | | taip | Pavardė |
| `telefono_numeris` | `VARCHAR` | | taip | Telefono numeris |
| `el_pastas` | `VARCHAR` | UK | taip | El. paštas, naudojamas prisijungti |
| `etatas` | `DOUBLE` | | taip | Etato dalis (0,25–1) |
| `role` | `DOUBLE` | | taip | Visada 1 – administratorius |
| `slaptazodis` | `VARCHAR` | | taip | Slaptažodžio maiša (PBKDF2); nustatomas kuriant, vėliau nekeičiamas |

### `laboratorijos_specialistai`

Darbuotojai, atliekantys DNR analizę ir klonavimą (`role = 2`). Turi visus `darbuotojai` laukus ir du papildomus.

| Laukas | Tipas | Raktas | Privalomas | Aprašymas |
|---|---|---|---|---|
| `id` … `slaptazodis` | | | taip | Kaip lentelėje `darbuotojai`; `role` visada 2 |
| `busena` | `BOOLEAN` | | taip | `TRUE` – aktyvus, `FALSE` – neaktyvus |
| `licencijos_numeris` | `VARCHAR` | UK | taip | Licencijos numeris |

## Vientisumo apribojimai

- **11 išorinių raktų.** Kaskadinis trynimas (`ON DELETE CASCADE`) taikomas priklausomiems duomenims: klientas → augintiniai → dokumentai, užsakymas, DNR pavyzdys; užsakymas → pranešimas; inkubatorius → matavimai.
- **Draudžiamas trynimas** (`ON DELETE RESTRICT`): užsakymo ir DNR pavyzdžio, kurie naudojami klonavime, ištrinti negalima, todėl negalima ištrinti ir augintinio ar kliento su vykdomu klonavimu.
- **`SET NULL`**: ištrynus specialistą ar inkubatorių, klonavimo istorija išlieka, tik be nuorodos į juos.
- **20 `CHECK` apribojimų** tikrina reikšmių sritis: būsenų, tipų ir rolių sąrašus, amžiaus, svorio, mikroschemos numerio ilgio, etato ir inkubatoriaus parametrų ribas, datų tvarką, o patvirtintam užsakymui reikalauja patvirtinimo datos.

## Skirtumai nuo ataskaitos schemos (4.2 pav.)

Realizacija atitinka 4.2 pav. schemą, išskyrus tris laukus, kurių kitaip realizuoti negalima. Juos reikia pataisyti ir esybių klasių diagramoje (2.32 pav.):

| Lentelė | Laukas | Schemoje | Realizacijoje | Priežastis |
|---|---|---|---|---|
| `klientai` | `asmens_kodas` | `int` | `BIGINT` | 11 skaitmenų asmens kodas netelpa į `INT` |
| `klientai` | `patikrinimo_data` | `NOT NULL` | `NULL` | Naujai užsiregistravusio kliento istorija dar nepatikrinta |
| `uzsakymai` | `patvirtinimo_data` | `NOT NULL` | `NULL` | Nepatvirtintas užsakymas patvirtinimo datos neturi |
