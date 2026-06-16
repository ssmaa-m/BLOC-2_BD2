--SEMAINE 6
CREATE SCHEMA systeme_gestion_evenement;

--ok
CREATE TABLE systeme_gestion_evenement.festivals (
    id_festival  SERIAL PRIMARY KEY ,
    nom          VARCHAR(50) NOT NULL CHECK ( trim(nom) <> '' )
);

--ok
CREATE TABLE systeme_gestion_evenement.salles (
    id_salle SERIAL PRIMARY KEY,
    nom      VARCHAR(50) NOT NULL check ( trim(nom) <> '' ),
    ville    VARCHAR(50) NOT NULL check ( trim(ville) <> '' ),
    capacite INTEGER  NOT NULL CHECK (capacite > 0)
);

--ok
CREATE TABLE systeme_gestion_evenement.clients (
    id_client       SERIAL PRIMARY KEY,
    nom_utilisateur VARCHAR(50) NOT NULL UNIQUE CHECK (trim(nom_utilisateur) <> ''),
    email           VARCHAR(50) NOT NULL    check ( email SIMILAR TO '%@([[:alnum:]]+[.-])*[[:alnum:]]+.[a-zA-Z]{2,4}' AND trim(email) <> ''),
    mot_de_passe    VARCHAR(60) NOT NULL
);

--ok
CREATE TABLE systeme_gestion_evenement.artistes (
    id_artiste   SERIAL PRIMARY KEY ,
    nom          VARCHAR(50) NOT NULL CHECK (trim(nom) != ''),
    nationalite  CHAR(3) NULL CHECK (trim(nationalite) SIMILAR TO '[A-Z]{3}')
);

--ok
CREATE TABLE systeme_gestion_evenement.evenements (
    salle          INTEGER NOT NULL REFERENCES systeme_gestion_evenement.salles(id_salle),
    festival       INTEGER NULL REFERENCES systeme_gestion_evenement.festivals(id_festival),
    date_evenement DATE NOT NULL ,
    nom            VARCHAR(50) NOT NULL CHECK (trim(nom) != ''),
    prix           MONEY NOT NULL CHECK (prix >= 0::MONEY),
    nb_places_restantes INTEGER NOT NULL CHECK (nb_places_restantes >= 0),
    PRIMARY KEY (salle,date_evenement)
);

--ok
CREATE TABLE systeme_gestion_evenement.reservations (
    salle INTEGER NOT NULL,
    date_evenement DATE NOT NULL ,
    num_reservation INTEGER NOT NULL,
    nb_tickets INTEGER CHECK (nb_tickets BETWEEN 1 AND 4),
    client INTEGER NOT NULL REFERENCES systeme_gestion_evenement.clients(id_client),
    FOREIGN KEY (salle , date_evenement) REFERENCES systeme_gestion_evenement.evenements(salle , date_evenement),
    PRIMARY KEY (salle, date_evenement , num_reservation)
);

--ok
CREATE TABLE systeme_gestion_evenement.concerts (
    artiste INTEGER NOT NULL REFERENCES systeme_gestion_evenement.artistes(id_artiste),
    date_evenement DATE NOT NULL,
    heure_debut TIME NOT NULL,
    salle INTEGER NOT NULL ,
    FOREIGN KEY (salle , date_evenement) REFERENCES systeme_gestion_evenement.evenements(salle, date_evenement),
    UNIQUE(salle,date_evenement,heure_debut),
    PRIMARY KEY (artiste,date_evenement)
);


-- AJOUTER UNE SALLE
CREATE OR REPLACE FUNCTION systeme_gestion_evenement.ajouter_salle (
    _nom VARCHAR(50),
    _ville VARCHAR(50),
    _capacite INTEGER
) RETURNS INTEGER AS $$
DECLARE
     _id_salle INTEGER;
BEGIN
     INSERT INTO systeme_gestion_evenement.salles
     VALUES (DEFAULT, _nom,_ville,_capacite)
     RETURNING id_salle INTO _id_salle;

    RETURN _id_salle;
END;
$$ LANGUAGE plpgsql;

SELECT systeme_gestion_evenement.ajouter_salle('forest national'::VARCHAR,'bruxelles'::VARCHAR,5000);


-- AJOUTER UN FESTIVAL
CREATE OR REPLACE FUNCTION systeme_gestion_evenement.ajouter_festival(
    _nom VARCHAR(100)
)RETURNS INTEGER AS $$

    DECLARE
         _id_festival INTEGER;
    BEGIN
        INSERT INTO systeme_gestion_evenement.festivals
        VALUES (DEFAULT,_nom)
        RETURNING id_festival INTO _id_festival;

        RETURN _id_festival;
    END;
$$ LANGUAGE plpgsql;

SELECT systeme_gestion_evenement.ajouter_festival('Les Ardentes'::VARCHAR);

--AJOUTER UN ARTISTE
CREATE OR REPLACE FUNCTION systeme_gestion_evenement.ajouter_artiste(
    _nom VARCHAR(50),
    _nationalite CHAR(3)
)RETURNS INTEGER AS $$

    DECLARE
        _id_artiste INTEGER;
    BEGIN
        INSERT INTO systeme_gestion_evenement.artistes
        VALUES (DEFAULT,_nom,_nationalite)
        RETURNING id_artiste INTO _id_artiste;

        RETURN _id_artiste;
    END;
