/* =====================================================================
   LIMPIEZA DE PRODUCTOS Y DEPARTAMENTOS  -  PDVDATA.fdb (Firebird 2.5)
   ---------------------------------------------------------------------
   ANTES DE CORRER:
     1. Cierra el punto de venta.
     2. Haz una COPIA de PDVDATA.fdb (por si algo sale mal).
     3. Abre la base en FlameRobin / IBExpert y ejecuta este script.
        Si aparece cualquier error, NO hagas COMMIT: haz ROLLBACK y
        mandame el mensaje de error.
   Al final revisa los conteos (paso 6) y si todo se ve bien, COMMIT.
   ===================================================================== */

SET TERM ^ ;

/* ---------------------------------------------------------------
   PASO 0 (opcional) - ver cuantos productos se van a afectar
   --------------------------------------------------------------- */
-- SELECT COUNT(*) FROM PRODUCTOS
--  WHERE (DESCRIPCION IS NULL OR TRIM(DESCRIPCION) = '')
--    AND (PVENTA IS NULL OR PVENTA = 0)^

/* ---------------------------------------------------------------
   PASO 1 - borrar productos SIN nombre y SIN precio
   --------------------------------------------------------------- */
DELETE FROM PRODUCTOS
 WHERE (DESCRIPCION IS NULL OR TRIM(DESCRIPCION) = '')
   AND (PVENTA IS NULL OR PVENTA = 0)^

/* ---------------------------------------------------------------
   PASO 2 - borrar duplicados (mismo nombre, sin importar mayusculas
            ni espacios). Se queda el de CODIGO menor.
   --------------------------------------------------------------- */
DELETE FROM PRODUCTOS P
 WHERE P.DESCRIPCION IS NOT NULL AND TRIM(P.DESCRIPCION) <> ''
   AND EXISTS (SELECT 1 FROM PRODUCTOS Q
                WHERE UPPER(TRIM(Q.DESCRIPCION)) = UPPER(TRIM(P.DESCRIPCION))
                  AND Q.CODIGO < P.CODIGO)^

/* ---------------------------------------------------------------
   PASO 3 - crear los departamentos que falten
   --------------------------------------------------------------- */
EXECUTE BLOCK AS
  DECLARE VARIABLE N VARCHAR(60);
BEGIN
  FOR SELECT NOMBRE FROM (
        SELECT 'TRUPER'         AS NOMBRE FROM RDB$DATABASE UNION ALL
        SELECT 'ABARROTES'      FROM RDB$DATABASE UNION ALL
        SELECT 'PEPSI'          FROM RDB$DATABASE UNION ALL
        SELECT 'BARCEL'         FROM RDB$DATABASE UNION ALL
        SELECT 'SABRITAS'       FROM RDB$DATABASE UNION ALL
        SELECT 'GAMESA'         FROM RDB$DATABASE UNION ALL
        SELECT 'PAN DULCE'      FROM RDB$DATABASE UNION ALL
        SELECT 'TORTILLAS'      FROM RDB$DATABASE UNION ALL
        SELECT 'NO REGISTRADOS' FROM RDB$DATABASE) INTO :N
  DO
    IF (NOT EXISTS (SELECT 1 FROM DEPARTAMENTOS
                     WHERE UPPER(TRIM(NOMBRE)) = :N)) THEN
      INSERT INTO DEPARTAMENTOS (NOMBRE) VALUES (:N);
END^

/* ---------------------------------------------------------------
   PASO 4 - acomodar productos por palabras en el nombre.
            Primero TODOS a NO REGISTRADOS; luego cada marca toma
            los suyos. Lo que no coincida se queda en NO REGISTRADOS.
            (Se busca palabra completa: ' '||nombre||' ')
   --------------------------------------------------------------- */
EXECUTE BLOCK AS
  DECLARE VARIABLE D_NOREG   INTEGER;
  DECLARE VARIABLE D_TRUPER  INTEGER;
  DECLARE VARIABLE D_TORT    INTEGER;
  DECLARE VARIABLE D_PAN     INTEGER;
  DECLARE VARIABLE D_PEPSI   INTEGER;
  DECLARE VARIABLE D_BARCEL  INTEGER;
  DECLARE VARIABLE D_SABRI   INTEGER;
  DECLARE VARIABLE D_GAMESA  INTEGER;
  DECLARE VARIABLE D_ABARR   INTEGER;
