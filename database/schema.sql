-- Gyvūnų klonavimo sistema – duomenų bazės schema (MySQL 8.4)
-- Atitinka duomenų bazės schemą (4.2 pav.), gautą transformuojant esybių klasių diagramą (2.32 pav.):
-- kiekviena «Entity» klasė tampa lentele, asociacijos – išoriniais raktais,
-- paveldėjimas Darbuotojas ← Laboratorijos specialistas – atskiromis lentelėmis su visais laukais (TPC),
-- išvardijimo tipas GyvunoTipas – lentele gyvuno_tipai.

CREATE DATABASE IF NOT EXISTS gyvunu_klonavimas
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_lt_0900_ai_ci;

USE gyvunu_klonavimas;

-- ---------- Kliento ir augintinio valdymas ----------

CREATE TABLE klientai (
    id                INT          NOT NULL AUTO_INCREMENT,
    vardas            VARCHAR(255) NOT NULL,
    pavarde           VARCHAR(255) NOT NULL,
    el_pastas         VARCHAR(255) NOT NULL,
    telefono_numeris  VARCHAR(255) NOT NULL,
    -- 11 skaitmenų asmens kodas į INT netelpa
    asmens_kodas      BIGINT       NOT NULL,
    slaptazodis       VARCHAR(255) NOT NULL,
    istorijos_busena  VARCHAR(255) NOT NULL DEFAULT 'Nepatikrintas',
    -- Naujai užsiregistravusio kliento istorija dar netikrinta
    patikrinimo_data  DATE         NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_klientai_el_pastas UNIQUE (el_pastas),
    CONSTRAINT uq_klientai_asmens_kodas UNIQUE (asmens_kodas),
    CONSTRAINT ck_klientai_istorijos_busena
        CHECK (istorijos_busena IN ('Nepatikrintas', 'Patikrintas', 'Netinkamas'))
);

-- «enumeration» GyvunoTipas
CREATE TABLE gyvuno_tipai (
    id    INT          NOT NULL,
    name  VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_gyvuno_tipai_name UNIQUE (name)
);

INSERT INTO gyvuno_tipai (id, name) VALUES
    (1, 'Šuo'), (2, 'Katė'), (3, 'Triušis'), (4, 'Žirgas'), (5, 'Avis'), (6, 'Kiaulė'), (7, 'Papūga');

CREATE TABLE augintiniai (
    id                    INT          NOT NULL AUTO_INCREMENT,
    vardas                VARCHAR(255) NOT NULL,
    veisle                VARCHAR(255) NOT NULL,
    amzius                INT          NOT NULL,
    lytis                 VARCHAR(255) NOT NULL,
    svoris                DOUBLE       NOT NULL,
    mikroschemos_numeris  VARCHAR(255) NOT NULL,
    tipas                 INT          NOT NULL,
    klientas_id           INT          NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_augintiniai_mikroschemos_numeris UNIQUE (mikroschemos_numeris),
    CONSTRAINT fk_augintiniai_klientai FOREIGN KEY (klientas_id)
        REFERENCES klientai (id) ON DELETE CASCADE,
    CONSTRAINT fk_augintiniai_gyvuno_tipai FOREIGN KEY (tipas)
        REFERENCES gyvuno_tipai (id),
    CONSTRAINT ck_augintiniai_amzius CHECK (amzius BETWEEN 0 AND 100),
    CONSTRAINT ck_augintiniai_svoris CHECK (svoris > 0),
    CONSTRAINT ck_augintiniai_lytis CHECK (lytis IN ('Patinas', 'Patelė')),
    CONSTRAINT ck_augintiniai_mikroschema CHECK (CHAR_LENGTH(mikroschemos_numeris) = 15)
);

CREATE TABLE dokumentai (
    id                 INT          NOT NULL AUTO_INCREMENT,
    failo_pavadinimas  VARCHAR(255) NOT NULL,
    dokumento_tipas    VARCHAR(255) NOT NULL,
    ikelimo_data       DATE         NOT NULL,
    failo_formatas     VARCHAR(255) NOT NULL,
    galiojimo_data     DATE         NOT NULL,
    pavadinimas        VARCHAR(255) NOT NULL,
    augintinis_id      INT          NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_dokumentai_augintiniai FOREIGN KEY (augintinis_id)
        REFERENCES augintiniai (id) ON DELETE CASCADE,
    CONSTRAINT ck_dokumentai_tipas
        CHECK (dokumento_tipas IN ('Kilmės sertifikatas', 'Sutartis', 'Veterinarinis pasas', 'Kita')),
    CONSTRAINT ck_dokumentai_formatas CHECK (failo_formatas IN ('PDF', 'JPG', 'PNG'))
);

