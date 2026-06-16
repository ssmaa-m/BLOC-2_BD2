--SEMAINE 8

CREATE OR REPLACE FUNCTION systeme_gestion_evenement.ajouter_reservation(
    _salle INTEGER,
    _date_evenement DATE,
    _nb_tickets INTEGER,
    _client INTEGER
)RETURNS INTEGER AS $$
DECLARE
    _num_reservation INTEGER;
BEGIN

    INSERT INTO systeme_gestion_evenement.reservations(salle, date_evenement, nb_tickets, client)
    VALUES (_salle,_date_evenement,_nb_tickets,_client)
    RETURNING num_reservation INTO  _num_reservation;

    RETURN _num_reservation;

END;
$$ LANGUAGE plpgsql;

--TRIGGER RESERVATION

CREATE OR REPLACE FUNCTION systeme_gestion_evenement.verifier_reservation()
RETURNS TRIGGER AS $$
DECLARE
  _nb_places_restantes INTEGER;
BEGIN

    --1
    if(NEW.date_evenement < CURRENT_DATE) THEN
        RAISE EXCEPTION 'MAUVAISE DATE';
    END IF;

    --2
    IF NOT EXISTS( SELECT 1
               FROM systeme_gestion_evenement.concerts  co
               WHERE co.date_evenement = NEW.date_evenement AND co.salle = NEW.salle)
    THEN RAISE EXCEPTION 'LEVENEMENT NA PAS DE CONCERT';
    END IF;

    --3
    IF(NEW.nb_tickets > 4) THEN
        RAISE EXCEPTION 'LE CLIENT RESERVE TROP DE PLACE';
    END IF;

    --4
    IF EXISTS(SELECT 1
              FROM systeme_gestion_evenement.reservations re
              WHERE NEW.client = re.client AND
                    NEW.date_evenement = re.date_evenement)
    THEN RAISE EXCEPTION 'LE CLIENT A DEJA UNE RESERVATION POUR CETTE DATE';
    END IF;


    -- 5
    SELECT COALESCE(MAX(re.num_reservation),0) + 1
    INTO NEW.num_reservation
    FROM systeme_gestion_evenement.reservations re
    WHERE re.salle = NEW.salle AND re.date_evenement = NEW.date_evenement;

    --6
    SELECT ev.nb_places_restantes
    INTO _nb_places_restantes
    FROM systeme_gestion_evenement.evenements ev
    WHERE ev.date_evenement = NEW.date_evenement AND
          ev.salle          = NEW.salle;

    if(_nb_places_restantes < NEW.nb_tickets) THEN
        RAISE EXCEPTION 'PAS ASSEZ DE PLACE RESTANTES';
    END IF;

    UPDATE systeme_gestion_evenement.evenements
    SET nb_places_restantes = nb_places_restantes - NEW.nb_tickets
    WHERE salle = NEW.salle AND date_evenement = NEW.date_evenement;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_verif_reservation
BEFORE INSERT ON systeme_gestion_evenement.reservations
FOR EACH ROW
EXECUTE PROCEDURE systeme_gestion_evenement.verifier_reservation();

--TEST
--cas ok
SELECT systeme_gestion_evenement.ajouter_reservation(1,'2026-06-12',2,1);
--bad date
SELECT systeme_gestion_evenement.ajouter_reservation(1, '2024-06-12', 2, 1);
--trop de ticket
SELECT systeme_gestion_evenement.ajouter_reservation(1, '2026-06-12', 5, 1);
--deja reserve
SELECT systeme_gestion_evenement.ajouter_reservation(1, '2026-06-12', 1, 1);