BEGIN
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'NO REGISTRADOS' INTO :D_NOREG;
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'TRUPER'         INTO :D_TRUPER;
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'TORTILLAS'      INTO :D_TORT;
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'PAN DULCE'      INTO :D_PAN;
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'PEPSI'          INTO :D_PEPSI;
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'BARCEL'         INTO :D_BARCEL;
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'SABRITAS'       INTO :D_SABRI;
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'GAMESA'         INTO :D_GAMESA;
  SELECT MIN(ID) FROM DEPARTAMENTOS WHERE UPPER(TRIM(NOMBRE)) = 'ABARROTES'      INTO :D_ABARR;

  /* todos a NO REGISTRADOS */
  UPDATE PRODUCTOS SET DEPT = :D_NOREG;

  /* TRUPER (herramienta) */
  UPDATE PRODUCTOS SET DEPT = :D_TRUPER WHERE DEPT = :D_NOREG AND (
       ' '||UPPER(DESCRIPCION)||' ' LIKE '% TRUPER %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PRETUL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% FOSET %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% VOLTECK %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% HERMEX %');

  /* TORTILLAS */
  UPDATE PRODUCTOS SET DEPT = :D_TORT WHERE DEPT = :D_NOREG AND (
       ' '||UPPER(DESCRIPCION)||' ' LIKE '% TORTILLA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% TORTILLAS %');

  /* PEPSI (refrescos y bebidas PepsiCo) */
  UPDATE PRODUCTOS SET DEPT = :D_PEPSI WHERE DEPT = :D_NOREG AND (
       ' '||UPPER(DESCRIPCION)||' ' LIKE '% PEPSI %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% 7UP %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% 7 UP %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SEVEN UP %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% MIRINDA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% MANZANITA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SANGRIA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SQUIRT %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% GATORADE %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% H2OH %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% EPURA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% LIPTON %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PASO DE LOS TOROS %');

  /* BARCEL */
  UPDATE PRODUCTOS SET DEPT = :D_BARCEL WHERE DEPT = :D_NOREG AND (
       ' '||UPPER(DESCRIPCION)||' ' LIKE '% BARCEL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% TAKIS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% RUNNERS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% HOT NUTS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% WAPAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% KACANG %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CHIPS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PAPATINAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% TOREADAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PISTACHOS %');

  /* SABRITAS */
  UPDATE PRODUCTOS SET DEPT = :D_SABRI WHERE DEPT = :D_NOREG AND (
       ' '||UPPER(DESCRIPCION)||' ' LIKE '% SABRITAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SABRITONES %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% RUFFLES %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% DORITOS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CHEETOS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% FRITOS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% TOSTITOS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CRUJITOS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% RANCHERITOS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PAKETAXO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% POFFETS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CHURRUMAIS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% QUESABRITAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SANTITAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% LAYS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PEPSICO %');

  /* GAMESA (galletas) */
  UPDATE PRODUCTOS SET DEPT = :D_GAMESA WHERE DEPT = :D_NOREG AND (
       ' '||UPPER(DESCRIPCION)||' ' LIKE '% GAMESA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% EMPERADOR %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% MARIAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CHOKIS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% ARCOIRIS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% FLORENTINAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CREMAX %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% MAMUT %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SALADITAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CRACKETS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% POPS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% TRIKITRAKES %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% GALLETA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% GALLETAS %');

  /* PAN DULCE */
  UPDATE PRODUCTOS SET DEPT = :D_PAN WHERE DEPT = :D_NOREG AND (
       ' '||UPPER(DESCRIPCION)||' ' LIKE '% PAN %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CONCHA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% DONA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% BIMBO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% MARINELA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% GANSITO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PINGUINOS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% NITO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% MANTECADAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PANQUE %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% ROLES %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% BOLILLO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% TIA ROSA %');

  /* ABARROTES (basicos de despensa, limpieza, lacteos, etc.) */
  UPDATE PRODUCTOS SET DEPT = :D_ABARR WHERE DEPT = :D_NOREG AND (
       ' '||UPPER(DESCRIPCION)||' ' LIKE '% ARROZ %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% FRIJOL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% ACEITE %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% AZUCAR %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SAL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% HARINA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% LECHE %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% HUEVO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% ATUN %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SOPA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PASTA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CAFE %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% NESCAFE %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CHILES %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SALSA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% MAYONESA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CONSOME %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% AVENA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CEREAL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% JABON %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% DETERGENTE %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CLORO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SUAVITEL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% FABULOSO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PINOL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PAPEL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SERVILLETAS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% SHAMPOO %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% PASTA DENTAL %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% CERILLOS %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% VELADORA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% LA COSTENA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% HERDEZ %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% LALA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% NESTLE %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% KNORR %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% MAIZENA %'
    OR ' '||UPPER(DESCRIPCION)||' ' LIKE '% VINAGRE %');
END^

/* ---------------------------------------------------------------
   PASO 5 - borrar los demas departamentos (ya no tienen productos)
   --------------------------------------------------------------- */
DELETE FROM DEPARTAMENTOS
 WHERE UPPER(TRIM(NOMBRE)) NOT IN ('TRUPER','ABARROTES','PEPSI','BARCEL',
       'SABRITAS','GAMESA','PAN DULCE','TORTILLAS','NO REGISTRADOS')^

/* duplicados de departamento con el mismo nombre (se queda el ID menor) */
DELETE FROM DEPARTAMENTOS D
 WHERE EXISTS (SELECT 1 FROM DEPARTAMENTOS E
                WHERE UPPER(TRIM(E.NOMBRE)) = UPPER(TRIM(D.NOMBRE))
                  AND E.ID < D.ID)^

SET TERM ; ^

/* ---------------------------------------------------------------
   PASO 6 - revisar resultado. Si se ve bien:  COMMIT;
   --------------------------------------------------------------- */
SELECT D.NOMBRE, COUNT(P.CODIGO) AS PRODUCTOS
  FROM DEPARTAMENTOS D
  LEFT JOIN PRODUCTOS P ON P.DEPT = D.ID
 GROUP BY D.NOMBRE
 ORDER BY D.NOMBRE;

-- COMMIT;
