import java.sql.*;
import java.util.Scanner;

public class Main {

    private final static String USER = "asmamellah";
    private final static String MDP  = "ZJ01UFYTX";
    private final static String URL  = "jdbc:postgresql://193.190.75.102:10924/dbasmamellah";

    public static void main(String[] args) {

        Scanner scanner = new Scanner(System.in);

        System.out.println("Entrez un nom de sport : ");
        String sport = scanner.nextLine();

        try (Connection connection = DriverManager.getConnection(URL, USER , MDP)) {

            String SQL = """
                    SELECT intitule , numero_semaine , nb_inscrit
                    FROM J2025.afficher_sport
                    WHERE sport = ?
                    """;
            PreparedStatement preparedStatement = connection.prepareStatement(SQL);
            preparedStatement.setString(1,sport);

            ResultSet rs = preparedStatement.executeQuery();

            while (rs.next()){
                String intitule = rs.getString(1);
                int numero_semaine = rs.getInt(2);
                int nb_inscrit = rs.getInt(3);

                System.out.println("Intitule : " + intitule + " " + "Numero semaine : " + numero_semaine + " Nb inscrit : " + nb_inscrit);
            }

            preparedStatement.close();
            rs.close();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }


    }
}
