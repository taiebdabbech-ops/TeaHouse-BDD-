# 🍵 TeaHouse — Système de Gestion d'une Chaîne de Salons de Thé

> **Projet Base de Données Relationnelles** · Groupe 8 · SUP'COM 2025/2026  
> **Auteurs :** Taieb DABBECH & Borhen Eddine LABIDI

---

## 📋 Description

**TeaHouse** est une base de données relationnelle complète conçue pour gérer une chaîne de salons de thé multi-établissements.  
Le système centralise et organise toutes les opérations : clients, réservations, commandes, employés, stocks et performances.

La base couvre **3 salons** simulés (Tunis · Sousse · Sfax) avec des données réelles de test.

---

## 🏗️ Structure du Projet

```
TeaHouse-BDD/
├── README.md
├── TeaHouse_SQL_Complet.sql          ← Script principal (DDL + DML + Triggers)
├── TeaHouse_30_Requetes.pdf          ← Les 30 requêtes SQL documentées
└── docs/
    ├── MCD_MLD_TeaHouse.pdf          ← Modèle Conceptuel & Logique de Données
    └── Cahier_des_charges.pdf        ← Spécifications fonctionnelles complètes
```

---

## 🎯 Objectifs du Système

| # | Fonctionnalité | Description |
|---|---------------|-------------|
| BF1 | 🏪 **Salons** | Gestion des établissements, statuts, horaires, tables |
| BF2 | 👥 **Employés** | Postes, affectations, hiérarchie, spécialisations, remplacements |
| BF3 | ⭐ **Clients** | Fidélité, cumul de points, niveaux Bronze → Platine |
| BF4 | 📅 **Réservations** | Disponibilité en temps réel, gestion des créneaux |
| BF5 | 🧾 **Commandes** | Sur place & à emporter, modes de paiement multiples |
| BF6 | 📦 **Stock** | Suivi par salon, alertes automatiques, seuils critiques |
| BF7 | 🏷️ **Produits** | Catalogue, catégories, promotions datées |
| BF8 | 📊 **Reporting** | CA, KPI, analyse ABC, classements, détection d'anomalies |

---

## 🗄️ Modèle de Données

### Chiffres clés

| Élément | Nombre |
|---------|--------|
| Tables Oracle SQL | **28** |
| Entités MCD | **15** |
| Relations N:N (entités associatives) | **8** |
| Contraintes d'intégrité (CI) | **15** |
| Niveaux de normalisation | **BCNF** |

### Tables principales

| Domaine | Tables |
|---------|--------|
| 🏗️ **Structure** | `CHAINE`, `SALON`, `TABLE_SALON`, `HORAIRE` |
| 👥 **Ressources Humaines** | `EMPLOYE`, `POSTE`, `AFFECTATION`, `REMPLACEMENT` |
| 👤 **Sous-types employés** | `EMP_GERANT`, `EMP_PREPARATEUR`, `EMP_SERVEUR`, `EMP_RESP_STOCK` |
| 🛒 **Commerce** | `COMMANDE`, `LIGNE_COMMANDE`, `RESERVATION`, `RES_TABLE` |
| 🧾 **Catalogue** | `PRODUIT`, `CATEGORIE`, `PROMOTION`, `PRODUIT_PROMOTION` |
| ⭐ **Fidélité** | `CLIENT`, `NIVEAU_FIDELITE` |
| 📦 **Stock** | `STOCK`, `INGREDIENT`, `RECETTE`, `MOUVEMENT_STOCK` |
| 🚚 **Approvisionnement** | `FOURNISSEUR`, `APPROVISIONNEMENT` |

### Héritage ISA — Spécialisation d'EMPLOYE

```
EMPLOYE (entité générale)
├── EMP_GERANT        → objectif_ca, taux_bonus, kpi_satisfaction
├── EMP_PREPARATEUR   → specialite, certification, niveau_expertise
├── EMP_SERVEUR       → zone_salle, nb_tables_max
└── EMP_RESP_STOCK    → zone_responsabilite, budget_mensuel
```

