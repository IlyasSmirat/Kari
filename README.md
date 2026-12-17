# Kraya — base de données de location de voitures

> Brief 12 · Sprint 4 · *Ilyas Smirat* · *17/12/2026*

## 1. Présentation

Kraya est une base de données relationnelle destinée à gérer l'activité d'une agence fictive de location de voitures située à Nador. Elle centralise les informations des clients, des véhicules, des réservations, des paiements et des entretiens. Ce dépôt contient le schéma SQL, les données de test et les dix requêtes métier demandées.

## 2. Environnement et installation

- **SGBD :** MySQL 8.0.46
- **Environnement :** Windows
- **Serveur :** MySQL Server
- **Moteur de stockage :** InnoDB
- **Encodage :** `utf8mb4`

### Fichiers du projet

| Fichier | Rôle |
|---|---|
| `schema.sql` | Création des cinq tables et de leurs contraintes |
| `seed.sql` | Insertion du jeu de données de test |
| `queries.sql` | Les dix requêtes métier |

### Exécution

1. Démarrer le serveur MySQL et se connecter avec un compte autorisé.
2. Créer et sélectionner la base de données :

```sql
CREATE DATABASE IF NOT EXISTS kraya;
USE kraya;
```

3. Exécuter les fichiers dans cet ordre :

```sql
SOURCE chemin/vers/schema.sql;
SOURCE chemin/vers/seed.sql;
```

4. Exécuter les requêtes du fichier `queries.sql` après le chargement des données.

> Adapter `chemin/vers/` au dossier réel contenant les fichiers SQL.

## 3. Modélisation

### Entités et attributs

| Entité | Attributs principaux | Clé primaire |
|---|---|---|
| CLIENT | `NOM`, `PRENOM`, `TELEPHONE`, `EMAIL`, `VILLE`, `DATE_PERMIS` | `CLIENT_ID` |
| VEHICULE | `IMMATRICULATION`, `MARQUE`, `MODELE`, `ANNEE`, `CARBURANT`, `COULEUR`, `PRIX_JOUR_CENT`, `KILOMETRAGE` | `VEHICULE_ID` |
| RESERVATION | `CLIENT_ID`, `VEHICULE_ID`, `DATE_CREATION`, `DATE_DEBUT`, `DATE_FIN`, `PRIX_JOUR_CENT`, `CAUTION_CENT`, `STATUT` | `RESERVATION_ID` |
| PAIEMENT | `RESERVATION_ID`, `MONTANT_CENT`, `DATE_PAIEMENT`, `MODE` | `PAIEMENT_ID` |
| ENTRETIEN | `VEHICULE_ID`, `TYPE`, `DATE_PREVUE`, `DATE_REALISEE`, `COUT_CENT`, `DETAIL` | `ENTRETIEN_ID` |

### Relations et cardinalités

| Relation | Cardinalité | Clé étrangère |
|---|---|---|
| CLIENT → RESERVATION | 1:N | `RESERVATION.CLIENT_ID` |
| VEHICULE → RESERVATION | 1:N | `RESERVATION.VEHICULE_ID` |
| RESERVATION → PAIEMENT | 1:N | `PAIEMENT.RESERVATION_ID` |
| VEHICULE → ENTRETIEN | 1:N | `ENTRETIEN.VEHICULE_ID` |

### ERD

![Diagramme entité-association (ERD)](docs/erd.png)

La relation entre `CLIENT` et `VEHICULE` est de type N:N : un client peut réserver plusieurs véhicules au fil du temps et un véhicule peut être réservé par plusieurs clients. La table `RESERVATION` joue le rôle de table associative : elle relie un client à un véhicule et porte les informations propres à chaque location (dates, tarif appliqué, caution et statut).

> Placer le fichier du diagramme dans `docs/erd.png` pour que l'image s'affiche sur GitHub.

## 4. Choix de modélisation

