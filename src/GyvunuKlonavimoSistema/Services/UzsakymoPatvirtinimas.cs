using GyvunuKlonavimoSistema.Data;
using GyvunuKlonavimoSistema.Models;
using Microsoft.EntityFrameworkCore;

namespace GyvunuKlonavimoSistema.Services;

public enum PatvirtinimoRezultatas { Patvirtintas, JauPatvirtintas, NegalimaPatvirtinti }

// PA „Patvirtinti užsakymą“ (2.15 pav.): klientas patvirtina užsakymą, sistema patikrina jo būseną
// ir augintinio DNR pavyzdžio tinkamumą; patvirtinus klientui per el. pašto serverį
// išsiunčiamas pranešimas (3.1.17 pav. „Automatinis kliento informavimas apie užsakymo patvirtinimą“)
public class UzsakymoPatvirtinimas(KlonavimoDbContext db, IElPastoServeris pastas, TimeProvider laikas)
{
    public async Task<PatvirtinimoRezultatas> PatvirtintiAsync(Uzsakymas uzsakymas)
    {
        if (uzsakymas.Busena) return PatvirtinimoRezultatas.JauPatvirtintas;

        var augintinis = await db.Augintiniai
            .Include(a => a.Klientas)
            .Include(a => a.DnrPavyzdys)
            .FirstAsync(a => a.Id == uzsakymas.AugintinisId);
        var pavyzdys = augintinis.DnrPavyzdys;
        if (pavyzdys is null || !DnrTinkamumoAnalize.Analizuoti(pavyzdys).Tinkamas)
            return PatvirtinimoRezultatas.NegalimaPatvirtinti;

        var siandien = DateOnly.FromDateTime(laikas.GetLocalNow().DateTime);
        uzsakymas.Busena = true;
        uzsakymas.PatvirtinimoData = siandien;
        var laiskas = LaiskoSablonas.UzsakymoPatvirtinimas(uzsakymas, augintinis, augintinis.Klientas, pavyzdys);
        db.Pranesimai.Add(new Pranesimas
        {
            Uzsakymas = uzsakymas,
            Tekstas = laiskas.Tekstas,
            SiuntimoData = siandien,
            Busena = pastas.Siusti(laiskas)
        });
        await db.SaveChangesAsync();
        return PatvirtinimoRezultatas.Patvirtintas;
    }
}
