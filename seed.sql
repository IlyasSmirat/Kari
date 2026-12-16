-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: kraya
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Dumping data for table `client`
--

LOCK TABLES `client` WRITE;
/*!40000 ALTER TABLE `client` DISABLE KEYS */;
INSERT INTO `client` VALUES (2,'El Amrani','Karim','0612345601','karim.elamrani@exemple.ma','Nador','2015-06-12','C01'),(3,'Benali','Sara','0623456702','sara.benali@exemple.ma','Nador','2019-03-04','C02'),(4,'Ouazzani','Mehdi','0634567803','mehdi.ouazzani@exemple.ma','Selouane','2012-11-20','C03'),(5,'Haddou','Nadia','0645678904','nadia.haddou@exemple.ma','Nador','2020-09-15','C04'),(6,'Martin','Julien','0656789005','julien.martin@exemple.fr','Lyon','2010-01-08','C05'),(7,'Ait Brahim','Youssra','0667890106','youssra.aitbrahim@exemple.ma','Zaio','2018-07-30','C06'),(8,'Tahiri','Omar','0678901207','omar.tahiri@exemple.ma','Nador','2016-05-22','C07'),(9,'Rahmouni','Imane','0689012308','imane.rahmouni@exemple.ma','Al Hoceima','2021-02-11','C08'),(10,'Garcia','Lucia','0690123409','lucia.garcia@exemple.es','Malaga','2014-10-03','C09'),(11,'Bouzid','Anas','0601234510','anas.bouzid@exemple.ma','Nador','2022-12-01','C10');
/*!40000 ALTER TABLE `client` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `entretien`
--

LOCK TABLES `entretien` WRITE;
/*!40000 ALTER TABLE `entretien` DISABLE KEYS */;
INSERT INTO `entretien` VALUES (4,'E01',2,'vidange','2026-09-20','2026-09-20',45000,'46000 km'),(5,'E02',5,'pneus','2026-10-05','2026-10-06',180000,'Michelin x4'),(6,'E03',7,'revision','2026-10-28','2026-10-29',120000,NULL),(7,'E04',6,'freins','2026-11-05','2026-11-05',65000,'plaquettes AV'),(8,'E05',3,'vidange','2026-11-18','2026-11-18',40000,NULL),(9,'E06',4,'controle technique','2026-12-28',NULL,30000,NULL),(10,'E07',5,'courroie distribution','2027-01-08',NULL,250000,'urgent avant 80000 km'),(11,'E08',2,'vidange','2027-01-02',NULL,45000,NULL),(12,'E09',7,'revision','2027-03-15',NULL,120000,NULL);
/*!40000 ALTER TABLE `entretien` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `paiement`
--

LOCK TABLES `paiement` WRITE;
/*!40000 ALTER TABLE `paiement` DISABLE KEYS */;
INSERT INTO `paiement` VALUES (1,1,75000,'2026-09-08','especes','P001'),(2,2,300000,'2026-09-10','carte','P002'),(3,2,300000,'2026-09-20','carte','P003'),(4,3,60000,'2026-09-14','especes','P004'),(5,4,315000,'2026-09-25','virement','P005'),(6,5,84000,'2026-10-01','especes','P006'),(7,6,350000,'2026-10-12','carte','P007'),(8,7,60000,'2026-10-12','especes','P008'),(9,9,180000,'2026-10-23','carte','P009'),(10,10,225000,'2026-11-02','virement','P010'),(11,11,70000,'2026-11-07','especes','P011'),(12,12,100000,'2026-11-15','especes','P012'),(13,13,50000,'2026-11-16','especes','P013'),(14,14,240000,'2026-11-24','carte','P014'),(15,16,140000,'2026-12-10','especes','P015'),(16,17,100000,'2026-12-12','especes','P016'),(17,19,200000,'2026-12-01','virement','P017'),(18,12,40000,'2026-11-30','especes','P018');
/*!40000 ALTER TABLE `paiement` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `reservation`
--

LOCK TABLES `reservation` WRITE;
/*!40000 ALTER TABLE `reservation` DISABLE KEYS */;
INSERT INTO `reservation` VALUES (1,2,2,NULL,'2026-09-05','2026-09-08',25000,200000,'terminee','R001'),(2,6,7,NULL,'2026-09-10','2026-09-20',60000,500000,'terminee','R002'),(3,3,3,NULL,'2026-09-12','2026-09-14',30000,150000,'terminee','R003'),(4,8,6,NULL,'2026-09-18','2026-09-25',45000,300000,'terminee','R004'),(5,4,5,NULL,'2026-09-28','2026-10-01',28000,0,'terminee','R005'),(6,10,4,NULL,'2026-10-02','2026-10-12',35000,250000,'terminee','R006'),(7,2,3,NULL,'2026-10-10','2026-10-12',30000,150000,'terminee','R007'),(8,5,2,NULL,'2026-10-15','2026-10-18',25000,200000,'annulee','R008'),(9,8,7,NULL,'2026-10-20','2026-10-23',60000,400000,'terminee','R009'),(10,7,6,NULL,'2026-10-28','2026-11-02',45000,300000,'terminee','R010'),(11,9,4,NULL,'2026-11-05','2026-11-07',35000,200000,'terminee','R011'),(12,3,5,NULL,'2026-11-10','2026-11-15',28000,150000,'terminee','R012'),(13,8,2,NULL,'2026-11-14','2026-11-16',25000,200000,'terminee','R013'),(14,2,7,NULL,'2026-11-20','2026-11-24',60000,400000,'terminee','R014'),(15,6,6,NULL,'2026-12-01','2026-12-05',45000,300000,'annulee','R015'),(16,4,4,NULL,'2026-12-10','2026-12-18',35000,200000,'en_cours','R016'),(17,5,2,NULL,'2026-12-12','2026-12-20',25000,200000,'en_cours','R017'),(18,7,3,NULL,'2026-12-19','2026-12-22',30000,150000,'confirmee','R018'),(19,10,7,NULL,'2026-12-23','2027-01-03',60000,500000,'confirmee','R019'),(20,9,5,NULL,'2026-12-26','2026-12-28',28000,150000,'en_attente','R020'),(21,8,6,NULL,'2027-01-05','2027-01-09',45000,300000,'en_attente','R021'),(22,3,2,NULL,'2027-01-15','2027-01-17',25000,200000,'confirmee','R022');
/*!40000 ALTER TABLE `reservation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping data for table `vehicule`
--

LOCK TABLES `vehicule` WRITE;
/*!40000 ALTER TABLE `vehicule` DISABLE KEYS */;
INSERT INTO `vehicule` VALUES (2,'48213-A-6','Dacia','Logan',2021,'Diesel','Blanc',25000,45200),(3,'51877-B-6','Renault','Clio 5',2022,'Essence','Gris',30000,31800),(4,'60342-A-6','Peugeot','208',2023,'Essence','Rouge',35000,18900),(5,'37129-D-6','Hyundai','Accent',2020,'Diesel','Noir',28000,78400),(6,'55901-B-6','Dacia','Duster',2022,'Diesel','Bleu',45000,40150),(7,'62458-A-6','Toyota','Corolla Hybride',2024,'Hybride','Blanc',60000,9600);
/*!40000 ALTER TABLE `vehicule` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-16 14:45:45
