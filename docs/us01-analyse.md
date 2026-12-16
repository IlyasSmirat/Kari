# US-01 — Analyse des données

## 1. Analyse des clients

### 1.1 Structure du fichier

Fichier : `clients_brut.csv`

| Colonne | Type de données proposé |
|---|---|
| ref_carnet | VARCHAR(10) |
| nom | VARCHAR(100) |
| prenom | VARCHAR(100) |
| telephone | CHAR(10) |
| email | VARCHAR(255) |
| ville | VARCHAR(100) |
| date_permis | DATE |
| source | VARCHAR(50) |
| remarque | TEXT |

**Remarque :** `ref_carnet` représente une référence du carnet papier et non une clé primaire de la base de données.

### 1.2 Anomalies et décisions

- C03 et C03b présentent les mêmes informations personnelles.
- Le numéro de téléphone de C03b contient des espaces, contrairement à celui de C03.
- Après normalisation des numéros de téléphone, les deux enregistrements correspondent au même client.

**Décisions :**
- Conserver l'enregistrement C03.
- Considérer C03b comme un doublon et l'exclure des données finales.
- Normaliser les numéros de téléphone en supprimant les espaces.
- Appliquer la règle RG-01 : le numéro de téléphone doit être unique.
- Appliquer la règle RG-02 : le nom, le prénom et le téléphone sont obligatoires.

## 2. Analyse des réservations

### 2.1 Structure du fichier

Fichier : `reservations_brut.csv`

| Colonne | Type de données proposé |
|---|---|
| ref | VARCHAR(10) |
| telephone_client | CHAR(10) |
| immatriculation | VARCHAR(10) |
| date_debut | DATE |
| date_fin | DATE |
| prix_jour_centimes | INT |
| caution_centimes | INT |
| statut | VARCHAR(20) |
| note | TEXT |

**Remarques :**
- `ref` représente une référence du carnet papier et non une clé primaire.
- `telephone_client` permet d'identifier le client à partir de son numéro de téléphone.
- `immatriculation` permet d'identifier le véhicule.
- L'attribut `date_creation` est demandé dans le cahier des charges, mais il est absent du fichier CSV. Il devra être pris en compte lors de la conception de la base de données.

### 2.2 Anomalies et décisions

**1. Doublon — R023**

- R023 présente les mêmes informations que R014.
- Les deux réservations concernent le même client, le même véhicule et la même période.
- Décision : conserver R014 et exclure R023 des données finales après validation.

**2. Chevauchement — R024**

- R024 chevauche la réservation R016 pour le véhicule `60342-A-6`.
- R016 est en cours et R024 est confirmée.
- Décision : signaler cette anomalie au responsable et attendre sa validation avant toute modification.

**3. Dates invalides — R025**

- La date de début est au format `12/11/2026`, contrairement au format attendu `AAAA-MM-JJ`.
- La date de fin est `2026-11-09`, antérieure à la date de début si celle-ci correspond au 12 novembre 2026.
- Décision : demander une vérification au responsable et ne pas corriger automatiquement les dates.

**4. Réservations annulées**

- Les réservations R008 et R015 ont le statut `annulee`.
- Selon la règle RG-12, les réservations annulées sont exclues du contrôle des chevauchements.
- Décision : conserver ces réservations dans l'historique, mais les exclure du contrôle des chevauchements.

**5. Vérification des règles de gestion**

- RG-06 : chaque réservation doit être liée à un seul client et un seul véhicule.
- RG-07 : la date de fin doit être strictement postérieure à la date de début.
- RG-08 : le prix journalier doit être enregistré dans la réservation au moment de sa création.
- RG-09 : la caution doit être comprise entre 0 et 500 000 centimes.
- RG-10 : le statut doit appartenir aux valeurs autorisées.
- RG-11 : un même client ne peut pas avoir deux réservations commençant le même jour.
- RG-12 : un même véhicule ne peut pas avoir deux réservations qui se chevauchent, sauf si l'une des réservations est annulée.

**6. Attribut manquant — date_creation**

- Le cahier des charges demande un attribut `date_creation` pour chaque réservation.
- Cet attribut est absent du fichier `reservations_brut.csv`.
- Décision : ajouter `date_creation` lors de la conception de la base de données, sans inventer de valeurs dans les données brutes.

**Conclusion :**

Les réservations valides sont conservées. Les doublons, les chevauchements et les dates invalides doivent être documentés et vérifiés avant toute correction ou exclusion.

## 3. Analyse des paiements

### 3.1 Structure du fichier

Fichier : `paiements_brut.csv`

| Colonne | Type de données proposé |
|---|---|
| ref | VARCHAR(10) |
| ref_reservation | VARCHAR(10) |
| date_paiement | DATE |
| montant | INT |
| mode | VARCHAR(20) |

