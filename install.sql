WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON

@@sql/01_schema.sql
@@sql/02_demo_data.sql
@@sql/03_logic.sql

DECLARE
    errors_found NUMBER;
BEGIN
    SELECT COUNT(*) INTO errors_found
    FROM user_errors
    WHERE attribute = 'ERROR'
      AND name IN (
          'T_NUME_PILOTI', 'CALCULEAZA_RAPORT_SEZON', 'RAPORT_ECHIPE_SOFERI',
          'GASESTE_ECHIPA_SOFER', 'VERIFICA_ACOPERIRE_SPONSOR',
          'TRG_ISTORIC_REZULTATE_FIX', 'TRG_PROTECTIE_SALARIU_SOFER',
          'PKG_MANAGEMENT_F1'
      );
    IF errors_found > 0 THEN
        RAISE_APPLICATION_ERROR(-20999, 'PL/SQL compilation failed. Inspect USER_ERRORS.');
    END IF;
END;
/

@@sql/04_examples.sql
