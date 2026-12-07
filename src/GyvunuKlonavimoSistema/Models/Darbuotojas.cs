// Sistemos architektūra: Modeliai 2. Darbuotojas
namespace GyvunuKlonavimoSistema.Models;

// Lentelė darbuotojai – administratoriai; specialistai saugomi savo lentelėje su visais laukais (TPC)
public class Darbuotojas
{
    public int Id { get; set; }
    public string Vardas { get; set; } = "";
    public string Pavarde { get; set; } = "";
    public string TelefonoNumeris { get; set; } = "";
    public string ElPastas { get; set; } = "";
    public double Etatas { get; set; }
    public double Role { get; set; } = DarbuotojoRoles.Administratorius;
    // {readOnly}: nustatomas kuriant darbuotoją ir nekeičiamas
    public string Slaptazodis { get; set; } = "";

    public string VardasPavarde => $"{Vardas} {Pavarde}";
}

// Atributo rolė : float reikšmės
public static class DarbuotojoRoles
{
    public const double Administratorius = 1;
    public const double LaboratorijosSpecialistas = 2;
}
