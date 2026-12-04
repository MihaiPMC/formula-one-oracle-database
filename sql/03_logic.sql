CREATE OR REPLACE TYPE t_nume_piloti AS VARRAY(10) OF VARCHAR2(100);
/


CREATE OR REPLACE PROCEDURE calculeaza_raport_sezon (
   p_lista_nume IN t_nume_piloti,
   p_an_sezon   IN NUMBER
) IS
   TYPE t_colectie_puncte IS TABLE OF NUMBER(5);
   v_puncte_curse t_colectie_puncte := t_colectie_puncte();


   TYPE t_map_performanta IS TABLE OF NUMBER(5) INDEX BY PLS_INTEGER;
   v_clasament t_map_performanta;


   v_id_sofer NUMBER(5);
   v_suma_puncte NUMBER(5);
   v_index_map PLS_INTEGER;
BEGIN
   DBMS_OUTPUT.PUT_LINE('Raport Performanta pentru Sezonul ' || p_an_sezon);


   FOR i IN 1..p_lista_nume.COUNT LOOP
           v_suma_puncte := 0;


           BEGIN
               SELECT id_sofer INTO v_id_sofer
               FROM SOFER
               WHERE nume = p_lista_nume(i);


               SELECT r.puncte
                   BULK COLLECT INTO v_puncte_curse
               FROM REZULTAT r
                        JOIN GRAND_PRIX gp ON r.id_gp = gp.id_gp
                        JOIN SEZON s ON gp.id_sezon = s.id_sezon
               WHERE r.id_sofer = v_id_sofer AND s.an = p_an_sezon;


               IF v_puncte_curse.COUNT > 0 THEN
                   FOR j IN v_puncte_curse.FIRST..v_puncte_curse.LAST LOOP
                           v_suma_puncte := v_suma_puncte + v_puncte_curse(j);
                       END LOOP;
               END IF;


               v_clasament(v_id_sofer) := v_suma_puncte;


           EXCEPTION
               WHEN NO_DATA_FOUND THEN
                   DBMS_OUTPUT.PUT_LINE('Pilotul ' || p_lista_nume(i) || ' nu a fost gasit.');
               WHEN OTHERS THEN
                   DBMS_OUTPUT.PUT_LINE('Eroare pentru ' || p_lista_nume(i));
           END;
       END LOOP;


   v_index_map := v_clasament.FIRST;
   WHILE v_index_map IS NOT NULL LOOP
           DBMS_OUTPUT.PUT_LINE('Pilot ID: ' || v_index_map || ' | Punctaj Total: ' || v_clasament(v_index_map));
           v_index_map := v_clasament.NEXT(v_index_map);
       END LOOP;
END;
/

CREATE OR REPLACE PROCEDURE raport_echipe_soferi IS
   CURSOR c_echipe IS
       SELECT id_echipa, nume
       FROM ECHIPA
       ORDER BY nume;
   CURSOR c_soferi_echipa(p_id_echipa NUMBER) IS
       SELECT s.nume AS nume_sofer, sz.an AS an_sezon
       FROM SOFER s
                JOIN CONTRACT_SOFER cs ON s.id_sofer = cs.id_sofer
                JOIN SEZON sz ON cs.id_sezon = sz.id_sezon
       WHERE cs.id_echipa = p_id_echipa
       ORDER BY sz.an DESC;
   v_nume_echipa ECHIPA.nume%TYPE;
   v_id_echipa   ECHIPA.id_echipa%TYPE;
   v_sofer_info  c_soferi_echipa%ROWTYPE;
   v_exista_date BOOLEAN;
BEGIN
   DBMS_OUTPUT.PUT_LINE('Raport istoric contracte pe echipe');


   OPEN c_echipe;
   LOOP
       FETCH c_echipe INTO v_id_echipa, v_nume_echipa;
       EXIT WHEN c_echipe%NOTFOUND;


       DBMS_OUTPUT.PUT_LINE('Echipa: ' || v_nume_echipa);
       v_exista_date := FALSE;


       OPEN c_soferi_echipa(v_id_echipa);
       LOOP
           FETCH c_soferi_echipa INTO v_sofer_info;
           EXIT WHEN c_soferi_echipa%NOTFOUND;


           v_exista_date := TRUE;
           DBMS_OUTPUT.PUT_LINE('   > Sofer: ' || v_sofer_info.nume_sofer || ' | Sezon: ' || v_sofer_info.an_sezon);
       END LOOP;


       IF NOT v_exista_date THEN
           DBMS_OUTPUT.PUT_LINE('   (Niciun contract gasit pentru aceasta echipa)');
       END IF;


       CLOSE c_soferi_echipa;
       DBMS_OUTPUT.PUT_LINE(' ');
   END LOOP;


   CLOSE c_echipe;
END;
/

CREATE OR REPLACE FUNCTION gaseste_echipa_sofer (
   p_nume_sofer VARCHAR2,
   p_an_sezon   NUMBER
) RETURN VARCHAR2 IS
   v_nume_echipa VARCHAR2(100);
   v_test_existenta NUMBER(5);
