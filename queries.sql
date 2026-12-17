-- ============================================
-- REQUETE 01 : Vehicules disponibles aujourd'hui
-- ============================================

SELECT *
FROM VEHICULE V
WHERE NOT EXISTS (
    SELECT 1
    FROM RESERVATION R
    WHERE R.VEHICULE_ID = V.VEHICULE_ID
      AND CURDATE() BETWEEN R.DATE_DEBUT AND R.DATE_FIN
      AND R.STATUT <> 'annulee'
);

--====================================================
-- REQUETE 02 : réservations d'un client avec modèle et immatriculation
--====================================================

select C.NOM,
 C.PRENOM,
 V.MODELE,
 V.IMMATRICULATION,
 R.DATE_DEBUT,
 R.DATE_FIN
 FROM client C
 JOIN reservation R
 ON C.CLIENT_ID = R.CLIENT_ID
 JOIN vehicule V
 ON R.VEHICULE_ID = V.VEHICULE_ID
 WHERE C.CLIENT_ID = 5


 --===================================
 -- REQUETE 03 : chiffre d'affaires par mois
 --===================================

 SELECT
YEAR(DATE_PAIEMENT) AS ANNEE,
MONTH(DATE_PAIEMENT) AS MOIS,
sum(MONTANT_CENT) AS CHIFFRE_AFFAIRE
FROM paiement
GROUP BY
ANNEE,
MOIS
ORDER BY
ANNEE,
MOIS;


--================================================
-- REQUETE 04 : clients sans réservation avec LEFT JOIN
--================================================

SELECT
    C.CLIENT_ID,
    C.NOM,
    C.PRENOM
FROM CLIENT C
LEFT JOIN RESERVATION R
    ON C.CLIENT_ID = R.CLIENT_ID
WHERE R.CLIENT_ID IS NULL;


--=================================================
-- REQUETE 05 : véhicules dont le prix_jour dépasse la moyenne.
--=================================================

SELECT *
FROM VEHICULE
WHERE PRIX_JOUR_CENT > (
    SELECT AVG(PRIX_JOUR_CENT)
    FROM VEHICULE
);


--===========================================
-- REQUETE 06 : réservations par statut avec GROUP BY
--===========================================

SELECT 
STATUT,
count(*) AS 'NUMBER'
FROM reservation
GROUP BY STATUT;


--=====================================================
-- REQUETE 07 : clients ayant plus de 2 réservations avec HAVING
--=====================================================

SELECT
    C.CLIENT_ID,
    C.NOM,
    C.PRENOM,
    COUNT(R.RESERVATION_ID) AS NOMBRE_RESERVATIONS
FROM CLIENT C
JOIN RESERVATION R
    ON C.CLIENT_ID = R.CLIENT_ID
GROUP BY
    C.CLIENT_ID,
    C.NOM,
    C.PRENOM
HAVING COUNT(R.RESERVATION_ID) > 2;

--====================================
-- REQUETE 08 : total encaissé par véhicule
--====================================

SELECT 
V.VEHICULE_ID,
V.MODELE,
SUM(P.MONTANT_CENT) AS 'ENCAISSE'
FROM vehicule V
JOIN reservation R
ON V.VEHICULE_ID = R.VEHICULE_ID
JOIN paiement P
ON R.RESERVATION_ID = P.RESERVATION_ID
group by
V.VEHICULE_ID,
V.MODELE;

--=====================================
-- REQUETE 09 :  entretiens prévus dans 30 jours
--=====================================

SELECT
    V.VEHICULE_ID,
    V.MARQUE,
    E.TYPE,
    E.DATE_PREVUE
FROM VEHICULE V
JOIN ENTRETIEN E
    ON V.VEHICULE_ID = E.VEHICULE_ID
WHERE E.DATE_PREVUE BETWEEN CURDATE()
    AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)
    AND E.DATE_REALISEE IS NULL;

--===================================================
-- REQUETE 10 :  top 3 des véhicules les plus loués avec LIMIT
--===================================================

SELECT
V.VEHICULE_ID,
V.MARQUE,
COUNT(R.RESERVATION_ID)
FROM vehicule V
JOIN reservation R
ON V.VEHICULE_ID = R.VEHICULE_ID
WHERE R.STATUT <> 'annulee'
group by
V.VEHICULE_ID,
V.MARQUE
ORDER BY
COUNT(R.RESERVATION_ID) DESC
LIMIT 3;