> Héritage **partiel** et **disjoint** selon la méthode Merise.

---

## 📐 Règles de Gestion Clés

| Code | Règle |
|------|-------|
| RG01 | Statuts contrôlés : `actif · fermé · réservée · payée` |
| RG03 | Programme fidélité : Bronze (0–99 pts) → Argent (100–299) → Or (300–699) → Platine (700+) |
| RG04 | Alerte stock automatique : `ALERTE · CRITIQUE · RUPTURE TOTALE` |
| RG06 | Vérification disponibilité avant toute réservation |
| RG08 | Promotions datées : `SYSDATE BETWEEN date_debut AND date_fin` |
| CI-01 | Anti-boucle superviseur : `id_superviseur ≠ id_employe` |
| CI-05 | Non-chevauchement des réservations sur la même table |
| CI-09 | Cohérence prix : `prix_vente ≥ cout_revient` |
| CI-10 | Stock non négatif : `quantite_disponible ≥ 0` |
| CI-11 | Exactement **1 gérant actif** par salon à tout moment |

---

## 💾 Les 30 Requêtes SQL — 4 Niveaux de Complexité

### Bloc A — Requêtes Simples (REQ-01 à REQ-05)
Sélections, filtres, tris de base.
- REQ-01 : Liste des salons actifs
- REQ-02 : Produits disponibles triés par prix décroissant
- REQ-03 : Employés d'un salon avec leur poste
- REQ-04 : Réservations des 7 prochains jours
- REQ-05 : Stocks en alerte (quantité ≤ seuil)

### Bloc B — Agrégations & Groupements (REQ-06 à REQ-11)
GROUP BY, HAVING, fonctions d'agrégation.
- REQ-06 : Chiffre d'affaires par salon
- REQ-07 : Produits les plus vendus (analyse des ventes)
- REQ-08 : Capital points du programme de fidélité
- REQ-09 : Performance des serveurs (CA généré)
- REQ-10 : Marge par catégorie de produits
- REQ-11 : Taux d'annulation des réservations par salon

### Bloc C — Jointures Multiples & Sous-requêtes (REQ-12 à REQ-20)
LEFT JOIN, EXISTS, NOT EXISTS, sous-requêtes corrélées.
- REQ-12 : Détail complet d'une commande (ticket de caisse)
- REQ-13 : Clients au-dessus du panier moyen
- REQ-14 : Promotions actives et produits associés
- REQ-15 : Hiérarchie de supervision (auto-jointure)
- REQ-16 : Ingrédients sans produit actif (LEFT JOIN + IS NULL)
- REQ-17 : Clients avec réservation ET commande (EXISTS)
- REQ-18 : Produits jamais commandés (NOT EXISTS)
- REQ-19 : Dépenses par fournisseur
- REQ-20 : Remplacements en cours (IN + sous-requête)

### Bloc D — Requêtes Métier Avancées (REQ-21 à REQ-30)
Fonctions fenêtres, CTE, RANK, LAG, CASE, FROM DUAL.
- REQ-21 : Analyse ABC des produits (classement cumulatif)
- REQ-22 : Classement RANK des salons par CA mensuel
- REQ-23 : Évolution journalière du CA avec variation via `LAG()`
- REQ-24 : Coût matière de chaque produit (CTE)
- REQ-25 : Clients éligibles à une montée de niveau (CTE + CASE)
- REQ-26 : Créneaux horaires de forte affluence
- REQ-27 : Alertes stock consolidées multi-salons
- REQ-28 : Salons sans activité en cours (NOT IN)
- REQ-29 : Vérification réalisabilité produit vs stock disponible
- REQ-30 : Dashboard direction — KPI global (FROM DUAL)

---

## 📊 Données de Test — Aperçu

```
Salons actifs    : 3  (Tunis Centre · Sousse · Sfax)
Employés actifs  : 11
Clients          : 8
Produits menu    : 11 disponibles
Promotions       : 2 actives (Happy Hour Thés · Ramadan Spécial)
Fournisseurs     : 4
CA simulé (mars) : 195.5 DT
```

