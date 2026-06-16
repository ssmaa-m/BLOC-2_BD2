
--8
CREATE OR REPLACE VIEW systeme_gestion_evenement.evenement_salle AS
    SELECT ev.nom AS nom_evenement ,
           ev.date_evenement ,
           sl.id_salle ,
           sl.nom AS nom_salle ,
           STRING_AGG(art.nom , ' + ') AS artistes ,
           ev.prix ,
           -- ON AURAIS PU FAIRE UNE FONCTION BOOLEAN
           CASE
               WHEN ev.nb_places_restantes = 0
               THEN 'Complet'
               ELSE 'Disponible'
           END AS status

    FROM systeme_gestion_evenement.evenements ev ,
         systeme_gestion_evenement.salles sl ,
         systeme_gestion_evenement.concerts co ,
         systeme_gestion_evenement.artistes art

    WHERE ev.salle = sl.id_salle AND
          ev.date_evenement = co.date_evenement AND
          art.id_artiste = co.artiste

    GROUP BY ev.nom, ev.date_evenement, sl.id_salle, sl.nom, ev.prix , ev.nb_places_restantes
    ORDER BY ev.date_evenement;

SELECT *
FROM systeme_gestion_evenement.evenement_salle
WHERE id_salle = 1
ORDER BY date_evenement;


--9
CREATE OR REPLACE VIEW systeme_gestion_evenement.evenement_artiste AS

    SELECT ev.nom AS nom_evenement ,
           ev.date_evenement ,
           sl.nom AS nom_salle ,
           STRING_AGG(art.nom , ' + ') AS artistes ,
           ev.prix ,
           CASE
               WHEN ev.nb_places_restantes = 0
               THEN 'Complet'
               ELSE 'Disponible'
           END AS status

    FROM systeme_gestion_evenement.evenements ev ,
         systeme_gestion_evenement.salles sl ,
         systeme_gestion_evenement.artistes art ,
         systeme_gestion_evenement.concerts co
    WHERE ev.salle = sl.id_salle AND
          ev.date_evenement = co.date_evenement AND
          co.artiste = art.id_artiste

    GROUP BY ev.nom, ev.date_evenement, sl.nom, ev.prix , ev.nb_places_restantes
    ORDER BY ev.date_evenement;

SELECT DISTINCT *
FROM systeme_gestion_evenement.evenement_artiste art
WHERE date_evenement IN (
    SELECT co.date_evenement
    FROM systeme_gestion_evenement.concerts co
    WHERE co.artiste = 1
    )
ORDER BY date_evenement;