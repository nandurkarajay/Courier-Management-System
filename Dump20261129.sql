-- MySQL dump 10.13  Distrib 8.0.40, for Win64 (x86_64)
--
-- Host: localhost    Database: courier_db
-- ------------------------------------------------------
-- Server version	8.0.40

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
-- Table structure for table `branch`
--

DROP TABLE IF EXISTS `branch`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `branch` (
  `bid` int NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pin` char(6) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cityid` int NOT NULL,
  PRIMARY KEY (`bid`),
  KEY `fk_branch_city` (`cityid`),
  CONSTRAINT `fk_branch_city` FOREIGN KEY (`cityid`) REFERENCES `city` (`city_id`)
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `branch`
--

LOCK TABLES `branch` WRITE;
/*!40000 ALTER TABLE `branch` DISABLE KEYS */;
INSERT INTO `branch` VALUES (1,'Pune Central Hub','Shivajinagar, FC Road','411005',1),(2,'Mumbai Central Hub','Dadar West, Tilak Road','400014',2),(3,'Nashik Hub','College Road','422005',3),(4,'Nagpur Hub','Sitabuldi Main Road','440012',4),(5,'Delhi Central Hub','Connaught Place, Block A','110001',5),(6,'Bengaluru Central Hub','MG Road','560001',6),(7,'Hyderabad Central Hub','Begumpet, Greenlands','500016',7),(8,'Chennai Central Hub','T Nagar, Usman Road','600017',8),(9,'Kolkata Central Hub','Park Street','700016',9),(10,'Ahmedabad Hub','CG Road, Navrangpura','380009',10),(11,'Jaipur Hub','MI Road','302001',11),(12,'Lucknow Hub','Hazratganj','226001',12),(13,'Indore Hub','Vijay Nagar','452010',13),(14,'Bhopal Hub','MP Nagar Zone 1','462011',14),(15,'Surat Hub','Ring Road','395002',15),(16,'Kochi Hub','MG Road, Ernakulam','682016',16),(17,'Chandigarh Hub','Sector 17','160017',17),(18,'Patna Hub','Boring Road','800001',18),(19,'Coimbatore Hub','RS Puram','641002',19),(20,'Visakhapatnam Hub','Dwaraka Nagar','530016',20),(21,'Pune Hinjewadi Branch','Hinjewadi Phase 1','411057',1),(22,'Mumbai Andheri Branch','Andheri East, MIDC','400069',2),(23,'Delhi Dwarka Branch','Sector 10, Dwarka','110075',5),(24,'Bengaluru Whitefield Branch','ITPL Main Road','560066',6),(25,'Hyderabad Gachibowli Branch','Financial District','500032',7);
/*!40000 ALTER TABLE `branch` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `city`
--

DROP TABLE IF EXISTS `city`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `city` (
  `city_id` int NOT NULL AUTO_INCREMENT,
  `cname` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`city_id`),
  UNIQUE KEY `uq_city_cname` (`cname`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `city`
--

LOCK TABLES `city` WRITE;
/*!40000 ALTER TABLE `city` DISABLE KEYS */;
INSERT INTO `city` VALUES (10,'Ahmedabad'),(6,'Bengaluru'),(14,'Bhopal'),(17,'Chandigarh'),(8,'Chennai'),(19,'Coimbatore'),(5,'Delhi'),(7,'Hyderabad'),(13,'Indore'),(11,'Jaipur'),(16,'Kochi'),(9,'Kolkata'),(12,'Lucknow'),(2,'Mumbai'),(4,'Nagpur'),(3,'Nashik'),(18,'Patna'),(1,'Pune'),(15,'Surat'),(20,'Visakhapatnam');
/*!40000 ALTER TABLE `city` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `courier`
--

DROP TABLE IF EXISTS `courier`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `courier` (
  `courier_id` int NOT NULL AUTO_INCREMENT,
  `cid` int NOT NULL,
  `s_bid` int NOT NULL,
  `d_bid` int NOT NULL,
  `pay_amt` decimal(10,2) NOT NULL,
  `mode_id` int NOT NULL,
  `date` date NOT NULL,
  `receiver_name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_ph` char(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Booked',
  `delivery_date` date DEFAULT NULL,
  PRIMARY KEY (`courier_id`),
  KEY `fk_courier_customer` (`cid`),
  KEY `fk_courier_src` (`s_bid`),
  KEY `fk_courier_dst` (`d_bid`),
  KEY `fk_courier_mode` (`mode_id`),
  CONSTRAINT `fk_courier_customer` FOREIGN KEY (`cid`) REFERENCES `customer` (`cid`),
  CONSTRAINT `fk_courier_dst` FOREIGN KEY (`d_bid`) REFERENCES `branch` (`bid`),
  CONSTRAINT `fk_courier_mode` FOREIGN KEY (`mode_id`) REFERENCES `mode` (`mid`),
  CONSTRAINT `fk_courier_src` FOREIGN KEY (`s_bid`) REFERENCES `branch` (`bid`),
  CONSTRAINT `ck_courier_amt` CHECK ((`pay_amt` > 0)),
  CONSTRAINT `ck_courier_branches` CHECK ((`s_bid` <> `d_bid`)),
  CONSTRAINT `ck_courier_dates` CHECK (((`delivery_date` is null) or (`delivery_date` >= `date`))),
  CONSTRAINT `ck_courier_status` CHECK ((`status` in (_utf8mb4'Booked',_utf8mb4'In Transit',_utf8mb4'Delivered',_utf8mb4'Returned',_utf8mb4'Cancelled')))
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `courier`
--

LOCK TABLES `courier` WRITE;
/*!40000 ALTER TABLE `courier` DISABLE KEYS */;
INSERT INTO `courier` VALUES (1,27,9,10,450.00,4,'2026-01-04','Isha Nair','7849855683','Delivered','2026-01-15'),(2,32,10,23,355.00,3,'2026-01-06','Sanjay Jadhav','7013327967','Delivered','2026-01-09'),(3,28,24,5,475.00,3,'2026-01-26','Vikram Kulkarni','8816354011','Delivered','2026-02-02'),(4,24,15,24,1050.00,1,'2026-02-08','Sneha Sharma','8592115327','Delivered','2026-02-10'),(5,11,9,17,805.00,2,'2026-02-13','Karan Rao','9770775106','Delivered','2026-02-18'),(6,18,7,3,160.00,4,'2026-03-05','Vikram Kulkarni','8461351619','Returned',NULL),(7,32,10,23,1170.00,1,'2026-03-11','Neha Jadhav','8089487464','Delivered','2026-03-13'),(8,22,24,12,490.00,3,'2026-03-20','Tanvi Rao','9995515669','Delivered','2026-03-25'),(9,45,25,19,555.00,2,'2026-03-21','Sanjay Jadhav','9565470567','Delivered','2026-03-23'),(10,48,7,5,1370.00,1,'2026-04-07','Nikhil Rao','7403301320','Cancelled',NULL),(11,38,12,1,1155.00,1,'2026-04-10','Ramesh Mehta','9119602780','Cancelled',NULL),(12,35,9,24,435.00,4,'2026-04-13','Neha Jadhav','8248296017','Delivered','2026-04-20'),(13,34,14,6,715.00,2,'2026-04-18','Karan Rao','9478923524','Delivered','2026-04-20'),(14,12,7,23,255.00,4,'2026-04-20','Anjali Pillai','7148335414','Delivered','2026-04-26'),(15,19,17,13,645.00,2,'2026-05-13','Sanjay Reddy','9384164975','Delivered','2026-05-15'),(16,27,9,18,240.00,3,'2026-05-18','Meera Pillai','7085347042','Delivered','2026-05-22'),(17,2,21,18,1345.00,1,'2026-05-23','Meera Patil','8544201461','Delivered','2026-05-25'),(18,37,7,25,135.00,2,'2026-05-30','Amit Chavan','8147865893','Delivered','2026-05-31'),(19,43,25,24,255.00,3,'2026-06-09','Rahul Kulkarni','8885681067','Delivered','2026-06-12'),(20,44,2,15,320.00,2,'2026-06-12','Divya Patil','8136334370','Delivered','2026-06-13'),(21,17,8,23,700.00,3,'2026-06-15','Ramesh Mehta','7424646686','Delivered','2026-06-22'),(22,29,23,22,1265.00,1,'2026-06-28','Tanvi Iyer','9342172334','Returned',NULL),(23,47,21,4,535.00,2,'2026-06-30','Mahesh Chavan','7168865611','Delivered','2026-07-02'),(24,10,21,1,150.00,2,'2026-07-02','Sanjay Kapoor','7534940429','Delivered','2026-07-03'),(25,4,16,6,125.00,4,'2026-07-06','Tanvi Rao','9619568080','Delivered','2026-07-10'),(26,3,5,21,235.00,4,'2026-07-08','Aarav Pillai','9703927330','Delivered','2026-07-14'),(27,41,5,20,345.00,4,'2026-07-10','Varun Gupta','8114635110','Delivered','2026-07-16'),(28,43,7,18,615.00,2,'2026-07-17','Manoj Mehta','9637167155','Delivered','2026-07-19'),(29,50,1,20,270.00,4,'2026-07-20','Deepak Pillai','7770579299','Delivered','2026-07-26'),(30,45,7,16,280.00,4,'2026-07-24','Sneha Sharma','9861581299','Delivered','2026-08-01'),(31,8,21,17,320.00,4,'2026-08-06','Nikhil Chavan','8635167682','Delivered','2026-08-13'),(32,30,11,2,960.00,1,'2026-08-07','Aditya Singh','7264366282','Delivered','2026-08-11'),(33,6,5,23,85.00,3,'2026-08-10','Sanjay Shah','7426283709','Delivered','2026-08-11'),(34,37,19,1,370.00,3,'2026-08-14','Aarav Pillai','7870415178','Returned',NULL),(35,32,10,2,190.00,3,'2026-08-22','Aditya Sharma','9782760821','Delivered','2026-08-25'),(36,41,23,2,275.00,4,'2026-08-27','Sanjay Shah','9238696953','Delivered','2026-09-03'),(37,36,4,24,410.00,3,'2026-09-05','Sneha Sharma','7510063717','Delivered','2026-09-10'),(38,45,7,16,1170.00,1,'2026-09-13','Tanvi Iyer','8098680154','Delivered','2026-09-15'),(39,16,25,7,145.00,2,'2026-09-15','Sanjay Jadhav','9215205114','Delivered','2026-09-16'),(40,39,1,3,135.00,4,'2026-09-16','Sanjay Shah','7238613521','Delivered','2026-09-22'),(41,33,5,22,1565.00,1,'2026-09-19','Arjun Shah','8604054246','Delivered','2026-09-21'),(42,42,16,4,1685.00,1,'2026-09-21','Deepak Joshi','7297447660','Delivered','2026-09-23'),(43,20,23,5,115.00,3,'2026-09-22','Mahesh Chavan','9496570960','Delivered','2026-09-24'),(44,45,25,22,310.00,3,'2026-10-04','Rahul Kulkarni','8710996444','In Transit',NULL),(45,22,24,1,170.00,4,'2026-10-09','Ramesh Rao','9660756896','In Transit',NULL),(46,25,9,10,395.00,4,'2026-10-15','Anjali Pillai','8220987695','Delivered','2026-10-23'),(47,41,23,5,195.00,2,'2026-10-20','Divya Nair','7760028220','Delivered','2026-10-21'),(48,23,1,12,425.00,3,'2026-10-23','Divya Nair','9062443177','Delivered','2026-10-28'),(49,1,22,24,325.00,3,'2026-10-26','Sneha Pillai','7534479672','In Transit',NULL),(50,15,11,1,600.00,2,'2026-10-27','Varun Gupta','8869227138','Booked',NULL);
/*!40000 ALTER TABLE `courier` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer`
--

DROP TABLE IF EXISTS `customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer` (
  `cid` int NOT NULL AUTO_INCREMENT,
  `cname` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ph` char(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cadd` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city_id` int NOT NULL,
  PRIMARY KEY (`cid`),
  UNIQUE KEY `uq_customer_ph` (`ph`),
  UNIQUE KEY `uq_customer_email` (`email`),
  KEY `fk_customer_city` (`city_id`),
  CONSTRAINT `fk_customer_city` FOREIGN KEY (`city_id`) REFERENCES `city` (`city_id`)
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer`
--

LOCK TABLES `customer` WRITE;
/*!40000 ALTER TABLE `customer` DISABLE KEYS */;
INSERT INTO `customer` VALUES (1,'Suresh Deshmukh','9692566636','83, Civil Lines, Mumbai','suresh.deshmukh46@yahoo.in',2),(2,'Karan Jadhav','9808864230','100, MG Road, Pune','karan.jadhav85@gmail.com',1),(3,'Pooja Jadhav','8452912808','70, Green Park, Delhi','pooja.jadhav3@outlook.com',5),(4,'Mahesh Pillai','9037038265','82, Model Colony, Kochi','mahesh.pillai34@outlook.com',16),(5,'Mahesh Iyer','8355778794','107, Civil Lines, Jaipur','mahesh.iyer30@yahoo.in',11),(6,'Anjali Shah','9705860214','81, Lake View Colony, Delhi','anjali.shah25@gmail.com',5),(7,'Manoj Patil','9108394906','94, Civil Lines, Pune','manoj.patil48@yahoo.in',1),(8,'Anjali Deshmukh','7112658440','67, MG Road, Pune','anjali.deshmukh49@yahoo.in',1),(9,'Anjali Nair','9448452630','85, Gandhi Nagar, Pune','anjali.nair95@yahoo.in',1),(10,'Meera Gupta','8828025822','62, Lake View Colony, Pune','meera.gupta78@yahoo.in',1),(11,'Manoj Rao','8154382993','66, Main Road, Kolkata','manoj.rao4@gmail.com',9),(12,'Meera Deshmukh','9164941577','42, Green Park, Hyderabad','meera.deshmukh17@gmail.com',7),(13,'Kavya Jadhav','8795111744','16, Gandhi Nagar, Patna',NULL,18),(14,'Riya Gupta','8688557652','29, MG Road, Delhi','riya.gupta97@yahoo.in',5),(15,'Suresh Das','8696327926','29, Model Colony, Jaipur','suresh.das26@outlook.com',11),(16,'Priya Das','8474284352','107, Station Road, Hyderabad','priya.das35@outlook.com',7),(17,'Sneha Jadhav','7766085651','35, Civil Lines, Chennai','sneha.jadhav72@gmail.com',8),(18,'Priya Kulkarni','8550620484','117, Gandhi Nagar, Hyderabad','priya.kulkarni87@outlook.com',7),(19,'Aditya Chavan','8750031450','75, Lake View Colony, Chandigarh','aditya.chavan17@outlook.com',17),(20,'Varun Kulkarni','7518380125','66, Civil Lines, Delhi','varun.kulkarni27@outlook.com',5),(21,'Vikram Singh','7419689821','27, MG Road, Mumbai','vikram.singh29@outlook.com',2),(22,'Vivaan Verma','9883755559','54, Main Road, Bengaluru','vivaan.verma4@outlook.com',6),(23,'Vikram Das','8072075473','63, Model Colony, Visakhapatnam','vikram.das62@outlook.com',20),(24,'Varun Kapoor','8390618847','66, Lake View Colony, Surat','varun.kapoor48@outlook.com',15),(25,'Amit Das','8555218248','110, Model Colony, Kolkata','amit.das79@gmail.com',9),(26,'Tanvi Kulkarni','7307336882','81, Station Road, Surat','tanvi.kulkarni67@outlook.com',15),(27,'Meera Rao','7728556898','102, Civil Lines, Kolkata','meera.rao66@gmail.com',9),(28,'Varun Rao','7229004422','78, MG Road, Chandigarh','varun.rao25@gmail.com',17),(29,'Anjali Reddy','9722022697','89, Model Colony, Delhi','anjali.reddy35@yahoo.in',5),(30,'Vikram Deshmukh','7581762528','39, Gandhi Nagar, Patna','vikram.deshmukh70@gmail.com',18),(31,'Karan Das','9594502831','1, Main Road, Delhi','karan.das6@outlook.com',5),(32,'Varun Pillai','9337352866','56, Gandhi Nagar, Ahmedabad','varun.pillai55@yahoo.in',10),(33,'Nikhil Iyer','8789713311','91, Gandhi Nagar, Bengaluru','nikhil.iyer59@outlook.com',6),(34,'Riya Kapoor','9236360824','87, MG Road, Pune','riya.kapoor46@yahoo.in',1),(35,'Tanvi Reddy','9787457212','47, Lake View Colony, Kolkata','tanvi.reddy37@yahoo.in',9),(36,'Karan Sharma','8990854177','46, Green Park, Nagpur','karan.sharma72@gmail.com',4),(37,'Kavya Joshi','8401901879','45, Station Road, Coimbatore',NULL,19),(38,'Riya Rao','7780252016','103, Green Park, Lucknow','riya.rao14@outlook.com',12),(39,'Rohan Shah','9019815247','69, Civil Lines, Pune','rohan.shah12@gmail.com',1),(40,'Aarav Patil','7363856073','92, Green Park, Jaipur','aarav.patil31@outlook.com',11),(41,'Suresh Kulkarni','9979678073','57, Gandhi Nagar, Delhi','suresh.kulkarni77@gmail.com',5),(42,'Sanjay Iyer','9438546905','5, Green Park, Kochi','sanjay.iyer50@yahoo.in',16),(43,'Divya Chavan','7539182761','22, Station Road, Hyderabad','divya.chavan78@yahoo.in',7),(44,'Ankit Verma','9304284514','52, Main Road, Delhi','ankit.verma14@outlook.com',5),(45,'Mahesh Kapoor','8805780370','28, Station Road, Hyderabad','mahesh.kapoor22@gmail.com',7),(46,'Pooja Pillai','8304907418','22, Station Road, Ahmedabad','pooja.pillai38@gmail.com',10),(47,'Tanvi Verma','8085386713','82, Gandhi Nagar, Pune','tanvi.verma22@yahoo.in',1),(48,'Aarav Kapoor','7179223283','53, Lake View Colony, Hyderabad','aarav.kapoor5@gmail.com',7),(49,'Anjali Kapoor','7271051298','52, Civil Lines, Pune','anjali.kapoor65@outlook.com',1),(50,'Anjali Jadhav','7527812061','112, MG Road, Pune','anjali.jadhav32@outlook.com',1);
/*!40000 ALTER TABLE `customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mode`
--

DROP TABLE IF EXISTS `mode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mode` (
  `mid` int NOT NULL AUTO_INCREMENT,
  `mname` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`mid`),
  UNIQUE KEY `uq_mode_mname` (`mname`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mode`
--

LOCK TABLES `mode` WRITE;
/*!40000 ALTER TABLE `mode` DISABLE KEYS */;
INSERT INTO `mode` VALUES (1,'Air'),(2,'Express'),(4,'Rail'),(3,'Road');
/*!40000 ALTER TABLE `mode` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-29 21:41:44
