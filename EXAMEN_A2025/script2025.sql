DROP SCHEMA IF EXISTS examen_a2025 CASCADE;
CREATE SCHEMA examen_a2025;
SET SEARCH_PATH TO examen_a2025;

CREATE TABLE clients (
    id SERIAL PRIMARY KEY ,
    nom VARCHAR(100) NOT NULL CHECK ( trim(nom) <> '' )
);

CREATE TABLE biens (
    id SERIAL PRIMARY KEY ,
    type VARCHAR (20) NOT NULL CHECK  ( type IN ('appartement' , 'maison' )),
    description VARCHAR(100) NOT NULL CHECK (trim(description) <> ''),
    date_debut TIMESTAMP NOT NULL ,
    date_fin   TIMESTAMP NOT NULL  CHECK ( date_fin > date_debut ),
    prix_depart INTEGER NOT NULL CHECK ( prix_depart > 0 ),
    nb_encherisseurs INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE encheres (
    numero INTEGER NOT NULL ,
    id_bien INTEGER REFERENCES biens(id) NOT NULL ,
    id_client INTEGER REFERENCES clients(id) NOT NULL ,
    date TIMESTAMP NOT NULL ,
    montant INTEGER NOT NULL ,
    PRIMARY KEY (numero , id_bien)
);

CREATE OR REPLACE FUNCTION ajouter_enchere(
_id_bien    INTEGER,
_id_client  INTEGER,
_montant    INTEGER)
RETURNS INTEGER AS $$
DECLARE
_nb_clients_sans_enchere INTEGER;
BEGIN

    INSERT INTO encheres (id_bien, id_client, date, montant)
    VALUES (_id_bien , _id_client, CURRENT_TIMESTAMP,_montant);

    _nb_clients_sans_enchere := (SELECT COUNT(DISTINCT cl.id)
                                 FROM clients cl
                                 WHERE NOT EXISTS (SELECT 1
                                                     FROM encheres e
                                                     WHERE e.id_client = cl.id));
    return _nb_clients_sans_enchere;
END;
$$ LANGUAGE plpgsql;

CREATE VIEW vue_max_montant AS
SELECT e.id_bien , MAX(e.montant) as montant_max
FROM encheres e
GROUP BY e.id_bien;

CREATE VIEW vue_biens_type AS
SELECT b.id as id_bien , e.montant as montant_max , cl.id as id_client , cl.nom , b.type , b.date_debut
FROM biens b , encheres e , clients cl
WHERE b.id = e.id_bien    AND
      e.id_client = cl.id AND
      e.montant = (SELECT MAX(e2.montant)
                   FROM encheres e2
                   WHERE e2.id_bien = b.id);

CREATE OR REPLACE FUNCTION verif_enchere()
RETURNS TRIGGER AS $$
DECLARE
_date_debut TIMESTAMP;
_date_fin TIMESTAMP;
_prix_depart INTEGER;
_montant_max INTEGER;
BEGIN

    _date_debut := (SELECT b.date_debut
                    FROM biens b
                    WHERE b.id = NEW.id_bien);

    _date_fin := (SELECT b.date_fin
                  FROM biens b
                  WHERE b.id = NEW.id_bien);

    IF CURRENT_TIMESTAMP < _date_debut OR CURRENT_TIMESTAMP > _date_fin THEN
        RAISE EXCEPTION 'La date est appelée en dehors de la période de début et de fin des enchères pour le bien concerné';
    END IF ;

    _montant_max := (SELECT v.montant_max
                     FROM vue_max_montant v
                     WHERE v.id_bien = NEW.id_bien);

    _prix_depart := (SELECT b.prix_depart
                     FROM biens b
                     WHERE b.id = NEW.id_bien);

    IF _montant_max IS NULL THEN
        IF NEW.montant < _prix_depart THEN
        RAISE EXCEPTION 'le montant de l''enchère n''est pas supérieur ou égale au prix de départ du bien';
    END IF;
    ELSE
        IF NEW.montant <= _montant_max THEN
               RAISE EXCEPTION 'ERREUR MONTANT MAX';
        END IF;
    END IF;

    NEW.numero := (SELECT coalesce(MAX(e.numero), 0) + 1
                    FROM encheres e
                    WHERE e.id_bien = NEW.id_bien);

    IF NOT EXISTS(SELECT 1
                  FROM encheres e
                  WHERE e.id_bien = NEW.id_bien AND
                        e.id_client = NEW.id_client )
    THEN
        UPDATE biens SET nb_encherisseurs = nb_encherisseurs + 1 WHERE biens.id = NEW.id_bien;
    end if;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_verif_enchere
BEFORE INSERT ON encheres
FOR EACH ROW
EXECUTE FUNCTION verif_enchere();




