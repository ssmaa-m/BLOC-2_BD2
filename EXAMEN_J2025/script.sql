DROP SCHEMA IF EXISTS J2025 CASCADE;
CREATE SCHEMA J2025;
SET search_path TO J2025;

CREATE TABLE enfants (
    id                    SERIAL NOT NULL PRIMARY KEY ,
    nom                   VARCHAR (100) NOT NULL CHECK ( nom <> trim('') ),
    prenom                VARCHAR (100) NOT NULL CHECK ( prenom <> trim('')),
    sexe                  CHAR(1)       NOT NULL CHECK ( sexe IN ('M' , 'F')),
    nb_stage_inscrit      INTEGER       NOT NULL check (nb_stage_inscrit >= 0)
);

CREATE TABLE stages (
    id                    SERIAL NOT NULL PRIMARY KEY,
    intitule              VARCHAR(100) NOT NULL CHECK ( intitule <> trim('')),
    sport                 VARCHAR(100) NOT NULL CHECK ( sport <> trim('')),
    numero_semaine        INTEGER      NOT NULL CHECK ( numero_semaine BETWEEN 1 AND 7),
    nb_max_participant    INTEGER      NOT NULL CHECK ( nb_max_participant > 0),
    sexe                  CHAR(1)      NOT NULL CHECK ( sexe IN ('M' , 'F'))
);

CREATE TABLE inscriptions (
    id_enfant      INTEGER NOT NULL REFERENCES enfants(id),
    id_stage       INTEGER NOT NULL REFERENCES stages(id),
    PRIMARY KEY (id_enfant , id_stage)
);


CREATE OR REPLACE FUNCTION ajouter_inscription (_id_enfant INTEGER, _id_stage  INTEGER )
RETURNS INTEGER AS $$
DECLARE
_nb_total_inscrits INTEGER;
_numero_semaine    INTEGER;
BEGIN
    _numero_semaine    := (SELECT numero_semaine FROM stages WHERE id = _id_stage);

    INSERT INTO inscriptions (id_enfant, id_stage) VALUES (_id_enfant, _id_stage);

    _nb_total_inscrits := (SELECT COUNT(DISTINCT i.id_enfant)
                           FROM inscriptions i , stages s
                           WHERE i.id_stage = s.id      AND
                                 s.numero_semaine = _numero_semaine);
    RETURN _nb_total_inscrits;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION verifier_inscription ()
RETURNS TRIGGER AS $$
DECLARE
_genreEnfant CHAR;
_genreStage  CHAR;
_semaineStage INTEGER;
_nb_total_inscrit INTEGER;
_nb_max_inscription INTEGER;
BEGIN
    _genreEnfant := (SELECT e.sexe
                     FROM enfants e
                     WHERE e.id = NEW.id_enfant);

    _genreStage := (SELECT s.sexe
                    FROM stages s
                    WHERE s.id = NEW.id_stage);

    IF _genreEnfant != _genreStage THEN
        RAISE EXCEPTION 'Le sexe de enfant est different du sexe du stage';
    END IF;

    _semaineStage := (SELECT s.numero_semaine
                      FROM stages s
                      WHERE s.id = NEW.id_stage);
    IF EXISTS(SELECT 1
              FROM inscriptions i , stages s
              WHERE i.id_stage = s.id AND
                    i.id_enfant = NEW.id_enfant AND
                    s.numero_semaine = _semaineStage) THEN
        RAISE EXCEPTION 'Un enfant ne peut pas sinscrire a dautre stage pour une meme semaine';
    END IF ;

    _nb_total_inscrit := (SELECT COUNT(DISTINCT i.id_enfant)
                          FROM inscriptions i
                          WHERE i.id_stage = NEW.id_stage);

    _nb_max_inscription := (SELECT s.nb_max_participant
                            FROM stages s
                            WHERE s.id = NEW.id_stage);

    IF _nb_total_inscrit >= _nb_max_inscription THEN
        RAISE EXCEPTION 'Le stage est complet';
    END IF ;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER tg_verifier_inscription BEFORE INSERT ON inscriptions
FOR EACH ROW EXECUTE PROCEDURE verifier_inscription ();

CREATE OR REPLACE FUNCTION tg_update_nb_max_enfant ()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE enfants SET nb_stage_inscrit = nb_stage_inscrit + 1 WHERE id = NEW.id_enfant;
    RETURN NEW;
END;
 $$ LANGUAGE plpgsql;

CREATE TRIGGER tg_verifier_update AFTER INSERT ON inscriptions
FOR EACH ROW EXECUTE PROCEDURE tg_update_nb_max_enfant();

INSERT INTO enfants (nom , prenom , sexe , nb_stage_inscrit)
VALUES ('Mellah' , 'Asma' , 'F', 0);

INSERT INTO enfants (nom, prenom, sexe, nb_stage_inscrit)
VALUES ('Mellah' , 'Hajar', 'F', 0);

INSERT INTO enfants (nom, prenom, sexe, nb_stage_inscrit)
VALUES ('Mellah' , 'Mohamed', 'M' , 0);

INSERT INTO stages (intitule, sport, numero_semaine, nb_max_participant, sexe)
VALUES  ('Stage foot fille' , 'Football' , 1 , 1, 'F' );

INSERT INTO stages (intitule, sport, numero_semaine, nb_max_participant, sexe)
VALUES ('Stage danse garcon' , 'Danse' , 1,1, 'M');

-- CAS OK
INSERT INTO inscriptions(id_enfant, id_stage) VALUES (1,1);
-- cas non ( stge complet )
INSERT INTO inscriptions(id_enfant, id_stage) VALUES (2,1);
-- CAS NON ( deja inscrit a un stage )
INSERT INTO inscriptions(id_enfant, id_stage) VALUES (1, 2);
-- CAS NON ( inscrit dans un stage different de son sexe )
INSERT INTO inscriptions(id_enfant, id_stage) VALUES (2,2);

SELECT * FROM enfants;
SELECT * FROM stages;
SELECT * FROM inscriptions;


CREATE OR REPLACE VIEW afficher_sport (intitule , sport , numero_semaine , nb_inscrit)
AS SELECT s.intitule , s.sport , s.numero_semaine , COUNT(i.id_enfant) as nb_inscrit
    FROM stages s
    LEFT JOIN inscriptions i ON s.id = i.id_stage
    GROUP BY s.intitule, s.sport ,  s.numero_semaine
    ORDER BY s.numero_semaine;
