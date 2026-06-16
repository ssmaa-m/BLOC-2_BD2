import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Date;
import java.util.Scanner;

public class Main {

    private static final String MDP  = "ZJ01UFYTX";
    private static final String USER = "asmamellah";
    private static final String URL  = "jdbc:postgresql://193.190.75.102:10924/dbasmamellah";
    private static PreparedStatement ps;

    public static void main(String[] args) {

        Scanner scanner = new Scanner(System.in);
        System.out.println("Entrez un numero de bloc : ");
        int bloc = scanner.nextInt();

        try (Connection connection = DriverManager.getConnection(URL , USER , MDP)){

            String SQL = """
                SELECT nom , date , nb_locaux
                FROM j2023.examens_bloc 
                WHERE bloc = ?
                ORDER BY date
                """;


            ps = connection.prepareStatement(SQL);
            ps.setInt(1 , bloc);

            ResultSet rs = ps.executeQuery();

            while (rs.next()){
                String nom = rs.getString(1);
                Date date = rs.getDate(2);
                int nb_locaux = rs.getInt(3);

                System.out.println("Nom : " + nom + " Date : " + date + " Nb locaux : " + nb_locaux);
            }

            rs.close();
            ps.close();

        } catch (Exception e) {
            throw new RuntimeException(e);
        }

    }
}