1. **Choix :** Utiliser des identifiants techniques indépendants comme clés primaires (`CLIENT_ID`, `VEHICULE_ID`, `RESERVATION_ID`, etc.).
   **Pourquoi :** Les références présentes dans les carnets papier ne sont pas des clés primaires de la base de données. Des identifiants indépendants permettent d'identifier chaque enregistrement.

2. **Choix :** Conserver `PRIX_JOUR_CENT` dans les tables `VEHICULE` et `RESERVATION`.
   **Pourquoi :** Le prix enregistré dans une réservation représente le tarif appliqué au moment de sa création. Il doit rester inchangé même si le prix actuel du véhicule évolue (RG-08).

3. **Choix :** Créer une table `PAIEMENT` liée à `RESERVATION` par une clé étrangère.
   **Pourquoi :** Une réservation peut avoir plusieurs paiements, par exemple un acompte puis le solde. Chaque paiement appartient à une seule réservation (RG-14).

## 5. Contraintes d'intégrité

| Table | Contrainte | Type (PK, FK, NOT NULL, UNIQUE, DEFAULT, CHECK) | Règle de gestion |
|---|---|---|---|
| CLIENT | CLIENT_ID | PK | Identification du client |
| CLIENT | TELEPHONE | UNIQUE, NOT NULL | RG-01 |
| CLIENT | NOM, PRENOM | NOT NULL | RG-02 |
| VEHICULE | VEHICULE_ID | PK | Identification du véhicule |
| VEHICULE | IMMATRICULATION | UNIQUE, NOT NULL | RG-03 |
| VEHICULE | PRIX_JOUR_CENT | CHECK (20000 à 80000) | RG-04 |
| VEHICULE | VEHICULE_ID dans ENTRETIEN et RESERVATION | FK | RG-05, RG-06, RG-17 |
| RESERVATION | RESERVATION_ID | PK | Identification de la réservation |
| RESERVATION | CLIENT_ID | FK, NOT NULL | RG-06 |
| RESERVATION | VEHICULE_ID | FK, NOT NULL | RG-06 |
| RESERVATION | DATE_FIN | CHECK (DATE_FIN > DATE_DEBUT) | RG-07 |
| RESERVATION | PRIX_JOUR_CENT | CHECK (20000 à 80000) | RG-08 |
| RESERVATION | CAUTION_CENT | CHECK (0 à 500000) | RG-09 |
| RESERVATION | STATUT | DEFAULT 'en_attente' et CHECK | RG-10 |
| RESERVATION | CLIENT_ID, DATE_DEBUT | UNIQUE composé | RG-11 |
| RESERVATION | Chevauchement des périodes pour un même véhicule | Contrôle par requête SQL | RG-12 |
| PAIEMENT | PAIEMENT_ID | PK | Identification du paiement |
| PAIEMENT | RESERVATION_ID | FK, NOT NULL | RG-13 |
| PAIEMENT | MONTANT_CENT | CHECK (> 0) | RG-14 |
| PAIEMENT | RESERVATION_ID | FK avec ON DELETE CASCADE | RG-15 |
| PAIEMENT | MODE | CHECK ('especes', 'carte', 'virement') | RG-16 |
| ENTRETIEN | ENTRETIEN_ID | PK | Identification de l'entretien |
| ENTRETIEN | VEHICULE_ID | FK, NOT NULL | RG-17 |
| ENTRETIEN | DATE_REALISEE | NULL autorisé | RG-18 |
| ENTRETIEN | COUT_CENT | CHECK (>= 0) | RG-18 |

**Suppression d'un véhicule référencé :**

La suppression d'un véhicule ayant des réservations ou des entretiens associés est refusée (`ON DELETE RESTRICT`) afin de préserver l'historique des réservations et des entretiens, conformément à la règle RG-05.

## 6. Nettoyage des données brutes

