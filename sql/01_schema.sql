CREATE TABLE SEZON (
    id_sezon NUMBER(5) NOT NULL,
    an NUMBER(5) NOT NULL,
    data_start DATE,
    data_final DATE,
    CONSTRAINT pk_sezon PRIMARY KEY (id_sezon),
    CONSTRAINT check_data_sezon CHECK (data_start <= data_final)
);


CREATE TABLE CIRCUIT (
    id_circuit NUMBER(5) NOT NULL,
    nume VARCHAR2(100) NOT NULL,
    lungime NUMBER(12, 2),
    tara VARCHAR2(100),
    CONSTRAINT pk_circuit PRIMARY KEY (id_circuit)
);


CREATE TABLE MOTOR (
    id_motor NUMBER(5) NOT NULL,
    producator VARCHAR2(100) NOT NULL,
    model VARCHAR2(100),
    putere NUMBER(5),
    CONSTRAINT pk_motor PRIMARY KEY (id_motor)
);


CREATE TABLE SOFER (
    id_sofer NUMBER(5) NOT NULL,
    nume VARCHAR2(100) NOT NULL,
    numar_masina NUMBER(5),
    CONSTRAINT pk_sofer PRIMARY KEY (id_sofer)
);


CREATE TABLE ECHIPA (
    id_echipa NUMBER(5) NOT NULL,
    nume VARCHAR2(100) NOT NULL,
    nume_director VARCHAR2(100),
    CONSTRAINT pk_echipa PRIMARY KEY (id_echipa)
);


CREATE TABLE SPONSOR (
    id_sponsor NUMBER(5) NOT NULL,
    nume VARCHAR2(100) NOT NULL,
    CONSTRAINT pk_sponsor PRIMARY KEY (id_sponsor)
);


CREATE TABLE TIP_CAUCIUC (
    id_cauciuc NUMBER(5) NOT NULL,
    compus VARCHAR2(100) NOT NULL,
    furnizor VARCHAR2(100) DEFAULT 'Pirelli',
    CONSTRAINT pk_tip_cauciuc PRIMARY KEY (id_cauciuc)
);


-- 2. TABELE DEPENDENTE


CREATE TABLE MASINA (
    id_masina NUMBER(5) NOT NULL,
    id_echipa NUMBER(5) NOT NULL,
    id_motor NUMBER(5) NOT NULL,
    model VARCHAR2(100),
    culoare VARCHAR2(100),
    greutate NUMBER(12, 2),
    CONSTRAINT pk_masina PRIMARY KEY (id_masina),
    CONSTRAINT fk_masina_echipa FOREIGN KEY (id_echipa) REFERENCES ECHIPA(id_echipa),
    CONSTRAINT fk_masina_motor FOREIGN KEY (id_motor) REFERENCES MOTOR(id_motor)
);


CREATE TABLE GRAND_PRIX (
    id_gp NUMBER(5) NOT NULL,
    id_sezon NUMBER(5) NOT NULL,
    id_circuit NUMBER(5) NOT NULL,
    nume VARCHAR2(100) NOT NULL,
    data_start DATE,
    data_final DATE,
    CONSTRAINT pk_gp PRIMARY KEY (id_gp),
    CONSTRAINT fk_gp_sezon FOREIGN KEY (id_sezon) REFERENCES SEZON(id_sezon),
    CONSTRAINT fk_gp_circuit FOREIGN KEY (id_circuit) REFERENCES CIRCUIT(id_circuit),
    CONSTRAINT check_data_gp CHECK (data_start <= data_final)
);


-- 3. TABELE ASOCIATIVE SI RELATII TERNARE


CREATE TABLE PARTICIPARE (
    id_echipa NUMBER(5) NOT NULL,
    id_sezon NUMBER(5) NOT NULL,
    CONSTRAINT pk_participare PRIMARY KEY (id_echipa, id_sezon),
    CONSTRAINT fk_part_echipa FOREIGN KEY (id_echipa) REFERENCES ECHIPA(id_echipa),
    CONSTRAINT fk_part_sezon FOREIGN KEY (id_sezon) REFERENCES SEZON(id_sezon)
);


-- Relatie Ternara: Sofer - Echipa - Sezon
CREATE TABLE CONTRACT_SOFER (
    id_sofer NUMBER(5) NOT NULL,
    id_echipa NUMBER(5) NOT NULL,
    id_sezon NUMBER(5) NOT NULL,
    salariu NUMBER(12, 2),
    CONSTRAINT pk_contract_sofer PRIMARY KEY (id_sofer, id_echipa, id_sezon),
    CONSTRAINT fk_cont_sofer FOREIGN KEY (id_sofer) REFERENCES SOFER(id_sofer),
    CONSTRAINT fk_cont_echipa FOREIGN KEY (id_echipa) REFERENCES ECHIPA(id_echipa),
    CONSTRAINT fk_cont_sezon FOREIGN KEY (id_sezon) REFERENCES SEZON(id_sezon)
);


CREATE TABLE SPONSORIZARE (
    id_sponsor NUMBER(5) NOT NULL,
    id_echipa NUMBER(5) NOT NULL,
    id_sezon NUMBER(5) NOT NULL,
    suma NUMBER(12, 2),
    CONSTRAINT pk_sponsorizare PRIMARY KEY (id_sponsor, id_echipa, id_sezon),
    CONSTRAINT fk_spon_sponsor FOREIGN KEY (id_sponsor) REFERENCES SPONSOR(id_sponsor),
    CONSTRAINT fk_spon_echipa FOREIGN KEY (id_echipa) REFERENCES ECHIPA(id_echipa),
    CONSTRAINT fk_spon_sezon FOREIGN KEY (id_sezon) REFERENCES SEZON(id_sezon)
);


CREATE TABLE ALOCARE_CAUCIUC (
    id_gp NUMBER(5) NOT NULL,
    id_cauciuc NUMBER(5) NOT NULL,
    rol_pneu VARCHAR2(100),
    culoare_marcaj VARCHAR2(100),
    CONSTRAINT pk_alocare_cauciuc PRIMARY KEY (id_gp, id_cauciuc),
    CONSTRAINT fk_aloc_gp FOREIGN KEY (id_gp) REFERENCES GRAND_PRIX(id_gp),
    CONSTRAINT fk_aloc_cauciuc FOREIGN KEY (id_cauciuc) REFERENCES TIP_CAUCIUC(id_cauciuc)
);


CREATE TABLE REZULTAT (
    id_sofer NUMBER(5) NOT NULL,
    id_gp NUMBER(5) NOT NULL,
    id_masina NUMBER(5) NOT NULL,
    pozitie NUMBER(5) CHECK (pozitie > 0),
    timp VARCHAR2(100),
    puncte NUMBER(5) DEFAULT 0,
    CONSTRAINT pk_rezultat PRIMARY KEY (id_sofer, id_gp, id_masina),
    CONSTRAINT fk_rez_sofer FOREIGN KEY (id_sofer) REFERENCES SOFER(id_sofer),
    CONSTRAINT fk_rez_gp FOREIGN KEY (id_gp) REFERENCES GRAND_PRIX(id_gp),
    CONSTRAINT fk_rez_masina FOREIGN KEY (id_masina) REFERENCES MASINA(id_masina)
);
