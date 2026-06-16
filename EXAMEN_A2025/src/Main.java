import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Scanner;

public class Main {

    private final static String URL   = "";
    private final static String USER  = "";
    private final static String MDP   = "";

    public static void main(String[] args) {

        Scanner scanner = new Scanner(System.in);
        System.out.println("Fournissez un type de bien (appartement , maison) : ");
        String type = scanner.nextLine();

        String SQL = """
        SELECT v.id_bien , v.montant_max , v.id_client , v.nom
        FROM vue_biens_type v
        WHERE v.type = ? 
        ORDER BY v.date_debut 
        """;

        try (Connection connection = DriverManager.getConnection(URL , USER , MDP)){

            PreparedStatement ps = connection.prepareStatement(SQL);
            ps.setString(1,type);

            ResultSet rs = ps.executeQuery();

            while (rs.next()){
                int id_bien = rs.getInt("id_bien");
                int montant_max = rs.getInt("montant_max");
                int id_client = rs.getInt("id_client");
                String nom_client = rs.getString("nom");
                System.out.println("Id bien : " + id_bien + " Montant Max : " + montant_max + " Id client : " + id_client + " Nom client : " + nom_client);
            }

            rs.close();
            ps.close();

        }catch (Exception e){
            e.printStackTrace();
        }

        scanner.close();
    }
}
