# Cahier des charges – Legendre Charge V1

Version Word complète : à ajouter dans ce dossier (`Legendre_Charge_Cahier_des_charges.docx`).

## 1. Vision
Réserver une borne en moins de 10 secondes depuis un smartphone (Power Apps) ou Teams sur PC. Affichage en temps réel de l'occupation des 3 bornes du site de Bassens.

## 2. Écrans
**Mobile (mobile first)** : bandeau « ⚡ BORNES BASSENS » + heure de mise à jour · 3 cartes bornes · bouton « Réserver 2h maintenant » · bouton « Libérer ma place » · planning du jour (08h–20h × 3 bornes) · mon statut.

**Teams / PC** : même application, responsive. Logo LEGENDRE, 3 bornes côte à côte, boutons, planning pleine largeur.

### États d'une borne
| État | Couleur | Règle |
|---|---|---|
| Libre | `#00B050` | Aucune réservation en cours |
| Bientôt libre | `#FF9800` | Fin dans 30 min ou moins (seuil à valider) |
| Occupée | `#E53935` | Fin dans plus de 30 min |
| Hors service | `#9AA5B1` | `Actif = Non` |

### Charte
Fond `#F6F8FA` · Bouton principal `#003B5C` (bleu foncé).

## 3. Données SharePoint

### BORNES_RECHARGE
| Colonne | Type |
|---|---|
| Title | Texte (Borne 1/2/3) |
| NumeroBorne | Nombre |
| Actif | Oui/Non |

### BORNES_RESERVATIONS
| Colonne | Type | Note |
|---|---|---|
| Title | Texte | |
| Utilisateur | Personne | |
| Mail | Texte | indexée |
| Borne | Recherche → BORNES_RECHARGE | |
| BorneNum | Nombre | ajout recommandé, indexée |
| Debut | Date et heure | indexée |
| Fin | Date et heure | indexée |
| Statut | Choix | Planifiée / En cours / Terminée / Annulée |
| LiberationAnticipee | Oui/Non | |
| NotifEnvoyee | Oui/Non | ajout recommandé |

Réservation **active** = statut Planifiée ou En cours.

## 4. Règles métier
R1 une réservation active par utilisateur · R2 durée max 4 h · R3 minimum 30 min · R4 08h00–20h00 · R5 libération anticipée · R6 aucun chevauchement.

## 5. Bouton principal
- **Cas 1 – borne libre** : première borne libre, début = maintenant, durée 2 h (plafonnée à 20h00).
- **Cas 2 – tout occupé** : recherche de la prochaine disponibilité → « Réserver dès 14h00 – Borne 2 » (statut Planifiée).

## 6. Notifications
- Teams, 10 min avant la fin : *« Votre réservation de borne se termine dans 10 minutes. Merci de déplacer votre véhicule. »*
- Email, objet : *« Fin imminente de votre réservation de borne »*

## 7. Recette
| Test | Attendu |
|---|---|
| Réserver avec 3 bornes libres | Borne 1, fin +2 h |
| Réserver une 2e fois | Blocage R1 |
| Réserver à 19h00 | Fin 20h00 |
| Réserver à 19h45 | Refus (< 30 min) |
| 3 bornes occupées | « Réserver dès HHhMM – Borne X » |
| Libérer ma place | Borne libre ≤ 60 s sur tous les appareils |
| Fin dans 10 min | Teams + email, une seule fois |
| Deux clics simultanés | Une seule réservation par borne |

## 8. V2
QR Code par borne (`?borne=1`) · confirmation de présence sous 15 min sinon annulation · tableau de bord Power BI (recharges, taux d'occupation, durée moyenne, utilisateurs réguliers, pics).