BEGIN
   SELECT COUNT(*)
   INTO v_test_existenta
   FROM SOFER
   WHERE nume = p_nume_sofer;


   IF v_test_existenta = 0 THEN
       RETURN 'EROARE: Soferul ' || p_nume_sofer || ' nu exista in baza de date.';
   END IF;


   SELECT e.nume
   INTO v_nume_echipa
   FROM ECHIPA e
            JOIN CONTRACT_SOFER cs ON e.id_echipa = cs.id_echipa
            JOIN SOFER s ON cs.id_sofer = s.id_sofer
            JOIN SEZON sz ON cs.id_sezon = sz.id_sezon
   WHERE s.nume = p_nume_sofer
     AND sz.an = p_an_sezon;


   RETURN v_nume_echipa;


EXCEPTION
   WHEN NO_DATA_FOUND THEN
       RETURN 'EROARE: Soferul exista, dar nu are contract in anul ' || p_an_sezon;


   WHEN TOO_MANY_ROWS THEN
       RETURN 'EROARE: Date multiple identificate pentru acest sofer in anul ' || p_an_sezon;


   WHEN OTHERS THEN
       RETURN 'EROARE NEASTEPTATA: ' || SQLERRM;
END;
/

CREATE OR REPLACE PROCEDURE verifica_acoperire_sponsor (
   p_nume_sofer   VARCHAR2,
   p_nume_sponsor VARCHAR2,
   p_an_sezon     NUMBER
) IS
   v_salariu        NUMBER(12, 2);
   v_suma_sponsor   NUMBER(12, 2);
   v_nume_echipa    VARCHAR2(100);


   e_salariu_depasit EXCEPTION;
   e_parteneriat_mic    EXCEPTION;
BEGIN
   SELECT cs.salariu, spz.suma, e.nume
   INTO v_salariu, v_suma_sponsor, v_nume_echipa
   FROM SOFER s
            JOIN CONTRACT_SOFER cs ON s.id_sofer = cs.id_sofer
            JOIN ECHIPA e          ON cs.id_echipa = e.id_echipa
            JOIN SEZON sz          ON cs.id_sezon = sz.id_sezon
            JOIN SPONSORIZARE spz  ON (e.id_echipa = spz.id_echipa AND sz.id_sezon = spz.id_sezon)
            JOIN SPONSOR sp        ON spz.id_sponsor = sp.id_sponsor
   WHERE s.nume = p_nume_sofer
     AND sp.nume = p_nume_sponsor
     AND sz.an = p_an_sezon;


   IF v_suma_sponsor < 10000000 THEN
       RAISE e_parteneriat_mic;
   END IF;


   IF v_salariu > v_suma_sponsor THEN
       RAISE e_salariu_depasit;
   END IF;


   DBMS_OUTPUT.PUT_LINE('Echipa: ' || v_nume_echipa);
   DBMS_OUTPUT.PUT_LINE('Pilot: ' || p_nume_sofer || ' (Salariu: ' || v_salariu || ')');
   DBMS_OUTPUT.PUT_LINE('Sponsor: ' || p_nume_sponsor || ' (Suma: ' || v_suma_sponsor || ')');
   DBMS_OUTPUT.PUT_LINE('Status: Salariul este acoperit integral de acest sponsor.');


EXCEPTION
   WHEN e_salariu_depasit THEN
       DBMS_OUTPUT.PUT_LINE('EROARE: Salariul lui ' || p_nume_sofer || ' depaseste suma de la ' || p_nume_sponsor);


   WHEN e_parteneriat_mic THEN
       DBMS_OUTPUT.PUT_LINE('INFO: Sponsorul ' || p_nume_sponsor || ' ofera sub 10M, parteneriat prea mic.');


   WHEN NO_DATA_FOUND THEN
       DBMS_OUTPUT.PUT_LINE('EROARE: Nu s-au gasit date pentru combinatia Pilot-Sponsor-An.');


   WHEN OTHERS THEN
       DBMS_OUTPUT.PUT_LINE('EROARE NEASTEPTATA: ' || SQLERRM);
END;
/

CREATE OR REPLACE TRIGGER trg_istoric_rezultate_fix
   BEFORE UPDATE OR DELETE ON REZULTAT
BEGIN
   RAISE_APPLICATION_ERROR(-20001, 'Eroare: Rezultatele curselor sunt oficiale si nu mai pot fi modificate sau sterse dupa adaugare!');


END;
/

CREATE OR REPLACE TRIGGER trg_protectie_salariu_sofer
   BEFORE UPDATE OF salariu ON CONTRACT_SOFER
   FOR EACH ROW
BEGIN
   IF :NEW.salariu < :OLD.salariu THEN
       RAISE_APPLICATION_ERROR(-20002, 'Eroare: Salariul pilotului nu poate fi micsorat! ' ||
                                       'Salariu actual: ' || :OLD.salariu ||
                                       ', Salariu propus: ' || :NEW.salariu);


   END IF;
END;
/

