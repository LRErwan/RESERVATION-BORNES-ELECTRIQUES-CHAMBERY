# ⚡ Legendre Charge

Réservation des bornes de recharge électriques – **Agence Chambéry / site de Bassens**.

Objectif : permettre à un collaborateur de réserver une borne **en moins de 10 secondes**, depuis son smartphone (Power Apps) ou depuis Microsoft Teams sur PC, sans appel, sans mail et sans Excel partagé.

> Ce dépôt contient la **maquette web cliquable** (démo) et la **documentation technique** de la version de production Power Platform.

---

## 🖥️ Démo

La maquette `index.html` fonctionne seule, sans serveur ni dépendance :

- **En local** : double-cliquer sur `index.html`.
- **En ligne** : activer GitHub Pages (voir plus bas), puis ouvrir `https://<compte>.github.io/legendre-charge/`.

Fonctions simulées :

| Fonction | Comportement |
|---|---|
| Cartes bornes | 🟢 Libre · 🟠 Bientôt libre (≤ 30 min) · 🔴 Occupée |
| Réserver 2h maintenant | Attribue la première borne libre |
| Toutes les bornes occupées | Bouton « Réserver dès HHhMM – Borne X » |
| Planning du jour | Clic sur une case ✔ pour réserver un créneau |
| Libérer ma place | La borne repasse libre immédiatement |
| Rappel | Notification simulée 10 min avant la fin |
| Heure simulée | Curseur / +15 min pour tester les scénarios |

⚠️ La démo stocke les réservations **dans le navigateur** (localStorage) : elles ne sont pas partagées entre utilisateurs. Le partage réel est assuré par SharePoint en production.

---

## 📏 Règles métier

| N° | Règle |
|---|---|
| R1 | Une seule réservation active par utilisateur – message : *« Vous disposez déjà d'une réservation active. »* |
| R2 | Durée maximale : 4 heures |
| R3 | Créneau minimum : 30 minutes |
| R4 | Horaires autorisés : 08h00 → 20h00 |
| R5 | Libération anticipée autorisée, borne disponible immédiatement |
| R6 | Aucun chevauchement sur une même borne |

---

## 🏗️ Architecture de production

```mermaid
flowchart TD
    A[Microsoft Entra ID] --> B[Power Apps Canvas<br/>mobile + onglet Teams]
    B --> C[(SharePoint Online<br/>BORNES_RECHARGE<br/>BORNES_RESERVATIONS)]
    C --> D[Power Automate]
    D --> E[Teams]
    D --> F[Outlook]
```

Connecteurs **standard** uniquement (SharePoint, Teams, Office 365 Outlook) : pas de licence Premium.

---

## 📁 Structure du dépôt

```
legendre-charge/
├── index.html                      # Maquette web cliquable (démo)
├── README.md
├── docs/
│   ├── cahier-des-charges.md       # Spécifications fonctionnelles
├── sharepoint/
│   └── create-lists.ps1            # Création des listes (PnP PowerShell)
├── powerapps/
│   └── formules-powerfx.md         # Formules Power Fx de référence
├── power-automate/
│   └── flux.md                     # Description des flux F1 à F3
└── .github/workflows/pages.yml     # Déploiement GitHub Pages
```

---

## 🚀 Mise en ligne sur GitHub

```bash
git init
git add .
git commit -m "Legendre Charge - maquette et documentation V1"
git branch -M main
git remote add origin https://github.com/<compte>/legendre-charge.git
git push -u origin main
```

Puis dans GitHub : **Settings → Pages → Source : GitHub Actions**. Le workflow `pages.yml` publie la démo à chaque push sur `main`.

> 🔒 Recommandation : créer le dépôt en **privé** (ou dans l'organisation GitHub de l'entreprise), la documentation décrivant un usage interne.

---

## 🗺️ Feuille de route

- [x] Maquette web cliquable
- [x] Cahier des charges V1
- [ ] Listes SharePoint
- [ ] Application Power Apps Canvas
- [ ] Flux Power Automate (rappel, statuts)
- [ ] Déploiement dans Teams
- [ ] V2 : QR Code par borne, contrôle anti-réservation fantôme (15 min), statistiques Power BI

## ⏱️ Estimation

| Tâche | Charge |
|---|---|
| SharePoint | 0,5 j |
| Power Apps | 2 j |
| Power Automate | 0,5 j |
| Tests | 0,5 j |
| Déploiement Teams | 0,5 j |
| **Total** | **3 à 4 jours homme** |

---

Projet porté par **Erwan Leroux** – Direction Après-Vente, LEGENDRE.