**Remarques :**
- `ref` représente une référence du carnet papier et non une clé primaire.
- `ref_reservation` permet d'identifier la réservation associée au paiement.
- Le montant sera stocké en centimes dans la base de données.
- Le mode de paiement doit respecter les valeurs autorisées par la règle RG-16 : `especes`, `carte` ou `virement`.

### 3.2 Anomalies et décisions

**1. Anomalie de format — P018**

- Le montant de P018 est indiqué en dirhams (`400 DH`) au lieu de centimes.
- Décision : convertir le montant en centimes.
- Montant corrigé : 40 000 centimes.

**Règle de conversion :**

1 DH = 100 centimes

400 × 100 = 40 000 centimes.

**2. Vérification de la date — P017**

- P017 concerne la réservation R019.
- La date du paiement est le 2026-12-01, alors que la réservation commence le 2026-12-23.
- Observation : le paiement a été effectué avant le début de la réservation.
- Décision : conserver ce paiement, car il peut représenter un acompte versé à l'avance.

**3. Vérification des règles de gestion**

- RG-13 : chaque paiement doit être lié à une réservation existante.
- RG-14 : une réservation peut avoir plusieurs paiements (acompte et solde).
- RG-15 : la suppression d'une réservation entraîne la suppression de ses paiements.
- RG-16 : le mode de paiement doit être `especes`, `carte` ou `virement`.

**Conclusion :**

Les paiements sont conservés avec leur date réelle et leur montant normalisé en centimes. Chaque paiement doit être associé à une réservation existante et respecter les règles de gestion.

## 4. Analyse des entretiens

### 4.1 Structure du fichier

Fichier : `entretiens_brut.csv`

| Colonne | Type de données proposé |
|---|---|
| ref | VARCHAR(10) |
| immatriculation | VARCHAR(10) |
| type | VARCHAR(50) |
| date_prevue | DATE |
| date_realisee | DATE |
| cout_centimes | INT |
| detail | TEXT |

**Remarques :**
- `ref` représente une référence du carnet papier et non une clé primaire.
- `immatriculation` permet d'identifier le véhicule concerné.
- `date_realisee` peut rester vide (`NULL`) tant que l'entretien n'est pas réalisé.
- Le coût est exprimé en centimes.

### 4.2 Vérification des dates de réalisation

- Les entretiens E06, E07, E08 et E09 ont une date de réalisation vide.
- Observation : ces entretiens peuvent être planifiés mais pas encore réalisés.
- Décision : conserver les dates de réalisation vides (`NULL`), conformément à la règle RG-18.

### 4.3 Anomalie à vérifier — E10

- Référence : E10
- Véhicule : `55901-B-6`
- Type : `assurance`
- Coût : 0 centime
- Observation : le type `assurance` ne représente pas clairement une opération d'entretien.
- Décision : demander confirmation au responsable avant de conserver ou d'exclure cet enregistrement.

### 4.4 Vérification des règles de gestion

- RG-17 : chaque entretien doit être lié à un véhicule.
- RG-18 : la date de réalisation peut rester vide jusqu'à la réalisation de l'entretien. Le coût doit être positif ou égal à zéro.

### 4.5 Décisions et conclusion

- Conserver les entretiens E01 à E09.
- Garder les dates de réalisation vides (`NULL`) pour E06, E07, E08 et E09.
- Demander confirmation au responsable concernant E10, car le type `assurance` ne représente pas clairement une opération d'entretien.
- Le coût de E10 égal à 0 centime est autorisé par la règle RG-18.

**Conclusion :**

Les entretiens E01 à E09 sont conservés. Le cas E10 reste en attente de validation par le responsable. Les données doivent respecter les règles RG-17 et RG-18.

## 5. Analyse du fichier VEHICULES

### 5.1 Structure du fichier

Fichier : `vehicules_brut.csv`

| Colonne | Type de données proposé | Description |
|---|---|---|
| immatriculation | VARCHAR(10) | Numéro d'immatriculation du véhicule |
| marque | VARCHAR(50) | Marque du véhicule |
| modele | VARCHAR(50) | Modèle du véhicule |
| annee | SMALLINT | Année de fabrication |
| carburant | VARCHAR(20) | Type de carburant |
| couleur | VARCHAR(30) | Couleur du véhicule |
| prix_jour_centimes | INT | Prix journalier en centimes |
| kilometrage | INT | Kilométrage du véhicule |

### 5.2 Anomalies et vérifications

- Le fichier contient 6 véhicules.
- Aucune immatriculation en double n'a été constatée.
- Toutes les immatriculations respectent le format attendu.
- Tous les prix journaliers sont compris entre 25 000 et 60 000 centimes, conformément à la règle RG-04 (20 000 à 80 000 centimes).
- Aucune anomalie évidente n'a été détectée dans les autres colonnes.

### 5.3 Décisions

- L'immatriculation sera unique et obligatoire.
- Le prix journalier sera contrôlé selon la règle RG-04.
- Les données des 6 véhicules peuvent être conservées.