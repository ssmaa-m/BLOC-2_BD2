DROP SCHEMA IF EXISTS J2023 CASCADE;
CREATE SCHEMA J2023;
SET search_path TO J2023;

CREATE TABLE examens (
    id                  SERIAL NOT NULL PRIMARY KEY ,
    code                CHAR(8) NOT NULL UNIQUE CHECK ( code SIMILAR TO 'BINV[0-9][0-9][0-9][0-9]'),
    nom                 VARCHAR(100) NOT NULL CHECK ( nom <> trim('') ),
    bloc                INTEGER NOT NULL CHECK ( bloc BETWEEN 1 AND 3),
    date                DATE NOT NULL ,
    nb_etudiant_inscrit INTEGER NOT NULL CHECK ( nb_etudiant_inscrit >= 0 ),
    complet             BOOLEAN NOT NULL DEFAULT FALSE,
    surMachine          BOOLEAN NOT NULL
);

CREATE TABLE locaux (
    id               SERIAL NOT NULL PRIMARY KEY ,
    nom              VARCHAR(100) NOT NULL UNIQUE CHECK ( nom <> trim('') ),
    nb_places        INTEGER NOT NULL CHECK ( nb_places > 0 ),
    contientMachine  BOOLEAN NOT NULL
);

CREATE TABLE reservations (
    id_local  INTEGER NOT NULL REFERENCES locaux(id),
    id_examen INTEGER NOT NULL REFERENCES examens(id),
    PRIMARY KEY (id_local , id_examen)
);


CREATE OR REPLACE FUNCTION insert_reservation (
    _nom_local VARCHAR(100),
    _code_examen CHAR(8)
)
RETURNS INTEGER AS $$
DECLARE
_nb_total_reservation INTEGER;
_id_local INTEGER;
_id_examen INTEGER;
BEGIN

    _id_local := (SELECT l.id
                    FROM locaux l
                    WHERE l.nom = _nom_local);
    _id_examen := (SELECT e.id
                    FROM examens e
                    WHERE e.code = _code_examen);

    INSERT INTO reservations (id_local, id_examen) VALUES (_id_local , _id_examen);

    _nb_total_reservation := (SELECT COUNT(r.id_examen)
                             FROM reservations r  , examens e
                             WHERE r.id_examen = e.id AND
                                   r.id_local = _id_local AND
                                   e.complet = TRUE);

    RETURN _nb_total_reservation;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION check_reservation ()
RETURNS TRIGGER AS $$
DECLARE
_surMachine        BOOLEAN;
_machineDisponible BOOLEAN;
_complet           BOOLEAN;
_date              DATE;
BEGIN

    _surMachine := (SELECT e.surMachine
                    FROM examens e
                    WHERE e.id = NEW.id_examen);
    _machineDisponible := (SELECT l.contientMachine
                            FROM locaux l
                            WHERE l.id = NEW.id_local);

    IF _surMachine = TRUE AND _machineDisponible = FALSE THEN
        RAISE EXCEPTION 'Un examen se deroulant sur machine dois se faire dans un local avec machine disponible';
    END IF;

    _complet := (SELECT e.complet
                 FROM examens e
                 WHERE e.id = NEW.id_examen);

    IF _complet = TRUE THEN
        RAISE EXCEPTION 'Cet examen est complet';
    END IF;

    _date := (SELECT e.date
              FROM examens e
              WHERE e.id = NEW.id_examen);

    IF EXISTS(SELECT 1
              FROM reservations r , examens e
              WHERE r.id_examen = e.id        AND
                    e.id != NEW.id_examen     AND
                    r.id_local = NEW.id_local AND
                    e.date = _date) THEN
        RAISE EXCEPTION 'Il existe deja une reservation pour un autre examen dans le local le meme jour';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_bf_insert_reservation
BEFORE INSERT ON reservations
FOR EACH ROW EXECUTE PROCEDURE check_reservation();

CREATE OR REPLACE FUNCTION check_update_complet ()
RETURNS TRIGGER AS $$
DECLARE
_nb_total_place INTEGER;
_nb_etudiant_inscrit INTEGER;
BEGIN

    _nb_total_place := (SELECT coalesce(SUM(l.nb_places) , 0)
                        FROM locaux l  , reservations r
                        WHERE l.id = r.id_local AND
                              r.id_examen = NEW.id_examen);

    _nb_etudiant_inscrit := (SELECT e.nb_etudiant_inscrit
                             FROM examens e
                             WHERE e.id = NEW.id_examen);

    IF _nb_total_place >= _nb_etudiant_inscrit THEN
        UPDATE examens SET complet = TRUE WHERE id = NEW.id_examen;
    END IF ;

    RETURN NEW;
END;

$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_af_insert_reservation
AFTER INSERT ON reservations
FOR EACH ROW EXECUTE PROCEDURE check_update_complet();

CREATE VIEW examens_bloc (bloc , nom , date , nb_locaux)
AS SELECT e.bloc , e.nom , e.date , COUNT(r.id_local)
    FROM examens e
    LEFT JOIN reservations r on e.id = r.id_examen
    GROUP BY e.bloc, e.nom, e.date;

