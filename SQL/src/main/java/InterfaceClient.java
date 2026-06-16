import java.sql.*;
import java.util.Scanner;
import org.mindrot.jbcrypt.BCrypt;

import static org.mindrot.jbcrypt.BCrypt.checkpw;


public class InterfaceClient {
    private Scanner scanner = new Scanner(System.in);
    private Connection conn;
    private PreparedStatement psVoirFestivalFutur;
    private PreparedStatement psinscrireClient;
    private PreparedStatement psconnecterClient;
    private PreparedStatement psVoirEvenementSalle;
    private PreparedStatement psAjouterReservation;
    private PreparedStatement psVoirReservations;
    private PreparedStatement psVoirEvenementArtiste;

    private int id_clientConnecter = -1;

    public InterfaceClient() {

        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            System.out.println("Driver PostgreSQL manquant !");
            System.exit(1);
        }

        String url = "jdbc:postgresql://193.190.75.102:10924/dbasmamellah";
        String user = "asmamellah";
        String password = "ZJ01UFYTX";

        try{
            this.conn = DriverManager.getConnection(url,user,password);
            System.out.println("Connexion Reussis");

            String sqlFestivalFuture = """
                    SELECT vff.*
                    FROM systeme_gestion_evenement.view_festivals_futurs vff
                    ORDER BY vff.date_premier_ev
                    """;

            this.psVoirFestivalFutur = conn.prepareStatement(sqlFestivalFuture);

            String sqlConnexion = """
                    SELECT id_client, mot_de_passe
                    FROM systeme_gestion_evenement.clients
                    WHERE email = ?
                    """;

            this.psconnecterClient = conn.prepareStatement(sqlConnexion);

            String sqlEvenementSalle = """
                    SELECT nom_evenement , date_evenement , id_salle , nom_salle , artistes , prix , status
                    FROM systeme_gestion_evenement.evenement_salle evS
                    WHERE id_salle = ?
                    ORDER BY date_evenement
                    """;

            this.psVoirEvenementSalle = conn.prepareStatement(sqlEvenementSalle);


            String sqlReserveTicket = """
                SELECT systeme_gestion_evenement.ajouter_reservation(?,?,?,?)
                """;
             this.psAjouterReservation = conn.prepareStatement(sqlReserveTicket);

             String sqlVoirReservation = """
                     SELECT nom_evenement , date_evenement , id_salle, nom_salle , num_reservation ,  client , nb_tickets
                     FROM systeme_gestion_evenement.view_reservations
                     WHERE client = ?
                     """;
             this.psVoirReservations = conn.prepareStatement(sqlVoirReservation);

             String sqlEvenementArtiste = """
                     SELECT nom_evenement , date_evenement , nom_salle , artistes , prix , status
                     FROM systeme_gestion_evenement.evenement_artiste
                     WHERE artistes LIKE ?
                     ORDER BY date_evenement
                     """;
             this.psVoirEvenementArtiste = conn.prepareStatement(sqlEvenementArtiste);

        }catch (SQLException e){
            System.out.println("Erreur connexion :" + e.getMessage());
            System.exit(1);
        }
    }

    public void lancerPremierMenu() {
        System.out.println("MENU CLIENT");
        System.out.println("1. S'INSCRIRE");
        System.out.println("2. SE CONNECTER");
        System.out.println("3. QUITTER");
    }

    public void lancerDeuxiemmeMenu() {
        System.out.println("MENU UTILISATEUR CONNECTER");
        System.out.println("a. VOIR EVENEMENT D'UNE SALLE");
        System.out.println("b. VOIR SES RESERVATIONS");
        System.out.println("c. VOIR FESTIVALS FUTURS");
        System.out.println("d. VOIR EVENEMENTS D'UN ARTISTE");
    }

    public void start(){
        lancerPremierMenu();
        System.out.println("Choix :");
        int choix = scanner.nextInt();
        scanner.nextLine();

        if(choix == 1){
            InscrireClient();
        }

        if(choix == 2){
            ConnecterClient();
        }
    }

    public void AfficherFestivalFutur() {

        try(ResultSet rs = psVoirFestivalFutur.executeQuery()){
            System.out.println("--------FESTIVAL FUTURS-------");
            while (rs.next()){
                String nom = rs.getString(1);
                Date datePremier = rs.getDate(2);
                Date dateDernier = rs.getDate(3);
                double sommePrix = rs.getDouble(4);


                System.out.println(
                        nom + " | " + "Début :" + datePremier + " Date Fin : " + dateDernier + " Prix Total :" + sommePrix
                );
            }
        }catch (SQLException e){
            System.out.println("Erreur SQL" + e.getMessage());
        };
    }

    public void InscrireClient (){


        System.out.println("INSCRIPTION");

        System.out.println("Entrez votre nom d'utilisateur : ");
        String nom = scanner.nextLine();

        System.out.println("Entrez votre email : ");
        String email = scanner.nextLine();

        System.out.println("Entrez votre mdp :");
        String mdp = scanner.nextLine();

        String hash = BCrypt.hashpw(mdp, BCrypt.gensalt());

        String sql = "SELECT systeme_gestion_evenement.ajouter_client(?, ?, ?)";

        try{
            this.psinscrireClient = conn.prepareStatement(sql);

            psinscrireClient.setString(1,nom);
            psinscrireClient.setString(2,email);
            psinscrireClient.setString(3,hash);

            ResultSet rs = psinscrireClient.executeQuery();

            // permet de lire la premiere ligne
            if(rs.next()){
                // on recupere l'id car la fonction ajouter client renvoie un id
                int id = rs.getInt(1);
                System.out.println(id);
            }else{
                System.out.println("Aucun resultat");
            }



        }catch (SQLException e){
            System.out.println("Error SQL : " + e.getMessage());
        }
    }

    public void ConnecterClient(){
        System.out.println("CONNEXION");

        System.out.println("Entrez votre email :");
        String email = scanner.nextLine();

        System.out.println("Entrez votre mdp :");
        String mdp = scanner.nextLine();

        try{
            psconnecterClient.setString(1,email);
            ResultSet rs = psconnecterClient.executeQuery();

            if(rs.next()){

                int id_client = rs.getInt("id_client");
                String hashEnDb = rs.getString("mot_de_passe");
                boolean ok = checkpw(mdp,hashEnDb);

                if(ok){
                    System.out.println("Connexion Reussis");
                    id_clientConnecter = id_client;

                    lancerDeuxiemmeMenu();
                    System.out.println("Choix : ");

                    String choixString = scanner.next();

                    switch (choixString){
                        case "a" -> VoirEvenementSalle();
                        case "b" -> VoirReservations();
                        case "c" -> AfficherFestivalFutur();
                        case "d" -> VoirEvenementArtiste();
                    }
                }else{
                    System.out.println("MOT DE PASSE INCORRECTE !");
                }
            }else{
                System.out.println("Aucun utilisateur avec cet email");
            }
        }catch (SQLException e){
            System.out.println("Erreur Sql :" + e.getMessage());
        }
    }

    public void VoirEvenementSalle() throws SQLException {

        System.out.println("Entrez l'id de la salle :");
        int id = scanner.nextInt();
        psVoirEvenementSalle.setInt(1,id);

        try (ResultSet rs = psVoirEvenementSalle.executeQuery()){

            System.out.println("EVENEMENT SALLE");


            int idSalleChoisis = -1;
            while (rs.next()){
                String nom_evenement = rs.getString("nom_evenement");
                Date date_evenement = rs.getDate("date_evenement");
                idSalleChoisis = rs.getInt("id_salle");
                String nom_salle = rs.getString("nom_salle");
                String artiste = rs.getString("artistes");
                int prix = rs.getInt("prix");
                String status = rs.getString("status");

                System.out.println(" Nom evenement : " + nom_evenement + " | " +
                                   " Date evenement : " + date_evenement + " | " +
                                   " Id_Salle : " + idSalleChoisis + " | " +
                                   " Nom salle : " + nom_salle + " | " +
                                   " Artiste : " + artiste + " | " +
                                   " Prix " + prix + " | " +
                                   " Status " + status
                );

                ReserverTickets(idSalleChoisis,date_evenement);
            }

        }catch (SQLException e){
            System.out.println("Erreur SQL : " + e.getMessage());
        }
    }

    public void ReserverTickets(int idSalle , Date dateEvenement){

        System.out.println("RESERVER UN TICKET : ");

        System.out.println("Entrez le nombre de tickets :");
        int nb_tickets = scanner.nextInt();


        try{
            psAjouterReservation.setInt(1,idSalle);
            psAjouterReservation.setDate(2,dateEvenement);
            psAjouterReservation.setInt(3,nb_tickets);
            psAjouterReservation.setInt(4,id_clientConnecter);

            ResultSet rs = psAjouterReservation.executeQuery();

            while (rs.next()){
                int id_evenement = rs.getInt(1);
                System.out.println(id_evenement);
            }

        }catch (SQLException e){
            System.out.println("Erreur SQL : " + e.getMessage());
        }
    }

    public void VoirReservations(){
        try{

            // set int permet de changer la valeur ? !!!
            psVoirReservations.setInt(1,id_clientConnecter);
            ResultSet rs = psVoirReservations.executeQuery();

            while (rs.next()){
                String nom_evenement = rs.getString("nom_evenement");
                int idSalle = rs.getInt("id_salle");
                String nom_salle = rs.getString("nom_salle");
                Date date_evenement = rs.getDate("date_evenement");
                int num_reservation = rs.getInt("num_reservation");
                int nb_tickets = rs.getInt("nb_tickets");
                int client = rs.getInt("client");

                System.out.println("Evenement : " + nom_evenement +
                        " Date evenement : " + date_evenement +
                        " Id Salle : " + idSalle +
                        " Nom salle : " + nom_salle +
                        " Numero de reservation : " + num_reservation +
                        " ID client : " + client +
                        " Nb Tickets : " + nb_tickets
                );


            }
        }catch(SQLException e){
            System.out.println("Erreur SQL : " + e.getMessage());
        }
    }

    public void VoirEvenementArtiste(){
        try{

            System.out.println("Entrez le nom de l'artiste pour lequel vous voulez voir les evenement : ");
            // a demander au prof
            scanner.nextLine();

            String Artiste = scanner.nextLine();

            // demander a la prof si c'est juste
            psVoirEvenementArtiste.setString(1, "%" + Artiste + "%");

            ResultSet rs = psVoirEvenementArtiste.executeQuery();

            while (rs.next()){
                String nom_evenement = rs.getString("nom_evenement");
                Date date_evenement = rs.getDate("date_evenement");
                String nom_salle = rs.getString("nom_salle");
                String artiste = rs.getString("artistes");
                int prix = rs.getInt("prix");
                String status = rs.getString("status");

                System.out.println("Nom evenement : " + nom_evenement +
                        " Date Evenement : " + date_evenement +
                        " Nom Salle : " + nom_salle +
                        " Artistes " + artiste +
                        " Prix :" + prix +
                        " Status : " + status);
            }

        }catch (SQLException e){
            System.out.println("Erreur SQL : " + e.getMessage());
        }
    }
}
