--SEMAINE 9

CREATE FUNCTION systeme_gestion_evenement.reserver_festival(
    _id_festival INTEGER,
    _id_client INTEGER,
    _nb_tickets INTEGER
) RETURNS VOID AS $$
DECLARE
    -- parcourir tous les evenement d'un festival ( evenement = salle et date evenement )
    -- et vue que c'est une boucle pour chaque select tu met les info dans salle et date evenement ( tableau )
    _salle INTEGER;
    _date_evenement DATE;
BEGIN

    FOR _salle , _date_evenement IN
            -- on recupere tous les evenements du festival !
               SELECT ev.salle , ev.date_evenement
               FROM systeme_gestion_evenement.evenements ev
               WHERE ev.festival = _id_festival
    LOOP
        PERFORM systeme_gestion_evenement.ajouter_reservation(_salle,_date_evenement, _nb_tickets,_id_client);
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
    RAISE EXCEPTION 'Erreur pendant la reservation d un festival';
END;
$$ LANGUAGE plpgsql;

--view

CREATE OR REPLACE VIEW systeme_gestion_evenement.view_festivals_futurs AS

    SELECT fe.nom ,
           MAX(ev.date_evenement) as date_dernier_ev ,
           MIN(ev.date_evenement) as date_premier_ev ,
           SUM(ev.prix) as somme_prix_ticket
    FROM systeme_gestion_evenement.festivals fe ,
         systeme_gestion_evenement.evenements ev
    WHERE fe.id_festival = ev.festival AND
          ev.date_evenement > CURRENT_DATE
    GROUP BY fe.nom
    ORDER BY date_premier_ev;

SELECT *
FROM systeme_gestion_evenement.view_festivals_futurs vff
ORDER BY vff.date_premier_ev;


CREATE OR REPLACE VIEW systeme_gestion_evenement.view_reservations AS

    SELECT ev.nom AS nom_evenement ,
           ev.date_evenement ,
           sa.id_salle ,
           sa.nom  AS nom_salle ,
           re.num_reservation ,
           re.client,
           re.nb_tickets
    FROM systeme_gestion_evenement.reservations re ,
         systeme_gestion_evenement.evenements ev ,
         systeme_gestion_evenement.salles sa
    WHERE re.salle = ev.salle AND
          ev.date_evenement = re.date_evenement AND
          ev.salle = sa.id_salle
    ORDER BY 2;

SELECT *
FROM systeme_gestion_evenement.view_reservations vr
WHERE vr.client = 1
ORDER BY vr.date_evenement;

