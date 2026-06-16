DROP SCHEMA IF EXISTS examen2025 CASCADE;
CREATE SCHEMA examen2025;
ALTER SCHEMA examen2025 RENAME TO examen2024;
SET search_path TO examen2024;

CREATE TABLE formations (
    id                  SERIAL PRIMARY KEY,
    niveau              INTEGER NOT NULL CHECK ( niveau BETWEEN 1 AND 5),
    date_formation      DATE    NOT NULL ,
    nb_max_participants INTEGER NOT NULL CHECK ( nb_max_participants >= 1 ),
    cloture             BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE participants (
    id                  SERIAL PRIMARY KEY ,
    nom                 VARCHAR (100) NOT NULL CHECK ( trim(nom) <> ''),
    prenom              VARCHAR (100) NOT NULL CHECK ( trim(prenom) <> ''),
    nationalite         VARCHAR(100)  NOT NULL CHECK ( trim(nationalite) <> '')
);

CREATE TABLE inscriptions (
    id_participant INTEGER NOT NULL REFERENCES participants(id),
    id_formation   INTEGER NOT NULL REFERENCES formations(id),
    PRIMARY KEY (id_participant , id_formation)
);

CREATE OR REPLACE FUNCTION ajouter_inscription(
    _id_participant INTEGER,
    _id_formation   INTEGER
)
RETURNS INTEGER AS $$
DECLARE
_nb_inscrit_niveau INTEGER;
_niveau INTEGER;
BEGIN

    INSERT INTO inscriptions (id_participant, id_formation)
    VALUES (_id_participant , _id_formation);

    _niveau := (SELECT f.niveau
                FROM formations f
                WHERE f.id = _id_formation);

    _nb_inscrit_niveau := (SELECT COUNT(DISTINCT i.id_participant)
                           FROM formations f , inscriptions i
                           WHERE f.id = i.id_formation
                             AND f.niveau = _niveau);

    return _nb_inscrit_niveau;

END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION tg_inscription ()
RETURNS TRIGGER AS $$
DECLARE
_cloture BOOLEAN;
_date DATE;
_niveau INTEGER;
_nb_participant_inscrit INTEGER;
_nb_max_participant INTEGER;
BEGIN

    _cloture := (SELECT f.cloture
                 FROM formations f
                 WHERE f.id = NEW.id_formation);

    IF _cloture = TRUE THEN
        RAISE EXCEPTION 'Les inscriptions sont cloturées';
    END IF;

    _date := (SELECT f.date_formation
              FROM formations f
              WHERE f.id = NEW.id_formation);

    IF _date < CURRENT_DATE THEN
        RAISE EXCEPTION 'La date de formation est passée';
    END IF;

    _niveau := (SELECT f.niveau
                FROM formations f
                WHERE f.id = NEW.id_formation);

    IF _niveau > 1 AND NOT EXISTS (
        SELECT 1
        FROM inscriptions i , formations f
        WHERE   i.id_formation = f.id
            AND i.id_participant = NEW.id_participant
            AND f.niveau = _niveau - 1 AND f.date_formation < _date
    ) THEN
        RAISE EXCEPTION 'Le participant n''a pas d''inscription à une formation de niveau strictement inférieur avant cette formation';
    END IF;

    _nb_participant_inscrit := (SELECT COUNT(DISTINCT i.id_participant)
                                FROM inscriptions i
                                WHERE i.id_formation = NEW.id_formation );

    _nb_max_participant := (SELECT f.nb_max_participants
                            FROM formations f
                            WHERE f.id = NEW.id_formation);

    IF _nb_participant_inscrit + 1 >= _nb_max_participant THEN
        UPDATE formations
        SET cloture  = TRUE
        WHERE id = NEW.id_formation;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_inscription BEFORE INSERT ON inscriptions
FOR EACH ROW EXECUTE PROCEDURE tg_inscription();

INSERT INTO participants (nom, prenom, nationalite) VALUES
 ('Mellah' , 'Asma'  , 'Marocaine'),
 ('Mellah' , 'Hajar' , 'Marocaine'),
 ('Hoang'  ,'Kim'    ,'Japonais');

INSERT INTO formations (niveau, date_formation, nb_max_participants) VALUES
(1, CURRENT_DATE - 10 , 2) , -- DATE PASSEE DONC DOIT ECHOUEYY
(2 , CURRENT_DATE + 10, 5) ,
(3, CURRENT_DATE + 50, 15),
(1,CURRENT_DATE + 5, 2);


SELECT ajouter_inscription(1,1); -- E-C-H-O-U-E-YYYYY
SELECT ajouter_inscription(1,2); -- E-C-H-O-U-E-YYYYY
SELECT ajouter_inscription(1,7); -- OKEYYYY
