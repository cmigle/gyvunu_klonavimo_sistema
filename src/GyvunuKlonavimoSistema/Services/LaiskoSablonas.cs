// Sistemos architektūra: Langai / Kliento posistemis 14. Laiško šablonas
using GyvunuKlonavimoSistema.Infrastructure;
using GyvunuKlonavimoSistema.Models;

namespace GyvunuKlonavimoSistema.Services;

public record Laiskas(string Gavejas, string Tema, string Tekstas);

// «boundary» Laiško šablonas (3.1.17 pav.): pranešimas apie užsakymo patvirtinimą.
// Tekstas saugomas pranešimų lentelėje (tekstas varchar(255)), todėl laiškas trumpas
public static class LaiskoSablonas
{
    public const int MaksIlgis = 255;

    public static Laiskas UzsakymoPatvirtinimas(Uzsakymas uzsakymas, Augintinis augintinis, Klientas klientas, DnrPavyzdys pavyzdys)
    {
        var tekstas = string.Join("\n",
            $"Gerb. {klientas.VardasPavarde},",
            "",
            $"užsakymas {uzsakymas.Numeris} augintiniui „{augintinis.Vardas}“ ({augintinis.Tipas.ToString().ToLowerInvariant()}) patvirtintas {Formatai.Data(uzsakymas.PatvirtinimoData)}.",
            $"DNR pavyzdys {pavyzdys.Kodas} tinkamas klonuoti. Kaina: {Formatai.Pinigai(uzsakymas.Kaina)}.",
            "",
            "Gyvūnų klonavimo sistema");
        return new(klientas.ElPastas, $"Užsakymas {uzsakymas.Numeris} patvirtintas",
            tekstas.Length <= MaksIlgis ? tekstas : tekstas[..MaksIlgis]);
    }
}
