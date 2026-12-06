// Sistemos architektūra: Modeliai 3. DNR pavyzdys
namespace GyvunuKlonavimoSistema.Models;

public class DnrPavyzdys
{
    public int Id { get; set; }
    public DateOnly PaemimoData { get; set; }
    public double SaugojimoTemperatura { get; set; }
    public double DnrKoncentracija { get; set; }
    public double TirpaloTuris { get; set; }
    public double BaltymuTarsa { get; set; }
    public double DinVerte { get; set; }
    public double LasteliuGyvybingumas { get; set; }

    public int AugintinisId { get; set; }
    public Augintinis Augintinis { get; set; } = null!;
    public Klonavimas? Klonavimas { get; set; }

    public string Kodas => $"DNR-{Id:D4}";
}

// Tinkamumas nesaugomas DB: jį pagal rezultatus nustato DNR tinkamumo analizė
public static class Tinkamumai
{
    public const string Tinkamas = "Tinkamas klonuoti";
    public const string Netinkamas = "Netinkamas";
}