### Programme de Fidélité — Répartition clients

| Niveau | Points | Clients |
|--------|--------|---------|
| 🥉 Bronze | 0 – 99 pts | 2 |
| 🥈 Argent | 100 – 299 pts | 2 |
| 🥇 Or | 300 – 699 pts | 2 |
| 💎 Platine | 700+ pts | 2 |

---

## ⚙️ Besoins Non Fonctionnels

| Critère | Détail |
|---------|--------|
| ⚡ **Performance** | Requêtes courantes < 2 secondes · Index optimisés |
| 🔒 **Sécurité** | Contrôle d'accès par rôles (RBAC) · Vues sécurisées |
| 🔗 **Intégrité** | PK, FK, CHECK, UNIQUE appliqués par le SGBD |
| 📈 **Scalabilité** | Jusqu'à 50 salons sans modification structurelle |
| 🔧 **Maintenabilité** | Normalisé BCNF · Dictionnaire de données complet |
| 🕐 **Traçabilité** | Tout mouvement horodaté avec id employé responsable |
| 💻 **Portabilité** | Compatible Oracle 19c+ · PostgreSQL 14+ |

---

## 🚀 Installation & Utilisation

### Prérequis
- Oracle SQL Developer ou tout client Oracle 19c+
- Connexion à une base Oracle (locale ou distante)

### Exécution

```sql
-- 1. Ouvrir Oracle SQL Developer
-- 2. Se connecter à votre base de données

-- 3. Exécuter le script complet dans l'ordre :
@TeaHouse_SQL_Complet.sql

-- Le script effectue automatiquement :
-- ① DROP des tables existantes (nettoyage)
-- ② CREATE de toutes les tables (DDL)
-- ③ INSERT des données de test (DML)
-- ④ COMMIT final
```

### Vérification rapide

```sql
-- Vérifier les salons créés
SELECT nom, ville, statut FROM SALON;

-- Vérifier le dashboard global
SELECT
  (SELECT COUNT(*) FROM SALON WHERE statut='actif')   AS salons_actifs,
  (SELECT COUNT(*) FROM EMPLOYE WHERE statut='actif') AS employes,
  (SELECT COUNT(*) FROM CLIENT)                       AS clients
FROM DUAL;
```

---

## 📁 Documentation

| Fichier | Contenu |
|---------|---------|
| [`docs/MCD_MLD_TeaHouse.pdf`](docs/MCD_MLD_TeaHouse.pdf) | Modèle Conceptuel (Merise) + Modèle Logique complet |
| [`docs/Cahier_des_charges.pdf`](docs/Cahier_des_charges.pdf) | Spécifications, acteurs, règles de gestion |
| [`TeaHouse_30_Requetes.pdf`](TeaHouse_30_Requetes.pdf) | Les 30 requêtes SQL avec explications et sorties |

---

## 🛠️ Technologies

![Oracle](https://img.shields.io/badge/Oracle-19c-red?logo=oracle)
![SQL](https://img.shields.io/badge/SQL-Relationnel-blue)
![Merise](https://img.shields.io/badge/Méthode-Merise-green)

- **SGBD :** Oracle 19c (Oracle SQL Developer)
- **Méthode de conception :** Merise (MCD → MLD → MPD)
- **Normalisation :** BCNF (Boyce-Codd Normal Form)
- **Paradigmes SQL :** DDL · DML · Fonctions fenêtres · CTE · Triggers

---

## 👨‍💻 Auteurs

| Nom | Rôle |
|-----|------|
| **Taieb DABBECH** | Conception BDD · Requêtes SQL · Documentation |
| **Borhen Eddine LABIDI** | Conception BDD · Requêtes SQL · Documentation |

**Groupe 8 — Bases de Données Relationnelles — SUP'COM 2025/2026**

---

*🍵 TeaHouse — Projet académique réalisé dans le cadre du cours de Bases de Données Relationnelles à SUP'COM.*