L'analyse des cinq fichiers CSV bruts a permis d'identifier plusieurs anomalies. Les corrections et décisions sont documentées ci-dessous afin de conserver la traçabilité des données.

### 6.1 Clients

- **C03 et C03b :** les deux lignes correspondent au même client. Le numéro de téléphone présente une différence de format (espaces).
- **Décision :** normaliser le numéro de téléphone en supprimant les espaces, conserver C03 et exclure C03b comme doublon.
- Les numéros de téléphone doivent respecter le format `06XXXXXXXX`.

### 6.2 Réservations

- **R023 :** doublon exact de R014.
  - Décision : conserver R014 et exclure R023.

- **R024 :** chevauchement avec R016 pour le même véhicule (`60342-A-6`).
  - Décision : signaler le conflit au responsable et attendre sa validation. Ne pas supprimer automatiquement la réservation.

- **R025 :** date de début au format incorrect (`12/11/2026`) et date de fin (`2026-11-09`) antérieure à la date de début.
  - Décision : signaler l'anomalie au responsable. Ne pas corriger les dates sans confirmation.

- **R008 et R015 :** réservations avec le statut `annulee`.
  - Décision : conserver ces réservations pour l'historique, mais les exclure du contrôle des chevauchements conformément à RG-12.

### 6.3 Paiements

- **P018 :** le montant est indiqué en dirhams (`400 DH`).
  - Décision : convertir le montant en centimes, soit `40000`.

- **P017 :** le paiement est effectué avant la date de début de la réservation R019.
  - Décision : conserver la date réelle du paiement. Il peut s'agir d'un acompte versé à l'avance.

- Les montants sont stockés en centimes dans la base de données.

### 6.4 Entretiens

- **E06 à E09 :** le champ `DATE_REALISEE` est vide.
  - Décision : conserver la valeur `NULL`, car l'entretien n'est pas encore réalisé (RG-18).

- **E10 :** le type indiqué est `assurance`, ce qui ne permet pas de confirmer qu'il s'agit d'un entretien.
  - Décision : demander une validation au responsable avant de conserver ou d'exclure cette ligne.

- Un coût égal à zéro est accepté conformément à RG-18.

### 6.5 Véhicules

- Les six véhicules ont été conservés.
- Aucune immatriculation en double n'a été détectée.
- Les immatriculations respectent le format attendu.
- Les prix journaliers sont compris entre `25000` et `60000` centimes, donc dans la plage autorisée par RG-04.

### 6.6 Règles générales de nettoyage

- Normaliser les formats des dates en `AAAA-MM-JJ`.
- Normaliser les numéros de téléphone en supprimant les espaces.
- Convertir les montants en centimes.
- Respecter l'unicité des numéros de téléphone des clients (RG-01) et des immatriculations des véhicules (RG-03).
- Conserver les données historiques utiles.
- Documenter toute anomalie et ne jamais supprimer ou modifier une donnée sans justification.

Les anomalies nécessitant une décision du responsable restent en attente de validation. Aucune correction incertaine n'est appliquée automatiquement.

## 7. Jeu d'essai

| Table | Nombre de lignes |
|---|---:|
| `CLIENT` | 10 |
| `VEHICULE` | 6 |
| `RESERVATION` | 22 |
| `PAIEMENT` | 18 |
| `ENTRETIEN` | 9 |
| **Total** | **65** |

**Contrôles d'intégrité à illustrer avec des captures :**
- Tenter d'insérer une immatriculation déjà utilisée : la contrainte `UNIQUE` doit refuser le doublon.
- Tenter de supprimer un véhicule déjà référencé dans une réservation ou un entretien : la clé étrangère doit protéger l'historique (`ON DELETE RESTRICT`).
- Vérifier qu'un paiement est supprimé automatiquement avec sa réservation (`ON DELETE CASCADE`), si ce test est réalisé sur une copie de la base.

## 8. Requêtes métier

