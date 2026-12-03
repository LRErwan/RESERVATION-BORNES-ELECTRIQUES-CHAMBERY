# Flux Power Automate

Tous les flux utilisent des connecteurs standard (SharePoint, Microsoft Teams, Office 365 Outlook).

| Flux | Déclencheur | Actions |
|---|---|---|
| F1 – Rappel fin | Récurrence 5 min (08h–20h) | Réservations *En cours*, fin ≤ 10 min, `NotifEnvoyee = Non` → message Teams + email → `NotifEnvoyee = Oui` |
| F2 – Démarrage | Récurrence 5 min | *Planifiée* dont le début est atteint → *En cours* |
| F3 – Clôture | Récurrence 5 min | *En cours* dont la fin est dépassée → *Terminée* |

## F1 – Filtre OData (« Obtenir les éléments »)
```
Statut eq 'En cours' and NotifEnvoyee eq 0
and Fin ge '@{utcNow()}' and Fin le '@{addMinutes(utcNow(), 10)}'
```

## F2 – Filtre OData
```
Statut eq 'Planifiée' and Debut le '@{utcNow()}'
```

## F3 – Filtre OData
```
Statut eq 'En cours' and Fin lt '@{utcNow()}'
```

## Messages
- **Teams** (Publier en tant que Flow bot, conversation avec `Mail`) :
  « Votre réservation de borne se termine dans 10 minutes. Merci de déplacer votre véhicule. »
- **Email** – objet : « Fin imminente de votre réservation de borne »

## V2 – Anti-réservation fantôme
Récurrence 5 min : *En cours* sans confirmation de présence et `Debut` < maintenant − 15 min → *Annulée* + notification.
