// Sistemos architektūra: Modeliai 9. Laboratorijos specialistas
namespace GyvunuKlonavimoSistema.Models;

// Paveldėjimas Darbuotojas ← Laboratorijos specialistas (TPC: atskira lentelė su visais darbuotojo laukais)
public class LaboratorijosSpecialistas : Darbuotojas
{
    public LaboratorijosSpecialistas() => Role = DarbuotojoRoles.LaboratorijosSpecialistas;

    public bool Busena { get; set; } = true;
    public string LicencijosNumeris { get; set; } = "";

    public List<Klonavimas> Klonavimai { get; set; } = [];

    public string BusenosPavadinimas => Busena ? "Aktyvus" : "Neaktyvus";
}
