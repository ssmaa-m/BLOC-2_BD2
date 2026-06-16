-- DONNER LES DROIT A UN USER !

-- 1) On crée le nouveaux user
CREATE USER asma_2 WITH PASSWORD 'asma22';
-- 2)  Donner accès à la base
GRANT CONNECT ON DATABASE dbasmamellah TO asma_2;
-- 3) Donner accès au SCHÉMA
GRANT USAGE ON SCHEMA systeme_gestion_evenement TO asma_2;
-- 4) Donner acces au table existante
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA  systeme_gestion_evenement TO asma_2;


-- VIEW

--b
CREATE OR REPLACE VIEW systeme_gestion_evenement.liste_artistes AS
    SELECT art.id_artiste , art.nom , coalesce(SUM(re.nb_tickets) , 0) AS total_tickets
    FROM systeme_gestion_evenement.artistes art
    LEFT JOIN systeme_gestion_evenement.concerts co ON  art.id_artiste = co.artiste
    LEFT JOIN systeme_gestion_evenement.reservations re ON co.date_evenement = re.date_evenement AND co.salle = re.salle
    GROUP BY art.id_artiste, art.nom
    ORDER BY total_tickets DESC;

SELECT *
FROM systeme_gestion_evenement.liste_artistes
ORDER BY total_tickets;


--c
CREATE OR REPLACE VIEW systeme_gestion_evenement.evenement_entre_deux_date AS
    SELECT ev.nom as nom_evenement , ev.date_evenement , sa.id_salle as id_salle , sa.nom as nom_salle , fe.nom as nom_festival,coalesce(SUM(re.nb_tickets),0) as total_tickets_vendu
    FROM systeme_gestion_evenement.evenements ev
    JOIN systeme_gestion_evenement.salles sa ON sa.id_salle = ev.salle
        -- si un evenement n'a pas de festival on affiche quand meme l'evenement alors que si j'avais mis join il aurais pas afficher l'evenement
    LEFT JOIN systeme_gestion_evenement.festivals fe ON ev.festival = fe.id_festival
    LEFT JOIN systeme_gestion_evenement.reservations re ON ev.date_evenement = re.date_evenement AND ev.salle = re.salle
    GROUP BY ev.nom, ev.date_evenement, sa.id_salle, sa.nom, fe.nom
    ORDER BY ev.date_evenement;

-- test
SELECT *
FROM systeme_gestion_evenement.evenement_entre_deux_date
WHERE date_part('year',date_evenement) = 2026
ORDER BY date_evenement;





