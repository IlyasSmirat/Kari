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
--
--===========================================
