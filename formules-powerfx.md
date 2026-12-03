# Formules Power Fx de référence

> Base de travail à vérifier et adapter dans Power Apps (noms de contrôles et de variables).

## Chargement / rafraîchissement (App.OnStart + minuteur 60 s)
```powerfx
Set(gUser, User());
Refresh(BORNES_RESERVATIONS);
ClearCollect(colBornes, Sort(Filter(BORNES_RECHARGE, Actif = true), NumeroBorne));
ClearCollect(colResaJour,
    Filter(BORNES_RESERVATIONS,
        Debut < DateAdd(Today(), 1, TimeUnit.Days) && Fin > Today()));
Set(gMaResa, LookUp(colResaJour, Mail = gUser.Email &&
    (Statut.Value = "En cours" || Statut.Value = "Planifiée")));
Set(gMaj, Now());
// Minuteur : Duration 60000, Repeat true, AutoStart true
```

## État d'une borne
```powerfx
With({r: LookUp(colResaJour, BorneNum = ThisItem.NumeroBorne &&
        Statut.Value = "En cours" && Debut <= Now() && Fin > Now())},
    If(IsBlank(r), "Libre",
       DateDiff(Now(), r.Fin, TimeUnit.Minutes) <= 30, "Bientôt libre",
       "Occupée"))

// Couleur
Switch(lblEtat.Text, "Libre", ColorValue("#00B050"),
    "Bientôt libre", ColorValue("#FF9800"), ColorValue("#E53935"))
```

## Bouton « Réserver 2h maintenant »
```powerfx
Refresh(BORNES_RESERVATIONS);
With({
  d: Now(),
  f: Min(DateAdd(Now(), 2, TimeUnit.Hours), DateAdd(Today(), 20, TimeUnit.Hours))},
  If(
    !IsBlank(LookUp(BORNES_RESERVATIONS, Mail = gUser.Email &&
        (Statut.Value = "En cours" || Statut.Value = "Planifiée"))),
      Notify("Vous disposez déjà d'une réservation active.", NotificationType.Error),
    Hour(d) < 8,
      Notify("Réservations possibles à partir de 08h00.", NotificationType.Warning),
    DateDiff(d, f, TimeUnit.Minutes) < 30,
      Notify("Créneau restant inférieur à 30 minutes.", NotificationType.Warning),
    With({b: First(Filter(colBornes,
        IsBlank(LookUp(BORNES_RESERVATIONS, BorneNum = NumeroBorne &&
          (Statut.Value = "En cours" || Statut.Value = "Planifiée") &&
          Debut < f && Fin > d))))},
      If(IsBlank(b),
        Notify("Aucune borne libre : voir la prochaine disponibilité."),
        Patch(BORNES_RESERVATIONS, Defaults(BORNES_RESERVATIONS), {
          Title: b.Title & " - " & gUser.FullName & " - " & Text(d, "dd/mm hh:mm"),
          Utilisateur: {
            '@odata.type': "#Microsoft.Azure.Connectors.SharePoint.SPListExpandedUser",
            Claims: "i:0#.f|membership|" & Lower(gUser.Email),
            DisplayName: gUser.FullName, Email: gUser.Email,
            Department: "", JobTitle: "", Picture: ""},
          Mail: gUser.Email,
          Borne: {Id: b.ID, Value: b.Title},
          BorneNum: b.NumeroBorne,
          Debut: d, Fin: f,
          Statut: {Value: "En cours"},
          LiberationAnticipee: false, NotifEnvoyee: false});
        Notify(b.Title & " réservée jusqu'à " & Text(f, "hh:mm"), NotificationType.Success)
      )
    )
  )
);
```

## Prochaine disponibilité
```powerfx
Set(gProchaine, First(Sort(
    Filter(colResaJour, Statut.Value = "En cours" && Fin > Now()),
    Fin, SortOrder.Ascending)));
```

## Libérer ma place
```powerfx
Patch(BORNES_RESERVATIONS, LookUp(BORNES_RESERVATIONS, ID = gMaResa.ID), {
    Fin: Now(), Statut: {Value: "Terminée"}, LiberationAnticipee: true});
Notify("Borne libérée, merci !", NotificationType.Success);
```

## Planning du jour
```powerfx
// Items de la galerie : 08h → 19h
Sequence(12, 8)

// Case borne 1
With({s: DateAdd(Today(), ThisItem.Value, TimeUnit.Hours)},
  If(IsBlank(LookUp(colResaJour, BorneNum = 1 &&
        (Statut.Value = "En cours" || Statut.Value = "Planifiée") &&
        Debut < DateAdd(s, 1, TimeUnit.Hours) && Fin > s)), "✔", "✖"))
```

## Points de vigilance
- Filtrer sur `Mail` et `BorneNum` (délégables) plutôt que sur les colonnes Personne / Recherche.
- SharePoint stocke en UTC : vérifier le fuseau du site (Paris).
- Relire la disponibilité juste avant le `Patch` (deux clics simultanés).
