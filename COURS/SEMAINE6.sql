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



