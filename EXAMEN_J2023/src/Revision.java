import java.sql.*;
import java.util.Scanner;

public class Revision {

    private static final String URL = "";
    private static final String MDP = "";
    private static final String USER = "";
    private static PreparedStatement ps;

    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);

        System.out.println("Entrez nom : ");
        String nom = scanner.nextLine();

        try(Connection connection = DriverManager.getConnection(URL , USER , MDP )){

            String SQL = """
                    
                    
                    """;
            ps.setString(1 , nom);
            ps = connection.prepareStatement(SQL);

            ResultSet rs = ps.executeQuery();
            while (rs.next()){

            }
            

        }catch (SQLException e){
            e.printStackTrace();
        }
    }
}
