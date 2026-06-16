DROP SCHEMA IF EXISTS examen CASCADE;
CREATE SCHEMA examen;
SET search_path TO examen;


CREATE TABLE examens (
    id             SERIAL      PRIMARY KEY,
    code           CHAR(8)     UNIQUE NOT NULL  CHECK ( code SIMILAR TO 'BINV[0-9][0-9][0-9][0-9]'),
    nom            VARCHAR(50) NOT NULL         CHECK ( nom != '' ),
    bloc           INT         NOT NULL         CHECK ( bloc BETWEEN 1 AND 3 ),
    date           DATE        NOT NULL,
    nbEtudiant     INT         NOT NULL         CHECK ( nbEtudiant > 0 ),
    complet        BOOLEAN     NOT NULL         DEFAULT FALSE,
    surMachine     BOOLEAN     NOT NULL
);

CREATE TABLE locaux (
    id                 SERIAL       PRIMARY KEY ,
    nom                VARCHAR(50)  NOT NULL  UNIQUE CHECK ( nom <> '' ),
    nbPlaces           INT          NOT NULL CHECK ( nbPlaces > 0 ),
    machineDisponible  BOOLEAN      NOT NULL
);

CREATE TABLE reservations (
    examen INTEGER REFERENCES examens(id) NOT NULL ,
    local  INTEGER REFERENCES locaux(id) NOT NULL ,
    PRIMARY KEY (examen , local)
);


-- PROCEDURE STOCKER

CREATE OR REPLACE FUNCTION ajouterReservation ( _nom VARCHAR(50) , _code CHAR(8))
    RETURNS INTEGER AS $$
DECLARE
_id_examen INTEGER;
_id_local  INTEGER;
_totalReservation INTEGER;
BEGIN

    _id_local  := (SELECT l.id  FROM locaux l  WHERE l.nom = _nom);
    _id_examen := (SELECT e.id  FROM examens e WHERE e.code = _code);

    INSERT INTO reservations VALUES (_id_examen , _id_local);

    _totalReservation := (SELECT COUNT(r.examen)
                          FROM locaux l , reservations r , examens e
                          WHERE l.id = r.local
                            AND r.examen = e.id
                            AND e.complet = TRUE
                            AND l.id = _id_local);

    RETURN _totalReservation;
END;
$$ LANGUAGE plpgsql;

-- TRIGGER

CREATE OR REPLACE FUNCTION verifierReservation ()
RETURNS TRIGGER AS $$
DECLARE
_surMachine BOOLEAN;
_machineDisponible BOOLEAN;
_somme INTEGER;
_nbEtudiant INTEGER;
_date DATE;
BEGIN

    _surMachine := (SELECT e.surMachine FROM examens e WHERE e.id = NEW.examen );
    _machineDisponible := (SELECT l.machineDisponible FROM locaux l WHERE l.id = NEW.local);

    IF _surMachine = TRUE AND _machineDisponible = FALSE THEN
        RAISE EXCEPTION 'Pas de machine disponible pour cette examen dans se local';
    end if;

    IF (SELECT e.complet FROM examens e WHERE e.id = NEW.examen) THEN
        RAISE EXCEPTION 'Lexamen est completement reserve';
    END IF;

    _date := (SELECT e.date FROM examens e WHERE e.id = NEW.examen);

    IF EXISTS(SELECT * FROM examens e , reservations r WHERE e.id = r.examen AND r.local = NEW.local AND e.date = _date AND e.id != NEW.examen)
    THEN RAISE EXCEPTION
        'Il existe deja une reservation pour un autre examen dans le local le meme jour';
    END IF;

    _somme := (SELECT coalesce(SUM(l.nbPlaces), 0)
               FROM locaux l , reservations r
               WHERE l.id = r.local AND r.examen = NEW.examen);

    _somme := _somme + (
        SELECT l.nbPlaces
        FROM locaux l
        WHERE l.id = NEW.local
    );

    _nbEtudiant := (SELECT e.nbEtudiant FROM examens e WHERE e.id = NEW.examen);

    IF _somme >= _nbEtudiant THEN
         UPDATE examens SET complet = TRUE WHERE id = NEW.examen;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;



-- OBLIGATOIRE

CREATE TRIGGER trigger_verifierReservation
BEFORE INSERT ON reservations
FOR EACH ROW
EXECUTE FUNCTION verifierReservation();

-- INSERT

INSERT INTO examens VALUES (DEFAULT, 'BINV2040','SQL',1,'2025-12-25',150,FALSE,TRUE);
INSERT INTO locaux VALUES  (DEFAULT, 'B05',30,TRUE);
INSERT INTO locaux VALUES  (DEFAULT, 'B26',60,FALSE);
INSERT INTO locaux VALUES  (DEFAULT, 'B50',10,TRUE);
INSERT INTO locaux VALUES  (DEFAULT, 'B48',70,TRUE);

-- ON TESTE LA FONCTION AJOUTER
--OK
SELECT ajouterReservation('B05' , 'BINV2040');
--NO
SELECT ajouterReservation('B26','BINV2040');


-- TEST EXAMEN DEJA COMPLET
SELECT ajouterReservation('B48', 'BINV2040');
SELECT ajouterReservation('B50','BINV2040');
SELECT ajouterReservation('B05', 'BINV2040');


SELECT  * FROM locaux;
SELECT * FROM examens;
SELECT * FROM reservations;