-- ---------- Užsakymo valdymas ----------

CREATE TABLE uzsakymai (
    id                 INT     NOT NULL AUTO_INCREMENT,
    kaina              DOUBLE  NOT NULL,
    sukurimo_data      DATE    NOT NULL,
    busena             BOOLEAN NOT NULL DEFAULT FALSE,
    -- Užpildoma, kai klientas patvirtina užsakymą
    patvirtinimo_data  DATE    NULL,
    augintinis_id      INT     NOT NULL,
    PRIMARY KEY (id),
    -- Augintinis turi ne daugiau kaip vieną užsakymą (1 : 0..1)
    CONSTRAINT uq_uzsakymai_augintinis UNIQUE (augintinis_id),
    CONSTRAINT fk_uzsakymai_augintiniai FOREIGN KEY (augintinis_id)
        REFERENCES augintiniai (id) ON DELETE CASCADE,
    CONSTRAINT ck_uzsakymai_kaina CHECK (kaina >= 0),
    CONSTRAINT ck_uzsakymai_patvirtinimas CHECK (busena = FALSE OR patvirtinimo_data IS NOT NULL)
);

CREATE TABLE pranesimai (
    id             INT          NOT NULL AUTO_INCREMENT,
    tekstas        VARCHAR(255) NOT NULL,
    siuntimo_data  DATE         NOT NULL,
    busena         BOOLEAN      NOT NULL DEFAULT FALSE,
    uzsakymas_id   INT          NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_pranesimai_uzsakymas UNIQUE (uzsakymas_id),
    CONSTRAINT fk_pranesimai_uzsakymai FOREIGN KEY (uzsakymas_id)
        REFERENCES uzsakymai (id) ON DELETE CASCADE
);

-- ---------- DNR pavyzdžio valdymas ----------

-- Tinkamumas nesaugomas: jį kiekvieną kartą nustato DNR tinkamumo analizė pagal rezultatus
CREATE TABLE dnr_pavyzdziai (
    id                     INT    NOT NULL AUTO_INCREMENT,
    paemimo_data           DATE   NOT NULL,
    saugojimo_temperatura  DOUBLE NOT NULL,
    dnr_koncentracija      DOUBLE NOT NULL,
    tirpalo_turis          DOUBLE NOT NULL,
    baltymu_tarsa          DOUBLE NOT NULL,
    din_verte              DOUBLE NOT NULL,
    lasteliu_gyvybingumas  DOUBLE NOT NULL,
    augintinis_id          INT    NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_dnr_pavyzdziai_augintinis UNIQUE (augintinis_id),
    CONSTRAINT fk_dnr_pavyzdziai_augintiniai FOREIGN KEY (augintinis_id)
        REFERENCES augintiniai (id) ON DELETE CASCADE
);

-- ---------- Inkubatorių valdymas ----------

CREATE TABLE inkubatoriai (
    id                    INT          NOT NULL AUTO_INCREMENT,
    modelis               VARCHAR(255) NOT NULL,
    serijinis_numeris     VARCHAR(255) NOT NULL,
    tiksline_temperatura  DOUBLE       NOT NULL,
    talpa                 DOUBLE       NOT NULL,
    co2_procentas         DOUBLE       NOT NULL,
    busena                BOOLEAN      NOT NULL DEFAULT FALSE,
    ph_lygis              DOUBLE       NOT NULL,
    o2_procentas          DOUBLE       NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_inkubatoriai_serijinis_numeris UNIQUE (serijinis_numeris),
    CONSTRAINT ck_inkubatoriai_temperatura CHECK (tiksline_temperatura BETWEEN 20 AND 45),
    CONSTRAINT ck_inkubatoriai_talpa CHECK (talpa > 0),
    CONSTRAINT ck_inkubatoriai_co2 CHECK (co2_procentas BETWEEN 0 AND 20),
    CONSTRAINT ck_inkubatoriai_o2 CHECK (o2_procentas BETWEEN 1 AND 21),
    CONSTRAINT ck_inkubatoriai_ph CHECK (ph_lygis BETWEEN 6 AND 8.5)
);