CREATE OR REPLACE PACKAGE pkg_management_f1 AS
   TYPE t_team_stats IS RECORD (
                                   nume_echipa    VARCHAR2(100),
                                   total_salarii  NUMBER(15, 2),
                                   total_venituri NUMBER(15, 2),
                                   numar_soferi   NUMBER(5)
                               );


   TYPE t_driver_list IS TABLE OF VARCHAR2(100);


   FUNCTION get_venituri_sponsor(p_id_echipa NUMBER, p_id_sezon NUMBER) RETURN NUMBER;
   FUNCTION get_cheltuieli_salarii(p_id_echipa NUMBER, p_id_sezon NUMBER) RETURN NUMBER;


   PROCEDURE adauga_contract_bugetat(
       p_id_sofer  NUMBER,
       p_id_echipa NUMBER,
       p_id_sezon  NUMBER,
       p_salariu   NUMBER
   );


   PROCEDURE generare_raport_echipa(p_id_echipa NUMBER, p_id_sezon NUMBER);
END pkg_management_f1;
/

CREATE OR REPLACE PACKAGE BODY pkg_management_f1 AS


   FUNCTION get_venituri_sponsor(p_id_echipa NUMBER, p_id_sezon NUMBER) RETURN NUMBER IS
       v_venit NUMBER(15, 2) := 0;
   BEGIN
       SELECT SUM(suma) INTO v_venit
       FROM SPONSORIZARE
       WHERE id_echipa = p_id_echipa AND id_sezon = p_id_sezon;
       RETURN NVL(v_venit, 0);
   END get_venituri_sponsor;


   FUNCTION get_cheltuieli_salarii(p_id_echipa NUMBER, p_id_sezon NUMBER) RETURN NUMBER IS
       v_total NUMBER(15, 2) := 0;
   BEGIN
       SELECT SUM(salariu) INTO v_total
       FROM CONTRACT_SOFER
       WHERE id_echipa = p_id_echipa AND id_sezon = p_id_sezon;
       RETURN NVL(v_total, 0);
   END get_cheltuieli_salarii;


   PROCEDURE adauga_contract_bugetat(
       p_id_sofer  NUMBER,
       p_id_echipa NUMBER,
       p_id_sezon  NUMBER,
       p_salariu   NUMBER
   ) IS
       v_venit_disponibil NUMBER(15, 2);
       v_salarii_actuale  NUMBER(15, 2);
   BEGIN
       v_venit_disponibil := get_venituri_sponsor(p_id_echipa, p_id_sezon);
       v_salarii_actuale  := get_cheltuieli_salarii(p_id_echipa, p_id_sezon);


       IF (v_salarii_actuale + p_salariu) <= v_venit_disponibil THEN
           INSERT INTO CONTRACT_SOFER (id_sofer, id_echipa, id_sezon, salariu)
           VALUES (p_id_sofer, p_id_echipa, p_id_sezon, p_salariu);
           DBMS_OUTPUT.PUT_LINE('Contract adaugat cu succes pentru soferul ' || p_id_sofer);
       ELSE
           DBMS_OUTPUT.PUT_LINE('EROARE: Buget insuficient! Venituri: ' || v_venit_disponibil ||
                                ', Salarii estimate: ' || (v_salarii_actuale + p_salariu) || ', Mai este nevoie de '
                               || ((v_salarii_actuale + p_salariu) - v_venit_disponibil) || ' pentru a acoperi salariul.');
       END IF;
   END adauga_contract_bugetat;


   PROCEDURE generare_raport_echipa(p_id_echipa NUMBER, p_id_sezon NUMBER) IS
       v_stats t_team_stats;
       v_soferi t_driver_list;
   BEGIN
       SELECT nume INTO v_stats.nume_echipa FROM ECHIPA WHERE id_echipa = p_id_echipa;
       v_stats.total_venituri := get_venituri_sponsor(p_id_echipa, p_id_sezon);
       v_stats.total_salarii  := get_cheltuieli_salarii(p_id_echipa, p_id_sezon);


       SELECT s.nume
           BULK COLLECT INTO v_soferi
       FROM SOFER s
                JOIN CONTRACT_SOFER cs ON s.id_sofer = cs.id_sofer
       WHERE cs.id_echipa = p_id_echipa AND cs.id_sezon = p_id_sezon;


       v_stats.numar_soferi := v_soferi.COUNT;


       DBMS_OUTPUT.PUT_LINE('RAPORT ECHIPA: ' || v_stats.nume_echipa);
       DBMS_OUTPUT.PUT_LINE('Venituri Sponsorizari: ' || v_stats.total_venituri);
       DBMS_OUTPUT.PUT_LINE('Cheltuieli Salariale: ' || v_stats.total_salarii);
       DBMS_OUTPUT.PUT_LINE('Numar soferi activi: ' || v_stats.numar_soferi);


       IF v_soferi.COUNT > 0 THEN
           FOR i IN v_soferi.FIRST..v_soferi.LAST LOOP
                   DBMS_OUTPUT.PUT_LINE('  - Pilot: ' || v_soferi(i));
               END LOOP;
       END IF;
   END generare_raport_echipa;


END pkg_management_f1;
/
