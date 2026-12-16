# Kraya — base de données de location de voitures

> Brief 12 · Sprint 4 · *Prénom Nom* · *date de rendu*

## 1. Présentation

*En 3 lignes : le besoin de Kraya et ce que contient ce dépôt.*

## 2. Installation

**SGBD choisi :** MySQL 8.0.46

**Environnement :** Windows

**Serveur :** MySQL Server

## 3. Modélisation

### Entités et attributs

| Entité | Attributs principaux | Clé primaire |
|---|---|---|
| | | |

### Relations et cardinalités

| Relation | Cardinalité | Clé étrangère |
|---|---|---|
| client → réservation | 1:N | |
| | | |

### ERD

![ERD](docs/erd.png)

*Si une relation N:N apparaît entre client et véhicule, expliquez ici le rôle de la table pivot.*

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
| RESERVATION | CAUTION_CENTIMES | CHECK (0 à 500000) | RG-09 |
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
| ENTRETIEN | COUT_CENTIMES | CHECK (>= 0) | RG-18 |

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
|---|---|
| client | |
| vehicule | |
| reservation | |
| paiement | |
| entretien | |

**Tests d'erreur provoqués :**
- Insertion d'une immatriculation en double → *message d'erreur obtenu + capture*
- Suppression d'une ligne référencée → *comportement obtenu + capture*

## 8. Requêtes métier

| N° | Question métier | Notions SQL utilisées |
|---|---|---|
| 1 | Véhicules disponibles aujourd'hui | |
| 2 | Réservations d'un client (modèle, immatriculation) | |
| 3 | Chiffre d'affaires par mois | |
| 4 | Clients sans réservation | LEFT JOIN |
| 5 | Véhicules au-dessus du prix moyen | |
| 6 | Réservations par statut | GROUP BY |
| 7 | Clients avec plus de 2 réservations | HAVING |
| 8 | Total encaissé par véhicule | |
| 9 | Entretiens prévus dans 30 jours | |
| 10 | Top 3 des véhicules les plus loués | LIMIT |

## 9. Difficultés rencontrées

*Problème → recherche effectuée → solution.*

## 10. Captures

*Résultats de requêtes, messages d'erreur, ERD.*
