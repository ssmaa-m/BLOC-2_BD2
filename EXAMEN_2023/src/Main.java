import java.sql.*;
import java.util.Scanner;

public class Main {

    private static final String URL = "jdbc:postgresql://193.190.75.102:10924/dbasmamellah";
    private static final String USER = "asmamellah";
    private static final String MDP = "ZJ01UFYTX";

    public static void main(String[] args) {

        Scanner scanner = new Scanner(System.in);
        System.out.println("Veuillez entrer un bloc :");
        int bloc = Integer.parseInt(scanner.nextLine());

        try (Connection connection = DriverManager.getConnection(URL,USER,MDP)) {

            String sql = """
                    SELECT e.nom , e.date , COUNT(r.local) as nb_locaux
                    FROM examens e
                    LEFT JOIN reservations r ON e.id = r.examen
                    WHERE e.bloc = ?
                    GROUP BY e.id , e.nom , e.date 
                    ORDER BY e.date
                    """;

            PreparedStatement ps = connection.prepareStatement(sql);
            ps.setInt(1,bloc);

            ResultSet rs = ps.executeQuery();

            while (rs.next()){
                System.out.println(
                        rs.getString("nom") + "|" + rs.getDate("date")  + "|" + rs.getInt("nb_locaux")
                );
            }

            rs.close();
            ps.close();

        } catch (SQLException e) {
            throw new RuntimeException(e);
        }
        scanner.close();
    }
}
