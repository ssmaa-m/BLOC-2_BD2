
import java.sql.*;
import java.util.Scanner;

public class Main {

    private final static String URL  = "jdbc:postgresql://193.190.75.102:10924/dbasmamellah";
    private final static String USER = "asmamellah";
    private final static String MDP  = "ZJ01UFYTX";

    public static void main(String[] args) {

        Scanner scanner = new Scanner(System.in);

        System.out.println("Entrez une nationalité : ");
        String nationalité = scanner.nextLine();

        try(Connection connection = DriverManager.getConnection(URL,USER,MDP)) {

            String SQL = """
              SELECT p.nom , p.prenom , coalesce(MAX(f.niveau),0) as niveau_max , current_date as date
              FROM examen2024participants p
              LEFT JOIN examen2024.inscriptions i ON p.id = i.id_participant
              LEFT JOIN examen2024.formations f   ON f.id = i.id_formation
              WHERE p.nationalite = ?
              GROUP BY p.nom, p.prenom
              ORDER BY nom , prenom
              """;

            PreparedStatement preparedStatement = connection.prepareStatement(SQL);
            preparedStatement.setString(1,nationalité);

            ResultSet rs = preparedStatement.executeQuery();

            while (rs.next()){
                String nom = rs.getString("nom");
                String prenom = rs.getString("prenom");
                int niveau = rs.getInt("niveau_max");
                Date date = rs.getDate("date");
                System.out.println("Nom : " + nom + " Prenom : " + prenom + " Niveau Max : " + niveau + " Date : " + date);
            }
            rs.close();
            preparedStatement.close();

        }catch (SQLException e){
            e.printStackTrace();
        }

        scanner.close();
    }
}