$$ LANGUAGE plpgsql;

SELECT systeme_gestion_evenement.ajouter_artiste('Asma'::VARCHAR,'BEL'::CHAR(3));
SELECT systeme_gestion_evenement.ajouter_artiste('Ines'::VARCHAR,'BEL'::CHAR(3));

--AJOUTER UN CLIENT
CREATE OR REPLACE FUNCTION systeme_gestion_evenement.ajouter_client(
    _nom_utilisateur VARCHAR(25),
    _email VARCHAR(50),
    _mot_de_passe CHAR(60)
)RETURNS INTEGER AS $$
    DECLARE
        _id_client INTEGER;
    BEGIN
        INSERT INTO systeme_gestion_evenement.clients
        VALUES (DEFAULT,_nom_utilisateur,_email,_mot_de_passe)
        RETURNING id_client INTO _id_client;

        RETURN _id_client;
    END;
$$ LANGUAGE plpgsql;

SELECT systeme_gestion_evenement.ajouter_client('Hajar','Hajar2006@gmail.com','Hajar2006');



-- SEMAINE 7 ET 8
--AJOUTER UN EVENEMENT
CREATE OR REPLACE FUNCTION systeme_gestion_evenement.ajouter_evenement(
    _salle INTEGER,
    _date_evenement DATE,
    _nom VARCHAR(50),
    _prix MONEY,
    _festival INTEGER
) RETURNS VOID AS $$
DECLARE
  _capacite INTEGER;
BEGIN
  SELECT capacite INTO _capacite
  FROM systeme_gestion_evenement.salles
  WHERE id_salle = _salle;

  INSERT INTO systeme_gestion_evenement.evenements
  VALUES (_salle,_festival,_date_evenement,_nom,_prix,_capacite);
END;
$$ LANGUAGE plpgsql;



CREATE OR REPLACE FUNCTION systeme_gestion_evenement.verifier_evenement()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.date_evenement <= CURRENT_DATE) THEN
        RAISE EXCEPTION 'La date de l''événement doit être postérieure à la date actuelle';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_verif_evenement
BEFORE INSERT ON systeme_gestion_evenement.evenements
FOR EACH ROW
EXECUTE PROCEDURE systeme_gestion_evenement.verifier_evenement();


--TEST DES AJOUTS SUCCES
SELECT systeme_gestion_evenement.ajouter_evenement(1,'2026-06-12'::DATE,'Concert Asma'::VARCHAR,50::money,1);
SELECT systeme_gestion_evenement.ajouter_evenement(2,'2026-06-12'::DATE,'Concert Asma'::VARCHAR,50::money,1);

--AVEC MAUVAISE DATE
SELECT systeme_gestion_evenement.ajouter_evenement(2,'2024-06-12'::DATE,'Concert Asma'::VARCHAR,50::money,1);



--AJOUTER UN CONCERT
CREATE OR REPLACE FUNCTION systeme_gestion_evenement.ajouter_concert(
    _artiste INTEGER,
    _date_evenement DATE,
    _heure_debut TIME,
    _salle INTEGER
)RETURNS VOID AS $$
    BEGIN

        INSERT INTO systeme_gestion_evenement.concerts
        VALUES (_artiste,_date_evenement,_heure_debut,_salle);

    END;

$$ LANGUAGE plpgsql;

SELECT systeme_gestion_evenement.ajouter_concert(1,'2026-06-12','15:30',1);
SELECT systeme_gestion_evenement.ajouter_concert(2,'2026-06-12', '17:00', 2);
-- AVEC MAUVAISE DATE
SELECT systeme_gestion_evenement.ajouter_concert(1,'2024-06-10','15:00',1);


CREATE OR REPLACE FUNCTION systeme_gestion_evenement.verifier_concert()
RETURNS TRIGGER AS $$
DECLARE _id_festival INTEGER;
BEGIN

    if(NEW.date_evenement < CURRENT_DATE)
            THEN RAISE EXCEPTION 'MAUVAISE DATE';
    END IF;

       -- ON RECUPERE LE FESTIVAL DE L'EVENEMENT
    SELECT evenements.festival INTO _id_festival
    FROM systeme_gestion_evenement.evenements
    WHERE evenements.salle = NEW.salle AND
              evenements.date_evenement = NEW.date_evenement;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Aucun evenement ne correspond a cette salle';
    END IF;


    IF EXISTS (SELECT  1
                    FROM systeme_gestion_evenement.concerts co,
                         systeme_gestion_evenement.evenements ev
                    WHERE co.salle = ev.salle        AND
                          _id_festival = ev.festival AND
                          co.artiste = NEW.artiste)
    THEN RAISE EXCEPTION 'UN ARTISTE NE PEUT PAS AVOIR DEUX CONCERT POUR LE MEME FESTIVAL';
            END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trigger_verif_concert
BEFORE INSERT ON systeme_gestion_evenement.concerts
FOR EACH ROW
EXECUTE PROCEDURE systeme_gestion_evenement.verifier_concert();