CREATE TABLE inkubatoriaus_matavimai (
    id               INT    NOT NULL AUTO_INCREMENT,
    matavimo_data    DATE   NOT NULL,
    temperatura      DOUBLE NOT NULL,
    dregme           DOUBLE NOT NULL,
    inkubatorius_id  INT    NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_inkubatoriaus_matavimai_inkubatoriai FOREIGN KEY (inkubatorius_id)
        REFERENCES inkubatoriai (id) ON DELETE CASCADE,
    CONSTRAINT ck_inkubatoriaus_matavimai_dregme CHECK (dregme BETWEEN 0 AND 100)
);

-- ---------- Darbuotojų valdymas ----------

-- Paveldėjimas (TPC): kiekviena lentelė turi visus darbuotojo laukus.
-- darbuotojai – administratoriai (role = 1), laboratorijos_specialistai – specialistai (role = 2).
-- Identifikatorius sistema skiria bendrai abiem lentelėms, todėl jis nesikartoja.
CREATE TABLE darbuotojai (
    id                INT          NOT NULL,
    vardas            VARCHAR(255) NOT NULL,
    pavarde           VARCHAR(255) NOT NULL,
    telefono_numeris  VARCHAR(255) NOT NULL,
    el_pastas         VARCHAR(255) NOT NULL,
    etatas            DOUBLE       NOT NULL,
    role              DOUBLE       NOT NULL DEFAULT 1,
    slaptazodis       VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_darbuotojai_el_pastas UNIQUE (el_pastas),
    CONSTRAINT ck_darbuotojai_etatas CHECK (etatas > 0 AND etatas <= 1),
    CONSTRAINT ck_darbuotojai_role CHECK (role = 1)
);

CREATE TABLE laboratorijos_specialistai (
    id                  INT          NOT NULL,
    vardas              VARCHAR(255) NOT NULL,
    pavarde             VARCHAR(255) NOT NULL,
    telefono_numeris    VARCHAR(255) NOT NULL,
    el_pastas           VARCHAR(255) NOT NULL,
    etatas              DOUBLE       NOT NULL,
    role                DOUBLE       NOT NULL DEFAULT 2,
    slaptazodis         VARCHAR(255) NOT NULL,
    busena              BOOLEAN      NOT NULL DEFAULT TRUE,
    licencijos_numeris  VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_laboratorijos_specialistai_el_pastas UNIQUE (el_pastas),
    CONSTRAINT uq_laboratorijos_specialistai_licencija UNIQUE (licencijos_numeris),
    CONSTRAINT ck_laboratorijos_specialistai_etatas CHECK (etatas > 0 AND etatas <= 1),
    CONSTRAINT ck_laboratorijos_specialistai_role CHECK (role = 2)
);

-- ---------- Klonavimas ----------

CREATE TABLE klonavimai (
    id                             INT          NOT NULL AUTO_INCREMENT,
    -- Datos neprivalomos; kol jų nėra, klonavimo trukmė krūvio analizėje laikoma 0 d.
    pradzios_data                  DATE         NULL,
    pabaigos_data                  DATE         NULL,
    rezultatas                     VARCHAR(255) NOT NULL,
    specialisto_patvirtinimas      BOOLEAN      NOT NULL DEFAULT FALSE,
    busena                         BOOLEAN      NOT NULL DEFAULT TRUE,
    uzsakymas_id                   INT          NOT NULL,
    dnr_pavyzdys_id                INT          NOT NULL,
    laboratorijos_specialistas_id  INT          NULL,
    inkubatorius_id                INT          NULL,
    PRIMARY KEY (id),
    CONSTRAINT uq_klonavimai_uzsakymas UNIQUE (uzsakymas_id),
    CONSTRAINT uq_klonavimai_dnr_pavyzdys UNIQUE (dnr_pavyzdys_id),
    -- Vykdomo ar baigto klonavimo užsakymo ir DNR pavyzdžio ištrinti negalima
    CONSTRAINT fk_klonavimai_uzsakymai FOREIGN KEY (uzsakymas_id)
        REFERENCES uzsakymai (id) ON DELETE RESTRICT,
    CONSTRAINT fk_klonavimai_dnr_pavyzdziai FOREIGN KEY (dnr_pavyzdys_id)
        REFERENCES dnr_pavyzdziai (id) ON DELETE RESTRICT,
    CONSTRAINT fk_klonavimai_laboratorijos_specialistai FOREIGN KEY (laboratorijos_specialistas_id)
        REFERENCES laboratorijos_specialistai (id) ON DELETE SET NULL,
    CONSTRAINT fk_klonavimai_inkubatoriai FOREIGN KEY (inkubatorius_id)
        REFERENCES inkubatoriai (id) ON DELETE SET NULL,
    CONSTRAINT ck_klonavimai_datos CHECK (pabaigos_data >= pradzios_data)
);