| N° | Question métier | Notions SQL utilisées |
|---|---|---|
| 1 | Véhicules disponibles aujourd'hui | `NOT EXISTS`, sous-requête, `CURDATE()`, `BETWEEN` |
| 2 | Réservations d'un client (modèle, immatriculation) | `INNER JOIN`, condition `WHERE` |
| 3 | Chiffre d'affaires par mois | `SUM()`, `YEAR()`, `MONTH()`, `GROUP BY`, `ORDER BY` |
| 4 | Clients sans réservation | `LEFT JOIN`, `IS NULL` |
| 5 | Véhicules au-dessus du prix moyen | `AVG()`, sous-requête |
| 6 | Réservations par statut | `COUNT()`, `GROUP BY` |
| 7 | Clients avec plus de 2 réservations | `COUNT()`, `GROUP BY`, `HAVING` |
| 8 | Total encaissé par véhicule | `SUM()`, `JOIN`, `GROUP BY` |
| 9 | Entretiens prévus dans 30 jours | `DATE_ADD()`, `BETWEEN`, `IS NULL` |
| 10 | Top 3 des véhicules les plus loués | `COUNT()`, `GROUP BY`, `ORDER BY DESC`, `LIMIT` |

**Remarque :** pour que le « Top 3 des véhicules les plus loués » représente les locations non annulées, la requête 10 doit exclure le statut `annulee` avec une condition `WHERE R.STATUT <> 'annulee'`.

## 9. Difficultés rencontrées et solutions

- **Modélisation de la relation client-véhicule :** un client peut louer plusieurs véhicules et un véhicule peut être loué par plusieurs clients. La table `RESERVATION` a été utilisée comme table associative et contient les clés étrangères vers `CLIENT` et `VEHICULE`.
- **Conservation du tarif historique :** le prix journalier est enregistré dans `RESERVATION` au moment de la réservation afin qu'une modification du tarif du véhicule ne change pas les anciennes réservations.
- **Calcul du chiffre d'affaires :** le montant encaissé est calculé à partir des paiements et de leur date réelle (`DATE_PAIEMENT`), et non à partir du prix théorique des réservations.
- **Contrôle des chevauchements :** les réservations annulées sont ignorées lors du contrôle. La règle RG-12 nécessite une requête de vérification dédiée, car elle ne se résume pas à une contrainte `CHECK`.
- **Requêtes avec agrégations :** `GROUP BY` et `HAVING` permettent respectivement de regrouper les résultats et de filtrer les groupes selon leur nombre de réservations.

## 10. Captures d'écran

Les captures sont regroupées dans le dossier `docs/screenshots/`. Les résultats des dix requêtes métier sont présentés deux par deux afin de garder des images lisibles.

### 10.1 Structure de la base de données

![Structure de la base de données](docs/screenshots/database.png)

### 10.2 Structure des tables

![Structure des tables](docs/screenshots/tables.png)

### 10.3 Jeu d'essai

![Données de test](docs/screenshots/seed-data.png)

### 10.4 Résultats des requêtes métier

#### Requêtes 1 et 2

![Résultats des requêtes 1 et 2](docs/screenshots/queries-1-2.png)

#### Requêtes 3 et 4

![Résultats des requêtes 3 et 4](docs/screenshots/queries-3-4.png)

#### Requêtes 5 et 6

![Résultats des requêtes 5 et 6](docs/screenshots/queries-5-6.png)

#### Requêtes 7 et 8

![Résultats des requêtes 7 et 8](docs/screenshots/queries-7-8.png)

#### Requêtes 9 et 10

![Résultats des requêtes 9 et 10](docs/screenshots/queries-9-10.png)

### 10.5 Tests des contraintes d'intégrité

![Tests des contraintes d'intégrité](docs/screenshots/constraints-tests.png)

> Les fichiers image doivent porter exactement les noms indiqués et être placés dans `docs/screenshots/` pour s'afficher correctement sur GitHub.
