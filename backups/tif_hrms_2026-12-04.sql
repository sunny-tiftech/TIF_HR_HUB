-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: 127.0.0.1    Database: tif_hrms
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.5

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `accounts_permission`
--

DROP TABLE IF EXISTS `accounts_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_permission` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `module` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_permission`
--

LOCK TABLES `accounts_permission` WRITE;
/*!40000 ALTER TABLE `accounts_permission` DISABLE KEYS */;
INSERT INTO `accounts_permission` VALUES (1,'people.view','View people','people'),(2,'people.manage','Manage people','people'),(3,'attendance.view','View attendance','attendance'),(4,'attendance.manage','Manage attendance','attendance'),(5,'leave.view','View leave','leave'),(6,'leave.manage','Manage leave','leave'),(7,'payroll.view','View payroll','payroll'),(8,'payroll.run','Run payroll','payroll'),(9,'performance.view','View performance','performance'),(10,'performance.manage','Manage performance','performance'),(11,'hire.view','View hiring','hire'),(12,'hire.manage','Manage hiring','hire'),(13,'engage.post','Post on the wall','engage'),(14,'helpdesk.manage','Manage helpdesk','helpdesk'),(15,'assets.view','View assets','assets'),(16,'assets.manage','Manage assets','assets'),(17,'expenses.approve','Approve expenses','expenses'),(18,'expenses.view','View all expenses','expenses'),(19,'psa.view','View projects','projects'),(20,'psa.approve','Approve timesheets','projects'),(21,'reports.view','View reports','reports'),(22,'settings.manage','Manage settings','settings'),(23,'learn.manage','Manage courses','learn');
/*!40000 ALTER TABLE `accounts_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_role`
--

DROP TABLE IF EXISTS `accounts_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_role` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `code` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_system` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_role`
--

LOCK TABLES `accounts_role` WRITE;
/*!40000 ALTER TABLE `accounts_role` DISABLE KEYS */;
INSERT INTO `accounts_role` VALUES (1,'2026-11-30 11:54:02.449752','2026-11-30 11:54:02.449766','global_admin','Global Admin','',1),(2,'2026-11-30 11:54:02.455191','2026-11-30 11:54:02.455205','executive','Executive','',1),(3,'2026-11-30 11:54:02.457411','2026-11-30 11:54:02.457427','hr_manager','Hr Manager','',1),(4,'2026-11-30 11:54:02.459941','2026-11-30 11:54:02.459952','payroll_admin','Payroll Admin','',1),(5,'2026-11-30 11:54:02.461177','2026-11-30 11:54:02.461187','finance','Finance','',1),(6,'2026-11-30 11:54:02.461977','2026-11-30 11:54:02.461985','manager','Manager','',1),(7,'2026-11-30 11:54:02.463431','2026-11-30 11:54:02.463441','employee','Employee','',1);
/*!40000 ALTER TABLE `accounts_role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_rolepermission`
--

DROP TABLE IF EXISTS `accounts_rolepermission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_rolepermission` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `permission_id` bigint NOT NULL,
  `role_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_role_permission` (`role_id`,`permission_id`),
  KEY `accounts_rolepermiss_permission_id_f7e3fe09_fk_accounts_` (`permission_id`),
  CONSTRAINT `accounts_rolepermiss_permission_id_f7e3fe09_fk_accounts_` FOREIGN KEY (`permission_id`) REFERENCES `accounts_permission` (`id`),
  CONSTRAINT `accounts_rolepermission_role_id_db688956_fk_accounts_role_id` FOREIGN KEY (`role_id`) REFERENCES `accounts_role` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=86 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_rolepermission`
--

LOCK TABLES `accounts_rolepermission` WRITE;
/*!40000 ALTER TABLE `accounts_rolepermission` DISABLE KEYS */;
INSERT INTO `accounts_rolepermission` VALUES (1,1,1),(2,2,1),(3,3,1),(4,4,1),(5,5,1),(6,6,1),(7,7,1),(8,8,1),(9,9,1),(10,10,1),(11,11,1),(12,12,1),(13,13,1),(14,14,1),(15,15,1),(16,16,1),(17,17,1),(18,18,1),(19,19,1),(20,20,1),(21,21,1),(22,22,1),(23,23,1),(24,1,2),(30,3,2),(31,5,2),(25,7,2),(26,9,2),(27,10,2),(28,11,2),(32,13,2),(33,15,2),(35,18,2),(34,19,2),(29,21,2),(36,1,3),(37,2,3),(38,3,3),(39,4,3),(40,5,3),(41,6,3),(42,7,3),(43,9,3),(44,10,3),(45,11,3),(46,12,3),(47,13,3),(48,14,3),(49,15,3),(50,16,3),(51,17,3),(55,19,3),(52,21,3),(53,22,3),(54,23,3),(56,1,4),(60,3,4),(61,5,4),(57,7,4),(58,8,4),(63,18,4),(59,21,4),(62,22,4),(64,1,5),(67,7,5),(69,15,5),(66,17,5),(65,18,5),(68,21,5),(70,1,6),(71,3,6),(72,5,6),(73,9,6),(74,11,6),(78,13,6),(79,15,6),(75,17,6),(76,19,6),(77,20,6),(80,1,7),(81,3,7),(82,5,7),(83,13,7),(84,15,7),(85,19,7);
/*!40000 ALTER TABLE `accounts_rolepermission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_user`
--

DROP TABLE IF EXISTS `accounts_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_user` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `password` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `username` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  `email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_user`
--

LOCK TABLES `accounts_user` WRITE;
/*!40000 ALTER TABLE `accounts_user` DISABLE KEYS */;
INSERT INTO `accounts_user` VALUES (1,'pbkdf2_sha256$870000$Mzqpyz58e35C7f2iYXMQUF$V311qFoaV7zyl+I3Ne0mMgVxrAqerHE9GyMgaMyNOf8=',NULL,0,'meera.iyer@tiftechnologies.com','Meera','Iyer',1,1,'2026-11-30 11:54:02.475620','meera.iyer@tiftechnologies.com'),(2,'pbkdf2_sha256$870000$QkDQHFsjs1w0T1iEpkPmkj$Ap/GJXU7YF9BDtAil5MHknvG43ZWH8/FxUVFuUiygoc=','2026-12-04 10:06:56.066491',1,'sunny@tiftechnologies.com','Sunny','Rao',1,1,'2026-11-30 11:54:02.665590','sunny@tiftechnologies.com'),(3,'pbkdf2_sha256$870000$XS3496kBRl3JbHcs6q0r2J$DHUlxRzYL93ZHefF0BrxRA/8z2ymC3jLtt5T0hcwOLo=','2026-12-04 09:41:04.528876',0,'arjun.deshmukh@tiftechnologies.com','Arjun','Deshmukh',1,1,'2026-11-30 11:54:02.847455','arjun.deshmukh@tiftechnologies.com'),(4,'pbkdf2_sha256$870000$vpQspDZN2r2wUHVyjBLw5k$02f16zDkFZB1uJh2X5BqL7PHjtYcBfd7qqQr5nGY+ZA=','2026-12-01 11:38:00.322990',0,'rohan.gupta@tiftechnologies.com','Rohan','Gupta',1,1,'2026-11-30 11:54:03.027255','rohan.gupta@tiftechnologies.com'),(5,'pbkdf2_sha256$870000$gK482Bsi6sP7TWA3V6K8AL$5rBF7IS70W5hv6ml9AOPEgSMzfx7S+1eY2XzGb/4eXM=','2026-12-01 11:38:00.437994',0,'priya.nair@tiftechnologies.com','Priya','Nair',1,1,'2026-11-30 11:54:03.207071','priya.nair@tiftechnologies.com'),(6,'pbkdf2_sha256$870000$mxXS9AvVXmqS2QPsu05oIh$6nr+nBl9/V/EHymjRzq8wRJg8JgwhluppbWmgRMmsNM=',NULL,0,'dev.patel@tiftechnologies.com','Dev','Patel',1,1,'2026-11-30 11:54:03.387045','dev.patel@tiftechnologies.com'),(7,'pbkdf2_sha256$870000$H8NI52t4G7OzyhkTGDAwKN$DPFrb8mVCyqThT0x0f2/e6Simkx2Yr41ZgSYw+LiBbA=','2026-12-04 14:58:57.522930',0,'aisha.khan@tiftechnologies.com','Aisha','Khan',0,1,'2026-11-30 11:54:03.567086','aisha.khan@tiftechnologies.com'),(8,'pbkdf2_sha256$870000$2UColy2rDNeOOnVU95EHDA$urw+r4eqVfSYnAs5w8S18KvfjCUwUUyOtQM3fGHHq0s=','2026-12-04 10:11:24.795499',0,'kabir.shah@tiftechnologies.com','Kabir','Shah',0,1,'2026-11-30 11:54:03.746966','kabir.shah@tiftechnologies.com'),(9,'pbkdf2_sha256$870000$26HJ3IdIMdWf3DBhp0cNG2$22fCwLIpRD+vnp+LqB56ITyBoa+0VFA37Vc9Xc30ZaM=',NULL,0,'neha.reddy@tiftechnologies.com','Neha','Reddy',0,1,'2026-11-30 11:54:03.926083','neha.reddy@tiftechnologies.com'),(10,'pbkdf2_sha256$870000$vWWXrYLPzwRMzNhy8lhvCB$NJrfyZ4yzwAilu9IefhEEE7pLw1faStp1d3SCOdQ6Zk=',NULL,0,'vikram.joshi@tiftechnologies.com','Vikram','Joshi',0,1,'2026-11-30 11:54:04.104825','vikram.joshi@tiftechnologies.com'),(11,'pbkdf2_sha256$870000$GArKworlpk5AROOwuEYraC$SNmFfZn7LxmmdmbPwJi1NHbYV1LZglClhdA1vLO3+6E=',NULL,0,'sara.dsouza@tiftechnologies.com','Sara','D\'Souza',0,1,'2026-11-30 11:54:04.286859','sara.dsouza@tiftechnologies.com'),(12,'pbkdf2_sha256$870000$5MwzoqgoRhtl98gETDpqS9$JoSEC2sakG/hy7QqD/XoN4QMrgF5JSB6BjLiysu6QvQ=',NULL,0,'imran.qureshi@tiftechnologies.com','Imran','Qureshi',0,1,'2026-11-30 11:54:04.465614','imran.qureshi@tiftechnologies.com'),(13,'pbkdf2_sha256$870000$melUpSbtS2lbESyGfOZLqx$JyF89OSlwOrIasGBXnDFY8eEx8k0u33qezCJ+BhfHFg=',NULL,0,'lakshmi.menon@tiftechnologies.com','Lakshmi','Menon',0,1,'2026-11-30 11:54:04.644109','lakshmi.menon@tiftechnologies.com'),(14,'pbkdf2_sha256$870000$HDfpOcCI2KwhZELzECjHRA$ekJF3FwupHTIrMIy0TQwGVas6Mo2e0trzXZKV/ie4L8=',NULL,0,'ananya.bose@tiftechnologies.com','Ananya','Bose',0,1,'2026-11-30 11:54:04.824216','ananya.bose@tiftechnologies.com'),(15,'pbkdf2_sha256$870000$fCgfOAsWtfBK84rWaQVZhd$FLVB7Kmt6HmuEyVft6LNkbR0Hf26hUMUhlF+3NVGM9g=',NULL,0,'harsh.vardhan@tiftechnologies.com','Harsh','Vardhan',0,1,'2026-11-30 11:54:05.003935','harsh.vardhan@tiftechnologies.com'),(16,'pbkdf2_sha256$870000$JCd4ve8lOiAQqZheGk95Zt$f9DkTZytddaOJdaeCR7ruYmMP8MnWQXMF795F6LrxeM=',NULL,0,'fatima.ali@tiftechnologies.com','Fatima','Ali',0,1,'2026-11-30 11:54:05.183208','fatima.ali@tiftechnologies.com'),(17,'pbkdf2_sha256$870000$OMFfehRtDsRoJ6xLo4noMO$xVQCko9NUp+v5eT98lF2qBDQaXqhabPTKXP/V3LWe8I=',NULL,0,'ravi.kumar@tiftechnologies.com','Ravi','Kumar',0,1,'2026-11-30 11:54:05.363388','ravi.kumar@tiftechnologies.com');
/*!40000 ALTER TABLE `accounts_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_user_groups`
--

DROP TABLE IF EXISTS `accounts_user_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_user_groups` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `group_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `accounts_user_groups_user_id_group_id_59c0b32f_uniq` (`user_id`,`group_id`),
  KEY `accounts_user_groups_group_id_bd11a704_fk_auth_group_id` (`group_id`),
  CONSTRAINT `accounts_user_groups_group_id_bd11a704_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  CONSTRAINT `accounts_user_groups_user_id_52b62117_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_user_groups`
--

LOCK TABLES `accounts_user_groups` WRITE;
/*!40000 ALTER TABLE `accounts_user_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `accounts_user_groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_user_user_permissions`
--

DROP TABLE IF EXISTS `accounts_user_user_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_user_user_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `accounts_user_user_permi_user_id_permission_id_2ab516c2_uniq` (`user_id`,`permission_id`),
  KEY `accounts_user_user_p_permission_id_113bb443_fk_auth_perm` (`permission_id`),
  CONSTRAINT `accounts_user_user_p_permission_id_113bb443_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `accounts_user_user_p_user_id_e4f0a161_fk_accounts_` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_user_user_permissions`
--

LOCK TABLES `accounts_user_user_permissions` WRITE;
/*!40000 ALTER TABLE `accounts_user_user_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `accounts_user_user_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `accounts_userrole`
--

DROP TABLE IF EXISTS `accounts_userrole`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts_userrole` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `role_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_user_role` (`user_id`,`role_id`),
  KEY `accounts_userrole_role_id_9448d870_fk_accounts_role_id` (`role_id`),
  CONSTRAINT `accounts_userrole_role_id_9448d870_fk_accounts_role_id` FOREIGN KEY (`role_id`) REFERENCES `accounts_role` (`id`),
  CONSTRAINT `accounts_userrole_user_id_eba3c754_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `accounts_userrole`
--

LOCK TABLES `accounts_userrole` WRITE;
/*!40000 ALTER TABLE `accounts_userrole` DISABLE KEYS */;
INSERT INTO `accounts_userrole` VALUES (1,'2026-11-30 11:54:02.653358','2026-11-30 11:54:02.653375',2,1),(2,'2026-11-30 11:54:02.839116','2026-11-30 11:54:02.839128',1,2),(3,'2026-11-30 11:54:03.019511','2026-11-30 11:54:03.019523',6,3),(4,'2026-11-30 11:54:03.200497','2026-11-30 11:54:03.200510',3,4),(5,'2026-11-30 11:54:03.379359','2026-11-30 11:54:03.379371',4,5),(6,'2026-11-30 11:54:03.560587','2026-11-30 11:54:03.560598',5,6),(7,'2026-11-30 11:54:03.739336','2026-11-30 11:54:03.739348',6,7),(8,'2026-11-30 11:54:03.919065','2026-11-30 11:54:03.919076',7,8),(9,'2026-11-30 11:54:04.098815','2026-11-30 11:54:04.098827',7,9),(10,'2026-11-30 11:54:04.279659','2026-11-30 11:54:04.279671',7,10),(11,'2026-11-30 11:54:04.459405','2026-11-30 11:54:04.459417',7,11),(12,'2026-11-30 11:54:04.638560','2026-11-30 11:54:04.638572',7,12),(13,'2026-11-30 11:54:04.817702','2026-11-30 11:54:04.817714',6,13),(14,'2026-11-30 11:54:04.997592','2026-11-30 11:54:04.997603',7,14),(15,'2026-11-30 11:54:05.176355','2026-11-30 11:54:05.176367',7,15),(16,'2026-11-30 11:54:05.355062','2026-11-30 11:54:05.355077',7,16),(17,'2026-11-30 11:54:05.536552','2026-11-30 11:54:05.536567',7,17);
/*!40000 ALTER TABLE `accounts_userrole` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assets_asset`
--

DROP TABLE IF EXISTS `assets_asset`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assets_asset` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `tag` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `serial_number` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `condition` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `purchase_date` date DEFAULT NULL,
  `value` decimal(12,2) NOT NULL,
  `category_id` bigint NOT NULL,
  `location_id` bigint DEFAULT NULL,
  `warranty_expires` date DEFAULT NULL,
  `asset_type_id` bigint DEFAULT NULL,
  `unavailable_reason_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `tag` (`tag`),
  KEY `assets_asset_category_id_b30c6baf_fk_assets_assetcategory_id` (`category_id`),
  KEY `assets_asset_location_id_8254f2f9_fk_organization_location_id` (`location_id`),
  KEY `assets_asset_asset_type_id_f6f89d04_fk_assets_assettype_id` (`asset_type_id`),
  KEY `assets_asset_unavailable_reason_i_d39081f1_fk_assets_as` (`unavailable_reason_id`),
  CONSTRAINT `assets_asset_asset_type_id_f6f89d04_fk_assets_assettype_id` FOREIGN KEY (`asset_type_id`) REFERENCES `assets_assettype` (`id`),
  CONSTRAINT `assets_asset_category_id_b30c6baf_fk_assets_assetcategory_id` FOREIGN KEY (`category_id`) REFERENCES `assets_assetcategory` (`id`),
  CONSTRAINT `assets_asset_location_id_8254f2f9_fk_organization_location_id` FOREIGN KEY (`location_id`) REFERENCES `organization_location` (`id`),
  CONSTRAINT `assets_asset_unavailable_reason_i_d39081f1_fk_assets_as` FOREIGN KEY (`unavailable_reason_id`) REFERENCES `assets_assetunavailablereason` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assets_asset`
--

LOCK TABLES `assets_asset` WRITE;
/*!40000 ALTER TABLE `assets_asset` DISABLE KEYS */;
INSERT INTO `assets_asset` VALUES (1,'2026-11-30 11:54:05.883913','2026-11-30 11:54:05.883922','AST-1001','MacBook Pro 14','C02-TIF-1001','assigned','good','2025-06-01',185000.00,1,NULL,NULL,NULL,NULL),(2,'2026-11-30 11:54:05.885236','2026-11-30 11:54:05.885251','AST-1008','ThinkPad spare','PF-TIF-1008','in_stock','good',NULL,92000.00,1,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `assets_asset` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assets_assetassignment`
--

DROP TABLE IF EXISTS `assets_assetassignment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assets_assetassignment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `assigned_on` date NOT NULL,
  `returned_on` date DEFAULT NULL,
  `notes` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `asset_id` bigint NOT NULL,
  `employee_id` bigint NOT NULL,
  `acknowledged_on` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `assets_assetassignment_asset_id_dc1a4798_fk_assets_asset_id` (`asset_id`),
  KEY `assets_assetassignme_employee_id_b89c8743_fk_people_em` (`employee_id`),
  CONSTRAINT `assets_assetassignme_employee_id_b89c8743_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `assets_assetassignment_asset_id_dc1a4798_fk_assets_asset_id` FOREIGN KEY (`asset_id`) REFERENCES `assets_asset` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assets_assetassignment`
--

LOCK TABLES `assets_assetassignment` WRITE;
/*!40000 ALTER TABLE `assets_assetassignment` DISABLE KEYS */;
INSERT INTO `assets_assetassignment` VALUES (1,'2026-11-30 11:54:05.884668','2026-11-30 11:54:05.884683','2025-06-02',NULL,'',1,8,NULL);
/*!40000 ALTER TABLE `assets_assetassignment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assets_assetcategory`
--

DROP TABLE IF EXISTS `assets_assetcategory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assets_assetcategory` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assets_assetcategory`
--

LOCK TABLES `assets_assetcategory` WRITE;
/*!40000 ALTER TABLE `assets_assetcategory` DISABLE KEYS */;
INSERT INTO `assets_assetcategory` VALUES (2,'Access card'),(1,'Laptop');
/*!40000 ALTER TABLE `assets_assetcategory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assets_assetconditionoption`
--

DROP TABLE IF EXISTS `assets_assetconditionoption`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assets_assetconditionoption` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assets_assetconditionoption`
--

LOCK TABLES `assets_assetconditionoption` WRITE;
/*!40000 ALTER TABLE `assets_assetconditionoption` DISABLE KEYS */;
INSERT INTO `assets_assetconditionoption` VALUES (1,'2026-12-02 13:44:25.558758','2026-12-02 13:44:25.558769','Excellent','Functional, with only minor wear.'),(2,'2026-12-02 13:44:25.561479','2026-12-02 13:44:25.561494','Good','Fully functional.'),(3,'2026-12-02 13:44:25.562649','2026-12-02 13:44:25.562663','Poor','Not reliable and due for repair or replacement.');
/*!40000 ALTER TABLE `assets_assetconditionoption` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assets_assetidseries`
--

DROP TABLE IF EXISTS `assets_assetidseries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assets_assetidseries` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `prefix` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `suffix` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `digits` smallint unsigned NOT NULL,
  `next_number` int unsigned NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `assets_assetidseries_chk_1` CHECK ((`digits` >= 0)),
  CONSTRAINT `assets_assetidseries_chk_2` CHECK ((`next_number` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assets_assetidseries`
--

LOCK TABLES `assets_assetidseries` WRITE;
/*!40000 ALTER TABLE `assets_assetidseries` DISABLE KEYS */;
INSERT INTO `assets_assetidseries` VALUES (1,'2026-12-02 13:44:25.544837','2026-12-02 13:44:25.544863','TIF IT Hardware','AST-','',4,1010,1);
/*!40000 ALTER TABLE `assets_assetidseries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assets_assetrequest`
--

DROP TABLE IF EXISTS `assets_assetrequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assets_assetrequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` bigint NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `assets_assetrequest_category_id_4e40e728_fk_assets_as` (`category_id`),
  KEY `assets_assetrequest_employee_id_3386648a_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `assets_assetrequest_category_id_4e40e728_fk_assets_as` FOREIGN KEY (`category_id`) REFERENCES `assets_assetcategory` (`id`),
  CONSTRAINT `assets_assetrequest_employee_id_3386648a_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assets_assetrequest`
--

LOCK TABLES `assets_assetrequest` WRITE;
/*!40000 ALTER TABLE `assets_assetrequest` DISABLE KEYS */;
INSERT INTO `assets_assetrequest` VALUES (1,'2026-11-30 11:54:05.885871','2026-11-30 11:54:05.885888','Internship laptop','pending',1,15);
/*!40000 ALTER TABLE `assets_assetrequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assets_assettype`
--

DROP TABLE IF EXISTS `assets_assettype`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assets_assettype` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `requestable` tinyint(1) NOT NULL,
  `category_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_asset_type_name` (`category_id`,`name`),
  CONSTRAINT `assets_assettype_category_id_50d6c3a8_fk_assets_assetcategory_id` FOREIGN KEY (`category_id`) REFERENCES `assets_assetcategory` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assets_assettype`
--

LOCK TABLES `assets_assettype` WRITE;
/*!40000 ALTER TABLE `assets_assettype` DISABLE KEYS */;
INSERT INTO `assets_assettype` VALUES (1,'2026-12-02 13:44:25.565276','2026-12-02 13:44:25.565291','MacBook Pro 14','Engineering laptops',1,1);
/*!40000 ALTER TABLE `assets_assettype` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `assets_assetunavailablereason`
--

DROP TABLE IF EXISTS `assets_assetunavailablereason`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `assets_assetunavailablereason` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `assets_assetunavailablereason`
--

LOCK TABLES `assets_assetunavailablereason` WRITE;
/*!40000 ALTER TABLE `assets_assetunavailablereason` DISABLE KEYS */;
INSERT INTO `assets_assetunavailablereason` VALUES (1,'2026-12-02 13:44:25.549126','2026-12-02 13:44:25.549141','Damaged','The asset cannot be used.'),(2,'2026-12-02 13:44:25.551423','2026-12-02 13:44:25.551439','Lost','The asset is lost or misplaced.'),(3,'2026-12-02 13:44:25.554965','2026-12-02 13:44:25.554983','Sold','The asset has been sold.'),(4,'2026-12-02 13:44:25.557003','2026-12-02 13:44:25.557018','Under repair','The asset is with service.');
/*!40000 ALTER TABLE `assets_assetunavailablereason` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance_attendanceday`
--

DROP TABLE IF EXISTS `attendance_attendanceday`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_attendanceday` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `work_date` date NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_in` datetime(6) DEFAULT NULL,
  `last_out` datetime(6) DEFAULT NULL,
  `worked_minutes` int unsigned DEFAULT NULL,
  `late_minutes` int unsigned NOT NULL,
  `note` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `shift_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_attendance_day` (`employee_id`,`work_date`),
  KEY `attendance_attendanc_shift_id_497c080e_fk_organizat` (`shift_id`),
  CONSTRAINT `attendance_attendanc_employee_id_42e6ccf2_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `attendance_attendanc_shift_id_497c080e_fk_organizat` FOREIGN KEY (`shift_id`) REFERENCES `organization_shift` (`id`),
  CONSTRAINT `attendance_attendanceday_chk_1` CHECK ((`worked_minutes` >= 0)),
  CONSTRAINT `attendance_attendanceday_chk_2` CHECK ((`late_minutes` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=395 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_attendanceday`
--

LOCK TABLES `attendance_attendanceday` WRITE;
/*!40000 ALTER TABLE `attendance_attendanceday` DISABLE KEYS */;
INSERT INTO `attendance_attendanceday` VALUES (1,'2026-11-30 11:54:05.559547','2026-11-30 11:54:05.559553','2026-11-02','present','2026-11-02 04:10:00.000000','2026-11-02 13:10:00.000000',480,0,'',1,1),(2,'2026-11-30 11:54:05.560259','2026-11-30 11:54:05.560271','2026-11-02','present','2026-11-02 04:04:00.000000','2026-11-02 13:04:00.000000',480,0,'',2,1),(3,'2026-11-30 11:54:05.560788','2026-11-30 11:54:05.560794','2026-11-02','present','2026-11-02 04:12:00.000000','2026-11-02 13:12:00.000000',480,2,'',3,1),(4,'2026-11-30 11:54:05.561268','2026-11-30 11:54:05.561274','2026-11-02','present','2026-11-02 04:01:00.000000','2026-11-02 13:01:00.000000',480,0,'',4,1),(5,'2026-11-30 11:54:05.561754','2026-11-30 11:54:05.561760','2026-11-02','present','2026-11-02 04:02:00.000000','2026-11-02 13:02:00.000000',480,0,'',5,1),(6,'2026-11-30 11:54:05.562219','2026-11-30 11:54:05.562226','2026-11-02','present','2026-11-02 04:17:00.000000','2026-11-02 13:17:00.000000',480,7,'',6,1),(7,'2026-11-30 11:54:05.562709','2026-11-30 11:54:05.562715','2026-11-02','present','2026-11-02 04:03:00.000000','2026-11-02 13:03:00.000000',480,0,'',7,1),(8,'2026-11-30 11:54:05.563165','2026-11-30 11:54:05.563171','2026-11-02','present','2026-11-02 04:11:00.000000','2026-11-02 13:11:00.000000',480,1,'',8,1),(9,'2026-11-30 11:54:05.563651','2026-11-30 11:54:05.563657','2026-11-02','present','2026-11-02 04:18:00.000000','2026-11-02 13:18:00.000000',480,8,'',9,1),(10,'2026-11-30 11:54:05.564133','2026-11-30 11:54:05.564140','2026-11-02','present','2026-11-02 04:01:00.000000','2026-11-02 13:01:00.000000',480,0,'',10,1),(11,'2026-11-30 11:54:05.564635','2026-11-30 11:54:05.564640','2026-11-02','present','2026-11-02 04:16:00.000000','2026-11-02 13:16:00.000000',480,6,'',11,1),(12,'2026-11-30 11:54:05.565112','2026-11-30 11:54:05.565118','2026-11-02','present','2026-11-02 04:06:00.000000','2026-11-02 13:06:00.000000',480,0,'',12,1),(13,'2026-11-30 11:54:05.565573','2026-11-30 11:54:05.565578','2026-11-02','present','2026-11-02 04:01:00.000000','2026-11-02 13:01:00.000000',480,0,'',13,1),(14,'2026-11-30 11:54:05.566032','2026-11-30 11:54:05.566038','2026-11-02','present','2026-11-02 04:02:00.000000','2026-11-02 13:02:00.000000',480,0,'',14,1),(15,'2026-11-30 11:54:05.566545','2026-11-30 11:54:05.566552','2026-11-02','present','2026-11-02 04:13:00.000000','2026-11-02 13:13:00.000000',480,3,'',16,1),(16,'2026-11-30 11:54:05.567124','2026-11-30 11:54:05.567129','2026-11-03','present','2026-11-03 04:13:00.000000','2026-11-03 13:13:00.000000',480,3,'',1,1),(17,'2026-11-30 11:54:05.567725','2026-11-30 11:54:05.567732','2026-11-03','present','2026-11-03 04:02:00.000000','2026-11-03 13:02:00.000000',480,0,'',2,1),(18,'2026-11-30 11:54:05.568223','2026-11-30 11:54:05.568230','2026-11-03','present','2026-11-03 04:07:00.000000','2026-11-03 13:07:00.000000',480,0,'',3,1),(19,'2026-11-30 11:54:05.568735','2026-11-30 11:54:05.568741','2026-11-03','present','2026-11-03 04:02:00.000000','2026-11-03 13:02:00.000000',480,0,'',4,1),(20,'2026-11-30 11:54:05.569201','2026-11-30 11:54:05.569206','2026-11-03','present','2026-11-03 04:17:00.000000','2026-11-03 13:17:00.000000',480,7,'',5,1),(21,'2026-11-30 11:54:05.569674','2026-11-30 11:54:05.569680','2026-11-03','present','2026-11-03 04:13:00.000000','2026-11-03 13:13:00.000000',480,3,'',6,1),(22,'2026-11-30 11:54:05.570138','2026-11-30 11:54:05.570143','2026-11-03','present','2026-11-03 04:01:00.000000','2026-11-03 13:01:00.000000',480,0,'',7,1),(23,'2026-11-30 11:54:05.570585','2026-11-30 11:54:05.570591','2026-11-03','present','2026-11-03 04:18:00.000000','2026-11-03 13:18:00.000000',480,8,'',8,1),(24,'2026-11-30 11:54:05.571068','2026-11-30 11:54:05.571074','2026-11-03','present','2026-11-03 04:03:00.000000','2026-11-03 13:03:00.000000',480,0,'',9,1),(25,'2026-11-30 11:54:05.571519','2026-11-30 11:54:05.571525','2026-11-03','present','2026-11-03 04:07:00.000000','2026-11-03 13:07:00.000000',480,0,'',10,1),(26,'2026-11-30 11:54:05.572002','2026-11-30 11:54:05.572008','2026-11-03','present','2026-11-03 04:18:00.000000','2026-11-03 13:18:00.000000',480,8,'',11,1),(27,'2026-11-30 11:54:05.572461','2026-11-30 11:54:05.572467','2026-11-03','present','2026-11-03 04:01:00.000000','2026-11-03 13:01:00.000000',480,0,'',12,1),(28,'2026-11-30 11:54:05.572912','2026-11-30 11:54:05.572919','2026-11-03','present','2026-11-03 04:18:00.000000','2026-11-03 13:18:00.000000',480,8,'',13,1),(29,'2026-11-30 11:54:05.573392','2026-11-30 11:54:05.573398','2026-11-03','present','2026-11-03 04:18:00.000000','2026-11-03 13:18:00.000000',480,8,'',14,1),(30,'2026-11-30 11:54:05.573856','2026-11-30 11:54:05.573862','2026-11-03','present','2026-11-03 04:12:00.000000','2026-11-03 13:12:00.000000',480,2,'',16,1),(31,'2026-11-30 11:54:05.574348','2026-11-30 11:54:05.574354','2026-11-04','present','2026-11-04 04:01:00.000000','2026-11-04 13:01:00.000000',480,0,'',1,1),(32,'2026-11-30 11:54:05.574831','2026-11-30 11:54:05.574837','2026-11-04','present','2026-11-04 04:07:00.000000','2026-11-04 13:07:00.000000',480,0,'',2,1),(33,'2026-11-30 11:54:05.575305','2026-11-30 11:54:05.575311','2026-11-04','present','2026-11-04 04:01:00.000000','2026-11-04 13:01:00.000000',480,0,'',3,1),(34,'2026-11-30 11:54:05.575757','2026-11-30 11:54:05.575762','2026-11-04','present','2026-11-04 04:17:00.000000','2026-11-04 13:17:00.000000',480,7,'',4,1),(35,'2026-11-30 11:54:05.576443','2026-11-30 11:54:05.576452','2026-11-04','present','2026-11-04 04:04:00.000000','2026-11-04 13:04:00.000000',480,0,'',5,1),(36,'2026-11-30 11:54:05.577427','2026-11-30 11:54:05.577433','2026-11-04','present','2026-11-04 04:09:00.000000','2026-11-04 13:09:00.000000',480,0,'',6,1),(37,'2026-11-30 11:54:05.577941','2026-11-30 11:54:05.577947','2026-11-04','present','2026-11-04 04:13:00.000000','2026-11-04 13:13:00.000000',480,3,'',7,1),(38,'2026-11-30 11:54:05.578747','2026-11-30 11:54:05.578754','2026-11-04','present','2026-11-04 04:04:00.000000','2026-11-04 13:04:00.000000',480,0,'',8,1),(39,'2026-11-30 11:54:05.579308','2026-11-30 11:54:05.579314','2026-11-04','present','2026-11-04 04:17:00.000000','2026-11-04 13:17:00.000000',480,7,'',9,1),(40,'2026-11-30 11:54:05.579795','2026-11-30 11:54:05.579801','2026-11-04','present','2026-11-04 04:03:00.000000','2026-11-04 13:03:00.000000',480,0,'',10,1),(41,'2026-11-30 11:54:05.580339','2026-11-30 11:54:05.580346','2026-11-04','present','2026-11-04 04:18:00.000000','2026-11-04 13:18:00.000000',480,8,'',11,1),(42,'2026-11-30 11:54:05.580871','2026-11-30 11:54:05.580877','2026-11-04','present','2026-11-04 04:09:00.000000','2026-11-04 13:09:00.000000',480,0,'',12,1),(43,'2026-11-30 11:54:05.581353','2026-11-30 11:54:05.581360','2026-11-04','present','2026-11-04 04:17:00.000000','2026-11-04 13:17:00.000000',480,7,'',13,1),(44,'2026-11-30 11:54:05.581835','2026-11-30 11:54:05.581841','2026-11-04','present','2026-11-04 04:05:00.000000','2026-11-04 13:05:00.000000',480,0,'',14,1),(45,'2026-11-30 11:54:05.582298','2026-11-30 11:54:05.582303','2026-11-04','present','2026-11-04 04:03:00.000000','2026-11-04 13:03:00.000000',480,0,'',16,1),(46,'2026-11-30 11:54:05.582790','2026-11-30 11:54:05.582795','2026-11-05','present','2026-11-05 04:18:00.000000','2026-11-05 13:18:00.000000',480,8,'',1,1),(47,'2026-11-30 11:54:05.583239','2026-11-30 11:54:05.583245','2026-11-05','present','2026-11-05 04:18:00.000000','2026-11-05 13:18:00.000000',480,8,'',2,1),(48,'2026-11-30 11:54:05.583700','2026-11-30 11:54:05.583706','2026-11-05','present','2026-11-05 04:06:00.000000','2026-11-05 13:06:00.000000',480,0,'',3,1),(49,'2026-11-30 11:54:05.584177','2026-11-30 11:54:05.584184','2026-11-05','present','2026-11-05 04:11:00.000000','2026-11-05 13:11:00.000000',480,1,'',4,1),(50,'2026-11-30 11:54:05.584651','2026-11-30 11:54:05.584657','2026-11-05','present','2026-11-05 04:03:00.000000','2026-11-05 13:03:00.000000',480,0,'',5,1),(51,'2026-11-30 11:54:05.585118','2026-11-30 11:54:05.585124','2026-11-05','present','2026-11-05 04:17:00.000000','2026-11-05 13:17:00.000000',480,7,'',6,1),(52,'2026-11-30 11:54:05.585572','2026-11-30 11:54:05.585578','2026-11-05','present','2026-11-05 04:02:00.000000','2026-11-05 13:02:00.000000',480,0,'',7,1),(53,'2026-11-30 11:54:05.586029','2026-11-30 11:54:05.586035','2026-11-05','present','2026-11-05 04:18:00.000000','2026-11-05 13:18:00.000000',480,8,'',8,1),(54,'2026-11-30 11:54:05.586529','2026-11-30 11:54:05.586536','2026-11-05','present','2026-11-05 04:01:00.000000','2026-11-05 13:01:00.000000',480,0,'',9,1),(55,'2026-11-30 11:54:05.587064','2026-11-30 11:54:05.587070','2026-11-05','present','2026-11-05 04:06:00.000000','2026-11-05 13:06:00.000000',480,0,'',10,1),(56,'2026-11-30 11:54:05.587561','2026-11-30 11:54:05.587567','2026-11-05','present','2026-11-05 04:15:00.000000','2026-11-05 13:15:00.000000',480,5,'',11,1),(57,'2026-11-30 11:54:05.588107','2026-11-30 11:54:05.588113','2026-11-05','present','2026-11-05 04:17:00.000000','2026-11-05 13:17:00.000000',480,7,'',12,1),(58,'2026-11-30 11:54:05.588621','2026-11-30 11:54:05.588627','2026-11-05','present','2026-11-05 04:13:00.000000','2026-11-05 13:13:00.000000',480,3,'',13,1),(59,'2026-11-30 11:54:05.589097','2026-11-30 11:54:05.589103','2026-11-05','present','2026-11-05 04:10:00.000000','2026-11-05 13:10:00.000000',480,0,'',14,1),(60,'2026-11-30 11:54:05.589568','2026-11-30 11:54:05.589574','2026-11-05','present','2026-11-05 04:14:00.000000','2026-11-05 13:14:00.000000',480,4,'',16,1),(61,'2026-11-30 11:54:05.590078','2026-11-30 11:54:05.590084','2026-11-06','present','2026-11-06 04:18:00.000000','2026-11-06 13:18:00.000000',480,8,'',1,1),(62,'2026-11-30 11:54:05.590577','2026-11-30 11:54:05.590583','2026-11-06','present','2026-11-06 04:14:00.000000','2026-11-06 13:14:00.000000',480,4,'',2,1),(63,'2026-11-30 11:54:05.591346','2026-11-30 11:54:05.591354','2026-11-06','present','2026-11-06 04:11:00.000000','2026-11-06 13:11:00.000000',480,1,'',3,1),(64,'2026-11-30 11:54:05.591930','2026-11-30 11:54:05.591937','2026-11-06','present','2026-11-06 04:09:00.000000','2026-11-06 13:09:00.000000',480,0,'',4,1),(65,'2026-11-30 11:54:05.592422','2026-11-30 11:54:05.592428','2026-11-06','present','2026-11-06 04:07:00.000000','2026-11-06 13:07:00.000000',480,0,'',5,1),(66,'2026-11-30 11:54:05.592923','2026-11-30 11:54:05.592929','2026-11-06','present','2026-11-06 04:05:00.000000','2026-11-06 13:05:00.000000',480,0,'',6,1),(67,'2026-11-30 11:54:05.593469','2026-11-30 11:54:05.593475','2026-11-06','present','2026-11-06 04:07:00.000000','2026-11-06 13:07:00.000000',480,0,'',7,1),(68,'2026-11-30 11:54:05.593956','2026-11-30 11:54:05.593962','2026-11-06','present','2026-11-06 04:02:00.000000','2026-11-06 13:02:00.000000',480,0,'',8,1),(69,'2026-11-30 11:54:05.594568','2026-11-30 11:54:05.594574','2026-11-06','present','2026-11-06 04:18:00.000000','2026-11-06 13:18:00.000000',480,8,'',9,1),(70,'2026-11-30 11:54:05.595050','2026-11-30 11:54:05.595056','2026-11-06','present','2026-11-06 04:09:00.000000','2026-11-06 13:09:00.000000',480,0,'',10,1),(71,'2026-11-30 11:54:05.595605','2026-11-30 11:54:05.595612','2026-11-06','present','2026-11-06 04:16:00.000000','2026-11-06 13:16:00.000000',480,6,'',11,1),(72,'2026-11-30 11:54:05.596122','2026-11-30 11:54:05.596128','2026-11-06','present','2026-11-06 04:15:00.000000','2026-11-06 13:15:00.000000',480,5,'',12,1),(73,'2026-11-30 11:54:05.596837','2026-11-30 11:54:05.596846','2026-11-06','present','2026-11-06 04:10:00.000000','2026-11-06 13:10:00.000000',480,0,'',13,1),(74,'2026-11-30 11:54:05.597365','2026-11-30 11:54:05.597372','2026-11-06','present','2026-11-06 04:14:00.000000','2026-11-06 13:14:00.000000',480,4,'',14,1),(75,'2026-11-30 11:54:05.597855','2026-11-30 11:54:05.597862','2026-11-06','present','2026-11-06 04:09:00.000000','2026-11-06 13:09:00.000000',480,0,'',16,1),(76,'2026-11-30 11:54:05.598048','2026-11-30 11:54:05.598055','2026-11-07','week_off',NULL,NULL,NULL,0,'',1,1),(77,'2026-11-30 11:54:05.598218','2026-11-30 11:54:05.598224','2026-11-07','week_off',NULL,NULL,NULL,0,'',2,1),(78,'2026-11-30 11:54:05.598382','2026-11-30 11:54:05.598388','2026-11-07','week_off',NULL,NULL,NULL,0,'',3,1),(79,'2026-11-30 11:54:05.598555','2026-11-30 11:54:05.598561','2026-11-07','week_off',NULL,NULL,NULL,0,'',4,1),(80,'2026-11-30 11:54:05.598719','2026-11-30 11:54:05.598725','2026-11-07','week_off',NULL,NULL,NULL,0,'',5,1),(81,'2026-11-30 11:54:05.598874','2026-11-30 11:54:05.598880','2026-11-07','week_off',NULL,NULL,NULL,0,'',6,1),(82,'2026-11-30 11:54:05.599028','2026-11-30 11:54:05.599034','2026-11-07','week_off',NULL,NULL,NULL,0,'',7,1),(83,'2026-11-30 11:54:05.599184','2026-11-30 11:54:05.599190','2026-11-07','week_off',NULL,NULL,NULL,0,'',8,1),(84,'2026-11-30 11:54:05.599336','2026-11-30 11:54:05.599342','2026-11-07','week_off',NULL,NULL,NULL,0,'',9,1),(85,'2026-11-30 11:54:05.599501','2026-11-30 11:54:05.599507','2026-11-07','week_off',NULL,NULL,NULL,0,'',10,1),(86,'2026-11-30 11:54:05.599661','2026-11-30 11:54:05.599667','2026-11-07','week_off',NULL,NULL,NULL,0,'',11,1),(87,'2026-11-30 11:54:05.599823','2026-11-30 11:54:05.599829','2026-11-07','week_off',NULL,NULL,NULL,0,'',12,1),(88,'2026-11-30 11:54:05.599978','2026-11-30 11:54:05.599984','2026-11-07','week_off',NULL,NULL,NULL,0,'',13,1),(89,'2026-11-30 11:54:05.600130','2026-11-30 11:54:05.600136','2026-11-07','week_off',NULL,NULL,NULL,0,'',14,1),(90,'2026-11-30 11:54:05.600286','2026-11-30 11:54:05.600292','2026-11-07','week_off',NULL,NULL,NULL,0,'',16,1),(91,'2026-11-30 11:54:05.600441','2026-11-30 11:54:05.600447','2026-11-08','week_off',NULL,NULL,NULL,0,'',1,1),(92,'2026-11-30 11:54:05.600610','2026-11-30 11:54:05.600616','2026-11-08','week_off',NULL,NULL,NULL,0,'',2,1),(93,'2026-11-30 11:54:05.600944','2026-11-30 11:54:05.600950','2026-11-08','week_off',NULL,NULL,NULL,0,'',3,1),(94,'2026-11-30 11:54:05.601178','2026-11-30 11:54:05.601185','2026-11-08','week_off',NULL,NULL,NULL,0,'',4,1),(95,'2026-11-30 11:54:05.601368','2026-11-30 11:54:05.601374','2026-11-08','week_off',NULL,NULL,NULL,0,'',5,1),(96,'2026-11-30 11:54:05.601540','2026-11-30 11:54:05.601546','2026-11-08','week_off',NULL,NULL,NULL,0,'',6,1),(97,'2026-11-30 11:54:05.601704','2026-11-30 11:54:05.601710','2026-11-08','week_off',NULL,NULL,NULL,0,'',7,1),(98,'2026-11-30 11:54:05.601869','2026-11-30 11:54:05.601875','2026-11-08','week_off',NULL,NULL,NULL,0,'',8,1),(99,'2026-11-30 11:54:05.602024','2026-11-30 11:54:05.602030','2026-11-08','week_off',NULL,NULL,NULL,0,'',9,1),(100,'2026-11-30 11:54:05.602176','2026-11-30 11:54:05.602182','2026-11-08','week_off',NULL,NULL,NULL,0,'',10,1),(101,'2026-11-30 11:54:05.602327','2026-11-30 11:54:05.602333','2026-11-08','week_off',NULL,NULL,NULL,0,'',11,1),(102,'2026-11-30 11:54:05.602485','2026-11-30 11:54:05.602491','2026-11-08','week_off',NULL,NULL,NULL,0,'',12,1),(103,'2026-11-30 11:54:05.602640','2026-11-30 11:54:05.602646','2026-11-08','week_off',NULL,NULL,NULL,0,'',13,1),(104,'2026-11-30 11:54:05.602802','2026-11-30 11:54:05.602808','2026-11-08','week_off',NULL,NULL,NULL,0,'',14,1),(105,'2026-11-30 11:54:05.602967','2026-11-30 11:54:05.602972','2026-11-08','week_off',NULL,NULL,NULL,0,'',16,1),(106,'2026-11-30 11:54:05.603444','2026-11-30 11:54:05.603450','2026-11-09','present','2026-11-09 04:02:00.000000','2026-11-09 13:02:00.000000',480,0,'',1,1),(107,'2026-11-30 11:54:05.603969','2026-11-30 11:54:05.603975','2026-11-09','present','2026-11-09 04:03:00.000000','2026-11-09 13:03:00.000000',480,0,'',2,1),(108,'2026-11-30 11:54:05.604460','2026-11-30 11:54:05.604466','2026-11-09','present','2026-11-09 04:16:00.000000','2026-11-09 13:16:00.000000',480,6,'',3,1),(109,'2026-11-30 11:54:05.604943','2026-11-30 11:54:05.604949','2026-11-09','present','2026-11-09 04:13:00.000000','2026-11-09 13:13:00.000000',480,3,'',4,1),(110,'2026-11-30 11:54:05.605398','2026-11-30 11:54:05.605404','2026-11-09','present','2026-11-09 04:05:00.000000','2026-11-09 13:05:00.000000',480,0,'',5,1),(111,'2026-11-30 11:54:05.606031','2026-11-30 11:54:05.606047','2026-11-09','present','2026-11-09 04:10:00.000000','2026-11-09 13:10:00.000000',480,0,'',6,1),(112,'2026-11-30 11:54:05.606737','2026-11-30 11:54:05.606744','2026-11-09','present','2026-11-09 04:04:00.000000','2026-11-09 13:04:00.000000',480,0,'',7,1),(113,'2026-11-30 11:54:05.607269','2026-11-30 11:54:05.607275','2026-11-09','present','2026-11-09 04:15:00.000000','2026-11-09 13:15:00.000000',480,5,'',8,1),(114,'2026-11-30 11:54:05.607773','2026-11-30 11:54:05.607786','2026-11-09','present','2026-11-09 04:13:00.000000','2026-11-09 13:13:00.000000',480,3,'',9,1),(115,'2026-11-30 11:54:05.608262','2026-11-30 11:54:05.608268','2026-11-09','present','2026-11-09 04:01:00.000000','2026-11-09 13:01:00.000000',480,0,'',10,1),(116,'2026-11-30 11:54:05.608715','2026-11-30 11:54:05.608722','2026-11-09','present','2026-11-09 04:02:00.000000','2026-11-09 13:02:00.000000',480,0,'',11,1),(117,'2026-11-30 11:54:05.609196','2026-11-30 11:54:05.609202','2026-11-09','present','2026-11-09 04:17:00.000000','2026-11-09 13:17:00.000000',480,7,'',12,1),(118,'2026-11-30 11:54:05.609655','2026-11-30 11:54:05.609661','2026-11-09','present','2026-11-09 04:18:00.000000','2026-11-09 13:18:00.000000',480,8,'',13,1),(119,'2026-11-30 11:54:05.610105','2026-11-30 11:54:05.610112','2026-11-09','present','2026-11-09 04:10:00.000000','2026-11-09 13:10:00.000000',480,0,'',14,1),(120,'2026-11-30 11:54:05.610583','2026-11-30 11:54:05.610589','2026-11-09','present','2026-11-09 04:10:00.000000','2026-11-09 13:10:00.000000',480,0,'',15,1),(121,'2026-11-30 11:54:05.611047','2026-11-30 11:54:05.611053','2026-11-09','present','2026-11-09 04:11:00.000000','2026-11-09 13:11:00.000000',480,1,'',16,1),(122,'2026-11-30 11:54:05.612018','2026-11-30 11:54:05.612026','2026-11-10','present','2026-11-10 04:15:00.000000','2026-11-10 13:15:00.000000',480,5,'',1,1),(123,'2026-11-30 11:54:05.612617','2026-11-30 11:54:05.612623','2026-11-10','present','2026-11-10 04:18:00.000000','2026-11-10 13:18:00.000000',480,8,'',2,1),(124,'2026-11-30 11:54:05.613136','2026-11-30 11:54:05.613143','2026-11-10','present','2026-11-10 04:14:00.000000','2026-11-10 13:14:00.000000',480,4,'',3,1),(125,'2026-11-30 11:54:05.613617','2026-11-30 11:54:05.613623','2026-11-10','present','2026-11-10 04:02:00.000000','2026-11-10 13:02:00.000000',480,0,'',4,1),(126,'2026-11-30 11:54:05.614102','2026-11-30 11:54:05.614108','2026-11-10','present','2026-11-10 04:02:00.000000','2026-11-10 13:02:00.000000',480,0,'',5,1),(127,'2026-11-30 11:54:05.614900','2026-11-30 11:54:05.614911','2026-11-10','present','2026-11-10 04:08:00.000000','2026-11-10 13:08:00.000000',480,0,'',6,1),(128,'2026-11-30 11:54:05.615554','2026-11-30 11:54:05.615568','2026-11-10','present','2026-11-10 04:15:00.000000','2026-11-10 13:15:00.000000',480,5,'',7,1),(129,'2026-11-30 11:54:05.616142','2026-11-30 11:54:05.616148','2026-11-10','present','2026-11-10 04:02:00.000000','2026-11-10 13:02:00.000000',480,0,'',8,1),(130,'2026-11-30 11:54:05.616737','2026-11-30 11:54:05.616746','2026-11-10','present','2026-11-10 04:01:00.000000','2026-11-10 13:01:00.000000',480,0,'',9,1),(131,'2026-11-30 11:54:05.617312','2026-11-30 11:54:05.617318','2026-11-10','present','2026-11-10 04:09:00.000000','2026-11-10 13:09:00.000000',480,0,'',10,1),(132,'2026-11-30 11:54:05.617781','2026-11-30 11:54:05.617787','2026-11-10','present','2026-11-10 04:18:00.000000','2026-11-10 13:18:00.000000',480,8,'',11,1),(133,'2026-11-30 11:54:05.618270','2026-11-30 11:54:05.618277','2026-11-10','present','2026-11-10 04:14:00.000000','2026-11-10 13:14:00.000000',480,4,'',12,1),(134,'2026-11-30 11:54:05.618766','2026-11-30 11:54:05.618772','2026-11-10','present','2026-11-10 04:09:00.000000','2026-11-10 13:09:00.000000',480,0,'',13,1),(135,'2026-11-30 11:54:05.619235','2026-11-30 11:54:05.619242','2026-11-10','present','2026-11-10 04:12:00.000000','2026-11-10 13:12:00.000000',480,2,'',14,1),(136,'2026-11-30 11:54:05.619690','2026-11-30 11:54:05.619696','2026-11-10','present','2026-11-10 04:11:00.000000','2026-11-10 13:11:00.000000',480,1,'',15,1),(137,'2026-11-30 11:54:05.620156','2026-11-30 11:54:05.620162','2026-11-10','present','2026-11-10 04:00:00.000000','2026-11-10 13:00:00.000000',480,0,'',16,1),(138,'2026-11-30 11:54:05.620337','2026-11-30 11:54:05.620343','2026-11-11','holiday',NULL,NULL,NULL,0,'',1,1),(139,'2026-11-30 11:54:05.620507','2026-11-30 11:54:05.620513','2026-11-11','holiday',NULL,NULL,NULL,0,'',2,1),(140,'2026-11-30 11:54:05.620665','2026-11-30 11:54:05.620672','2026-11-11','holiday',NULL,NULL,NULL,0,'',3,1),(141,'2026-11-30 11:54:05.620830','2026-11-30 11:54:05.620837','2026-11-11','holiday',NULL,NULL,NULL,0,'',4,1),(142,'2026-11-30 11:54:05.620988','2026-11-30 11:54:05.620995','2026-11-11','holiday',NULL,NULL,NULL,0,'',5,1),(143,'2026-11-30 11:54:05.621150','2026-11-30 11:54:05.621156','2026-11-11','holiday',NULL,NULL,NULL,0,'',6,1),(144,'2026-11-30 11:54:05.621304','2026-11-30 11:54:05.621310','2026-11-11','holiday',NULL,NULL,NULL,0,'',7,1),(145,'2026-11-30 11:54:05.621655','2026-11-30 11:54:05.621672','2026-11-11','holiday',NULL,NULL,NULL,0,'',8,1),(146,'2026-11-30 11:54:05.621969','2026-11-30 11:54:05.621978','2026-11-11','holiday',NULL,NULL,NULL,0,'',9,1),(147,'2026-11-30 11:54:05.622175','2026-11-30 11:54:05.622182','2026-11-11','holiday',NULL,NULL,NULL,0,'',10,1),(148,'2026-11-30 11:54:05.622355','2026-11-30 11:54:05.622362','2026-11-11','holiday',NULL,NULL,NULL,0,'',11,1),(149,'2026-11-30 11:54:05.622532','2026-11-30 11:54:05.622538','2026-11-11','holiday',NULL,NULL,NULL,0,'',12,1),(150,'2026-11-30 11:54:05.622695','2026-11-30 11:54:05.622702','2026-11-11','holiday',NULL,NULL,NULL,0,'',13,1),(151,'2026-11-30 11:54:05.622861','2026-11-30 11:54:05.622868','2026-11-11','holiday',NULL,NULL,NULL,0,'',14,1),(152,'2026-11-30 11:54:05.623030','2026-11-30 11:54:05.623036','2026-11-11','holiday',NULL,NULL,NULL,0,'',15,1),(153,'2026-11-30 11:54:05.623187','2026-11-30 11:54:05.623192','2026-11-11','holiday',NULL,NULL,NULL,0,'',16,1),(154,'2026-11-30 11:54:05.623690','2026-11-30 11:54:05.623696','2026-11-12','present','2026-11-12 04:14:00.000000','2026-11-12 13:14:00.000000',480,4,'',1,1),(155,'2026-11-30 11:54:05.624179','2026-11-30 11:54:05.624185','2026-11-12','present','2026-11-12 04:11:00.000000','2026-11-12 13:11:00.000000',480,1,'',2,1),(156,'2026-11-30 11:54:05.624670','2026-11-30 11:54:05.624676','2026-11-12','present','2026-11-12 04:05:00.000000','2026-11-12 13:05:00.000000',480,0,'',3,1),(157,'2026-11-30 11:54:05.625168','2026-11-30 11:54:05.625176','2026-11-12','present','2026-11-12 04:03:00.000000','2026-11-12 13:03:00.000000',480,0,'',4,1),(158,'2026-11-30 11:54:05.625656','2026-11-30 11:54:05.625662','2026-11-12','present','2026-11-12 04:15:00.000000','2026-11-12 13:15:00.000000',480,5,'',5,1),(159,'2026-11-30 11:54:05.626140','2026-11-30 11:54:05.626147','2026-11-12','present','2026-11-12 04:01:00.000000','2026-11-12 13:01:00.000000',480,0,'',6,1),(160,'2026-11-30 11:54:05.627304','2026-11-30 11:54:05.627310','2026-11-12','present','2026-11-12 04:06:00.000000','2026-11-12 13:06:00.000000',480,0,'',7,1),(161,'2026-11-30 11:54:05.627808','2026-11-30 11:54:05.627814','2026-11-12','present','2026-11-12 04:09:00.000000','2026-11-12 13:09:00.000000',480,0,'',8,1),(162,'2026-11-30 11:54:05.628308','2026-11-30 11:54:05.628314','2026-11-12','present','2026-11-12 04:04:00.000000','2026-11-12 13:04:00.000000',480,0,'',9,1),(163,'2026-11-30 11:54:05.628776','2026-11-30 11:54:05.628782','2026-11-12','present','2026-11-12 04:07:00.000000','2026-11-12 13:07:00.000000',480,0,'',10,1),(164,'2026-11-30 11:54:05.629246','2026-11-30 11:54:05.629256','2026-11-12','present','2026-11-12 04:12:00.000000','2026-11-12 13:12:00.000000',480,2,'',11,1),(165,'2026-11-30 11:54:05.629713','2026-11-30 11:54:05.629719','2026-11-12','present','2026-11-12 04:12:00.000000','2026-11-12 13:12:00.000000',480,2,'',12,1),(166,'2026-11-30 11:54:05.630161','2026-11-30 11:54:05.630167','2026-11-12','present','2026-11-12 04:15:00.000000','2026-11-12 13:15:00.000000',480,5,'',13,1),(167,'2026-11-30 11:54:05.630634','2026-11-30 11:54:05.630640','2026-11-12','present','2026-11-12 04:02:00.000000','2026-11-12 13:02:00.000000',480,0,'',14,1),(168,'2026-11-30 11:54:05.631083','2026-11-30 11:54:05.631089','2026-11-12','present','2026-11-12 04:05:00.000000','2026-11-12 13:05:00.000000',480,0,'',15,1),(169,'2026-11-30 11:54:05.631539','2026-11-30 11:54:05.631545','2026-11-12','present','2026-11-12 04:14:00.000000','2026-11-12 13:14:00.000000',480,4,'',16,1),(170,'2026-11-30 11:54:05.632394','2026-11-30 11:54:05.632400','2026-11-13','present','2026-11-13 04:12:00.000000','2026-11-13 13:12:00.000000',480,2,'',1,1),(171,'2026-11-30 11:54:05.633106','2026-11-30 11:54:05.633112','2026-11-13','present','2026-11-13 04:17:00.000000','2026-11-13 13:17:00.000000',480,7,'',2,1),(172,'2026-11-30 11:54:05.633770','2026-11-30 11:54:05.633776','2026-11-13','present','2026-11-13 04:08:00.000000','2026-11-13 13:08:00.000000',480,0,'',3,1),(173,'2026-11-30 11:54:05.634350','2026-11-30 11:54:05.634356','2026-11-13','present','2026-11-13 04:04:00.000000','2026-11-13 13:04:00.000000',480,0,'',4,1),(174,'2026-11-30 11:54:05.634871','2026-11-30 11:54:05.634878','2026-11-13','present','2026-11-13 04:13:00.000000','2026-11-13 13:13:00.000000',480,3,'',5,1),(175,'2026-11-30 11:54:05.635355','2026-11-30 11:54:05.635360','2026-11-13','present','2026-11-13 04:17:00.000000','2026-11-13 13:17:00.000000',480,7,'',6,1),(176,'2026-11-30 11:54:05.635842','2026-11-30 11:54:05.635848','2026-11-13','present','2026-11-13 04:08:00.000000','2026-11-13 13:08:00.000000',480,0,'',7,1),(177,'2026-11-30 11:54:05.636308','2026-11-30 11:54:05.636314','2026-11-13','present','2026-11-13 04:13:00.000000','2026-11-13 13:13:00.000000',480,3,'',8,1),(178,'2026-11-30 11:54:05.636844','2026-11-30 11:54:05.636851','2026-11-13','present','2026-11-13 04:11:00.000000','2026-11-13 13:11:00.000000',480,1,'',9,1),(179,'2026-11-30 11:54:05.637355','2026-11-30 11:54:05.637361','2026-11-13','present','2026-11-13 04:12:00.000000','2026-11-13 13:12:00.000000',480,2,'',10,1),(180,'2026-11-30 11:54:05.637807','2026-11-30 11:54:05.637813','2026-11-13','present','2026-11-13 04:07:00.000000','2026-11-13 13:07:00.000000',480,0,'',11,1),(181,'2026-11-30 11:54:05.638273','2026-11-30 11:54:05.638279','2026-11-13','present','2026-11-13 04:04:00.000000','2026-11-13 13:04:00.000000',480,0,'',12,1),(182,'2026-11-30 11:54:05.638722','2026-11-30 11:54:05.638728','2026-11-13','present','2026-11-13 04:02:00.000000','2026-11-13 13:02:00.000000',480,0,'',13,1),(183,'2026-11-30 11:54:05.639186','2026-11-30 11:54:05.639193','2026-11-13','present','2026-11-13 04:05:00.000000','2026-11-13 13:05:00.000000',480,0,'',14,1),(184,'2026-11-30 11:54:05.639650','2026-11-30 11:54:05.639655','2026-11-13','present','2026-11-13 04:04:00.000000','2026-11-13 13:04:00.000000',480,0,'',15,1),(185,'2026-11-30 11:54:05.640402','2026-11-30 11:54:05.640409','2026-11-13','present','2026-11-13 04:07:00.000000','2026-11-13 13:07:00.000000',480,0,'',16,1),(186,'2026-11-30 11:54:05.640618','2026-11-30 11:54:05.640624','2026-11-14','week_off',NULL,NULL,NULL,0,'',1,1),(187,'2026-11-30 11:54:05.640803','2026-11-30 11:54:05.640810','2026-11-14','week_off',NULL,NULL,NULL,0,'',2,1),(188,'2026-11-30 11:54:05.640983','2026-11-30 11:54:05.640989','2026-11-14','week_off',NULL,NULL,NULL,0,'',3,1),(189,'2026-11-30 11:54:05.641157','2026-11-30 11:54:05.641163','2026-11-14','week_off',NULL,NULL,NULL,0,'',4,1),(190,'2026-11-30 11:54:05.641332','2026-11-30 11:54:05.641339','2026-11-14','week_off',NULL,NULL,NULL,0,'',5,1),(191,'2026-11-30 11:54:05.641499','2026-11-30 11:54:05.641505','2026-11-14','week_off',NULL,NULL,NULL,0,'',6,1),(192,'2026-11-30 11:54:05.641660','2026-11-30 11:54:05.641666','2026-11-14','week_off',NULL,NULL,NULL,0,'',7,1),(193,'2026-11-30 11:54:05.641818','2026-11-30 11:54:05.641824','2026-11-14','week_off',NULL,NULL,NULL,0,'',8,1),(194,'2026-11-30 11:54:05.641971','2026-11-30 11:54:05.641977','2026-11-14','week_off',NULL,NULL,NULL,0,'',9,1),(195,'2026-11-30 11:54:05.642129','2026-11-30 11:54:05.642135','2026-11-14','week_off',NULL,NULL,NULL,0,'',10,1),(196,'2026-11-30 11:54:05.642286','2026-11-30 11:54:05.642293','2026-11-14','week_off',NULL,NULL,NULL,0,'',11,1),(197,'2026-11-30 11:54:05.642447','2026-11-30 11:54:05.642453','2026-11-14','week_off',NULL,NULL,NULL,0,'',12,1),(198,'2026-11-30 11:54:05.642600','2026-11-30 11:54:05.642606','2026-11-14','week_off',NULL,NULL,NULL,0,'',13,1),(199,'2026-11-30 11:54:05.642756','2026-11-30 11:54:05.642762','2026-11-14','week_off',NULL,NULL,NULL,0,'',14,1),(200,'2026-11-30 11:54:05.642908','2026-11-30 11:54:05.642913','2026-11-14','week_off',NULL,NULL,NULL,0,'',15,1),(201,'2026-11-30 11:54:05.643057','2026-11-30 11:54:05.643063','2026-11-14','week_off',NULL,NULL,NULL,0,'',16,1),(202,'2026-11-30 11:54:05.643321','2026-11-30 11:54:05.643329','2026-11-15','week_off',NULL,NULL,NULL,0,'',1,1),(203,'2026-11-30 11:54:05.643526','2026-11-30 11:54:05.643533','2026-11-15','week_off',NULL,NULL,NULL,0,'',2,1),(204,'2026-11-30 11:54:05.643703','2026-11-30 11:54:05.643709','2026-11-15','week_off',NULL,NULL,NULL,0,'',3,1),(205,'2026-11-30 11:54:05.643883','2026-11-30 11:54:05.643889','2026-11-15','week_off',NULL,NULL,NULL,0,'',4,1),(206,'2026-11-30 11:54:05.644052','2026-11-30 11:54:05.644057','2026-11-15','week_off',NULL,NULL,NULL,0,'',5,1),(207,'2026-11-30 11:54:05.644207','2026-11-30 11:54:05.644213','2026-11-15','week_off',NULL,NULL,NULL,0,'',6,1),(208,'2026-11-30 11:54:05.644376','2026-11-30 11:54:05.644382','2026-11-15','week_off',NULL,NULL,NULL,0,'',7,1),(209,'2026-11-30 11:54:05.644543','2026-11-30 11:54:05.644549','2026-11-15','week_off',NULL,NULL,NULL,0,'',8,1),(210,'2026-11-30 11:54:05.644705','2026-11-30 11:54:05.644711','2026-11-15','week_off',NULL,NULL,NULL,0,'',9,1),(211,'2026-11-30 11:54:05.644859','2026-11-30 11:54:05.644865','2026-11-15','week_off',NULL,NULL,NULL,0,'',10,1),(212,'2026-11-30 11:54:05.645013','2026-11-30 11:54:05.645018','2026-11-15','week_off',NULL,NULL,NULL,0,'',11,1),(213,'2026-11-30 11:54:05.645165','2026-11-30 11:54:05.645171','2026-11-15','week_off',NULL,NULL,NULL,0,'',12,1),(214,'2026-11-30 11:54:05.645456','2026-11-30 11:54:05.645472','2026-11-15','week_off',NULL,NULL,NULL,0,'',13,1),(215,'2026-11-30 11:54:05.645725','2026-11-30 11:54:05.645733','2026-11-15','week_off',NULL,NULL,NULL,0,'',14,1),(216,'2026-11-30 11:54:05.645934','2026-11-30 11:54:05.645941','2026-11-15','week_off',NULL,NULL,NULL,0,'',15,1),(217,'2026-11-30 11:54:05.646109','2026-11-30 11:54:05.646116','2026-11-15','week_off',NULL,NULL,NULL,0,'',16,1),(218,'2026-11-30 11:54:05.646694','2026-11-30 11:54:05.646702','2026-11-16','present','2026-11-16 04:07:00.000000','2026-11-16 13:07:00.000000',480,0,'',1,1),(219,'2026-11-30 11:54:05.647298','2026-11-30 11:54:05.647305','2026-11-16','present','2026-11-16 04:00:00.000000','2026-11-16 13:00:00.000000',480,0,'',2,1),(220,'2026-11-30 11:54:05.648000','2026-11-30 11:54:05.648006','2026-11-16','present','2026-11-16 04:15:00.000000','2026-11-16 13:15:00.000000',480,5,'',3,1),(221,'2026-11-30 11:54:05.648514','2026-11-30 11:54:05.648520','2026-11-16','present','2026-11-16 04:18:00.000000','2026-11-16 13:18:00.000000',480,8,'',4,1),(222,'2026-11-30 11:54:05.649017','2026-11-30 11:54:05.649023','2026-11-16','present','2026-11-16 04:05:00.000000','2026-11-16 13:05:00.000000',480,0,'',5,1),(223,'2026-11-30 11:54:05.649486','2026-11-30 11:54:05.649491','2026-11-16','present','2026-11-16 04:08:00.000000','2026-11-16 13:08:00.000000',480,0,'',6,1),(224,'2026-11-30 11:54:05.649960','2026-11-30 11:54:05.649967','2026-11-16','present','2026-11-16 04:09:00.000000','2026-11-16 13:09:00.000000',480,0,'',7,1),(225,'2026-11-30 11:54:05.650139','2026-11-30 11:54:05.650146','2026-11-16','leave',NULL,NULL,NULL,0,'Casual leave',8,1),(226,'2026-11-30 11:54:05.650601','2026-11-30 11:54:05.650608','2026-11-16','present','2026-11-16 04:00:00.000000','2026-11-16 13:00:00.000000',480,0,'',9,1),(227,'2026-11-30 11:54:05.651111','2026-11-30 11:54:05.651117','2026-11-16','present','2026-11-16 04:04:00.000000','2026-11-16 13:04:00.000000',480,0,'',10,1),(228,'2026-11-30 11:54:05.651576','2026-11-30 11:54:05.651582','2026-11-16','present','2026-11-16 04:13:00.000000','2026-11-16 13:13:00.000000',480,3,'',11,1),(229,'2026-11-30 11:54:05.652830','2026-11-30 11:54:05.652837','2026-11-16','present','2026-11-16 04:17:00.000000','2026-11-16 13:17:00.000000',480,7,'',12,1),(230,'2026-11-30 11:54:05.653400','2026-11-30 11:54:05.653407','2026-11-16','present','2026-11-16 04:11:00.000000','2026-11-16 13:11:00.000000',480,1,'',13,1),(231,'2026-11-30 11:54:05.653884','2026-11-30 11:54:05.653890','2026-11-16','present','2026-11-16 04:18:00.000000','2026-11-16 13:18:00.000000',480,8,'',14,1),(232,'2026-11-30 11:54:05.654355','2026-11-30 11:54:05.654361','2026-11-16','present','2026-11-16 04:10:00.000000','2026-11-16 13:10:00.000000',480,0,'',15,1),(233,'2026-11-30 11:54:05.654814','2026-11-30 11:54:05.654820','2026-11-16','present','2026-11-16 04:04:00.000000','2026-11-16 13:04:00.000000',480,0,'',16,1),(234,'2026-11-30 11:54:05.655318','2026-11-30 11:54:05.655324','2026-11-17','present','2026-11-17 04:16:00.000000','2026-11-17 13:16:00.000000',480,6,'',1,1),(235,'2026-11-30 11:54:05.655790','2026-11-30 11:54:05.655797','2026-11-17','present','2026-11-17 04:01:00.000000','2026-11-17 13:01:00.000000',480,0,'',2,1),(236,'2026-11-30 11:54:05.656267','2026-11-30 11:54:05.656274','2026-11-17','present','2026-11-17 04:14:00.000000','2026-11-17 13:14:00.000000',480,4,'',3,1),(237,'2026-11-30 11:54:05.656845','2026-11-30 11:54:05.656853','2026-11-17','present','2026-11-17 04:17:00.000000','2026-11-17 13:17:00.000000',480,7,'',4,1),(238,'2026-11-30 11:54:05.657369','2026-11-30 11:54:05.657375','2026-11-17','present','2026-11-17 04:12:00.000000','2026-11-17 13:12:00.000000',480,2,'',5,1),(239,'2026-11-30 11:54:05.657829','2026-11-30 11:54:05.657836','2026-11-17','present','2026-11-17 04:12:00.000000','2026-11-17 13:12:00.000000',480,2,'',6,1),(240,'2026-11-30 11:54:05.658285','2026-11-30 11:54:05.658291','2026-11-17','present','2026-11-17 04:12:00.000000','2026-11-17 13:12:00.000000',480,2,'',7,1),(241,'2026-11-30 11:54:05.659027','2026-11-30 11:54:05.659033','2026-11-17','present','2026-11-17 04:12:00.000000','2026-11-17 13:12:00.000000',480,2,'',8,1),(242,'2026-11-30 11:54:05.659516','2026-11-30 11:54:05.659523','2026-11-17','present','2026-11-17 04:03:00.000000','2026-11-17 13:03:00.000000',480,0,'',9,1),(243,'2026-11-30 11:54:05.660010','2026-11-30 11:54:05.660016','2026-11-17','present','2026-11-17 04:15:00.000000','2026-11-17 13:15:00.000000',480,5,'',10,1),(244,'2026-11-30 11:54:05.660501','2026-11-30 11:54:05.660507','2026-11-17','present','2026-11-17 04:12:00.000000','2026-11-17 13:12:00.000000',480,2,'',11,1),(245,'2026-11-30 11:54:05.660968','2026-11-30 11:54:05.660974','2026-11-17','present','2026-11-17 04:01:00.000000','2026-11-17 13:01:00.000000',480,0,'',12,1),(246,'2026-11-30 11:54:05.661508','2026-11-30 11:54:05.661514','2026-11-17','present','2026-11-17 04:06:00.000000','2026-11-17 13:06:00.000000',480,0,'',13,1),(247,'2026-11-30 11:54:05.662031','2026-11-30 11:54:05.662037','2026-11-17','present','2026-11-17 04:02:00.000000','2026-11-17 13:02:00.000000',480,0,'',14,1),(248,'2026-11-30 11:54:05.662537','2026-11-30 11:54:05.662543','2026-11-17','present','2026-11-17 04:06:00.000000','2026-11-17 13:06:00.000000',480,0,'',15,1),(249,'2026-11-30 11:54:05.663010','2026-11-30 11:54:05.663015','2026-11-17','present','2026-11-17 04:14:00.000000','2026-11-17 13:14:00.000000',480,4,'',16,1),(250,'2026-11-30 11:54:05.663712','2026-11-30 11:54:05.663719','2026-11-18','present','2026-11-18 04:05:00.000000','2026-11-18 13:05:00.000000',480,0,'',1,1),(251,'2026-11-30 11:54:05.664505','2026-11-30 11:54:05.664512','2026-11-18','present','2026-11-18 04:03:00.000000','2026-11-18 13:03:00.000000',480,0,'',2,1),(252,'2026-11-30 11:54:05.665060','2026-11-30 11:54:05.665066','2026-11-18','present','2026-11-18 04:10:00.000000','2026-11-18 13:10:00.000000',480,0,'',3,1),(253,'2026-11-30 11:54:05.665573','2026-11-30 11:54:05.665579','2026-11-18','present','2026-11-18 04:01:00.000000','2026-11-18 13:01:00.000000',480,0,'',4,1),(254,'2026-11-30 11:54:05.666062','2026-11-30 11:54:05.666068','2026-11-18','present','2026-11-18 04:03:00.000000','2026-11-18 13:03:00.000000',480,0,'',5,1),(255,'2026-11-30 11:54:05.666550','2026-11-30 11:54:05.666556','2026-11-18','present','2026-11-18 04:00:00.000000','2026-11-18 13:00:00.000000',480,0,'',6,1),(256,'2026-11-30 11:54:05.667132','2026-11-30 11:54:05.667144','2026-11-18','present','2026-11-18 04:18:00.000000','2026-11-18 13:18:00.000000',480,8,'',7,1),(257,'2026-11-30 11:54:05.667733','2026-11-30 11:54:05.667740','2026-11-18','present','2026-11-18 04:04:00.000000','2026-11-18 13:04:00.000000',480,0,'',8,1),(258,'2026-11-30 11:54:05.668245','2026-11-30 11:54:05.668251','2026-11-18','present','2026-11-18 04:17:00.000000','2026-11-18 13:17:00.000000',480,7,'',9,1),(259,'2026-11-30 11:54:05.669003','2026-11-30 11:54:05.669010','2026-11-18','present','2026-11-18 04:03:00.000000','2026-11-18 13:03:00.000000',480,0,'',10,1),(260,'2026-11-30 11:54:05.669496','2026-11-30 11:54:05.669502','2026-11-18','present','2026-11-18 04:11:00.000000','2026-11-18 13:11:00.000000',480,1,'',11,1),(261,'2026-11-30 11:54:05.669671','2026-11-30 11:54:05.669677','2026-11-18','wfh',NULL,NULL,NULL,0,'',12,1),(262,'2026-11-30 11:54:05.670126','2026-11-30 11:54:05.670133','2026-11-18','present','2026-11-18 04:00:00.000000','2026-11-18 13:00:00.000000',480,0,'',13,1),(263,'2026-11-30 11:54:05.670601','2026-11-30 11:54:05.670607','2026-11-18','present','2026-11-18 04:02:00.000000','2026-11-18 13:02:00.000000',480,0,'',14,1),(264,'2026-11-30 11:54:05.671057','2026-11-30 11:54:05.671062','2026-11-18','present','2026-11-18 04:06:00.000000','2026-11-18 13:06:00.000000',480,0,'',15,1),(265,'2026-11-30 11:54:05.671518','2026-11-30 11:54:05.671524','2026-11-18','present','2026-11-18 04:12:00.000000','2026-11-18 13:12:00.000000',480,2,'',16,1),(266,'2026-11-30 11:54:05.671987','2026-11-30 11:54:05.671993','2026-11-19','present','2026-11-19 04:04:00.000000','2026-11-19 13:04:00.000000',480,0,'',1,1),(267,'2026-11-30 11:54:05.672447','2026-11-30 11:54:05.672453','2026-11-19','present','2026-11-19 04:08:00.000000','2026-11-19 13:08:00.000000',480,0,'',2,1),(268,'2026-11-30 11:54:05.672906','2026-11-30 11:54:05.672912','2026-11-19','present','2026-11-19 04:11:00.000000','2026-11-19 13:11:00.000000',480,1,'',3,1),(269,'2026-11-30 11:54:05.673365','2026-11-30 11:54:05.673371','2026-11-19','present','2026-11-19 04:11:00.000000','2026-11-19 13:11:00.000000',480,1,'',4,1),(270,'2026-11-30 11:54:05.673837','2026-11-30 11:54:05.673843','2026-11-19','present','2026-11-19 04:15:00.000000','2026-11-19 13:15:00.000000',480,5,'',5,1),(271,'2026-11-30 11:54:05.674291','2026-11-30 11:54:05.674296','2026-11-19','present','2026-11-19 04:03:00.000000','2026-11-19 13:03:00.000000',480,0,'',6,1),(272,'2026-11-30 11:54:05.674759','2026-11-30 11:54:05.674764','2026-11-19','present','2026-11-19 04:03:00.000000','2026-11-19 13:03:00.000000',480,0,'',7,1),(273,'2026-11-30 11:54:05.675218','2026-11-30 11:54:05.675223','2026-11-19','present','2026-11-19 04:15:00.000000','2026-11-19 13:15:00.000000',480,5,'',8,1),(274,'2026-11-30 11:54:05.675690','2026-11-30 11:54:05.675696','2026-11-19','present','2026-11-19 04:14:00.000000','2026-11-19 13:14:00.000000',480,4,'',9,1),(275,'2026-11-30 11:54:05.676168','2026-11-30 11:54:05.676174','2026-11-19','present','2026-11-19 04:15:00.000000','2026-11-19 13:15:00.000000',480,5,'',10,1),(276,'2026-11-30 11:54:05.677072','2026-11-30 11:54:05.677079','2026-11-19','present','2026-11-19 04:15:00.000000','2026-11-19 13:15:00.000000',480,5,'',11,1),(277,'2026-11-30 11:54:05.677591','2026-11-30 11:54:05.677598','2026-11-19','present','2026-11-19 04:09:00.000000','2026-11-19 13:09:00.000000',480,0,'',12,1),(278,'2026-11-30 11:54:05.678054','2026-11-30 11:54:05.678061','2026-11-19','present','2026-11-19 04:02:00.000000','2026-11-19 13:02:00.000000',480,0,'',13,1),(279,'2026-11-30 11:54:05.678542','2026-11-30 11:54:05.678548','2026-11-19','present','2026-11-19 04:04:00.000000','2026-11-19 13:04:00.000000',480,0,'',14,1),(280,'2026-11-30 11:54:05.678998','2026-11-30 11:54:05.679004','2026-11-19','present','2026-11-19 04:03:00.000000','2026-11-19 13:03:00.000000',480,0,'',15,1),(281,'2026-11-30 11:54:05.679450','2026-11-30 11:54:05.679456','2026-11-19','present','2026-11-19 04:10:00.000000','2026-11-19 13:10:00.000000',480,0,'',16,1),(282,'2026-11-30 11:54:05.679951','2026-11-30 11:54:05.679957','2026-11-20','present','2026-11-20 04:08:00.000000','2026-11-20 13:08:00.000000',480,0,'',1,1),(283,'2026-11-30 11:54:05.680404','2026-11-30 11:54:05.680410','2026-11-20','present','2026-11-20 04:15:00.000000','2026-11-20 13:15:00.000000',480,5,'',2,1),(284,'2026-11-30 11:54:05.681214','2026-11-30 11:54:05.681222','2026-11-20','present','2026-11-20 04:05:00.000000','2026-11-20 13:05:00.000000',480,0,'',3,1),(285,'2026-11-30 11:54:05.681749','2026-11-30 11:54:05.681756','2026-11-20','present','2026-11-20 04:16:00.000000','2026-11-20 13:16:00.000000',480,6,'',4,1),(286,'2026-11-30 11:54:05.682237','2026-11-30 11:54:05.682244','2026-11-20','present','2026-11-20 04:00:00.000000','2026-11-20 13:00:00.000000',480,0,'',5,1),(287,'2026-11-30 11:54:05.682925','2026-11-30 11:54:05.682931','2026-11-20','present','2026-11-20 04:06:00.000000','2026-11-20 13:06:00.000000',480,0,'',6,1),(288,'2026-11-30 11:54:05.683506','2026-11-30 11:54:05.683512','2026-11-20','present','2026-11-20 04:16:00.000000','2026-11-20 13:16:00.000000',480,6,'',7,1),(289,'2026-11-30 11:54:05.684185','2026-11-30 11:54:05.684191','2026-11-20','present','2026-11-20 04:11:00.000000','2026-11-20 13:11:00.000000',480,1,'',8,1),(290,'2026-11-30 11:54:05.684718','2026-11-30 11:54:05.684725','2026-11-20','present','2026-11-20 04:04:00.000000','2026-11-20 13:04:00.000000',480,0,'',9,1),(291,'2026-11-30 11:54:05.685194','2026-11-30 11:54:05.685200','2026-11-20','present','2026-11-20 04:17:00.000000','2026-11-20 13:17:00.000000',480,7,'',10,1),(292,'2026-11-30 11:54:05.685384','2026-11-30 11:54:05.685391','2026-11-20','absent',NULL,NULL,NULL,0,'',11,1),(293,'2026-11-30 11:54:05.685859','2026-11-30 11:54:05.685865','2026-11-20','present','2026-11-20 04:00:00.000000','2026-11-20 13:00:00.000000',480,0,'',12,1),(294,'2026-11-30 11:54:05.686325','2026-11-30 11:54:05.686332','2026-11-20','present','2026-11-20 04:16:00.000000','2026-11-20 13:16:00.000000',480,6,'',13,1),(295,'2026-11-30 11:54:05.686815','2026-11-30 11:54:05.686821','2026-11-20','present','2026-11-20 04:09:00.000000','2026-11-20 13:09:00.000000',480,0,'',14,1),(296,'2026-11-30 11:54:05.687317','2026-11-30 11:54:05.687323','2026-11-20','present','2026-11-20 04:02:00.000000','2026-11-20 13:02:00.000000',480,0,'',15,1),(297,'2026-11-30 11:54:05.687795','2026-11-30 11:54:05.687801','2026-11-20','present','2026-11-20 04:08:00.000000','2026-11-20 13:08:00.000000',480,0,'',16,1),(298,'2026-11-30 11:54:05.687990','2026-11-30 11:54:05.687997','2026-11-21','week_off',NULL,NULL,NULL,0,'',1,1),(299,'2026-11-30 11:54:05.688170','2026-11-30 11:54:05.688177','2026-11-21','week_off',NULL,NULL,NULL,0,'',2,1),(300,'2026-11-30 11:54:05.688333','2026-11-30 11:54:05.688339','2026-11-21','week_off',NULL,NULL,NULL,0,'',3,1),(301,'2026-11-30 11:54:05.688492','2026-11-30 11:54:05.688498','2026-11-21','week_off',NULL,NULL,NULL,0,'',4,1),(302,'2026-11-30 11:54:05.688648','2026-11-30 11:54:05.688654','2026-11-21','week_off',NULL,NULL,NULL,0,'',5,1),(303,'2026-11-30 11:54:05.688802','2026-11-30 11:54:05.688808','2026-11-21','week_off',NULL,NULL,NULL,0,'',6,1),(304,'2026-11-30 11:54:05.688955','2026-11-30 11:54:05.688961','2026-11-21','week_off',NULL,NULL,NULL,0,'',7,1),(305,'2026-11-30 11:54:05.689115','2026-11-30 11:54:05.689122','2026-11-21','week_off',NULL,NULL,NULL,0,'',8,1),(306,'2026-11-30 11:54:05.689277','2026-11-30 11:54:05.689283','2026-11-21','week_off',NULL,NULL,NULL,0,'',9,1),(307,'2026-11-30 11:54:05.689433','2026-11-30 11:54:05.689439','2026-11-21','week_off',NULL,NULL,NULL,0,'',10,1),(308,'2026-11-30 11:54:05.689590','2026-11-30 11:54:05.689596','2026-11-21','week_off',NULL,NULL,NULL,0,'',11,1),(309,'2026-11-30 11:54:05.689743','2026-11-30 11:54:05.689749','2026-11-21','week_off',NULL,NULL,NULL,0,'',12,1),(310,'2026-11-30 11:54:05.689901','2026-11-30 11:54:05.689908','2026-11-21','week_off',NULL,NULL,NULL,0,'',13,1),(311,'2026-11-30 11:54:05.690061','2026-11-30 11:54:05.690067','2026-11-21','week_off',NULL,NULL,NULL,0,'',14,1),(312,'2026-11-30 11:54:05.690296','2026-11-30 11:54:05.690302','2026-11-21','week_off',NULL,NULL,NULL,0,'',15,1),(313,'2026-11-30 11:54:05.690498','2026-11-30 11:54:05.690504','2026-11-21','week_off',NULL,NULL,NULL,0,'',16,1),(314,'2026-11-30 11:54:05.690688','2026-11-30 11:54:05.690694','2026-11-22','week_off',NULL,NULL,NULL,0,'',1,1),(315,'2026-11-30 11:54:05.690857','2026-11-30 11:54:05.690863','2026-11-22','week_off',NULL,NULL,NULL,0,'',2,1),(316,'2026-11-30 11:54:05.691022','2026-11-30 11:54:05.691028','2026-11-22','week_off',NULL,NULL,NULL,0,'',3,1),(317,'2026-11-30 11:54:05.691187','2026-11-30 11:54:05.691194','2026-11-22','week_off',NULL,NULL,NULL,0,'',4,1),(318,'2026-11-30 11:54:05.691351','2026-11-30 11:54:05.691357','2026-11-22','week_off',NULL,NULL,NULL,0,'',5,1),(319,'2026-11-30 11:54:05.691505','2026-11-30 11:54:05.691511','2026-11-22','week_off',NULL,NULL,NULL,0,'',6,1),(320,'2026-11-30 11:54:05.691663','2026-11-30 11:54:05.691669','2026-11-22','week_off',NULL,NULL,NULL,0,'',7,1),(321,'2026-11-30 11:54:05.691829','2026-11-30 11:54:05.691835','2026-11-22','week_off',NULL,NULL,NULL,0,'',8,1),(322,'2026-11-30 11:54:05.692002','2026-11-30 11:54:05.692008','2026-11-22','week_off',NULL,NULL,NULL,0,'',9,1),(323,'2026-11-30 11:54:05.692161','2026-11-30 11:54:05.692168','2026-11-22','week_off',NULL,NULL,NULL,0,'',10,1),(324,'2026-11-30 11:54:05.692453','2026-11-30 11:54:05.692469','2026-11-22','week_off',NULL,NULL,NULL,0,'',11,1),(325,'2026-11-30 11:54:05.692722','2026-11-30 11:54:05.692731','2026-11-22','week_off',NULL,NULL,NULL,0,'',12,1),(326,'2026-11-30 11:54:05.692923','2026-11-30 11:54:05.692930','2026-11-22','week_off',NULL,NULL,NULL,0,'',13,1),(327,'2026-11-30 11:54:05.693102','2026-11-30 11:54:05.693109','2026-11-22','week_off',NULL,NULL,NULL,0,'',14,1),(328,'2026-11-30 11:54:05.693270','2026-11-30 11:54:05.693276','2026-11-22','week_off',NULL,NULL,NULL,0,'',15,1),(329,'2026-11-30 11:54:05.693444','2026-11-30 11:54:05.693450','2026-11-22','week_off',NULL,NULL,NULL,0,'',16,1),(330,'2026-11-30 11:54:05.693929','2026-11-30 11:54:05.693936','2026-11-23','present','2026-11-23 04:16:00.000000','2026-11-23 13:16:00.000000',480,6,'',1,1),(331,'2026-11-30 11:54:05.694496','2026-11-30 11:54:05.694506','2026-11-23','present','2026-11-23 04:11:00.000000','2026-11-23 13:11:00.000000',480,1,'',2,1),(332,'2026-11-30 11:54:05.695010','2026-11-30 11:54:05.695017','2026-11-23','present','2026-11-23 04:05:00.000000','2026-11-23 13:05:00.000000',480,0,'',3,1),(333,'2026-11-30 11:54:05.695489','2026-11-30 11:54:05.695495','2026-11-23','present','2026-11-23 04:11:00.000000','2026-11-23 13:11:00.000000',480,1,'',4,1),(334,'2026-11-30 11:54:05.695972','2026-11-30 11:54:05.695979','2026-11-23','present','2026-11-23 04:07:00.000000','2026-11-23 13:07:00.000000',480,0,'',5,1),(335,'2026-11-30 11:54:05.696483','2026-11-30 11:54:05.696491','2026-11-23','present','2026-11-23 04:17:00.000000','2026-11-23 13:17:00.000000',480,7,'',6,1),(336,'2026-11-30 11:54:05.697028','2026-11-30 11:54:05.697036','2026-11-23','present','2026-11-23 04:17:00.000000','2026-11-23 13:17:00.000000',480,7,'',7,1),(337,'2026-11-30 11:54:05.697526','2026-11-30 11:54:05.697532','2026-11-23','present','2026-11-23 04:16:00.000000','2026-11-23 13:16:00.000000',480,6,'',8,1),(338,'2026-11-30 11:54:05.697987','2026-11-30 11:54:05.697992','2026-11-23','present','2026-11-23 04:10:00.000000','2026-11-23 13:10:00.000000',480,0,'',9,1),(339,'2026-11-30 11:54:05.698444','2026-11-30 11:54:05.698450','2026-11-23','present','2026-11-23 04:07:00.000000','2026-11-23 13:07:00.000000',480,0,'',10,1),(340,'2026-11-30 11:54:05.698910','2026-11-30 11:54:05.698916','2026-11-23','present','2026-11-23 04:06:00.000000','2026-11-23 13:06:00.000000',480,0,'',11,1),(341,'2026-11-30 11:54:05.699393','2026-11-30 11:54:05.699399','2026-11-23','present','2026-11-23 04:07:00.000000','2026-11-23 13:07:00.000000',480,0,'',12,1),(342,'2026-11-30 11:54:05.699857','2026-11-30 11:54:05.699863','2026-11-23','present','2026-11-23 04:12:00.000000','2026-11-23 13:12:00.000000',480,2,'',13,1),(343,'2026-11-30 11:54:05.700337','2026-11-30 11:54:05.700343','2026-11-23','present','2026-11-23 04:07:00.000000','2026-11-23 13:07:00.000000',480,0,'',14,1),(344,'2026-11-30 11:54:05.700797','2026-11-30 11:54:05.700803','2026-11-23','present','2026-11-23 04:06:00.000000','2026-11-23 13:06:00.000000',480,0,'',15,1),(345,'2026-11-30 11:54:05.701277','2026-11-30 11:54:05.701282','2026-11-23','present','2026-11-23 04:16:00.000000','2026-11-23 13:16:00.000000',480,6,'',16,1),(346,'2026-11-30 11:54:05.701748','2026-11-30 11:54:05.701753','2026-11-24','present','2026-11-24 04:15:00.000000','2026-11-24 13:15:00.000000',480,5,'',1,1),(347,'2026-11-30 11:54:05.702213','2026-11-30 11:54:05.702219','2026-11-24','present','2026-11-24 04:11:00.000000','2026-11-24 13:11:00.000000',480,1,'',2,1),(348,'2026-11-30 11:54:05.702665','2026-11-30 11:54:05.702671','2026-11-24','present','2026-11-24 04:00:00.000000','2026-11-24 13:00:00.000000',480,0,'',3,1),(349,'2026-11-30 11:54:05.703115','2026-11-30 11:54:05.703121','2026-11-24','present','2026-11-24 04:00:00.000000','2026-11-24 13:00:00.000000',480,0,'',4,1),(350,'2026-11-30 11:54:05.703565','2026-11-30 11:54:05.703571','2026-11-24','present','2026-11-24 04:08:00.000000','2026-11-24 13:08:00.000000',480,0,'',5,1),(351,'2026-11-30 11:54:05.704036','2026-11-30 11:54:05.704042','2026-11-24','present','2026-11-24 04:15:00.000000','2026-11-24 13:15:00.000000',480,5,'',6,1),(352,'2026-11-30 11:54:05.704491','2026-11-30 11:54:05.704497','2026-11-24','present','2026-11-24 04:08:00.000000','2026-11-24 13:08:00.000000',480,0,'',7,1),(353,'2026-11-30 11:54:05.704941','2026-11-30 11:54:05.704946','2026-11-24','present','2026-11-24 04:06:00.000000','2026-11-24 13:06:00.000000',480,0,'',8,1),(354,'2026-11-30 11:54:05.705770','2026-11-30 11:54:05.705777','2026-11-24','present','2026-11-24 04:11:00.000000','2026-11-24 13:11:00.000000',480,1,'',9,1),(355,'2026-11-30 11:54:05.706305','2026-11-30 11:54:05.706311','2026-11-24','present','2026-11-24 04:14:00.000000','2026-11-24 13:14:00.000000',480,4,'',10,1),(356,'2026-11-30 11:54:05.706864','2026-11-30 11:54:05.706871','2026-11-24','present','2026-11-24 04:11:00.000000','2026-11-24 13:11:00.000000',480,1,'',11,1),(357,'2026-11-30 11:54:05.707371','2026-11-30 11:54:05.707377','2026-11-24','present','2026-11-24 04:11:00.000000','2026-11-24 13:11:00.000000',480,1,'',12,1),(358,'2026-11-30 11:54:05.707873','2026-11-30 11:54:05.707880','2026-11-24','present','2026-11-24 04:02:00.000000','2026-11-24 13:02:00.000000',480,0,'',13,1),(359,'2026-11-30 11:54:05.708506','2026-11-30 11:54:05.708512','2026-11-24','present','2026-11-24 04:07:00.000000','2026-11-24 13:07:00.000000',480,0,'',14,1),(360,'2026-11-30 11:54:05.709117','2026-11-30 11:54:05.709123','2026-11-24','present','2026-11-24 04:03:00.000000','2026-11-24 13:03:00.000000',480,0,'',15,1),(361,'2026-11-30 11:54:05.709600','2026-11-30 11:54:05.709606','2026-11-24','present','2026-11-24 04:07:00.000000','2026-11-24 13:07:00.000000',480,0,'',16,1),(362,'2026-11-30 11:54:05.710084','2026-11-30 11:54:05.710090','2026-11-25','present','2026-11-25 04:15:00.000000','2026-11-25 13:15:00.000000',480,5,'',1,1),(363,'2026-11-30 11:54:05.710546','2026-11-30 11:54:05.710552','2026-11-25','present','2026-11-25 04:06:00.000000','2026-11-25 13:06:00.000000',480,0,'',2,1),(364,'2026-11-30 11:54:05.711004','2026-11-30 11:54:05.711011','2026-11-25','present','2026-11-25 04:10:00.000000','2026-11-25 13:10:00.000000',480,0,'',3,1),(365,'2026-11-30 11:54:05.711559','2026-11-30 11:54:05.711574','2026-11-25','present','2026-11-25 04:06:00.000000','2026-11-25 13:06:00.000000',480,0,'',4,1),(366,'2026-11-30 11:54:05.712602','2026-11-30 11:54:05.712611','2026-11-25','present','2026-11-25 04:15:00.000000','2026-11-25 13:15:00.000000',480,5,'',5,1),(367,'2026-11-30 11:54:05.713194','2026-11-30 11:54:05.713200','2026-11-25','present','2026-11-25 04:00:00.000000','2026-11-25 13:00:00.000000',480,0,'',6,1),(368,'2026-11-30 11:54:05.713676','2026-11-30 11:54:05.713681','2026-11-25','present','2026-11-25 04:15:00.000000','2026-11-25 13:15:00.000000',480,5,'',7,1),(369,'2026-11-30 11:54:05.714206','2026-11-30 11:54:05.714212','2026-11-25','present','2026-11-25 04:11:00.000000','2026-11-25 13:11:00.000000',480,1,'',8,1),(370,'2026-11-30 11:54:05.714661','2026-11-30 11:54:05.714667','2026-11-25','present','2026-11-25 04:02:00.000000','2026-11-25 13:02:00.000000',480,0,'',9,1),(371,'2026-11-30 11:54:05.715141','2026-11-30 11:54:05.715147','2026-11-25','present','2026-11-25 04:03:00.000000','2026-11-25 13:03:00.000000',480,0,'',10,1),(372,'2026-11-30 11:54:05.715599','2026-11-30 11:54:05.715606','2026-11-25','present','2026-11-25 04:12:00.000000','2026-11-25 13:12:00.000000',480,2,'',11,1),(373,'2026-11-30 11:54:05.716103','2026-11-30 11:54:05.716109','2026-11-25','present','2026-11-25 04:06:00.000000','2026-11-25 13:06:00.000000',480,0,'',12,1),(374,'2026-11-30 11:54:05.716588','2026-11-30 11:54:05.716594','2026-11-25','present','2026-11-25 04:15:00.000000','2026-11-25 13:15:00.000000',480,5,'',13,1),(375,'2026-11-30 11:54:05.717132','2026-11-30 11:54:05.717139','2026-11-25','present','2026-11-25 04:05:00.000000','2026-11-25 13:05:00.000000',480,0,'',14,1),(376,'2026-11-30 11:54:05.717626','2026-11-30 11:54:05.717632','2026-11-25','present','2026-11-25 04:13:00.000000','2026-11-25 13:13:00.000000',480,3,'',15,1),(377,'2026-11-30 11:54:05.718085','2026-11-30 11:54:05.718091','2026-11-25','present','2026-11-25 04:10:00.000000','2026-11-25 13:10:00.000000',480,0,'',16,1),(378,'2026-11-30 11:54:05.718555','2026-11-30 11:54:05.718561','2026-11-26','present','2026-11-26 04:02:00.000000','2026-11-26 13:02:00.000000',480,0,'',1,1),(379,'2026-11-30 11:54:05.719010','2026-11-30 11:54:05.719016','2026-11-26','present','2026-11-26 04:12:00.000000','2026-11-26 13:12:00.000000',480,2,'',2,1),(380,'2026-11-30 11:54:05.719482','2026-11-30 11:54:05.719488','2026-11-26','present','2026-11-26 04:14:00.000000','2026-11-26 13:14:00.000000',480,4,'',3,1),(381,'2026-11-30 11:54:05.719941','2026-11-30 19:20:26.781790','2026-11-26','present','2026-11-26 04:12:00.000000','2026-11-26 13:12:00.000000',480,15,'',4,1),(382,'2026-11-30 11:54:05.720418','2026-11-30 11:54:05.720424','2026-11-26','present','2026-11-26 04:02:00.000000','2026-11-26 13:02:00.000000',480,0,'',5,1),(383,'2026-11-30 11:54:05.720884','2026-11-30 11:54:05.720890','2026-11-26','present','2026-11-26 04:05:00.000000','2026-11-26 13:05:00.000000',480,0,'',6,1),(384,'2026-11-30 11:54:05.721341','2026-11-30 11:54:05.721347','2026-11-26','present','2026-11-26 04:05:00.000000','2026-11-26 13:05:00.000000',480,0,'',7,1),(385,'2026-11-30 11:54:05.721784','2026-11-30 11:54:05.721790','2026-11-26','present','2026-11-26 04:04:00.000000','2026-11-26 13:04:00.000000',480,0,'',8,1),(386,'2026-11-30 11:54:05.722245','2026-11-30 11:54:05.722251','2026-11-26','present','2026-11-26 04:00:00.000000','2026-11-26 13:00:00.000000',480,0,'',9,1),(387,'2026-11-30 11:54:05.722699','2026-11-30 11:54:05.722705','2026-11-26','present','2026-11-26 04:04:00.000000','2026-11-26 13:04:00.000000',480,0,'',10,1),(388,'2026-11-30 11:54:05.723149','2026-11-30 11:54:05.723155','2026-11-26','present','2026-11-26 04:18:00.000000','2026-11-26 13:18:00.000000',480,8,'',11,1),(389,'2026-11-30 11:54:05.723627','2026-11-30 11:54:05.723633','2026-11-26','present','2026-11-26 04:14:00.000000','2026-11-26 13:14:00.000000',480,4,'',12,1),(390,'2026-11-30 11:54:05.724087','2026-11-30 11:54:05.724093','2026-11-26','present','2026-11-26 04:04:00.000000','2026-11-26 13:04:00.000000',480,0,'',13,1),(391,'2026-11-30 11:54:05.724562','2026-11-30 11:54:05.724568','2026-11-26','present','2026-11-26 04:15:00.000000','2026-11-26 13:15:00.000000',480,5,'',14,1),(392,'2026-11-30 11:54:05.725022','2026-11-30 11:54:05.725028','2026-11-26','present','2026-11-26 04:11:00.000000','2026-11-26 13:11:00.000000',480,1,'',15,1),(393,'2026-11-30 11:54:05.725647','2026-11-30 11:54:05.725655','2026-11-26','present','2026-11-26 04:04:00.000000','2026-11-26 13:04:00.000000',480,0,'',16,1);
/*!40000 ALTER TABLE `attendance_attendanceday` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance_attendancepunch`
--

DROP TABLE IF EXISTS `attendance_attendancepunch`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_attendancepunch` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `punched_at` datetime(6) NOT NULL,
  `direction` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `source` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `note` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `review_status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `attendance_attendanc_employee_id_a68fdf78_fk_people_em` (`employee_id`),
  CONSTRAINT `attendance_attendanc_employee_id_a68fdf78_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=562 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_attendancepunch`
--

LOCK TABLES `attendance_attendancepunch` WRITE;
/*!40000 ALTER TABLE `attendance_attendancepunch` DISABLE KEYS */;
INSERT INTO `attendance_attendancepunch` VALUES (1,'2026-11-30 11:54:05.559047','2026-11-30 11:54:05.559055','2026-11-02 04:10:00.000000','in','web','',1,'approved'),(2,'2026-11-30 11:54:05.559312','2026-11-30 11:54:05.559319','2026-11-02 13:10:00.000000','out','web','',1,'approved'),(3,'2026-11-30 11:54:05.559856','2026-11-30 11:54:05.559862','2026-11-02 04:04:00.000000','in','web','',2,'approved'),(4,'2026-11-30 11:54:05.560062','2026-11-30 11:54:05.560069','2026-11-02 13:04:00.000000','out','web','',2,'approved'),(5,'2026-11-30 11:54:05.560478','2026-11-30 11:54:05.560485','2026-11-02 04:12:00.000000','in','web','',3,'approved'),(6,'2026-11-30 11:54:05.560633','2026-11-30 11:54:05.560639','2026-11-02 13:12:00.000000','out','web','',3,'approved'),(7,'2026-11-30 11:54:05.560964','2026-11-30 11:54:05.560970','2026-11-02 04:01:00.000000','in','web','',4,'approved'),(8,'2026-11-30 11:54:05.561110','2026-11-30 11:54:05.561116','2026-11-02 13:01:00.000000','out','web','',4,'approved'),(9,'2026-11-30 11:54:05.561456','2026-11-30 11:54:05.561462','2026-11-02 04:02:00.000000','in','web','',5,'approved'),(10,'2026-11-30 11:54:05.561605','2026-11-30 11:54:05.561610','2026-11-02 13:02:00.000000','out','web','',5,'approved'),(11,'2026-11-30 11:54:05.561928','2026-11-30 11:54:05.561934','2026-11-02 04:17:00.000000','in','web','',6,'approved'),(12,'2026-11-30 11:54:05.562068','2026-11-30 11:54:05.562073','2026-11-02 13:17:00.000000','out','web','',6,'approved'),(13,'2026-11-30 11:54:05.562408','2026-11-30 11:54:05.562414','2026-11-02 04:03:00.000000','in','web','',7,'approved'),(14,'2026-11-30 11:54:05.562560','2026-11-30 11:54:05.562566','2026-11-02 13:03:00.000000','out','web','',7,'approved'),(15,'2026-11-30 11:54:05.562881','2026-11-30 11:54:05.562887','2026-11-02 04:11:00.000000','in','web','',8,'approved'),(16,'2026-11-30 11:54:05.563020','2026-11-30 11:54:05.563026','2026-11-02 13:11:00.000000','out','web','',8,'approved'),(17,'2026-11-30 11:54:05.563357','2026-11-30 11:54:05.563364','2026-11-02 04:18:00.000000','in','web','',9,'approved'),(18,'2026-11-30 11:54:05.563504','2026-11-30 11:54:05.563510','2026-11-02 13:18:00.000000','out','web','',9,'approved'),(19,'2026-11-30 11:54:05.563828','2026-11-30 11:54:05.563835','2026-11-02 04:01:00.000000','in','web','',10,'approved'),(20,'2026-11-30 11:54:05.563978','2026-11-30 11:54:05.563984','2026-11-02 13:01:00.000000','out','web','',10,'approved'),(21,'2026-11-30 11:54:05.564326','2026-11-30 11:54:05.564332','2026-11-02 04:16:00.000000','in','web','',11,'approved'),(22,'2026-11-30 11:54:05.564483','2026-11-30 11:54:05.564489','2026-11-02 13:16:00.000000','out','web','',11,'approved'),(23,'2026-11-30 11:54:05.564809','2026-11-30 11:54:05.564816','2026-11-02 04:06:00.000000','in','web','',12,'approved'),(24,'2026-11-30 11:54:05.564960','2026-11-30 11:54:05.564966','2026-11-02 13:06:00.000000','out','web','',12,'approved'),(25,'2026-11-30 11:54:05.565284','2026-11-30 11:54:05.565290','2026-11-02 04:01:00.000000','in','web','',13,'approved'),(26,'2026-11-30 11:54:05.565426','2026-11-30 11:54:05.565431','2026-11-02 13:01:00.000000','out','web','',13,'approved'),(27,'2026-11-30 11:54:05.565741','2026-11-30 11:54:05.565747','2026-11-02 04:02:00.000000','in','web','',14,'approved'),(28,'2026-11-30 11:54:05.565882','2026-11-30 11:54:05.565888','2026-11-02 13:02:00.000000','out','web','',14,'approved'),(29,'2026-11-30 11:54:05.566204','2026-11-30 11:54:05.566210','2026-11-02 04:13:00.000000','in','web','',16,'approved'),(30,'2026-11-30 11:54:05.566341','2026-11-30 11:54:05.566347','2026-11-02 13:13:00.000000','out','web','',16,'approved'),(31,'2026-11-30 11:54:05.566759','2026-11-30 11:54:05.566767','2026-11-03 04:13:00.000000','in','web','',1,'approved'),(32,'2026-11-30 11:54:05.566948','2026-11-30 11:54:05.566955','2026-11-03 13:13:00.000000','out','web','',1,'approved'),(33,'2026-11-30 11:54:05.567374','2026-11-30 11:54:05.567383','2026-11-03 04:02:00.000000','in','web','',2,'approved'),(34,'2026-11-30 11:54:05.567547','2026-11-30 11:54:05.567555','2026-11-03 13:02:00.000000','out','web','',2,'approved'),(35,'2026-11-30 11:54:05.567922','2026-11-30 11:54:05.567929','2026-11-03 04:07:00.000000','in','web','',3,'approved'),(36,'2026-11-30 11:54:05.568070','2026-11-30 11:54:05.568076','2026-11-03 13:07:00.000000','out','web','',3,'approved'),(37,'2026-11-30 11:54:05.568411','2026-11-30 11:54:05.568418','2026-11-03 04:02:00.000000','in','web','',4,'approved'),(38,'2026-11-30 11:54:05.568567','2026-11-30 11:54:05.568573','2026-11-03 13:02:00.000000','out','web','',4,'approved'),(39,'2026-11-30 11:54:05.568911','2026-11-30 11:54:05.568917','2026-11-03 04:17:00.000000','in','web','',5,'approved'),(40,'2026-11-30 11:54:05.569052','2026-11-30 11:54:05.569058','2026-11-03 13:17:00.000000','out','web','',5,'approved'),(41,'2026-11-30 11:54:05.569373','2026-11-30 11:54:05.569380','2026-11-03 04:13:00.000000','in','web','',6,'approved'),(42,'2026-11-30 11:54:05.569522','2026-11-30 11:54:05.569529','2026-11-03 13:13:00.000000','out','web','',6,'approved'),(43,'2026-11-30 11:54:05.569844','2026-11-30 11:54:05.569850','2026-11-03 04:01:00.000000','in','web','',7,'approved'),(44,'2026-11-30 11:54:05.569992','2026-11-30 11:54:05.569998','2026-11-03 13:01:00.000000','out','web','',7,'approved'),(45,'2026-11-30 11:54:05.570303','2026-11-30 11:54:05.570309','2026-11-03 04:18:00.000000','in','web','',8,'approved'),(46,'2026-11-30 11:54:05.570441','2026-11-30 11:54:05.570446','2026-11-03 13:18:00.000000','out','web','',8,'approved'),(47,'2026-11-30 11:54:05.570763','2026-11-30 11:54:05.570770','2026-11-03 04:03:00.000000','in','web','',9,'approved'),(48,'2026-11-30 11:54:05.570919','2026-11-30 11:54:05.570925','2026-11-03 13:03:00.000000','out','web','',9,'approved'),(49,'2026-11-30 11:54:05.571236','2026-11-30 11:54:05.571242','2026-11-03 04:07:00.000000','in','web','',10,'approved'),(50,'2026-11-30 11:54:05.571374','2026-11-30 11:54:05.571380','2026-11-03 13:07:00.000000','out','web','',10,'approved'),(51,'2026-11-30 11:54:05.571686','2026-11-30 11:54:05.571692','2026-11-03 04:18:00.000000','in','web','',11,'approved'),(52,'2026-11-30 11:54:05.571846','2026-11-30 11:54:05.571853','2026-11-03 13:18:00.000000','out','web','',11,'approved'),(53,'2026-11-30 11:54:05.572175','2026-11-30 11:54:05.572182','2026-11-03 04:01:00.000000','in','web','',12,'approved'),(54,'2026-11-30 11:54:05.572315','2026-11-30 11:54:05.572321','2026-11-03 13:01:00.000000','out','web','',12,'approved'),(55,'2026-11-30 11:54:05.572626','2026-11-30 11:54:05.572632','2026-11-03 04:18:00.000000','in','web','',13,'approved'),(56,'2026-11-30 11:54:05.572761','2026-11-30 11:54:05.572766','2026-11-03 13:18:00.000000','out','web','',13,'approved'),(57,'2026-11-30 11:54:05.573088','2026-11-30 11:54:05.573094','2026-11-03 04:18:00.000000','in','web','',14,'approved'),(58,'2026-11-30 11:54:05.573240','2026-11-30 11:54:05.573246','2026-11-03 13:18:00.000000','out','web','',14,'approved'),(59,'2026-11-30 11:54:05.573563','2026-11-30 11:54:05.573569','2026-11-03 04:12:00.000000','in','web','',16,'approved'),(60,'2026-11-30 11:54:05.573706','2026-11-30 11:54:05.573712','2026-11-03 13:12:00.000000','out','web','',16,'approved'),(61,'2026-11-30 11:54:05.574046','2026-11-30 11:54:05.574052','2026-11-04 04:01:00.000000','in','web','',1,'approved'),(62,'2026-11-30 11:54:05.574194','2026-11-30 11:54:05.574200','2026-11-04 13:01:00.000000','out','web','',1,'approved'),(63,'2026-11-30 11:54:05.574522','2026-11-30 11:54:05.574528','2026-11-04 04:07:00.000000','in','web','',2,'approved'),(64,'2026-11-30 11:54:05.574669','2026-11-30 11:54:05.574681','2026-11-04 13:07:00.000000','out','web','',2,'approved'),(65,'2026-11-30 11:54:05.575006','2026-11-30 11:54:05.575021','2026-11-04 04:01:00.000000','in','web','',3,'approved'),(66,'2026-11-30 11:54:05.575156','2026-11-30 11:54:05.575162','2026-11-04 13:01:00.000000','out','web','',3,'approved'),(67,'2026-11-30 11:54:05.575474','2026-11-30 11:54:05.575480','2026-11-04 04:17:00.000000','in','web','',4,'approved'),(68,'2026-11-30 11:54:05.575612','2026-11-30 11:54:05.575617','2026-11-04 13:17:00.000000','out','web','',4,'approved'),(69,'2026-11-30 11:54:05.575934','2026-11-30 11:54:05.575940','2026-11-04 04:04:00.000000','in','web','',5,'approved'),(70,'2026-11-30 11:54:05.576082','2026-11-30 11:54:05.576088','2026-11-04 13:04:00.000000','out','web','',5,'approved'),(71,'2026-11-30 11:54:05.577032','2026-11-30 11:54:05.577039','2026-11-04 04:09:00.000000','in','web','',6,'approved'),(72,'2026-11-30 11:54:05.577255','2026-11-30 11:54:05.577261','2026-11-04 13:09:00.000000','out','web','',6,'approved'),(73,'2026-11-30 11:54:05.577627','2026-11-30 11:54:05.577634','2026-11-04 04:13:00.000000','in','web','',7,'approved'),(74,'2026-11-30 11:54:05.577785','2026-11-30 11:54:05.577791','2026-11-04 13:13:00.000000','out','web','',7,'approved'),(75,'2026-11-30 11:54:05.578291','2026-11-30 11:54:05.578311','2026-11-04 04:04:00.000000','in','web','',8,'approved'),(76,'2026-11-30 11:54:05.578538','2026-11-30 11:54:05.578546','2026-11-04 13:04:00.000000','out','web','',8,'approved'),(77,'2026-11-30 11:54:05.578968','2026-11-30 11:54:05.578977','2026-11-04 04:17:00.000000','in','web','',9,'approved'),(78,'2026-11-30 11:54:05.579143','2026-11-30 11:54:05.579149','2026-11-04 13:17:00.000000','out','web','',9,'approved'),(79,'2026-11-30 11:54:05.579489','2026-11-30 11:54:05.579496','2026-11-04 04:03:00.000000','in','web','',10,'approved'),(80,'2026-11-30 11:54:05.579634','2026-11-30 11:54:05.579640','2026-11-04 13:03:00.000000','out','web','',10,'approved'),(81,'2026-11-30 11:54:05.579978','2026-11-30 11:54:05.579984','2026-11-04 04:18:00.000000','in','web','',11,'approved'),(82,'2026-11-30 11:54:05.580120','2026-11-30 11:54:05.580126','2026-11-04 13:18:00.000000','out','web','',11,'approved'),(83,'2026-11-30 11:54:05.580550','2026-11-30 11:54:05.580557','2026-11-04 04:09:00.000000','in','web','',12,'approved'),(84,'2026-11-30 11:54:05.580713','2026-11-30 11:54:05.580719','2026-11-04 13:09:00.000000','out','web','',12,'approved'),(85,'2026-11-30 11:54:05.581049','2026-11-30 11:54:05.581055','2026-11-04 04:17:00.000000','in','web','',13,'approved'),(86,'2026-11-30 11:54:05.581196','2026-11-30 11:54:05.581202','2026-11-04 13:17:00.000000','out','web','',13,'approved'),(87,'2026-11-30 11:54:05.581536','2026-11-30 11:54:05.581543','2026-11-04 04:05:00.000000','in','web','',14,'approved'),(88,'2026-11-30 11:54:05.581682','2026-11-30 11:54:05.581688','2026-11-04 13:05:00.000000','out','web','',14,'approved'),(89,'2026-11-30 11:54:05.582016','2026-11-30 11:54:05.582022','2026-11-04 04:03:00.000000','in','web','',16,'approved'),(90,'2026-11-30 11:54:05.582154','2026-11-30 11:54:05.582160','2026-11-04 13:03:00.000000','out','web','',16,'approved'),(91,'2026-11-30 11:54:05.582493','2026-11-30 11:54:05.582499','2026-11-05 04:18:00.000000','in','web','',1,'approved'),(92,'2026-11-30 11:54:05.582640','2026-11-30 11:54:05.582646','2026-11-05 13:18:00.000000','out','web','',1,'approved'),(93,'2026-11-30 11:54:05.582957','2026-11-30 11:54:05.582963','2026-11-05 04:18:00.000000','in','web','',2,'approved'),(94,'2026-11-30 11:54:05.583094','2026-11-30 11:54:05.583099','2026-11-05 13:18:00.000000','out','web','',2,'approved'),(95,'2026-11-30 11:54:05.583403','2026-11-30 11:54:05.583410','2026-11-05 04:06:00.000000','in','web','',3,'approved'),(96,'2026-11-30 11:54:05.583551','2026-11-30 11:54:05.583557','2026-11-05 13:06:00.000000','out','web','',3,'approved'),(97,'2026-11-30 11:54:05.583881','2026-11-30 11:54:05.583887','2026-11-05 04:11:00.000000','in','web','',4,'approved'),(98,'2026-11-30 11:54:05.584022','2026-11-30 11:54:05.584028','2026-11-05 13:11:00.000000','out','web','',4,'approved'),(99,'2026-11-30 11:54:05.584357','2026-11-30 11:54:05.584363','2026-11-05 04:03:00.000000','in','web','',5,'approved'),(100,'2026-11-30 11:54:05.584499','2026-11-30 11:54:05.584505','2026-11-05 13:03:00.000000','out','web','',5,'approved'),(101,'2026-11-30 11:54:05.584821','2026-11-30 11:54:05.584828','2026-11-05 04:17:00.000000','in','web','',6,'approved'),(102,'2026-11-30 11:54:05.584969','2026-11-30 11:54:05.584975','2026-11-05 13:17:00.000000','out','web','',6,'approved'),(103,'2026-11-30 11:54:05.585287','2026-11-30 11:54:05.585293','2026-11-05 04:02:00.000000','in','web','',7,'approved'),(104,'2026-11-30 11:54:05.585426','2026-11-30 11:54:05.585432','2026-11-05 13:02:00.000000','out','web','',7,'approved'),(105,'2026-11-30 11:54:05.585743','2026-11-30 11:54:05.585749','2026-11-05 04:18:00.000000','in','web','',8,'approved'),(106,'2026-11-30 11:54:05.585881','2026-11-30 11:54:05.585886','2026-11-05 13:18:00.000000','out','web','',8,'approved'),(107,'2026-11-30 11:54:05.586202','2026-11-30 11:54:05.586209','2026-11-05 04:01:00.000000','in','web','',9,'approved'),(108,'2026-11-30 11:54:05.586350','2026-11-30 11:54:05.586357','2026-11-05 13:01:00.000000','out','web','',9,'approved'),(109,'2026-11-30 11:54:05.586716','2026-11-30 11:54:05.586722','2026-11-05 04:06:00.000000','in','web','',10,'approved'),(110,'2026-11-30 11:54:05.586901','2026-11-30 11:54:05.586908','2026-11-05 13:06:00.000000','out','web','',10,'approved'),(111,'2026-11-30 11:54:05.587260','2026-11-30 11:54:05.587266','2026-11-05 04:15:00.000000','in','web','',11,'approved'),(112,'2026-11-30 11:54:05.587410','2026-11-30 11:54:05.587416','2026-11-05 13:15:00.000000','out','web','',11,'approved'),(113,'2026-11-30 11:54:05.587741','2026-11-30 11:54:05.587748','2026-11-05 04:17:00.000000','in','web','',12,'approved'),(114,'2026-11-30 11:54:05.587943','2026-11-30 11:54:05.587949','2026-11-05 13:17:00.000000','out','web','',12,'approved'),(115,'2026-11-30 11:54:05.588313','2026-11-30 11:54:05.588319','2026-11-05 04:13:00.000000','in','web','',13,'approved'),(116,'2026-11-30 11:54:05.588467','2026-11-30 11:54:05.588473','2026-11-05 13:13:00.000000','out','web','',13,'approved'),(117,'2026-11-30 11:54:05.588806','2026-11-30 11:54:05.588812','2026-11-05 04:10:00.000000','in','web','',14,'approved'),(118,'2026-11-30 11:54:05.588949','2026-11-30 11:54:05.588955','2026-11-05 13:10:00.000000','out','web','',14,'approved'),(119,'2026-11-30 11:54:05.589273','2026-11-30 11:54:05.589278','2026-11-05 04:14:00.000000','in','web','',16,'approved'),(120,'2026-11-30 11:54:05.589413','2026-11-30 11:54:05.589419','2026-11-05 13:14:00.000000','out','web','',16,'approved'),(121,'2026-11-30 11:54:05.589744','2026-11-30 11:54:05.589750','2026-11-06 04:18:00.000000','in','web','',1,'approved'),(122,'2026-11-30 11:54:05.589916','2026-11-30 11:54:05.589922','2026-11-06 13:18:00.000000','out','web','',1,'approved'),(123,'2026-11-30 11:54:05.590266','2026-11-30 11:54:05.590272','2026-11-06 04:14:00.000000','in','web','',2,'approved'),(124,'2026-11-30 11:54:05.590405','2026-11-30 11:54:05.590411','2026-11-06 13:14:00.000000','out','web','',2,'approved'),(125,'2026-11-30 11:54:05.590773','2026-11-30 11:54:05.590779','2026-11-06 04:11:00.000000','in','web','',3,'approved'),(126,'2026-11-30 11:54:05.591073','2026-11-30 11:54:05.591091','2026-11-06 13:11:00.000000','out','web','',3,'approved'),(127,'2026-11-30 11:54:05.591578','2026-11-30 11:54:05.591585','2026-11-06 04:09:00.000000','in','web','',4,'approved'),(128,'2026-11-30 11:54:05.591749','2026-11-30 11:54:05.591755','2026-11-06 13:09:00.000000','out','web','',4,'approved'),(129,'2026-11-30 11:54:05.592115','2026-11-30 11:54:05.592122','2026-11-06 04:07:00.000000','in','web','',5,'approved'),(130,'2026-11-30 11:54:05.592266','2026-11-30 11:54:05.592272','2026-11-06 13:07:00.000000','out','web','',5,'approved'),(131,'2026-11-30 11:54:05.592601','2026-11-30 11:54:05.592609','2026-11-06 04:05:00.000000','in','web','',6,'approved'),(132,'2026-11-30 11:54:05.592758','2026-11-30 11:54:05.592765','2026-11-06 13:05:00.000000','out','web','',6,'approved'),(133,'2026-11-30 11:54:05.593148','2026-11-30 11:54:05.593156','2026-11-06 04:07:00.000000','in','web','',7,'approved'),(134,'2026-11-30 11:54:05.593308','2026-11-30 11:54:05.593314','2026-11-06 13:07:00.000000','out','web','',7,'approved'),(135,'2026-11-30 11:54:05.593652','2026-11-30 11:54:05.593659','2026-11-06 04:02:00.000000','in','web','',8,'approved'),(136,'2026-11-30 11:54:05.593803','2026-11-30 11:54:05.593809','2026-11-06 13:02:00.000000','out','web','',8,'approved'),(137,'2026-11-30 11:54:05.594197','2026-11-30 11:54:05.594209','2026-11-06 04:18:00.000000','in','web','',9,'approved'),(138,'2026-11-30 11:54:05.594394','2026-11-30 11:54:05.594400','2026-11-06 13:18:00.000000','out','web','',9,'approved'),(139,'2026-11-30 11:54:05.594754','2026-11-30 11:54:05.594761','2026-11-06 04:09:00.000000','in','web','',10,'approved'),(140,'2026-11-30 11:54:05.594899','2026-11-30 11:54:05.594905','2026-11-06 13:09:00.000000','out','web','',10,'approved'),(141,'2026-11-30 11:54:05.595266','2026-11-30 11:54:05.595275','2026-11-06 04:16:00.000000','in','web','',11,'approved'),(142,'2026-11-30 11:54:05.595448','2026-11-30 11:54:05.595455','2026-11-06 13:16:00.000000','out','web','',11,'approved'),(143,'2026-11-30 11:54:05.595816','2026-11-30 11:54:05.595822','2026-11-06 04:15:00.000000','in','web','',12,'approved'),(144,'2026-11-30 11:54:05.595968','2026-11-30 11:54:05.595975','2026-11-06 13:15:00.000000','out','web','',12,'approved'),(145,'2026-11-30 11:54:05.596352','2026-11-30 11:54:05.596362','2026-11-06 04:10:00.000000','in','web','',13,'approved'),(146,'2026-11-30 11:54:05.596606','2026-11-30 11:54:05.596614','2026-11-06 13:10:00.000000','out','web','',13,'approved'),(147,'2026-11-30 11:54:05.597058','2026-11-30 11:54:05.597065','2026-11-06 04:14:00.000000','in','web','',14,'approved'),(148,'2026-11-30 11:54:05.597210','2026-11-30 11:54:05.597216','2026-11-06 13:14:00.000000','out','web','',14,'approved'),(149,'2026-11-30 11:54:05.597542','2026-11-30 11:54:05.597548','2026-11-06 04:09:00.000000','in','web','',16,'approved'),(150,'2026-11-30 11:54:05.597697','2026-11-30 11:54:05.597704','2026-11-06 13:09:00.000000','out','web','',16,'approved'),(151,'2026-11-30 11:54:05.603132','2026-11-30 11:54:05.603138','2026-11-09 04:02:00.000000','in','web','',1,'approved'),(152,'2026-11-30 11:54:05.603291','2026-11-30 11:54:05.603296','2026-11-09 13:02:00.000000','out','web','',1,'approved'),(153,'2026-11-30 11:54:05.603635','2026-11-30 11:54:05.603642','2026-11-09 04:03:00.000000','in','web','',2,'approved'),(154,'2026-11-30 11:54:05.603804','2026-11-30 11:54:05.603811','2026-11-09 13:03:00.000000','out','web','',2,'approved'),(155,'2026-11-30 11:54:05.604158','2026-11-30 11:54:05.604165','2026-11-09 04:16:00.000000','in','web','',3,'approved'),(156,'2026-11-30 11:54:05.604306','2026-11-30 11:54:05.604313','2026-11-09 13:16:00.000000','out','web','',3,'approved'),(157,'2026-11-30 11:54:05.604642','2026-11-30 11:54:05.604648','2026-11-09 04:13:00.000000','in','web','',4,'approved'),(158,'2026-11-30 11:54:05.604788','2026-11-30 11:54:05.604794','2026-11-09 13:13:00.000000','out','web','',4,'approved'),(159,'2026-11-30 11:54:05.605114','2026-11-30 11:54:05.605120','2026-11-09 04:05:00.000000','in','web','',5,'approved'),(160,'2026-11-30 11:54:05.605253','2026-11-30 11:54:05.605259','2026-11-09 13:05:00.000000','out','web','',5,'approved'),(161,'2026-11-30 11:54:05.605574','2026-11-30 11:54:05.605580','2026-11-09 04:10:00.000000','in','web','',6,'approved'),(162,'2026-11-30 11:54:05.605717','2026-11-30 11:54:05.605724','2026-11-09 13:10:00.000000','out','web','',6,'approved'),(163,'2026-11-30 11:54:05.606326','2026-11-30 11:54:05.606334','2026-11-09 04:04:00.000000','in','web','',7,'approved'),(164,'2026-11-30 11:54:05.606553','2026-11-30 11:54:05.606560','2026-11-09 13:04:00.000000','out','web','',7,'approved'),(165,'2026-11-30 11:54:05.606935','2026-11-30 11:54:05.606942','2026-11-09 04:15:00.000000','in','web','',8,'approved'),(166,'2026-11-30 11:54:05.607098','2026-11-30 11:54:05.607104','2026-11-09 13:15:00.000000','out','web','',8,'approved'),(167,'2026-11-30 11:54:05.607456','2026-11-30 11:54:05.607462','2026-11-09 04:13:00.000000','in','web','',9,'approved'),(168,'2026-11-30 11:54:05.607611','2026-11-30 11:54:05.607618','2026-11-09 13:13:00.000000','out','web','',9,'approved'),(169,'2026-11-30 11:54:05.607968','2026-11-30 11:54:05.607974','2026-11-09 04:01:00.000000','in','web','',10,'approved'),(170,'2026-11-30 11:54:05.608113','2026-11-30 11:54:05.608119','2026-11-09 13:01:00.000000','out','web','',10,'approved'),(171,'2026-11-30 11:54:05.608431','2026-11-30 11:54:05.608437','2026-11-09 04:02:00.000000','in','web','',11,'approved'),(172,'2026-11-30 11:54:05.608569','2026-11-30 11:54:05.608574','2026-11-09 13:02:00.000000','out','web','',11,'approved'),(173,'2026-11-30 11:54:05.608896','2026-11-30 11:54:05.608902','2026-11-09 04:17:00.000000','in','web','',12,'approved'),(174,'2026-11-30 11:54:05.609044','2026-11-30 11:54:05.609050','2026-11-09 13:17:00.000000','out','web','',12,'approved'),(175,'2026-11-30 11:54:05.609365','2026-11-30 11:54:05.609371','2026-11-09 04:18:00.000000','in','web','',13,'approved'),(176,'2026-11-30 11:54:05.609508','2026-11-30 11:54:05.609514','2026-11-09 13:18:00.000000','out','web','',13,'approved'),(177,'2026-11-30 11:54:05.609820','2026-11-30 11:54:05.609826','2026-11-09 04:10:00.000000','in','web','',14,'approved'),(178,'2026-11-30 11:54:05.609957','2026-11-30 11:54:05.609963','2026-11-09 13:10:00.000000','out','web','',14,'approved'),(179,'2026-11-30 11:54:05.610285','2026-11-30 11:54:05.610292','2026-11-09 04:10:00.000000','in','web','',15,'approved'),(180,'2026-11-30 11:54:05.610429','2026-11-30 11:54:05.610434','2026-11-09 13:10:00.000000','out','web','',15,'approved'),(181,'2026-11-30 11:54:05.610752','2026-11-30 11:54:05.610758','2026-11-09 04:11:00.000000','in','web','',16,'approved'),(182,'2026-11-30 11:54:05.610895','2026-11-30 11:54:05.610901','2026-11-09 13:11:00.000000','out','web','',16,'approved'),(183,'2026-11-30 11:54:05.611370','2026-11-30 11:54:05.611385','2026-11-10 04:15:00.000000','in','web','',1,'approved'),(184,'2026-11-30 11:54:05.611690','2026-11-30 11:54:05.611700','2026-11-10 13:15:00.000000','out','web','',1,'approved'),(185,'2026-11-30 11:54:05.612269','2026-11-30 11:54:05.612276','2026-11-10 04:18:00.000000','in','web','',2,'approved'),(186,'2026-11-30 11:54:05.612442','2026-11-30 11:54:05.612448','2026-11-10 13:18:00.000000','out','web','',2,'approved'),(187,'2026-11-30 11:54:05.612809','2026-11-30 11:54:05.612817','2026-11-10 04:14:00.000000','in','web','',3,'approved'),(188,'2026-11-30 11:54:05.612969','2026-11-30 11:54:05.612976','2026-11-10 13:14:00.000000','out','web','',3,'approved'),(189,'2026-11-30 11:54:05.613318','2026-11-30 11:54:05.613324','2026-11-10 04:02:00.000000','in','web','',4,'approved'),(190,'2026-11-30 11:54:05.613466','2026-11-30 11:54:05.613472','2026-11-10 13:02:00.000000','out','web','',4,'approved'),(191,'2026-11-30 11:54:05.613797','2026-11-30 11:54:05.613804','2026-11-10 04:02:00.000000','in','web','',5,'approved'),(192,'2026-11-30 11:54:05.613949','2026-11-30 11:54:05.613955','2026-11-10 13:02:00.000000','out','web','',5,'approved'),(193,'2026-11-30 11:54:05.614275','2026-11-30 11:54:05.614281','2026-11-10 04:08:00.000000','in','web','',6,'approved'),(194,'2026-11-30 11:54:05.614597','2026-11-30 11:54:05.614616','2026-11-10 13:08:00.000000','out','web','',6,'approved'),(195,'2026-11-30 11:54:05.615136','2026-11-30 11:54:05.615143','2026-11-10 04:15:00.000000','in','web','',7,'approved'),(196,'2026-11-30 11:54:05.615306','2026-11-30 11:54:05.615314','2026-11-10 13:15:00.000000','out','web','',7,'approved'),(197,'2026-11-30 11:54:05.615806','2026-11-30 11:54:05.615814','2026-11-10 04:02:00.000000','in','web','',8,'approved'),(198,'2026-11-30 11:54:05.615973','2026-11-30 11:54:05.615980','2026-11-10 13:02:00.000000','out','web','',8,'approved'),(199,'2026-11-30 11:54:05.616333','2026-11-30 11:54:05.616339','2026-11-10 04:01:00.000000','in','web','',9,'approved'),(200,'2026-11-30 11:54:05.616515','2026-11-30 11:54:05.616523','2026-11-10 13:01:00.000000','out','web','',9,'approved'),(201,'2026-11-30 11:54:05.616985','2026-11-30 11:54:05.616993','2026-11-10 04:09:00.000000','in','web','',10,'approved'),(202,'2026-11-30 11:54:05.617157','2026-11-30 11:54:05.617163','2026-11-10 13:09:00.000000','out','web','',10,'approved'),(203,'2026-11-30 11:54:05.617488','2026-11-30 11:54:05.617494','2026-11-10 04:18:00.000000','in','web','',11,'approved'),(204,'2026-11-30 11:54:05.617631','2026-11-30 11:54:05.617636','2026-11-10 13:18:00.000000','out','web','',11,'approved'),(205,'2026-11-30 11:54:05.617967','2026-11-30 11:54:05.617975','2026-11-10 04:14:00.000000','in','web','',12,'approved'),(206,'2026-11-30 11:54:05.618119','2026-11-30 11:54:05.618125','2026-11-10 13:14:00.000000','out','web','',12,'approved'),(207,'2026-11-30 11:54:05.618439','2026-11-30 11:54:05.618445','2026-11-10 04:09:00.000000','in','web','',13,'approved'),(208,'2026-11-30 11:54:05.618577','2026-11-30 11:54:05.618583','2026-11-10 13:09:00.000000','out','web','',13,'approved'),(209,'2026-11-30 11:54:05.618940','2026-11-30 11:54:05.618946','2026-11-10 04:12:00.000000','in','web','',14,'approved'),(210,'2026-11-30 11:54:05.619086','2026-11-30 11:54:05.619092','2026-11-10 13:12:00.000000','out','web','',14,'approved'),(211,'2026-11-30 11:54:05.619405','2026-11-30 11:54:05.619411','2026-11-10 04:11:00.000000','in','web','',15,'approved'),(212,'2026-11-30 11:54:05.619545','2026-11-30 11:54:05.619551','2026-11-10 13:11:00.000000','out','web','',15,'approved'),(213,'2026-11-30 11:54:05.619868','2026-11-30 11:54:05.619874','2026-11-10 04:00:00.000000','in','web','',16,'approved'),(214,'2026-11-30 11:54:05.620009','2026-11-30 11:54:05.620015','2026-11-10 13:00:00.000000','out','web','',16,'approved'),(215,'2026-11-30 11:54:05.623365','2026-11-30 11:54:05.623373','2026-11-12 04:14:00.000000','in','web','',1,'approved'),(216,'2026-11-30 11:54:05.623528','2026-11-30 11:54:05.623534','2026-11-12 13:14:00.000000','out','web','',1,'approved'),(217,'2026-11-30 11:54:05.623879','2026-11-30 11:54:05.623885','2026-11-12 04:11:00.000000','in','web','',2,'approved'),(218,'2026-11-30 11:54:05.624025','2026-11-30 11:54:05.624031','2026-11-12 13:11:00.000000','out','web','',2,'approved'),(219,'2026-11-30 11:54:05.624372','2026-11-30 11:54:05.624378','2026-11-12 04:05:00.000000','in','web','',3,'approved'),(220,'2026-11-30 11:54:05.624519','2026-11-30 11:54:05.624525','2026-11-12 13:05:00.000000','out','web','',3,'approved'),(221,'2026-11-30 11:54:05.624845','2026-11-30 11:54:05.624851','2026-11-12 04:03:00.000000','in','web','',4,'approved'),(222,'2026-11-30 11:54:05.624984','2026-11-30 11:54:05.624990','2026-11-12 13:03:00.000000','out','web','',4,'approved'),(223,'2026-11-30 11:54:05.625359','2026-11-30 11:54:05.625365','2026-11-12 04:15:00.000000','in','web','',5,'approved'),(224,'2026-11-30 11:54:05.625505','2026-11-30 11:54:05.625511','2026-11-12 13:15:00.000000','out','web','',5,'approved'),(225,'2026-11-30 11:54:05.625824','2026-11-30 11:54:05.625831','2026-11-12 04:01:00.000000','in','web','',6,'approved'),(226,'2026-11-30 11:54:05.625972','2026-11-30 11:54:05.625978','2026-11-12 13:01:00.000000','out','web','',6,'approved'),(227,'2026-11-30 11:54:05.626329','2026-11-30 11:54:05.626335','2026-11-12 04:06:00.000000','in','web','',7,'approved'),(228,'2026-11-30 11:54:05.626533','2026-11-30 11:54:05.626541','2026-11-12 13:06:00.000000','out','web','',7,'approved'),(229,'2026-11-30 11:54:05.627507','2026-11-30 11:54:05.627513','2026-11-12 04:09:00.000000','in','web','',8,'approved'),(230,'2026-11-30 11:54:05.627652','2026-11-30 11:54:05.627658','2026-11-12 13:09:00.000000','out','web','',8,'approved'),(231,'2026-11-30 11:54:05.627997','2026-11-30 11:54:05.628004','2026-11-12 04:04:00.000000','in','web','',9,'approved'),(232,'2026-11-30 11:54:05.628146','2026-11-30 11:54:05.628152','2026-11-12 13:04:00.000000','out','web','',9,'approved'),(233,'2026-11-30 11:54:05.628486','2026-11-30 11:54:05.628492','2026-11-12 04:07:00.000000','in','web','',10,'approved'),(234,'2026-11-30 11:54:05.628630','2026-11-30 11:54:05.628636','2026-11-12 13:07:00.000000','out','web','',10,'approved'),(235,'2026-11-30 11:54:05.628947','2026-11-30 11:54:05.628953','2026-11-12 04:12:00.000000','in','web','',11,'approved'),(236,'2026-11-30 11:54:05.629093','2026-11-30 11:54:05.629098','2026-11-12 13:12:00.000000','out','web','',11,'approved'),(237,'2026-11-30 11:54:05.629423','2026-11-30 11:54:05.629429','2026-11-12 04:12:00.000000','in','web','',12,'approved'),(238,'2026-11-30 11:54:05.629567','2026-11-30 11:54:05.629573','2026-11-12 13:12:00.000000','out','web','',12,'approved'),(239,'2026-11-30 11:54:05.629880','2026-11-30 11:54:05.629886','2026-11-12 04:15:00.000000','in','web','',13,'approved'),(240,'2026-11-30 11:54:05.630016','2026-11-30 11:54:05.630022','2026-11-12 13:15:00.000000','out','web','',13,'approved'),(241,'2026-11-30 11:54:05.630336','2026-11-30 11:54:05.630342','2026-11-12 04:02:00.000000','in','web','',14,'approved'),(242,'2026-11-30 11:54:05.630478','2026-11-30 11:54:05.630491','2026-11-12 13:02:00.000000','out','web','',14,'approved'),(243,'2026-11-30 11:54:05.630799','2026-11-30 11:54:05.630805','2026-11-12 04:05:00.000000','in','web','',15,'approved'),(244,'2026-11-30 11:54:05.630936','2026-11-30 11:54:05.630942','2026-11-12 13:05:00.000000','out','web','',15,'approved'),(245,'2026-11-30 11:54:05.631245','2026-11-30 11:54:05.631251','2026-11-12 04:14:00.000000','in','web','',16,'approved'),(246,'2026-11-30 11:54:05.631379','2026-11-30 11:54:05.631385','2026-11-12 13:14:00.000000','out','web','',16,'approved'),(247,'2026-11-30 11:54:05.632067','2026-11-30 11:54:05.632074','2026-11-13 04:12:00.000000','in','web','',1,'approved'),(248,'2026-11-30 11:54:05.632244','2026-11-30 11:54:05.632250','2026-11-13 13:12:00.000000','out','web','',1,'approved'),(249,'2026-11-30 11:54:05.632732','2026-11-30 11:54:05.632738','2026-11-13 04:17:00.000000','in','web','',2,'approved'),(250,'2026-11-30 11:54:05.632933','2026-11-30 11:54:05.632939','2026-11-13 13:17:00.000000','out','web','',2,'approved'),(251,'2026-11-30 11:54:05.633307','2026-11-30 11:54:05.633313','2026-11-13 04:08:00.000000','in','web','',3,'approved'),(252,'2026-11-30 11:54:05.633472','2026-11-30 11:54:05.633478','2026-11-13 13:08:00.000000','out','web','',3,'approved'),(253,'2026-11-30 11:54:05.634019','2026-11-30 11:54:05.634025','2026-11-13 04:04:00.000000','in','web','',4,'approved'),(254,'2026-11-30 11:54:05.634190','2026-11-30 11:54:05.634196','2026-11-13 13:04:00.000000','out','web','',4,'approved'),(255,'2026-11-30 11:54:05.634527','2026-11-30 11:54:05.634533','2026-11-13 04:13:00.000000','in','web','',5,'approved'),(256,'2026-11-30 11:54:05.634697','2026-11-30 11:54:05.634705','2026-11-13 13:13:00.000000','out','web','',5,'approved'),(257,'2026-11-30 11:54:05.635066','2026-11-30 11:54:05.635072','2026-11-13 04:17:00.000000','in','web','',6,'approved'),(258,'2026-11-30 11:54:05.635208','2026-11-30 11:54:05.635214','2026-11-13 13:17:00.000000','out','web','',6,'approved'),(259,'2026-11-30 11:54:05.635524','2026-11-30 11:54:05.635530','2026-11-13 04:08:00.000000','in','web','',7,'approved'),(260,'2026-11-30 11:54:05.635681','2026-11-30 11:54:05.635688','2026-11-13 13:08:00.000000','out','web','',7,'approved'),(261,'2026-11-30 11:54:05.636023','2026-11-30 11:54:05.636029','2026-11-13 04:13:00.000000','in','web','',8,'approved'),(262,'2026-11-30 11:54:05.636163','2026-11-30 11:54:05.636169','2026-11-13 13:13:00.000000','out','web','',8,'approved'),(263,'2026-11-30 11:54:05.636515','2026-11-30 11:54:05.636523','2026-11-13 04:11:00.000000','in','web','',9,'approved'),(264,'2026-11-30 11:54:05.636673','2026-11-30 11:54:05.636678','2026-11-13 13:11:00.000000','out','web','',9,'approved'),(265,'2026-11-30 11:54:05.637047','2026-11-30 11:54:05.637054','2026-11-13 04:12:00.000000','in','web','',10,'approved'),(266,'2026-11-30 11:54:05.637200','2026-11-30 11:54:05.637206','2026-11-13 13:12:00.000000','out','web','',10,'approved'),(267,'2026-11-30 11:54:05.637525','2026-11-30 11:54:05.637531','2026-11-13 04:07:00.000000','in','web','',11,'approved'),(268,'2026-11-30 11:54:05.637664','2026-11-30 11:54:05.637669','2026-11-13 13:07:00.000000','out','web','',11,'approved'),(269,'2026-11-30 11:54:05.637980','2026-11-30 11:54:05.637986','2026-11-13 04:04:00.000000','in','web','',12,'approved'),(270,'2026-11-30 11:54:05.638123','2026-11-30 11:54:05.638130','2026-11-13 13:04:00.000000','out','web','',12,'approved'),(271,'2026-11-30 11:54:05.638441','2026-11-30 11:54:05.638447','2026-11-13 04:02:00.000000','in','web','',13,'approved'),(272,'2026-11-30 11:54:05.638578','2026-11-30 11:54:05.638584','2026-11-13 13:02:00.000000','out','web','',13,'approved'),(273,'2026-11-30 11:54:05.638892','2026-11-30 11:54:05.638898','2026-11-13 04:05:00.000000','in','web','',14,'approved'),(274,'2026-11-30 11:54:05.639038','2026-11-30 11:54:05.639043','2026-11-13 13:05:00.000000','out','web','',14,'approved'),(275,'2026-11-30 11:54:05.639364','2026-11-30 11:54:05.639370','2026-11-13 04:04:00.000000','in','web','',15,'approved'),(276,'2026-11-30 11:54:05.639506','2026-11-30 11:54:05.639512','2026-11-13 13:04:00.000000','out','web','',15,'approved'),(277,'2026-11-30 11:54:05.639825','2026-11-30 11:54:05.639831','2026-11-13 04:07:00.000000','in','web','',16,'approved'),(278,'2026-11-30 11:54:05.640131','2026-11-30 11:54:05.640153','2026-11-13 13:07:00.000000','out','web','',16,'approved'),(279,'2026-11-30 11:54:05.646297','2026-11-30 11:54:05.646309','2026-11-16 04:07:00.000000','in','web','',1,'approved'),(280,'2026-11-30 11:54:05.646500','2026-11-30 11:54:05.646509','2026-11-16 13:07:00.000000','out','web','',1,'approved'),(281,'2026-11-30 11:54:05.646952','2026-11-30 11:54:05.646960','2026-11-16 04:00:00.000000','in','web','',2,'approved'),(282,'2026-11-30 11:54:05.647123','2026-11-30 11:54:05.647131','2026-11-16 13:00:00.000000','out','web','',2,'approved'),(283,'2026-11-30 11:54:05.647583','2026-11-30 11:54:05.647599','2026-11-16 04:15:00.000000','in','web','',3,'approved'),(284,'2026-11-30 11:54:05.647815','2026-11-30 11:54:05.647822','2026-11-16 13:15:00.000000','out','web','',3,'approved'),(285,'2026-11-30 11:54:05.648200','2026-11-30 11:54:05.648206','2026-11-16 04:18:00.000000','in','web','',4,'approved'),(286,'2026-11-30 11:54:05.648351','2026-11-30 11:54:05.648357','2026-11-16 13:18:00.000000','out','web','',4,'approved'),(287,'2026-11-30 11:54:05.648708','2026-11-30 11:54:05.648715','2026-11-16 04:05:00.000000','in','web','',5,'approved'),(288,'2026-11-30 11:54:05.648862','2026-11-30 11:54:05.648868','2026-11-16 13:05:00.000000','out','web','',5,'approved'),(289,'2026-11-30 11:54:05.649189','2026-11-30 11:54:05.649195','2026-11-16 04:08:00.000000','in','web','',6,'approved'),(290,'2026-11-30 11:54:05.649332','2026-11-30 11:54:05.649338','2026-11-16 13:08:00.000000','out','web','',6,'approved'),(291,'2026-11-30 11:54:05.649661','2026-11-30 11:54:05.649666','2026-11-16 04:09:00.000000','in','web','',7,'approved'),(292,'2026-11-30 11:54:05.649804','2026-11-30 11:54:05.649810','2026-11-16 13:09:00.000000','out','web','',7,'approved'),(293,'2026-11-30 11:54:05.650308','2026-11-30 11:54:05.650314','2026-11-16 04:00:00.000000','in','web','',9,'approved'),(294,'2026-11-30 11:54:05.650450','2026-11-30 11:54:05.650456','2026-11-16 13:00:00.000000','out','web','',9,'approved'),(295,'2026-11-30 11:54:05.650801','2026-11-30 11:54:05.650807','2026-11-16 04:04:00.000000','in','web','',10,'approved'),(296,'2026-11-30 11:54:05.650951','2026-11-30 11:54:05.650957','2026-11-16 13:04:00.000000','out','web','',10,'approved'),(297,'2026-11-30 11:54:05.651282','2026-11-30 11:54:05.651287','2026-11-16 04:13:00.000000','in','web','',11,'approved'),(298,'2026-11-30 11:54:05.651422','2026-11-30 11:54:05.651428','2026-11-16 13:13:00.000000','out','web','',11,'approved'),(299,'2026-11-30 11:54:05.651920','2026-11-30 11:54:05.651937','2026-11-16 04:17:00.000000','in','web','',12,'approved'),(300,'2026-11-30 11:54:05.652578','2026-11-30 11:54:05.652586','2026-11-16 13:17:00.000000','out','web','',12,'approved'),(301,'2026-11-30 11:54:05.653066','2026-11-30 11:54:05.653073','2026-11-16 04:11:00.000000','in','web','',13,'approved'),(302,'2026-11-30 11:54:05.653237','2026-11-30 11:54:05.653243','2026-11-16 13:11:00.000000','out','web','',13,'approved'),(303,'2026-11-30 11:54:05.653582','2026-11-30 11:54:05.653588','2026-11-16 04:18:00.000000','in','web','',14,'approved'),(304,'2026-11-30 11:54:05.653727','2026-11-30 11:54:05.653733','2026-11-16 13:18:00.000000','out','web','',14,'approved'),(305,'2026-11-30 11:54:05.654065','2026-11-30 11:54:05.654071','2026-11-16 04:10:00.000000','in','web','',15,'approved'),(306,'2026-11-30 11:54:05.654208','2026-11-30 11:54:05.654214','2026-11-16 13:10:00.000000','out','web','',15,'approved'),(307,'2026-11-30 11:54:05.654529','2026-11-30 11:54:05.654535','2026-11-16 04:04:00.000000','in','web','',16,'approved'),(308,'2026-11-30 11:54:05.654668','2026-11-30 11:54:05.654673','2026-11-16 13:04:00.000000','out','web','',16,'approved'),(309,'2026-11-30 11:54:05.654999','2026-11-30 11:54:05.655007','2026-11-17 04:16:00.000000','in','web','',1,'approved'),(310,'2026-11-30 11:54:05.655152','2026-11-30 11:54:05.655158','2026-11-17 13:16:00.000000','out','web','',1,'approved'),(311,'2026-11-30 11:54:05.655495','2026-11-30 11:54:05.655501','2026-11-17 04:01:00.000000','in','web','',2,'approved'),(312,'2026-11-30 11:54:05.655635','2026-11-30 11:54:05.655640','2026-11-17 13:01:00.000000','out','web','',2,'approved'),(313,'2026-11-30 11:54:05.655967','2026-11-30 11:54:05.655972','2026-11-17 04:14:00.000000','in','web','',3,'approved'),(314,'2026-11-30 11:54:05.656116','2026-11-30 11:54:05.656122','2026-11-17 13:14:00.000000','out','web','',3,'approved'),(315,'2026-11-30 11:54:05.656485','2026-11-30 11:54:05.656493','2026-11-17 04:17:00.000000','in','web','',4,'approved'),(316,'2026-11-30 11:54:05.656657','2026-11-30 11:54:05.656663','2026-11-17 13:17:00.000000','out','web','',4,'approved'),(317,'2026-11-30 11:54:05.657067','2026-11-30 11:54:05.657076','2026-11-17 04:12:00.000000','in','web','',5,'approved'),(318,'2026-11-30 11:54:05.657222','2026-11-30 11:54:05.657228','2026-11-17 13:12:00.000000','out','web','',5,'approved'),(319,'2026-11-30 11:54:05.657537','2026-11-30 11:54:05.657543','2026-11-17 04:12:00.000000','in','web','',6,'approved'),(320,'2026-11-30 11:54:05.657676','2026-11-30 11:54:05.657682','2026-11-17 13:12:00.000000','out','web','',6,'approved'),(321,'2026-11-30 11:54:05.658000','2026-11-30 11:54:05.658006','2026-11-17 04:12:00.000000','in','web','',7,'approved'),(322,'2026-11-30 11:54:05.658139','2026-11-30 11:54:05.658144','2026-11-17 13:12:00.000000','out','web','',7,'approved'),(323,'2026-11-30 11:54:05.658629','2026-11-30 11:54:05.658637','2026-11-17 04:12:00.000000','in','web','',8,'approved'),(324,'2026-11-30 11:54:05.658844','2026-11-30 11:54:05.658851','2026-11-17 13:12:00.000000','out','web','',8,'approved'),(325,'2026-11-30 11:54:05.659220','2026-11-30 11:54:05.659226','2026-11-17 04:03:00.000000','in','web','',9,'approved'),(326,'2026-11-30 11:54:05.659367','2026-11-30 11:54:05.659373','2026-11-17 13:03:00.000000','out','web','',9,'approved'),(327,'2026-11-30 11:54:05.659690','2026-11-30 11:54:05.659696','2026-11-17 04:15:00.000000','in','web','',10,'approved'),(328,'2026-11-30 11:54:05.659847','2026-11-30 11:54:05.659853','2026-11-17 13:15:00.000000','out','web','',10,'approved'),(329,'2026-11-30 11:54:05.660184','2026-11-30 11:54:05.660191','2026-11-17 04:12:00.000000','in','web','',11,'approved'),(330,'2026-11-30 11:54:05.660340','2026-11-30 11:54:05.660347','2026-11-17 13:12:00.000000','out','web','',11,'approved'),(331,'2026-11-30 11:54:05.660679','2026-11-30 11:54:05.660685','2026-11-17 04:01:00.000000','in','web','',12,'approved'),(332,'2026-11-30 11:54:05.660820','2026-11-30 11:54:05.660826','2026-11-17 13:01:00.000000','out','web','',12,'approved'),(333,'2026-11-30 11:54:05.661150','2026-11-30 11:54:05.661156','2026-11-17 04:06:00.000000','in','web','',13,'approved'),(334,'2026-11-30 11:54:05.661297','2026-11-30 11:54:05.661303','2026-11-17 13:06:00.000000','out','web','',13,'approved'),(335,'2026-11-30 11:54:05.661712','2026-11-30 11:54:05.661718','2026-11-17 04:02:00.000000','in','web','',14,'approved'),(336,'2026-11-30 11:54:05.661874','2026-11-30 11:54:05.661880','2026-11-17 13:02:00.000000','out','web','',14,'approved'),(337,'2026-11-30 11:54:05.662200','2026-11-30 11:54:05.662206','2026-11-17 04:06:00.000000','in','web','',15,'approved'),(338,'2026-11-30 11:54:05.662339','2026-11-30 11:54:05.662345','2026-11-17 13:06:00.000000','out','web','',15,'approved'),(339,'2026-11-30 11:54:05.662719','2026-11-30 11:54:05.662725','2026-11-17 04:14:00.000000','in','web','',16,'approved'),(340,'2026-11-30 11:54:05.662862','2026-11-30 11:54:05.662868','2026-11-17 13:14:00.000000','out','web','',16,'approved'),(341,'2026-11-30 11:54:05.663177','2026-11-30 11:54:05.663183','2026-11-18 04:05:00.000000','in','web','',1,'approved'),(342,'2026-11-30 11:54:05.663545','2026-11-30 11:54:05.663551','2026-11-18 13:05:00.000000','out','web','',1,'approved'),(343,'2026-11-30 11:54:05.664041','2026-11-30 11:54:05.664059','2026-11-18 04:03:00.000000','in','web','',2,'approved'),(344,'2026-11-30 11:54:05.664300','2026-11-30 11:54:05.664310','2026-11-18 13:03:00.000000','out','web','',2,'approved'),(345,'2026-11-30 11:54:05.664731','2026-11-30 11:54:05.664737','2026-11-18 04:10:00.000000','in','web','',3,'approved'),(346,'2026-11-30 11:54:05.664888','2026-11-30 11:54:05.664895','2026-11-18 13:10:00.000000','out','web','',3,'approved'),(347,'2026-11-30 11:54:05.665271','2026-11-30 11:54:05.665277','2026-11-18 04:01:00.000000','in','web','',4,'approved'),(348,'2026-11-30 11:54:05.665420','2026-11-30 11:54:05.665426','2026-11-18 13:01:00.000000','out','web','',4,'approved'),(349,'2026-11-30 11:54:05.665760','2026-11-30 11:54:05.665766','2026-11-18 04:03:00.000000','in','web','',5,'approved'),(350,'2026-11-30 11:54:05.665904','2026-11-30 11:54:05.665911','2026-11-18 13:03:00.000000','out','web','',5,'approved'),(351,'2026-11-30 11:54:05.666239','2026-11-30 11:54:05.666245','2026-11-18 04:00:00.000000','in','web','',6,'approved'),(352,'2026-11-30 11:54:05.666381','2026-11-30 11:54:05.666387','2026-11-18 13:00:00.000000','out','web','',6,'approved'),(353,'2026-11-30 11:54:05.666733','2026-11-30 11:54:05.666739','2026-11-18 04:18:00.000000','in','web','',7,'approved'),(354,'2026-11-30 11:54:05.666884','2026-11-30 11:54:05.666900','2026-11-18 13:18:00.000000','out','web','',7,'approved'),(355,'2026-11-30 11:54:05.667394','2026-11-30 11:54:05.667402','2026-11-18 04:04:00.000000','in','web','',8,'approved'),(356,'2026-11-30 11:54:05.667561','2026-11-30 11:54:05.667567','2026-11-18 13:04:00.000000','out','web','',8,'approved'),(357,'2026-11-30 11:54:05.667944','2026-11-30 11:54:05.667950','2026-11-18 04:17:00.000000','in','web','',9,'approved'),(358,'2026-11-30 11:54:05.668093','2026-11-30 11:54:05.668099','2026-11-18 13:17:00.000000','out','web','',9,'approved'),(359,'2026-11-30 11:54:05.668673','2026-11-30 11:54:05.668679','2026-11-18 04:03:00.000000','in','web','',10,'approved'),(360,'2026-11-30 11:54:05.668848','2026-11-30 11:54:05.668853','2026-11-18 13:03:00.000000','out','web','',10,'approved'),(361,'2026-11-30 11:54:05.669198','2026-11-30 11:54:05.669204','2026-11-18 04:11:00.000000','in','web','',11,'approved'),(362,'2026-11-30 11:54:05.669347','2026-11-30 11:54:05.669353','2026-11-18 13:11:00.000000','out','web','',11,'approved'),(363,'2026-11-30 11:54:05.669835','2026-11-30 11:54:05.669840','2026-11-18 04:00:00.000000','in','web','',13,'approved'),(364,'2026-11-30 11:54:05.669978','2026-11-30 11:54:05.669983','2026-11-18 13:00:00.000000','out','web','',13,'approved'),(365,'2026-11-30 11:54:05.670308','2026-11-30 11:54:05.670314','2026-11-18 04:02:00.000000','in','web','',14,'approved'),(366,'2026-11-30 11:54:05.670453','2026-11-30 11:54:05.670459','2026-11-18 13:02:00.000000','out','web','',14,'approved'),(367,'2026-11-30 11:54:05.670769','2026-11-30 11:54:05.670775','2026-11-18 04:06:00.000000','in','web','',15,'approved'),(368,'2026-11-30 11:54:05.670908','2026-11-30 11:54:05.670914','2026-11-18 13:06:00.000000','out','web','',15,'approved'),(369,'2026-11-30 11:54:05.671223','2026-11-30 11:54:05.671229','2026-11-18 04:12:00.000000','in','web','',16,'approved'),(370,'2026-11-30 11:54:05.671369','2026-11-30 11:54:05.671375','2026-11-18 13:12:00.000000','out','web','',16,'approved'),(371,'2026-11-30 11:54:05.671690','2026-11-30 11:54:05.671696','2026-11-19 04:04:00.000000','in','web','',1,'approved'),(372,'2026-11-30 11:54:05.671838','2026-11-30 11:54:05.671843','2026-11-19 13:04:00.000000','out','web','',1,'approved'),(373,'2026-11-30 11:54:05.672164','2026-11-30 11:54:05.672170','2026-11-19 04:08:00.000000','in','web','',2,'approved'),(374,'2026-11-30 11:54:05.672302','2026-11-30 11:54:05.672308','2026-11-19 13:08:00.000000','out','web','',2,'approved'),(375,'2026-11-30 11:54:05.672611','2026-11-30 11:54:05.672617','2026-11-19 04:11:00.000000','in','web','',3,'approved'),(376,'2026-11-30 11:54:05.672757','2026-11-30 11:54:05.672763','2026-11-19 13:11:00.000000','out','web','',3,'approved'),(377,'2026-11-30 11:54:05.673076','2026-11-30 11:54:05.673081','2026-11-19 04:11:00.000000','in','web','',4,'approved'),(378,'2026-11-30 11:54:05.673218','2026-11-30 11:54:05.673224','2026-11-19 13:11:00.000000','out','web','',4,'approved'),(379,'2026-11-30 11:54:05.673545','2026-11-30 11:54:05.673551','2026-11-19 04:15:00.000000','in','web','',5,'approved'),(380,'2026-11-30 11:54:05.673691','2026-11-30 11:54:05.673697','2026-11-19 13:15:00.000000','out','web','',5,'approved'),(381,'2026-11-30 11:54:05.674005','2026-11-30 11:54:05.674011','2026-11-19 04:03:00.000000','in','web','',6,'approved'),(382,'2026-11-30 11:54:05.674145','2026-11-30 11:54:05.674150','2026-11-19 13:03:00.000000','out','web','',6,'approved'),(383,'2026-11-30 11:54:05.674458','2026-11-30 11:54:05.674464','2026-11-19 04:03:00.000000','in','web','',7,'approved'),(384,'2026-11-30 11:54:05.674604','2026-11-30 11:54:05.674610','2026-11-19 13:03:00.000000','out','web','',7,'approved'),(385,'2026-11-30 11:54:05.674935','2026-11-30 11:54:05.674941','2026-11-19 04:15:00.000000','in','web','',8,'approved'),(386,'2026-11-30 11:54:05.675073','2026-11-30 11:54:05.675079','2026-11-19 13:15:00.000000','out','web','',8,'approved'),(387,'2026-11-30 11:54:05.675393','2026-11-30 11:54:05.675399','2026-11-19 04:14:00.000000','in','web','',9,'approved'),(388,'2026-11-30 11:54:05.675531','2026-11-30 11:54:05.675537','2026-11-19 13:14:00.000000','out','web','',9,'approved'),(389,'2026-11-30 11:54:05.675877','2026-11-30 11:54:05.675883','2026-11-19 04:15:00.000000','in','web','',10,'approved'),(390,'2026-11-30 11:54:05.676021','2026-11-30 11:54:05.676027','2026-11-19 13:15:00.000000','out','web','',10,'approved'),(391,'2026-11-30 11:54:05.676572','2026-11-30 11:54:05.676580','2026-11-19 04:15:00.000000','in','web','',11,'approved'),(392,'2026-11-30 11:54:05.676859','2026-11-30 11:54:05.676867','2026-11-19 13:15:00.000000','out','web','',11,'approved'),(393,'2026-11-30 11:54:05.677276','2026-11-30 11:54:05.677282','2026-11-19 04:09:00.000000','in','web','',12,'approved'),(394,'2026-11-30 11:54:05.677437','2026-11-30 11:54:05.677444','2026-11-19 13:09:00.000000','out','web','',12,'approved'),(395,'2026-11-30 11:54:05.677766','2026-11-30 11:54:05.677772','2026-11-19 04:02:00.000000','in','web','',13,'approved'),(396,'2026-11-30 11:54:05.677908','2026-11-30 11:54:05.677914','2026-11-19 13:02:00.000000','out','web','',13,'approved'),(397,'2026-11-30 11:54:05.678240','2026-11-30 11:54:05.678246','2026-11-19 04:04:00.000000','in','web','',14,'approved'),(398,'2026-11-30 11:54:05.678387','2026-11-30 11:54:05.678393','2026-11-19 13:04:00.000000','out','web','',14,'approved'),(399,'2026-11-30 11:54:05.678712','2026-11-30 11:54:05.678718','2026-11-19 04:03:00.000000','in','web','',15,'approved'),(400,'2026-11-30 11:54:05.678851','2026-11-30 11:54:05.678857','2026-11-19 13:03:00.000000','out','web','',15,'approved'),(401,'2026-11-30 11:54:05.679164','2026-11-30 11:54:05.679170','2026-11-19 04:10:00.000000','in','web','',16,'approved'),(402,'2026-11-30 11:54:05.679301','2026-11-30 11:54:05.679307','2026-11-19 13:10:00.000000','out','web','',16,'approved'),(403,'2026-11-30 11:54:05.679640','2026-11-30 11:54:05.679646','2026-11-20 04:08:00.000000','in','web','',1,'approved'),(404,'2026-11-30 11:54:05.679796','2026-11-30 11:54:05.679802','2026-11-20 13:08:00.000000','out','web','',1,'approved'),(405,'2026-11-30 11:54:05.680119','2026-11-30 11:54:05.680125','2026-11-20 04:15:00.000000','in','web','',2,'approved'),(406,'2026-11-30 11:54:05.680257','2026-11-30 11:54:05.680263','2026-11-20 13:15:00.000000','out','web','',2,'approved'),(407,'2026-11-30 11:54:05.680740','2026-11-30 11:54:05.680760','2026-11-20 04:05:00.000000','in','web','',3,'approved'),(408,'2026-11-30 11:54:05.681002','2026-11-30 11:54:05.681010','2026-11-20 13:05:00.000000','out','web','',3,'approved'),(409,'2026-11-30 11:54:05.681425','2026-11-30 11:54:05.681431','2026-11-20 04:16:00.000000','in','web','',4,'approved'),(410,'2026-11-30 11:54:05.681586','2026-11-30 11:54:05.681592','2026-11-20 13:16:00.000000','out','web','',4,'approved'),(411,'2026-11-30 11:54:05.681936','2026-11-30 11:54:05.681942','2026-11-20 04:00:00.000000','in','web','',5,'approved'),(412,'2026-11-30 11:54:05.682081','2026-11-30 11:54:05.682087','2026-11-20 13:00:00.000000','out','web','',5,'approved'),(413,'2026-11-30 11:54:05.682424','2026-11-30 11:54:05.682430','2026-11-20 04:06:00.000000','in','web','',6,'approved'),(414,'2026-11-30 11:54:05.682612','2026-11-30 11:54:05.682619','2026-11-20 13:06:00.000000','out','web','',6,'approved'),(415,'2026-11-30 11:54:05.683166','2026-11-30 11:54:05.683172','2026-11-20 04:16:00.000000','in','web','',7,'approved'),(416,'2026-11-30 11:54:05.683339','2026-11-30 11:54:05.683345','2026-11-20 13:16:00.000000','out','web','',7,'approved'),(417,'2026-11-30 11:54:05.683699','2026-11-30 11:54:05.683707','2026-11-20 04:11:00.000000','in','web','',8,'approved'),(418,'2026-11-30 11:54:05.683986','2026-11-30 11:54:05.683993','2026-11-20 13:11:00.000000','out','web','',8,'approved'),(419,'2026-11-30 11:54:05.684411','2026-11-30 11:54:05.684417','2026-11-20 04:04:00.000000','in','web','',9,'approved'),(420,'2026-11-30 11:54:05.684563','2026-11-30 11:54:05.684569','2026-11-20 13:04:00.000000','out','web','',9,'approved'),(421,'2026-11-30 11:54:05.684900','2026-11-30 11:54:05.684906','2026-11-20 04:17:00.000000','in','web','',10,'approved'),(422,'2026-11-30 11:54:05.685043','2026-11-30 11:54:05.685049','2026-11-20 13:17:00.000000','out','web','',10,'approved'),(423,'2026-11-30 11:54:05.685559','2026-11-30 11:54:05.685565','2026-11-20 04:00:00.000000','in','web','',12,'approved'),(424,'2026-11-30 11:54:05.685709','2026-11-30 11:54:05.685715','2026-11-20 13:00:00.000000','out','web','',12,'approved'),(425,'2026-11-30 11:54:05.686030','2026-11-30 11:54:05.686036','2026-11-20 04:16:00.000000','in','web','',13,'approved'),(426,'2026-11-30 11:54:05.686171','2026-11-30 11:54:05.686177','2026-11-20 13:16:00.000000','out','web','',13,'approved'),(427,'2026-11-30 11:54:05.686521','2026-11-30 11:54:05.686527','2026-11-20 04:09:00.000000','in','web','',14,'approved'),(428,'2026-11-30 11:54:05.686666','2026-11-30 11:54:05.686672','2026-11-20 13:09:00.000000','out','web','',14,'approved'),(429,'2026-11-30 11:54:05.687000','2026-11-30 11:54:05.687007','2026-11-20 04:02:00.000000','in','web','',15,'approved'),(430,'2026-11-30 11:54:05.687159','2026-11-30 11:54:05.687165','2026-11-20 13:02:00.000000','out','web','',15,'approved'),(431,'2026-11-30 11:54:05.687494','2026-11-30 11:54:05.687500','2026-11-20 04:08:00.000000','in','web','',16,'approved'),(432,'2026-11-30 11:54:05.687638','2026-11-30 11:54:05.687643','2026-11-20 13:08:00.000000','out','web','',16,'approved'),(433,'2026-11-30 11:54:05.693618','2026-11-30 11:54:05.693625','2026-11-23 04:16:00.000000','in','web','',1,'approved'),(434,'2026-11-30 11:54:05.693772','2026-11-30 11:54:05.693778','2026-11-23 13:16:00.000000','out','web','',1,'approved'),(435,'2026-11-30 11:54:05.694121','2026-11-30 11:54:05.694128','2026-11-23 04:11:00.000000','in','web','',2,'approved'),(436,'2026-11-30 11:54:05.694275','2026-11-30 11:54:05.694281','2026-11-23 13:11:00.000000','out','web','',2,'approved'),(437,'2026-11-30 11:54:05.694706','2026-11-30 11:54:05.694713','2026-11-23 04:05:00.000000','in','web','',3,'approved'),(438,'2026-11-30 11:54:05.694855','2026-11-30 11:54:05.694861','2026-11-23 13:05:00.000000','out','web','',3,'approved'),(439,'2026-11-30 11:54:05.695191','2026-11-30 11:54:05.695198','2026-11-23 04:11:00.000000','in','web','',4,'approved'),(440,'2026-11-30 11:54:05.695339','2026-11-30 11:54:05.695345','2026-11-23 13:11:00.000000','out','web','',4,'approved'),(441,'2026-11-30 11:54:05.695662','2026-11-30 11:54:05.695668','2026-11-23 04:07:00.000000','in','web','',5,'approved'),(442,'2026-11-30 11:54:05.695814','2026-11-30 11:54:05.695820','2026-11-23 13:07:00.000000','out','web','',5,'approved'),(443,'2026-11-30 11:54:05.696151','2026-11-30 11:54:05.696157','2026-11-23 04:17:00.000000','in','web','',6,'approved'),(444,'2026-11-30 11:54:05.696299','2026-11-30 11:54:05.696305','2026-11-23 13:17:00.000000','out','web','',6,'approved'),(445,'2026-11-30 11:54:05.696675','2026-11-30 11:54:05.696682','2026-11-23 04:17:00.000000','in','web','',7,'approved'),(446,'2026-11-30 11:54:05.696844','2026-11-30 11:54:05.696852','2026-11-23 13:17:00.000000','out','web','',7,'approved'),(447,'2026-11-30 11:54:05.697223','2026-11-30 11:54:05.697230','2026-11-23 04:16:00.000000','in','web','',8,'approved'),(448,'2026-11-30 11:54:05.697374','2026-11-30 11:54:05.697380','2026-11-23 13:16:00.000000','out','web','',8,'approved'),(449,'2026-11-30 11:54:05.697700','2026-11-30 11:54:05.697706','2026-11-23 04:10:00.000000','in','web','',9,'approved'),(450,'2026-11-30 11:54:05.697839','2026-11-30 11:54:05.697845','2026-11-23 13:10:00.000000','out','web','',9,'approved'),(451,'2026-11-30 11:54:05.698151','2026-11-30 11:54:05.698157','2026-11-23 04:07:00.000000','in','web','',10,'approved'),(452,'2026-11-30 11:54:05.698288','2026-11-30 11:54:05.698294','2026-11-23 13:07:00.000000','out','web','',10,'approved'),(453,'2026-11-30 11:54:05.698618','2026-11-30 11:54:05.698624','2026-11-23 04:06:00.000000','in','web','',11,'approved'),(454,'2026-11-30 11:54:05.698762','2026-11-30 11:54:05.698767','2026-11-23 13:06:00.000000','out','web','',11,'approved'),(455,'2026-11-30 11:54:05.699092','2026-11-30 11:54:05.699100','2026-11-23 04:07:00.000000','in','web','',12,'approved'),(456,'2026-11-30 11:54:05.699242','2026-11-30 11:54:05.699248','2026-11-23 13:07:00.000000','out','web','',12,'approved'),(457,'2026-11-30 11:54:05.699562','2026-11-30 11:54:05.699568','2026-11-23 04:12:00.000000','in','web','',13,'approved'),(458,'2026-11-30 11:54:05.699702','2026-11-30 11:54:05.699708','2026-11-23 13:12:00.000000','out','web','',13,'approved'),(459,'2026-11-30 11:54:05.700033','2026-11-30 11:54:05.700040','2026-11-23 04:07:00.000000','in','web','',14,'approved'),(460,'2026-11-30 11:54:05.700180','2026-11-30 11:54:05.700186','2026-11-23 13:07:00.000000','out','web','',14,'approved'),(461,'2026-11-30 11:54:05.700509','2026-11-30 11:54:05.700515','2026-11-23 04:06:00.000000','in','web','',15,'approved'),(462,'2026-11-30 11:54:05.700649','2026-11-30 11:54:05.700655','2026-11-23 13:06:00.000000','out','web','',15,'approved'),(463,'2026-11-30 11:54:05.700977','2026-11-30 11:54:05.700983','2026-11-23 04:16:00.000000','in','web','',16,'approved'),(464,'2026-11-30 11:54:05.701121','2026-11-30 11:54:05.701127','2026-11-23 13:16:00.000000','out','web','',16,'approved'),(465,'2026-11-30 11:54:05.701454','2026-11-30 11:54:05.701461','2026-11-24 04:15:00.000000','in','web','',1,'approved'),(466,'2026-11-30 11:54:05.701597','2026-11-30 11:54:05.701603','2026-11-24 13:15:00.000000','out','web','',1,'approved'),(467,'2026-11-30 11:54:05.701922','2026-11-30 11:54:05.701928','2026-11-24 04:11:00.000000','in','web','',2,'approved'),(468,'2026-11-30 11:54:05.702063','2026-11-30 11:54:05.702069','2026-11-24 13:11:00.000000','out','web','',2,'approved'),(469,'2026-11-30 11:54:05.702378','2026-11-30 11:54:05.702384','2026-11-24 04:00:00.000000','in','web','',3,'approved'),(470,'2026-11-30 11:54:05.702514','2026-11-30 11:54:05.702520','2026-11-24 13:00:00.000000','out','web','',3,'approved'),(471,'2026-11-30 11:54:05.702832','2026-11-30 11:54:05.702838','2026-11-24 04:00:00.000000','in','web','',4,'approved'),(472,'2026-11-30 11:54:05.702971','2026-11-30 11:54:05.702977','2026-11-24 13:00:00.000000','out','web','',4,'approved'),(473,'2026-11-30 11:54:05.703283','2026-11-30 11:54:05.703289','2026-11-24 04:08:00.000000','in','web','',5,'approved'),(474,'2026-11-30 11:54:05.703420','2026-11-30 11:54:05.703426','2026-11-24 13:08:00.000000','out','web','',5,'approved'),(475,'2026-11-30 11:54:05.703729','2026-11-30 11:54:05.703736','2026-11-24 04:15:00.000000','in','web','',6,'approved'),(476,'2026-11-30 11:54:05.703882','2026-11-30 11:54:05.703888','2026-11-24 13:15:00.000000','out','web','',6,'approved'),(477,'2026-11-30 11:54:05.704205','2026-11-30 11:54:05.704211','2026-11-24 04:08:00.000000','in','web','',7,'approved'),(478,'2026-11-30 11:54:05.704342','2026-11-30 11:54:05.704347','2026-11-24 13:08:00.000000','out','web','',7,'approved'),(479,'2026-11-30 11:54:05.704659','2026-11-30 11:54:05.704665','2026-11-24 04:06:00.000000','in','web','',8,'approved'),(480,'2026-11-30 11:54:05.704797','2026-11-30 11:54:05.704802','2026-11-24 13:06:00.000000','out','web','',8,'approved'),(481,'2026-11-30 11:54:05.705289','2026-11-30 11:54:05.705308','2026-11-24 04:11:00.000000','in','web','',9,'approved'),(482,'2026-11-30 11:54:05.705561','2026-11-30 11:54:05.705569','2026-11-24 13:11:00.000000','out','web','',9,'approved'),(483,'2026-11-30 11:54:05.705980','2026-11-30 11:54:05.705986','2026-11-24 04:14:00.000000','in','web','',10,'approved'),(484,'2026-11-30 11:54:05.706138','2026-11-30 11:54:05.706144','2026-11-24 13:14:00.000000','out','web','',10,'approved'),(485,'2026-11-30 11:54:05.706529','2026-11-30 11:54:05.706538','2026-11-24 04:11:00.000000','in','web','',11,'approved'),(486,'2026-11-30 11:54:05.706703','2026-11-30 11:54:05.706710','2026-11-24 13:11:00.000000','out','web','',11,'approved'),(487,'2026-11-30 11:54:05.707053','2026-11-30 11:54:05.707060','2026-11-24 04:11:00.000000','in','web','',12,'approved'),(488,'2026-11-30 11:54:05.707210','2026-11-30 11:54:05.707217','2026-11-24 13:11:00.000000','out','web','',12,'approved'),(489,'2026-11-30 11:54:05.707555','2026-11-30 11:54:05.707562','2026-11-24 04:02:00.000000','in','web','',13,'approved'),(490,'2026-11-30 11:54:05.707710','2026-11-30 11:54:05.707717','2026-11-24 13:02:00.000000','out','web','',13,'approved'),(491,'2026-11-30 11:54:05.708050','2026-11-30 11:54:05.708056','2026-11-24 04:07:00.000000','in','web','',14,'approved'),(492,'2026-11-30 11:54:05.708190','2026-11-30 11:54:05.708196','2026-11-24 13:07:00.000000','out','web','',14,'approved'),(493,'2026-11-30 11:54:05.708768','2026-11-30 11:54:05.708775','2026-11-24 04:03:00.000000','in','web','',15,'approved'),(494,'2026-11-30 11:54:05.708951','2026-11-30 11:54:05.708957','2026-11-24 13:03:00.000000','out','web','',15,'approved'),(495,'2026-11-30 11:54:05.709298','2026-11-30 11:54:05.709304','2026-11-24 04:07:00.000000','in','web','',16,'approved'),(496,'2026-11-30 11:54:05.709448','2026-11-30 11:54:05.709454','2026-11-24 13:07:00.000000','out','web','',16,'approved'),(497,'2026-11-30 11:54:05.709778','2026-11-30 11:54:05.709785','2026-11-25 04:15:00.000000','in','web','',1,'approved'),(498,'2026-11-30 11:54:05.709931','2026-11-30 11:54:05.709936','2026-11-25 13:15:00.000000','out','web','',1,'approved'),(499,'2026-11-30 11:54:05.710256','2026-11-30 11:54:05.710263','2026-11-25 04:06:00.000000','in','web','',2,'approved'),(500,'2026-11-30 11:54:05.710395','2026-11-30 11:54:05.710402','2026-11-25 13:06:00.000000','out','web','',2,'approved'),(501,'2026-11-30 11:54:05.710718','2026-11-30 11:54:05.710724','2026-11-25 04:10:00.000000','in','web','',3,'approved'),(502,'2026-11-30 11:54:05.710857','2026-11-30 11:54:05.710863','2026-11-25 13:10:00.000000','out','web','',3,'approved'),(503,'2026-11-30 11:54:05.711182','2026-11-30 11:54:05.711188','2026-11-25 04:06:00.000000','in','web','',4,'approved'),(504,'2026-11-30 11:54:05.711325','2026-11-30 11:54:05.711331','2026-11-25 13:06:00.000000','out','web','',4,'approved'),(505,'2026-11-30 11:54:05.711814','2026-11-30 11:54:05.711822','2026-11-25 04:15:00.000000','in','web','',5,'approved'),(506,'2026-11-30 11:54:05.712314','2026-11-30 11:54:05.712330','2026-11-25 13:15:00.000000','out','web','',5,'approved'),(507,'2026-11-30 11:54:05.712852','2026-11-30 11:54:05.712859','2026-11-25 04:00:00.000000','in','web','',6,'approved'),(508,'2026-11-30 11:54:05.713026','2026-11-30 11:54:05.713032','2026-11-25 13:00:00.000000','out','web','',6,'approved'),(509,'2026-11-30 11:54:05.713380','2026-11-30 11:54:05.713386','2026-11-25 04:15:00.000000','in','web','',7,'approved'),(510,'2026-11-30 11:54:05.713525','2026-11-30 11:54:05.713531','2026-11-25 13:15:00.000000','out','web','',7,'approved'),(511,'2026-11-30 11:54:05.713896','2026-11-30 11:54:05.713903','2026-11-25 04:11:00.000000','in','web','',8,'approved'),(512,'2026-11-30 11:54:05.714052','2026-11-30 11:54:05.714058','2026-11-25 13:11:00.000000','out','web','',8,'approved'),(513,'2026-11-30 11:54:05.714376','2026-11-30 11:54:05.714382','2026-11-25 04:02:00.000000','in','web','',9,'approved'),(514,'2026-11-30 11:54:05.714515','2026-11-30 11:54:05.714521','2026-11-25 13:02:00.000000','out','web','',9,'approved'),(515,'2026-11-30 11:54:05.714843','2026-11-30 11:54:05.714850','2026-11-25 04:03:00.000000','in','web','',10,'approved'),(516,'2026-11-30 11:54:05.714991','2026-11-30 11:54:05.714997','2026-11-25 13:03:00.000000','out','web','',10,'approved'),(517,'2026-11-30 11:54:05.715311','2026-11-30 11:54:05.715317','2026-11-25 04:12:00.000000','in','web','',11,'approved'),(518,'2026-11-30 11:54:05.715450','2026-11-30 11:54:05.715455','2026-11-25 13:12:00.000000','out','web','',11,'approved'),(519,'2026-11-30 11:54:05.715797','2026-11-30 11:54:05.715804','2026-11-25 04:06:00.000000','in','web','',12,'approved'),(520,'2026-11-30 11:54:05.715953','2026-11-30 11:54:05.715959','2026-11-25 13:06:00.000000','out','web','',12,'approved'),(521,'2026-11-30 11:54:05.716273','2026-11-30 11:54:05.716279','2026-11-25 04:15:00.000000','in','web','',13,'approved'),(522,'2026-11-30 11:54:05.716419','2026-11-30 11:54:05.716424','2026-11-25 13:15:00.000000','out','web','',13,'approved'),(523,'2026-11-30 11:54:05.716770','2026-11-30 11:54:05.716777','2026-11-25 04:05:00.000000','in','web','',14,'approved'),(524,'2026-11-30 11:54:05.716940','2026-11-30 11:54:05.716948','2026-11-25 13:05:00.000000','out','web','',14,'approved'),(525,'2026-11-30 11:54:05.717333','2026-11-30 11:54:05.717339','2026-11-25 04:13:00.000000','in','web','',15,'approved'),(526,'2026-11-30 11:54:05.717474','2026-11-30 11:54:05.717479','2026-11-25 13:13:00.000000','out','web','',15,'approved'),(527,'2026-11-30 11:54:05.717795','2026-11-30 11:54:05.717801','2026-11-25 04:10:00.000000','in','web','',16,'approved'),(528,'2026-11-30 11:54:05.717933','2026-11-30 11:54:05.717939','2026-11-25 13:10:00.000000','out','web','',16,'approved'),(529,'2026-11-30 11:54:05.718257','2026-11-30 11:54:05.718264','2026-11-26 04:02:00.000000','in','web','',1,'approved'),(530,'2026-11-30 11:54:05.718407','2026-11-30 11:54:05.718413','2026-11-26 13:02:00.000000','out','web','',1,'approved'),(531,'2026-11-30 11:54:05.718723','2026-11-30 11:54:05.718729','2026-11-26 04:12:00.000000','in','web','',2,'approved'),(532,'2026-11-30 11:54:05.718860','2026-11-30 11:54:05.718866','2026-11-26 13:12:00.000000','out','web','',2,'approved'),(533,'2026-11-30 11:54:05.719190','2026-11-30 11:54:05.719196','2026-11-26 04:14:00.000000','in','web','',3,'approved'),(534,'2026-11-30 11:54:05.719333','2026-11-30 11:54:05.719339','2026-11-26 13:14:00.000000','out','web','',3,'approved'),(535,'2026-11-30 11:54:05.719648','2026-11-30 11:54:05.719654','2026-11-26 04:12:00.000000','in','web','',4,'approved'),(536,'2026-11-30 11:54:05.719791','2026-11-30 11:54:05.719796','2026-11-26 13:12:00.000000','out','web','',4,'approved'),(537,'2026-11-30 11:54:05.720112','2026-11-30 11:54:05.720118','2026-11-26 04:02:00.000000','in','web','',5,'approved'),(538,'2026-11-30 11:54:05.720261','2026-11-30 11:54:05.720267','2026-11-26 13:02:00.000000','out','web','',5,'approved'),(539,'2026-11-30 11:54:05.720589','2026-11-30 11:54:05.720595','2026-11-26 04:05:00.000000','in','web','',6,'approved'),(540,'2026-11-30 11:54:05.720730','2026-11-30 11:54:05.720736','2026-11-26 13:05:00.000000','out','web','',6,'approved'),(541,'2026-11-30 11:54:05.721055','2026-11-30 11:54:05.721061','2026-11-26 04:05:00.000000','in','web','',7,'approved'),(542,'2026-11-30 11:54:05.721195','2026-11-30 11:54:05.721201','2026-11-26 13:05:00.000000','out','web','',7,'approved'),(543,'2026-11-30 11:54:05.721507','2026-11-30 11:54:05.721513','2026-11-26 04:04:00.000000','in','web','',8,'approved'),(544,'2026-11-30 11:54:05.721643','2026-11-30 11:54:05.721648','2026-11-26 13:04:00.000000','out','web','',8,'approved'),(545,'2026-11-30 11:54:05.721946','2026-11-30 11:54:05.721952','2026-11-26 04:00:00.000000','in','web','',9,'approved'),(546,'2026-11-30 11:54:05.722091','2026-11-30 11:54:05.722098','2026-11-26 13:00:00.000000','out','web','',9,'approved'),(547,'2026-11-30 11:54:05.722416','2026-11-30 11:54:05.722422','2026-11-26 04:04:00.000000','in','web','',10,'approved'),(548,'2026-11-30 11:54:05.722554','2026-11-30 11:54:05.722560','2026-11-26 13:04:00.000000','out','web','',10,'approved'),(549,'2026-11-30 11:54:05.722867','2026-11-30 11:54:05.722872','2026-11-26 04:18:00.000000','in','web','',11,'approved'),(550,'2026-11-30 11:54:05.723003','2026-11-30 11:54:05.723009','2026-11-26 13:18:00.000000','out','web','',11,'approved'),(551,'2026-11-30 11:54:05.723332','2026-11-30 11:54:05.723338','2026-11-26 04:14:00.000000','in','web','',12,'approved'),(552,'2026-11-30 11:54:05.723480','2026-11-30 11:54:05.723486','2026-11-26 13:14:00.000000','out','web','',12,'approved'),(553,'2026-11-30 11:54:05.723799','2026-11-30 11:54:05.723805','2026-11-26 04:04:00.000000','in','web','',13,'approved'),(554,'2026-11-30 11:54:05.723941','2026-11-30 11:54:05.723947','2026-11-26 13:04:00.000000','out','web','',13,'approved'),(555,'2026-11-30 11:54:05.724259','2026-11-30 11:54:05.724265','2026-11-26 04:15:00.000000','in','web','',14,'approved'),(556,'2026-11-30 11:54:05.724408','2026-11-30 11:54:05.724415','2026-11-26 13:15:00.000000','out','web','',14,'approved'),(557,'2026-11-30 11:54:05.724737','2026-11-30 11:54:05.724744','2026-11-26 04:11:00.000000','in','web','',15,'approved'),(558,'2026-11-30 11:54:05.724877','2026-11-30 11:54:05.724883','2026-11-26 13:11:00.000000','out','web','',15,'approved'),(559,'2026-11-30 11:54:05.725187','2026-11-30 11:54:05.725192','2026-11-26 04:04:00.000000','in','web','',16,'approved'),(560,'2026-11-30 11:54:05.725417','2026-11-30 11:54:05.725436','2026-11-26 13:04:00.000000','out','web','',16,'approved');
/*!40000 ALTER TABLE `attendance_attendancepunch` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance_overtimerequest`
--

DROP TABLE IF EXISTS `attendance_overtimerequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_overtimerequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `work_date` date NOT NULL,
  `minutes` int unsigned NOT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `attendance_overtimer_approver_id_0b7b555b_fk_people_em` (`approver_id`),
  KEY `attendance_overtimer_employee_id_de9c8da3_fk_people_em` (`employee_id`),
  CONSTRAINT `attendance_overtimer_approver_id_0b7b555b_fk_people_em` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `attendance_overtimer_employee_id_de9c8da3_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `attendance_overtimerequest_chk_1` CHECK ((`minutes` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_overtimerequest`
--

LOCK TABLES `attendance_overtimerequest` WRITE;
/*!40000 ALTER TABLE `attendance_overtimerequest` DISABLE KEYS */;
INSERT INTO `attendance_overtimerequest` VALUES (1,'2026-11-30 11:54:05.558524','2026-11-30 11:54:05.558532','2026-11-07',180,'Release support','approved','',1800.00,7,10);
/*!40000 ALTER TABLE `attendance_overtimerequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance_partialdayrequest`
--

DROP TABLE IF EXISTS `attendance_partialdayrequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_partialdayrequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `work_date` date NOT NULL,
  `from_time` time(6) NOT NULL,
  `to_time` time(6) NOT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `attendance_partialda_approver_id_2a998c86_fk_people_em` (`approver_id`),
  KEY `attendance_partialda_employee_id_9cb697fe_fk_people_em` (`employee_id`),
  CONSTRAINT `attendance_partialda_approver_id_2a998c86_fk_people_em` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `attendance_partialda_employee_id_9cb697fe_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_partialdayrequest`
--

LOCK TABLES `attendance_partialdayrequest` WRITE;
/*!40000 ALTER TABLE `attendance_partialdayrequest` DISABLE KEYS */;
/*!40000 ALTER TABLE `attendance_partialdayrequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance_regularizationrequest`
--

DROP TABLE IF EXISTS `attendance_regularizationrequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_regularizationrequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `work_date` date NOT NULL,
  `requested_in` time(6) NOT NULL,
  `requested_out` time(6) NOT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decided_at` datetime(6) DEFAULT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `attendance_regulariz_approver_id_cfb822f3_fk_people_em` (`approver_id`),
  KEY `attendance_regulariz_employee_id_9b139f1c_fk_people_em` (`employee_id`),
  CONSTRAINT `attendance_regulariz_approver_id_cfb822f3_fk_people_em` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `attendance_regulariz_employee_id_9b139f1c_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_regularizationrequest`
--

LOCK TABLES `attendance_regularizationrequest` WRITE;
/*!40000 ALTER TABLE `attendance_regularizationrequest` DISABLE KEYS */;
INSERT INTO `attendance_regularizationrequest` VALUES (1,'2026-11-30 11:54:05.558163','2026-11-30 11:54:05.558174','2026-11-12','09:40:00.000000','18:45:00.000000','Forgot to clock out','pending','',NULL,7,10);
/*!40000 ALTER TABLE `attendance_regularizationrequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance_remoteworkrequest`
--

DROP TABLE IF EXISTS `attendance_remoteworkrequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_remoteworkrequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decided_at` datetime(6) DEFAULT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `attendance_remotewor_approver_id_8410c17f_fk_people_em` (`approver_id`),
  KEY `attendance_remotewor_employee_id_289598fb_fk_people_em` (`employee_id`),
  CONSTRAINT `attendance_remotewor_approver_id_8410c17f_fk_people_em` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `attendance_remotewor_employee_id_289598fb_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_remoteworkrequest`
--

LOCK TABLES `attendance_remoteworkrequest` WRITE;
/*!40000 ALTER TABLE `attendance_remoteworkrequest` DISABLE KEYS */;
INSERT INTO `attendance_remoteworkrequest` VALUES (1,'2026-11-30 11:54:05.557162','2026-11-30 11:54:05.557178','wfh','2026-11-18','2026-11-18','Home repair','approved','','2026-11-30 11:54:05.556985',3,12),(2,'2026-11-30 11:54:05.557763','2026-11-30 11:54:05.557778','wfh','2026-11-27','2026-11-27','Bengaluru rain','pending','',NULL,7,9);
/*!40000 ALTER TABLE `attendance_remoteworkrequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance_shiftassignment`
--

DROP TABLE IF EXISTS `attendance_shiftassignment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance_shiftassignment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  `shift_id` bigint NOT NULL,
  `weekly_off_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `attendance_shiftassi_employee_id_c981221c_fk_people_em` (`employee_id`),
  KEY `attendance_shiftassi_shift_id_4ecbd3a7_fk_organizat` (`shift_id`),
  KEY `attendance_shiftassi_weekly_off_id_a4123c5a_fk_organizat` (`weekly_off_id`),
  CONSTRAINT `attendance_shiftassi_employee_id_c981221c_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `attendance_shiftassi_shift_id_4ecbd3a7_fk_organizat` FOREIGN KEY (`shift_id`) REFERENCES `organization_shift` (`id`),
  CONSTRAINT `attendance_shiftassi_weekly_off_id_a4123c5a_fk_organizat` FOREIGN KEY (`weekly_off_id`) REFERENCES `organization_weeklyoffpattern` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance_shiftassignment`
--

LOCK TABLES `attendance_shiftassignment` WRITE;
/*!40000 ALTER TABLE `attendance_shiftassignment` DISABLE KEYS */;
INSERT INTO `attendance_shiftassignment` VALUES (1,'2026-11-30 11:54:02.664052','2026-11-30 11:54:02.664066','2016-11-11',NULL,1,1,1),(2,'2026-11-30 11:54:02.846095','2026-11-30 11:54:02.846108','2018-01-08',NULL,2,1,1),(3,'2026-11-30 11:54:03.026227','2026-11-30 11:54:03.026239','2017-06-01',NULL,3,1,1),(4,'2026-11-30 11:54:03.206098','2026-11-30 19:20:26.866044','2019-04-15',NULL,4,1,1),(5,'2026-11-30 11:54:03.386093','2026-11-30 11:54:03.386105','2020-08-03',NULL,5,1,1),(6,'2026-11-30 11:54:03.566126','2026-11-30 11:54:03.566137','2019-02-11',NULL,6,1,1),(7,'2026-11-30 11:54:03.745995','2026-11-30 11:54:03.746007','2019-09-16',NULL,7,1,1),(8,'2026-11-30 11:54:03.925155','2026-11-30 11:54:03.925170','2021-03-01',NULL,8,1,1),(9,'2026-11-30 11:54:04.103988','2026-11-30 11:54:04.103999','2021-07-12',NULL,9,1,1),(10,'2026-11-30 11:54:04.285810','2026-11-30 11:54:04.285821','2023-01-09',NULL,10,1,1),(11,'2026-11-30 11:54:04.464810','2026-11-30 11:54:04.464821','2022-11-21',NULL,11,1,1),(12,'2026-11-30 11:54:04.643287','2026-11-30 11:54:04.643298','2020-05-04',NULL,12,2,1),(13,'2026-11-30 11:54:04.823360','2026-11-30 11:54:04.823371','2018-10-01',NULL,13,1,1),(14,'2026-11-30 11:54:05.003085','2026-11-30 11:54:05.003096','2024-02-19',NULL,14,1,1),(15,'2026-11-30 11:54:05.182403','2026-11-30 11:54:05.182413','2026-11-09',NULL,15,1,1),(16,'2026-11-30 11:54:05.362507','2026-11-30 11:54:05.362519','2022-04-04',NULL,16,1,1),(17,'2026-11-30 11:54:05.543113','2026-11-30 11:54:05.543124','2020-01-06',NULL,17,1,1);
/*!40000 ALTER TABLE `attendance_shiftassignment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_group`
--

DROP TABLE IF EXISTS `auth_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_group`
--

LOCK TABLES `auth_group` WRITE;
/*!40000 ALTER TABLE `auth_group` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_group_permissions`
--

DROP TABLE IF EXISTS `auth_group_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `group_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_group_permissions`
--

LOCK TABLES `auth_group_permissions` WRITE;
/*!40000 ALTER TABLE `auth_group_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `auth_permission`
--

DROP TABLE IF EXISTS `auth_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_permission` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content_type_id` int NOT NULL,
  `codename` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`),
  CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=565 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_permission`
--

LOCK TABLES `auth_permission` WRITE;
/*!40000 ALTER TABLE `auth_permission` DISABLE KEYS */;
INSERT INTO `auth_permission` VALUES (1,'Can add log entry',1,'add_logentry'),(2,'Can change log entry',1,'change_logentry'),(3,'Can delete log entry',1,'delete_logentry'),(4,'Can view log entry',1,'view_logentry'),(5,'Can add permission',2,'add_permission'),(6,'Can change permission',2,'change_permission'),(7,'Can delete permission',2,'delete_permission'),(8,'Can view permission',2,'view_permission'),(9,'Can add group',3,'add_group'),(10,'Can change group',3,'change_group'),(11,'Can delete group',3,'delete_group'),(12,'Can view group',3,'view_group'),(13,'Can add content type',4,'add_contenttype'),(14,'Can change content type',4,'change_contenttype'),(15,'Can delete content type',4,'delete_contenttype'),(16,'Can view content type',4,'view_contenttype'),(17,'Can add session',5,'add_session'),(18,'Can change session',5,'change_session'),(19,'Can delete session',5,'delete_session'),(20,'Can view session',5,'view_session'),(21,'Can add permission',6,'add_permission'),(22,'Can change permission',6,'change_permission'),(23,'Can delete permission',6,'delete_permission'),(24,'Can view permission',6,'view_permission'),(25,'Can add role',7,'add_role'),(26,'Can change role',7,'change_role'),(27,'Can delete role',7,'delete_role'),(28,'Can view role',7,'view_role'),(29,'Can add user',8,'add_user'),(30,'Can change user',8,'change_user'),(31,'Can delete user',8,'delete_user'),(32,'Can view user',8,'view_user'),(33,'Can add role permission',9,'add_rolepermission'),(34,'Can change role permission',9,'change_rolepermission'),(35,'Can delete role permission',9,'delete_rolepermission'),(36,'Can view role permission',9,'view_rolepermission'),(37,'Can add user role',10,'add_userrole'),(38,'Can change user role',10,'change_userrole'),(39,'Can delete user role',10,'delete_userrole'),(40,'Can view user role',10,'view_userrole'),(41,'Can add business unit',11,'add_businessunit'),(42,'Can change business unit',11,'change_businessunit'),(43,'Can delete business unit',11,'delete_businessunit'),(44,'Can view business unit',11,'view_businessunit'),(45,'Can add Attendance capture setting',12,'add_capturesetting'),(46,'Can change Attendance capture setting',12,'change_capturesetting'),(47,'Can delete Attendance capture setting',12,'delete_capturesetting'),(48,'Can view Attendance capture setting',12,'view_capturesetting'),(49,'Can add company',13,'add_company'),(50,'Can change company',13,'change_company'),(51,'Can delete company',13,'delete_company'),(52,'Can view company',13,'view_company'),(53,'Can add company document',14,'add_companydocument'),(54,'Can change company document',14,'change_companydocument'),(55,'Can delete company document',14,'delete_companydocument'),(56,'Can view company document',14,'view_companydocument'),(57,'Can add cost center',15,'add_costcenter'),(58,'Can change cost center',15,'change_costcenter'),(59,'Can delete cost center',15,'delete_costcenter'),(60,'Can view cost center',15,'view_costcenter'),(61,'Can add designation',16,'add_designation'),(62,'Can change designation',16,'change_designation'),(63,'Can delete designation',16,'delete_designation'),(64,'Can view designation',16,'view_designation'),(65,'Can add location',17,'add_location'),(66,'Can change location',17,'change_location'),(67,'Can delete location',17,'delete_location'),(68,'Can view location',17,'view_location'),(69,'Can add overtime policy',18,'add_overtimepolicy'),(70,'Can change overtime policy',18,'change_overtimepolicy'),(71,'Can delete overtime policy',18,'delete_overtimepolicy'),(72,'Can view overtime policy',18,'view_overtimepolicy'),(73,'Can add penalization policy',19,'add_penalizationpolicy'),(74,'Can change penalization policy',19,'change_penalizationpolicy'),(75,'Can delete penalization policy',19,'delete_penalizationpolicy'),(76,'Can view penalization policy',19,'view_penalizationpolicy'),(77,'Can add shift',20,'add_shift'),(78,'Can change shift',20,'change_shift'),(79,'Can delete shift',20,'delete_shift'),(80,'Can view shift',20,'view_shift'),(81,'Can add weekly off pattern',21,'add_weeklyoffpattern'),(82,'Can change weekly off pattern',21,'change_weeklyoffpattern'),(83,'Can delete weekly off pattern',21,'delete_weeklyoffpattern'),(84,'Can view weekly off pattern',21,'view_weeklyoffpattern'),(85,'Can add department',22,'add_department'),(86,'Can change department',22,'change_department'),(87,'Can delete department',22,'delete_department'),(88,'Can view department',22,'view_department'),(89,'Can add holiday calendar',23,'add_holidaycalendar'),(90,'Can change holiday calendar',23,'change_holidaycalendar'),(91,'Can delete holiday calendar',23,'delete_holidaycalendar'),(92,'Can view holiday calendar',23,'view_holidaycalendar'),(93,'Can add weekly off day',24,'add_weeklyoffday'),(94,'Can change weekly off day',24,'change_weeklyoffday'),(95,'Can delete weekly off day',24,'delete_weeklyoffday'),(96,'Can view weekly off day',24,'view_weeklyoffday'),(97,'Can add holiday',25,'add_holiday'),(98,'Can change holiday',25,'change_holiday'),(99,'Can delete holiday',25,'delete_holiday'),(100,'Can view holiday',25,'view_holiday'),(101,'Can add document type',26,'add_documenttype'),(102,'Can change document type',26,'change_documenttype'),(103,'Can delete document type',26,'delete_documenttype'),(104,'Can view document type',26,'view_documenttype'),(105,'Can add employee',27,'add_employee'),(106,'Can change employee',27,'change_employee'),(107,'Can delete employee',27,'delete_employee'),(108,'Can view employee',27,'view_employee'),(109,'Can add emergency contact',28,'add_emergencycontact'),(110,'Can change emergency contact',28,'change_emergencycontact'),(111,'Can delete emergency contact',28,'delete_emergencycontact'),(112,'Can view emergency contact',28,'view_emergencycontact'),(113,'Can add employee document',29,'add_employeedocument'),(114,'Can change employee document',29,'change_employeedocument'),(115,'Can delete employee document',29,'delete_employeedocument'),(116,'Can view employee document',29,'view_employeedocument'),(117,'Can add employee personal',30,'add_employeepersonal'),(118,'Can change employee personal',30,'change_employeepersonal'),(119,'Can delete employee personal',30,'delete_employeepersonal'),(120,'Can view employee personal',30,'view_employeepersonal'),(121,'Can add job history',31,'add_jobhistory'),(122,'Can change job history',31,'change_jobhistory'),(123,'Can delete job history',31,'delete_jobhistory'),(124,'Can view job history',31,'view_jobhistory'),(125,'Can add onboarding task',32,'add_onboardingtask'),(126,'Can change onboarding task',32,'change_onboardingtask'),(127,'Can delete onboarding task',32,'delete_onboardingtask'),(128,'Can view onboarding task',32,'view_onboardingtask'),(129,'Can add resignation',33,'add_resignation'),(130,'Can change resignation',33,'change_resignation'),(131,'Can delete resignation',33,'delete_resignation'),(132,'Can view resignation',33,'view_resignation'),(133,'Can add exit task',34,'add_exittask'),(134,'Can change exit task',34,'change_exittask'),(135,'Can delete exit task',34,'delete_exittask'),(136,'Can view exit task',34,'view_exittask'),(137,'Can add employee address',35,'add_employeeaddress'),(138,'Can change employee address',35,'change_employeeaddress'),(139,'Can delete employee address',35,'delete_employeeaddress'),(140,'Can view employee address',35,'view_employeeaddress'),(141,'Can add employee bank',36,'add_employeebank'),(142,'Can change employee bank',36,'change_employeebank'),(143,'Can delete employee bank',36,'delete_employeebank'),(144,'Can view employee bank',36,'view_employeebank'),(145,'Can add attendance punch',37,'add_attendancepunch'),(146,'Can change attendance punch',37,'change_attendancepunch'),(147,'Can delete attendance punch',37,'delete_attendancepunch'),(148,'Can view attendance punch',37,'view_attendancepunch'),(149,'Can add overtime request',38,'add_overtimerequest'),(150,'Can change overtime request',38,'change_overtimerequest'),(151,'Can delete overtime request',38,'delete_overtimerequest'),(152,'Can view overtime request',38,'view_overtimerequest'),(153,'Can add partial day request',39,'add_partialdayrequest'),(154,'Can change partial day request',39,'change_partialdayrequest'),(155,'Can delete partial day request',39,'delete_partialdayrequest'),(156,'Can view partial day request',39,'view_partialdayrequest'),(157,'Can add regularization request',40,'add_regularizationrequest'),(158,'Can change regularization request',40,'change_regularizationrequest'),(159,'Can delete regularization request',40,'delete_regularizationrequest'),(160,'Can view regularization request',40,'view_regularizationrequest'),(161,'Can add remote work request',41,'add_remoteworkrequest'),(162,'Can change remote work request',41,'change_remoteworkrequest'),(163,'Can delete remote work request',41,'delete_remoteworkrequest'),(164,'Can view remote work request',41,'view_remoteworkrequest'),(165,'Can add shift assignment',42,'add_shiftassignment'),(166,'Can change shift assignment',42,'change_shiftassignment'),(167,'Can delete shift assignment',42,'delete_shiftassignment'),(168,'Can view shift assignment',42,'view_shiftassignment'),(169,'Can add attendance day',43,'add_attendanceday'),(170,'Can change attendance day',43,'change_attendanceday'),(171,'Can delete attendance day',43,'delete_attendanceday'),(172,'Can view attendance day',43,'view_attendanceday'),(173,'Can add leave type',44,'add_leavetype'),(174,'Can change leave type',44,'change_leavetype'),(175,'Can delete leave type',44,'delete_leavetype'),(176,'Can view leave type',44,'view_leavetype'),(177,'Can add comp off credit',45,'add_compoffcredit'),(178,'Can change comp off credit',45,'change_compoffcredit'),(179,'Can delete comp off credit',45,'delete_compoffcredit'),(180,'Can view comp off credit',45,'view_compoffcredit'),(181,'Can add leave request',46,'add_leaverequest'),(182,'Can change leave request',46,'change_leaverequest'),(183,'Can delete leave request',46,'delete_leaverequest'),(184,'Can view leave request',46,'view_leaverequest'),(185,'Can add leave notify',47,'add_leavenotify'),(186,'Can change leave notify',47,'change_leavenotify'),(187,'Can delete leave notify',47,'delete_leavenotify'),(188,'Can view leave notify',47,'view_leavenotify'),(189,'Can add leave balance',48,'add_leavebalance'),(190,'Can change leave balance',48,'change_leavebalance'),(191,'Can delete leave balance',48,'delete_leavebalance'),(192,'Can view leave balance',48,'view_leavebalance'),(193,'Can add income tax slab',49,'add_incometaxslab'),(194,'Can change income tax slab',49,'change_incometaxslab'),(195,'Can delete income tax slab',49,'delete_incometaxslab'),(196,'Can view income tax slab',49,'view_incometaxslab'),(197,'Can add pay group',50,'add_paygroup'),(198,'Can change pay group',50,'change_paygroup'),(199,'Can delete pay group',50,'delete_paygroup'),(200,'Can view pay group',50,'view_paygroup'),(201,'Can add professional tax slab',51,'add_professionaltaxslab'),(202,'Can change professional tax slab',51,'change_professionaltaxslab'),(203,'Can delete professional tax slab',51,'delete_professionaltaxslab'),(204,'Can view professional tax slab',51,'view_professionaltaxslab'),(205,'Can add salary component',52,'add_salarycomponent'),(206,'Can change salary component',52,'change_salarycomponent'),(207,'Can delete salary component',52,'delete_salarycomponent'),(208,'Can view salary component',52,'view_salarycomponent'),(209,'Can add salary structure',53,'add_salarystructure'),(210,'Can change salary structure',53,'change_salarystructure'),(211,'Can delete salary structure',53,'delete_salarystructure'),(212,'Can view salary structure',53,'view_salarystructure'),(213,'Can add statutory config',54,'add_statutoryconfig'),(214,'Can change statutory config',54,'change_statutoryconfig'),(215,'Can delete statutory config',54,'delete_statutoryconfig'),(216,'Can view statutory config',54,'view_statutoryconfig'),(217,'Can add employee salary',55,'add_employeesalary'),(218,'Can change employee salary',55,'change_employeesalary'),(219,'Can delete employee salary',55,'delete_employeesalary'),(220,'Can view employee salary',55,'view_employeesalary'),(221,'Can add loan',56,'add_loan'),(222,'Can change loan',56,'change_loan'),(223,'Can delete loan',56,'delete_loan'),(224,'Can view loan',56,'view_loan'),(225,'Can add payroll cycle',57,'add_payrollcycle'),(226,'Can change payroll cycle',57,'change_payrollcycle'),(227,'Can delete payroll cycle',57,'delete_payrollcycle'),(228,'Can view payroll cycle',57,'view_payrollcycle'),(229,'Can add loan installment',58,'add_loaninstallment'),(230,'Can change loan installment',58,'change_loaninstallment'),(231,'Can delete loan installment',58,'delete_loaninstallment'),(232,'Can view loan installment',58,'view_loaninstallment'),(233,'Can add bonus payout',59,'add_bonuspayout'),(234,'Can change bonus payout',59,'change_bonuspayout'),(235,'Can delete bonus payout',59,'delete_bonuspayout'),(236,'Can view bonus payout',59,'view_bonuspayout'),(237,'Can add adhoc transaction',60,'add_adhoctransaction'),(238,'Can change adhoc transaction',60,'change_adhoctransaction'),(239,'Can delete adhoc transaction',60,'delete_adhoctransaction'),(240,'Can view adhoc transaction',60,'view_adhoctransaction'),(241,'Can add payroll input',61,'add_payrollinput'),(242,'Can change payroll input',61,'change_payrollinput'),(243,'Can delete payroll input',61,'delete_payrollinput'),(244,'Can view payroll input',61,'view_payrollinput'),(245,'Can add payslip',62,'add_payslip'),(246,'Can change payslip',62,'change_payslip'),(247,'Can delete payslip',62,'delete_payslip'),(248,'Can view payslip',62,'view_payslip'),(249,'Can add payslip line',63,'add_payslipline'),(250,'Can change payslip line',63,'change_payslipline'),(251,'Can delete payslip line',63,'delete_payslipline'),(252,'Can view payslip line',63,'view_payslipline'),(253,'Can add employee salary line',64,'add_employeesalaryline'),(254,'Can change employee salary line',64,'change_employeesalaryline'),(255,'Can delete employee salary line',64,'delete_employeesalaryline'),(256,'Can view employee salary line',64,'view_employeesalaryline'),(257,'Can add salary revision',65,'add_salaryrevision'),(258,'Can change salary revision',65,'change_salaryrevision'),(259,'Can delete salary revision',65,'delete_salaryrevision'),(260,'Can view salary revision',65,'view_salaryrevision'),(261,'Can add salary structure line',66,'add_salarystructureline'),(262,'Can change salary structure line',66,'change_salarystructureline'),(263,'Can delete salary structure line',66,'delete_salarystructureline'),(264,'Can view salary structure line',66,'view_salarystructureline'),(265,'Can add settlement',67,'add_settlement'),(266,'Can change settlement',67,'change_settlement'),(267,'Can delete settlement',67,'delete_settlement'),(268,'Can view settlement',67,'view_settlement'),(269,'Can add review cycle',68,'add_reviewcycle'),(270,'Can change review cycle',68,'change_reviewcycle'),(271,'Can delete review cycle',68,'delete_reviewcycle'),(272,'Can view review cycle',68,'view_reviewcycle'),(273,'Can add skill',69,'add_skill'),(274,'Can change skill',69,'change_skill'),(275,'Can delete skill',69,'delete_skill'),(276,'Can view skill',69,'view_skill'),(277,'Can add career path',70,'add_careerpath'),(278,'Can change career path',70,'change_careerpath'),(279,'Can delete career path',70,'delete_careerpath'),(280,'Can view career path',70,'view_careerpath'),(281,'Can add feedback',71,'add_feedback'),(282,'Can change feedback',71,'change_feedback'),(283,'Can delete feedback',71,'delete_feedback'),(284,'Can view feedback',71,'view_feedback'),(285,'Can add goal',72,'add_goal'),(286,'Can change goal',72,'change_goal'),(287,'Can delete goal',72,'delete_goal'),(288,'Can view goal',72,'view_goal'),(289,'Can add growth plan',73,'add_growthplan'),(290,'Can change growth plan',73,'change_growthplan'),(291,'Can delete growth plan',73,'delete_growthplan'),(292,'Can view growth plan',73,'view_growthplan'),(293,'Can add growth item',74,'add_growthitem'),(294,'Can change growth item',74,'change_growthitem'),(295,'Can delete growth item',74,'delete_growthitem'),(296,'Can view growth item',74,'view_growthitem'),(297,'Can add key result',75,'add_keyresult'),(298,'Can change key result',75,'change_keyresult'),(299,'Can delete key result',75,'delete_keyresult'),(300,'Can view key result',75,'view_keyresult'),(301,'Can add one on one',76,'add_oneonone'),(302,'Can change one on one',76,'change_oneonone'),(303,'Can delete one on one',76,'delete_oneonone'),(304,'Can view one on one',76,'view_oneonone'),(305,'Can add performance plan',77,'add_performanceplan'),(306,'Can change performance plan',77,'change_performanceplan'),(307,'Can delete performance plan',77,'delete_performanceplan'),(308,'Can view performance plan',77,'view_performanceplan'),(309,'Can add plan task',78,'add_plantask'),(310,'Can change plan task',78,'change_plantask'),(311,'Can delete plan task',78,'delete_plantask'),(312,'Can view plan task',78,'view_plantask'),(313,'Can add review',79,'add_review'),(314,'Can change review',79,'change_review'),(315,'Can delete review',79,'delete_review'),(316,'Can view review',79,'view_review'),(317,'Can add review question',80,'add_reviewquestion'),(318,'Can change review question',80,'change_reviewquestion'),(319,'Can delete review question',80,'delete_reviewquestion'),(320,'Can view review question',80,'view_reviewquestion'),(321,'Can add review answer',81,'add_reviewanswer'),(322,'Can change review answer',81,'change_reviewanswer'),(323,'Can delete review answer',81,'delete_reviewanswer'),(324,'Can view review answer',81,'view_reviewanswer'),(325,'Can add employee skill',82,'add_employeeskill'),(326,'Can change employee skill',82,'change_employeeskill'),(327,'Can delete employee skill',82,'delete_employeeskill'),(328,'Can view employee skill',82,'view_employeeskill'),(329,'Can add career level',83,'add_careerlevel'),(330,'Can change career level',83,'change_careerlevel'),(331,'Can delete career level',83,'delete_careerlevel'),(332,'Can view career level',83,'view_careerlevel'),(333,'Can add expense category',84,'add_expensecategory'),(334,'Can change expense category',84,'change_expensecategory'),(335,'Can delete expense category',84,'delete_expensecategory'),(336,'Can view expense category',84,'view_expensecategory'),(337,'Can add expense item',85,'add_expenseitem'),(338,'Can change expense item',85,'change_expenseitem'),(339,'Can delete expense item',85,'delete_expenseitem'),(340,'Can view expense item',85,'view_expenseitem'),(341,'Can add expense policy',86,'add_expensepolicy'),(342,'Can change expense policy',86,'change_expensepolicy'),(343,'Can delete expense policy',86,'delete_expensepolicy'),(344,'Can view expense policy',86,'view_expensepolicy'),(345,'Can add travel request',87,'add_travelrequest'),(346,'Can change travel request',87,'change_travelrequest'),(347,'Can delete travel request',87,'delete_travelrequest'),(348,'Can view travel request',87,'view_travelrequest'),(349,'Can add advance request',88,'add_advancerequest'),(350,'Can change advance request',88,'change_advancerequest'),(351,'Can delete advance request',88,'delete_advancerequest'),(352,'Can view advance request',88,'view_advancerequest'),(353,'Can add expense claim',89,'add_expenseclaim'),(354,'Can change expense claim',89,'change_expenseclaim'),(355,'Can delete expense claim',89,'delete_expenseclaim'),(356,'Can view expense claim',89,'view_expenseclaim'),(357,'Can add candidate',90,'add_candidate'),(358,'Can change candidate',90,'change_candidate'),(359,'Can delete candidate',90,'delete_candidate'),(360,'Can view candidate',90,'view_candidate'),(361,'Can add pipeline stage',91,'add_pipelinestage'),(362,'Can change pipeline stage',91,'change_pipelinestage'),(363,'Can delete pipeline stage',91,'delete_pipelinestage'),(364,'Can view pipeline stage',91,'view_pipelinestage'),(365,'Can add interview',92,'add_interview'),(366,'Can change interview',92,'change_interview'),(367,'Can delete interview',92,'delete_interview'),(368,'Can view interview',92,'view_interview'),(369,'Can add job opening',93,'add_jobopening'),(370,'Can change job opening',93,'change_jobopening'),(371,'Can delete job opening',93,'delete_jobopening'),(372,'Can view job opening',93,'view_jobopening'),(373,'Can add offer',94,'add_offer'),(374,'Can change offer',94,'change_offer'),(375,'Can delete offer',94,'delete_offer'),(376,'Can view offer',94,'view_offer'),(377,'Can add badge',95,'add_badge'),(378,'Can change badge',95,'change_badge'),(379,'Can delete badge',95,'delete_badge'),(380,'Can view badge',95,'view_badge'),(381,'Can add survey',96,'add_survey'),(382,'Can change survey',96,'change_survey'),(383,'Can delete survey',96,'delete_survey'),(384,'Can view survey',96,'view_survey'),(385,'Can add poll',97,'add_poll'),(386,'Can change poll',97,'change_poll'),(387,'Can delete poll',97,'delete_poll'),(388,'Can view poll',97,'view_poll'),(389,'Can add poll option',98,'add_polloption'),(390,'Can change poll option',98,'change_polloption'),(391,'Can delete poll option',98,'delete_polloption'),(392,'Can view poll option',98,'view_polloption'),(393,'Can add post',99,'add_post'),(394,'Can change post',99,'change_post'),(395,'Can delete post',99,'delete_post'),(396,'Can view post',99,'view_post'),(397,'Can add post comment',100,'add_postcomment'),(398,'Can change post comment',100,'change_postcomment'),(399,'Can delete post comment',100,'delete_postcomment'),(400,'Can view post comment',100,'view_postcomment'),(401,'Can add praise',101,'add_praise'),(402,'Can change praise',101,'change_praise'),(403,'Can delete praise',101,'delete_praise'),(404,'Can view praise',101,'view_praise'),(405,'Can add survey question',102,'add_surveyquestion'),(406,'Can change survey question',102,'change_surveyquestion'),(407,'Can delete survey question',102,'delete_surveyquestion'),(408,'Can view survey question',102,'view_surveyquestion'),(409,'Can add survey response',103,'add_surveyresponse'),(410,'Can change survey response',103,'change_surveyresponse'),(411,'Can delete survey response',103,'delete_surveyresponse'),(412,'Can view survey response',103,'view_surveyresponse'),(413,'Can add survey answer',104,'add_surveyanswer'),(414,'Can change survey answer',104,'change_surveyanswer'),(415,'Can delete survey answer',104,'delete_surveyanswer'),(416,'Can view survey answer',104,'view_surveyanswer'),(417,'Can add poll vote',105,'add_pollvote'),(418,'Can change poll vote',105,'change_pollvote'),(419,'Can delete poll vote',105,'delete_pollvote'),(420,'Can view poll vote',105,'view_pollvote'),(421,'Can add post reaction',106,'add_postreaction'),(422,'Can change post reaction',106,'change_postreaction'),(423,'Can delete post reaction',106,'delete_postreaction'),(424,'Can view post reaction',106,'view_postreaction'),(425,'Can add ticket category',107,'add_ticketcategory'),(426,'Can change ticket category',107,'change_ticketcategory'),(427,'Can delete ticket category',107,'delete_ticketcategory'),(428,'Can view ticket category',107,'view_ticketcategory'),(429,'Can add ticket',108,'add_ticket'),(430,'Can change ticket',108,'change_ticket'),(431,'Can delete ticket',108,'delete_ticket'),(432,'Can view ticket',108,'view_ticket'),(433,'Can add ticket comment',109,'add_ticketcomment'),(434,'Can change ticket comment',109,'change_ticketcomment'),(435,'Can delete ticket comment',109,'delete_ticketcomment'),(436,'Can view ticket comment',109,'view_ticketcomment'),(437,'Can add asset',110,'add_asset'),(438,'Can change asset',110,'change_asset'),(439,'Can delete asset',110,'delete_asset'),(440,'Can view asset',110,'view_asset'),(441,'Can add asset category',111,'add_assetcategory'),(442,'Can change asset category',111,'change_assetcategory'),(443,'Can delete asset category',111,'delete_assetcategory'),(444,'Can view asset category',111,'view_assetcategory'),(445,'Can add asset assignment',112,'add_assetassignment'),(446,'Can change asset assignment',112,'change_assetassignment'),(447,'Can delete asset assignment',112,'delete_assetassignment'),(448,'Can view asset assignment',112,'view_assetassignment'),(449,'Can add asset request',113,'add_assetrequest'),(450,'Can change asset request',113,'change_assetrequest'),(451,'Can delete asset request',113,'delete_assetrequest'),(452,'Can view asset request',113,'view_assetrequest'),(453,'Can add client',114,'add_client'),(454,'Can change client',114,'change_client'),(455,'Can delete client',114,'delete_client'),(456,'Can view client',114,'view_client'),(457,'Can add project',115,'add_project'),(458,'Can change project',115,'change_project'),(459,'Can delete project',115,'delete_project'),(460,'Can view project',115,'view_project'),(461,'Can add timesheet',116,'add_timesheet'),(462,'Can change timesheet',116,'change_timesheet'),(463,'Can delete timesheet',116,'delete_timesheet'),(464,'Can view timesheet',116,'view_timesheet'),(465,'Can add timesheet entry',117,'add_timesheetentry'),(466,'Can change timesheet entry',117,'change_timesheetentry'),(467,'Can delete timesheet entry',117,'delete_timesheetentry'),(468,'Can view timesheet entry',117,'view_timesheetentry'),(469,'Can add project member',118,'add_projectmember'),(470,'Can change project member',118,'change_projectmember'),(471,'Can delete project member',118,'delete_projectmember'),(472,'Can view project member',118,'view_projectmember'),(473,'Can add course category',119,'add_coursecategory'),(474,'Can change course category',119,'change_coursecategory'),(475,'Can delete course category',119,'delete_coursecategory'),(476,'Can view course category',119,'view_coursecategory'),(477,'Can add course',120,'add_course'),(478,'Can change course',120,'change_course'),(479,'Can delete course',120,'delete_course'),(480,'Can view course',120,'view_course'),(481,'Can add enrollment',121,'add_enrollment'),(482,'Can change enrollment',121,'change_enrollment'),(483,'Can delete enrollment',121,'delete_enrollment'),(484,'Can view enrollment',121,'view_enrollment'),(485,'Can add welcome answer',122,'add_welcomeanswer'),(486,'Can change welcome answer',122,'change_welcomeanswer'),(487,'Can delete welcome answer',122,'delete_welcomeanswer'),(488,'Can view welcome answer',122,'view_welcomeanswer'),(489,'Can add agenda template',123,'add_agendatemplate'),(490,'Can change agenda template',123,'change_agendatemplate'),(491,'Can delete agenda template',123,'delete_agendatemplate'),(492,'Can view agenda template',123,'view_agendatemplate'),(493,'Can add leave encashment',124,'add_leaveencashment'),(494,'Can change leave encashment',124,'change_leaveencashment'),(495,'Can delete leave encashment',124,'delete_leaveencashment'),(496,'Can view leave encashment',124,'view_leaveencashment'),(497,'Can add profile change request',125,'add_profilechangerequest'),(498,'Can change profile change request',125,'change_profilechangerequest'),(499,'Can delete profile change request',125,'delete_profilechangerequest'),(500,'Can view profile change request',125,'view_profilechangerequest'),(501,'Can add asset condition option',126,'add_assetconditionoption'),(502,'Can change asset condition option',126,'change_assetconditionoption'),(503,'Can delete asset condition option',126,'delete_assetconditionoption'),(504,'Can view asset condition option',126,'view_assetconditionoption'),(505,'Can add asset id series',127,'add_assetidseries'),(506,'Can change asset id series',127,'change_assetidseries'),(507,'Can delete asset id series',127,'delete_assetidseries'),(508,'Can view asset id series',127,'view_assetidseries'),(509,'Can add asset unavailable reason',128,'add_assetunavailablereason'),(510,'Can change asset unavailable reason',128,'change_assetunavailablereason'),(511,'Can delete asset unavailable reason',128,'delete_assetunavailablereason'),(512,'Can view asset unavailable reason',128,'view_assetunavailablereason'),(513,'Can add asset type',129,'add_assettype'),(514,'Can change asset type',129,'change_assettype'),(515,'Can delete asset type',129,'delete_assettype'),(516,'Can view asset type',129,'view_assettype'),(517,'Can add form16 release',130,'add_form16release'),(518,'Can change form16 release',130,'change_form16release'),(519,'Can delete form16 release',130,'delete_form16release'),(520,'Can view form16 release',130,'view_form16release'),(521,'Can add component claim',131,'add_componentclaim'),(522,'Can change component claim',131,'change_componentclaim'),(523,'Can delete component claim',131,'delete_componentclaim'),(524,'Can view component claim',131,'view_componentclaim'),(525,'Can add previous income',132,'add_previousincome'),(526,'Can change previous income',132,'change_previousincome'),(527,'Can delete previous income',132,'delete_previousincome'),(528,'Can view previous income',132,'view_previousincome'),(529,'Can add tax declaration',133,'add_taxdeclaration'),(530,'Can change tax declaration',133,'change_taxdeclaration'),(531,'Can delete tax declaration',133,'delete_taxdeclaration'),(532,'Can view tax declaration',133,'view_taxdeclaration'),(533,'Can add slip release',134,'add_sliprelease'),(534,'Can change slip release',134,'change_sliprelease'),(535,'Can delete slip release',134,'delete_sliprelease'),(536,'Can view slip release',134,'view_sliprelease'),(537,'Can add other source income',135,'add_othersourceincome'),(538,'Can change other source income',135,'change_othersourceincome'),(539,'Can delete other source income',135,'delete_othersourceincome'),(540,'Can view other source income',135,'view_othersourceincome'),(541,'Can add house residence',136,'add_houseresidence'),(542,'Can change house residence',136,'change_houseresidence'),(543,'Can delete house residence',136,'delete_houseresidence'),(544,'Can view house residence',136,'view_houseresidence'),(545,'Can add competency request',137,'add_competencyrequest'),(546,'Can change competency request',137,'change_competencyrequest'),(547,'Can delete competency request',137,'delete_competencyrequest'),(548,'Can view competency request',137,'view_competencyrequest'),(549,'Can add meeting action',138,'add_meetingaction'),(550,'Can change meeting action',138,'change_meetingaction'),(551,'Can delete meeting action',138,'delete_meetingaction'),(552,'Can view meeting action',138,'view_meetingaction'),(553,'Can add conversation',139,'add_conversation'),(554,'Can change conversation',139,'change_conversation'),(555,'Can delete conversation',139,'delete_conversation'),(556,'Can view conversation',139,'view_conversation'),(557,'Can add message',140,'add_message'),(558,'Can change message',140,'change_message'),(559,'Can delete message',140,'delete_message'),(560,'Can view message',140,'view_message'),(561,'Can add conversation member',141,'add_conversationmember'),(562,'Can change conversation member',141,'change_conversationmember'),(563,'Can delete conversation member',141,'delete_conversationmember'),(564,'Can view conversation member',141,'view_conversationmember');
/*!40000 ALTER TABLE `auth_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_conversation`
--

DROP TABLE IF EXISTS `chat_conversation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_conversation` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `pair_key` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pair_key` (`pair_key`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_conversation`
--

LOCK TABLES `chat_conversation` WRITE;
/*!40000 ALTER TABLE `chat_conversation` DISABLE KEYS */;
INSERT INTO `chat_conversation` VALUES (1,'2026-12-04 10:00:02.168549','2026-12-04 10:00:18.823699','7:8'),(2,'2026-12-04 10:00:02.174383','2026-12-04 10:00:02.177515','2:7'),(3,'2026-12-04 10:00:33.576490','2026-12-04 10:00:34.295012','7:14'),(4,'2026-12-04 10:08:04.987883','2026-12-04 10:08:11.071496','2:15');
/*!40000 ALTER TABLE `chat_conversation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_conversationmember`
--

DROP TABLE IF EXISTS `chat_conversationmember`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_conversationmember` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `last_read_id` bigint unsigned NOT NULL,
  `conversation_id` bigint NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_chat_member` (`conversation_id`,`employee_id`),
  KEY `chat_conversationmem_employee_id_85c7dce7_fk_people_em` (`employee_id`),
  CONSTRAINT `chat_conversationmem_conversation_id_84927fb6_fk_chat_conv` FOREIGN KEY (`conversation_id`) REFERENCES `chat_conversation` (`id`),
  CONSTRAINT `chat_conversationmem_employee_id_85c7dce7_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `chat_conversationmember_chk_1` CHECK ((`last_read_id` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_conversationmember`
--

LOCK TABLES `chat_conversationmember` WRITE;
/*!40000 ALTER TABLE `chat_conversationmember` DISABLE KEYS */;
INSERT INTO `chat_conversationmember` VALUES (1,5,1,7),(2,5,1,8),(3,4,2,2),(4,4,2,7),(5,6,3,7),(6,0,3,14),(7,7,4,2),(8,0,4,15);
/*!40000 ALTER TABLE `chat_conversationmember` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_message`
--

DROP TABLE IF EXISTS `chat_message`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_message` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `conversation_id` bigint NOT NULL,
  `sender_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `chat_message_sender_id_991c686c_fk_people_employee_id` (`sender_id`),
  KEY `chat_messag_convers_0a488e_idx` (`conversation_id`,`id`),
  CONSTRAINT `chat_message_conversation_id_a1207bf4_fk_chat_conversation_id` FOREIGN KEY (`conversation_id`) REFERENCES `chat_conversation` (`id`),
  CONSTRAINT `chat_message_sender_id_991c686c_fk_people_employee_id` FOREIGN KEY (`sender_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_message`
--

LOCK TABLES `chat_message` WRITE;
/*!40000 ALTER TABLE `chat_message` DISABLE KEYS */;
INSERT INTO `chat_message` VALUES (1,'2026-12-04 10:00:02.170184','2026-12-04 10:00:02.170204','Kabir, can you join the standup at 10:30?',1,7),(2,'2026-12-04 10:00:02.171700','2026-12-04 10:00:02.171714','Yes, I will be there. I have the payslip notes ready.',1,8),(3,'2026-12-04 10:00:02.175708','2026-12-04 10:00:02.175724','Please review Kabir\'s leave before Friday.',2,2),(4,'2026-12-04 10:00:02.177515','2026-12-04 10:00:02.177531','I will look at it this afternoon.',2,7),(5,'2026-12-04 10:00:18.823699','2026-12-04 10:00:18.823715','On my way to the standup.',1,8),(6,'2026-12-04 10:00:34.295012','2026-12-04 10:00:34.295037','Hello from Aisha, checking the new chat.',3,7),(7,'2026-12-04 10:08:11.071496','2026-12-04 10:08:11.071513','Hi',4,2);
/*!40000 ALTER TABLE `chat_message` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_admin_log`
--

DROP TABLE IF EXISTS `django_admin_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_admin_log` (
  `id` int NOT NULL AUTO_INCREMENT,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext COLLATE utf8mb4_unicode_ci,
  `object_repr` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `action_flag` smallint unsigned NOT NULL,
  `change_message` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `content_type_id` int DEFAULT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  KEY `django_admin_log_user_id_c564eba6_fk_accounts_user_id` (`user_id`),
  CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  CONSTRAINT `django_admin_log_user_id_c564eba6_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `django_admin_log_chk_1` CHECK ((`action_flag` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_admin_log`
--

LOCK TABLES `django_admin_log` WRITE;
/*!40000 ALTER TABLE `django_admin_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `django_admin_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_content_type`
--

DROP TABLE IF EXISTS `django_content_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_content_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `app_label` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`)
) ENGINE=InnoDB AUTO_INCREMENT=142 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_content_type`
--

LOCK TABLES `django_content_type` WRITE;
/*!40000 ALTER TABLE `django_content_type` DISABLE KEYS */;
INSERT INTO `django_content_type` VALUES (6,'accounts','permission'),(7,'accounts','role'),(9,'accounts','rolepermission'),(8,'accounts','user'),(10,'accounts','userrole'),(1,'admin','logentry'),(110,'assets','asset'),(112,'assets','assetassignment'),(111,'assets','assetcategory'),(126,'assets','assetconditionoption'),(127,'assets','assetidseries'),(113,'assets','assetrequest'),(129,'assets','assettype'),(128,'assets','assetunavailablereason'),(43,'attendance','attendanceday'),(37,'attendance','attendancepunch'),(38,'attendance','overtimerequest'),(39,'attendance','partialdayrequest'),(40,'attendance','regularizationrequest'),(41,'attendance','remoteworkrequest'),(42,'attendance','shiftassignment'),(3,'auth','group'),(2,'auth','permission'),(139,'chat','conversation'),(141,'chat','conversationmember'),(140,'chat','message'),(4,'contenttypes','contenttype'),(95,'engage','badge'),(97,'engage','poll'),(98,'engage','polloption'),(105,'engage','pollvote'),(99,'engage','post'),(100,'engage','postcomment'),(106,'engage','postreaction'),(101,'engage','praise'),(96,'engage','survey'),(104,'engage','surveyanswer'),(102,'engage','surveyquestion'),(103,'engage','surveyresponse'),(88,'expenses','advancerequest'),(84,'expenses','expensecategory'),(89,'expenses','expenseclaim'),(85,'expenses','expenseitem'),(86,'expenses','expensepolicy'),(87,'expenses','travelrequest'),(108,'helpdesk','ticket'),(107,'helpdesk','ticketcategory'),(109,'helpdesk','ticketcomment'),(90,'hiring','candidate'),(92,'hiring','interview'),(93,'hiring','jobopening'),(94,'hiring','offer'),(91,'hiring','pipelinestage'),(120,'learn','course'),(119,'learn','coursecategory'),(121,'learn','enrollment'),(45,'leave','compoffcredit'),(48,'leave','leavebalance'),(124,'leave','leaveencashment'),(47,'leave','leavenotify'),(46,'leave','leaverequest'),(44,'leave','leavetype'),(11,'organization','businessunit'),(12,'organization','capturesetting'),(13,'organization','company'),(14,'organization','companydocument'),(15,'organization','costcenter'),(22,'organization','department'),(16,'organization','designation'),(25,'organization','holiday'),(23,'organization','holidaycalendar'),(17,'organization','location'),(18,'organization','overtimepolicy'),(19,'organization','penalizationpolicy'),(20,'organization','shift'),(24,'organization','weeklyoffday'),(21,'organization','weeklyoffpattern'),(60,'payroll','adhoctransaction'),(59,'payroll','bonuspayout'),(131,'payroll','componentclaim'),(55,'payroll','employeesalary'),(64,'payroll','employeesalaryline'),(130,'payroll','form16release'),(136,'payroll','houseresidence'),(49,'payroll','incometaxslab'),(56,'payroll','loan'),(58,'payroll','loaninstallment'),(135,'payroll','othersourceincome'),(50,'payroll','paygroup'),(57,'payroll','payrollcycle'),(61,'payroll','payrollinput'),(62,'payroll','payslip'),(63,'payroll','payslipline'),(132,'payroll','previousincome'),(51,'payroll','professionaltaxslab'),(52,'payroll','salarycomponent'),(65,'payroll','salaryrevision'),(53,'payroll','salarystructure'),(66,'payroll','salarystructureline'),(67,'payroll','settlement'),(134,'payroll','sliprelease'),(54,'payroll','statutoryconfig'),(133,'payroll','taxdeclaration'),(26,'people','documenttype'),(28,'people','emergencycontact'),(27,'people','employee'),(35,'people','employeeaddress'),(36,'people','employeebank'),(29,'people','employeedocument'),(30,'people','employeepersonal'),(34,'people','exittask'),(31,'people','jobhistory'),(32,'people','onboardingtask'),(125,'people','profilechangerequest'),(33,'people','resignation'),(122,'people','welcomeanswer'),(123,'performance','agendatemplate'),(83,'performance','careerlevel'),(70,'performance','careerpath'),(137,'performance','competencyrequest'),(82,'performance','employeeskill'),(71,'performance','feedback'),(72,'performance','goal'),(74,'performance','growthitem'),(73,'performance','growthplan'),(75,'performance','keyresult'),(138,'performance','meetingaction'),(76,'performance','oneonone'),(77,'performance','performanceplan'),(78,'performance','plantask'),(79,'performance','review'),(81,'performance','reviewanswer'),(68,'performance','reviewcycle'),(80,'performance','reviewquestion'),(69,'performance','skill'),(114,'psa','client'),(115,'psa','project'),(118,'psa','projectmember'),(116,'psa','timesheet'),(117,'psa','timesheetentry'),(5,'sessions','session');
/*!40000 ALTER TABLE `django_content_type` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_migrations`
--

DROP TABLE IF EXISTS `django_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_migrations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `app` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `applied` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=48 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_migrations`
--

LOCK TABLES `django_migrations` WRITE;
/*!40000 ALTER TABLE `django_migrations` DISABLE KEYS */;
INSERT INTO `django_migrations` VALUES (1,'contenttypes','0001_initial','2026-11-30 11:53:56.161460'),(2,'contenttypes','0002_remove_content_type_name','2026-11-30 11:53:56.181816'),(3,'auth','0001_initial','2026-11-30 11:53:56.255291'),(4,'auth','0002_alter_permission_name_max_length','2026-11-30 11:53:56.270817'),(5,'auth','0003_alter_user_email_max_length','2026-11-30 11:53:56.273446'),(6,'auth','0004_alter_user_username_opts','2026-11-30 11:53:56.277141'),(7,'auth','0005_alter_user_last_login_null','2026-11-30 11:53:56.280974'),(8,'auth','0006_require_contenttypes_0002','2026-11-30 11:53:56.282607'),(9,'auth','0007_alter_validators_add_error_messages','2026-11-30 11:53:56.285321'),(10,'auth','0008_alter_user_username_max_length','2026-11-30 11:53:56.287897'),(11,'auth','0009_alter_user_last_name_max_length','2026-11-30 11:53:56.291844'),(12,'auth','0010_alter_group_name_max_length','2026-11-30 11:53:56.299028'),(13,'auth','0011_update_proxy_permissions','2026-11-30 11:53:56.302616'),(14,'auth','0012_alter_user_first_name_max_length','2026-11-30 11:53:56.305108'),(15,'accounts','0001_initial','2026-11-30 11:53:56.433252'),(16,'admin','0001_initial','2026-11-30 11:53:56.468232'),(17,'admin','0002_logentry_remove_auto_add','2026-11-30 11:53:56.472171'),(18,'admin','0003_logentry_add_action_flag_choices','2026-11-30 11:53:56.475858'),(19,'organization','0001_initial','2026-11-30 11:53:56.616145'),(20,'people','0001_initial','2026-11-30 11:53:57.111254'),(21,'assets','0001_initial','2026-11-30 11:53:57.245712'),(22,'attendance','0001_initial','2026-11-30 11:53:57.615283'),(23,'engage','0001_initial','2026-11-30 11:53:58.181993'),(24,'payroll','0001_initial','2026-11-30 11:53:59.196114'),(25,'expenses','0001_initial','2026-11-30 11:53:59.351927'),(26,'expenses','0002_initial','2026-11-30 11:53:59.594295'),(27,'helpdesk','0001_initial','2026-11-30 11:53:59.754736'),(28,'hiring','0001_initial','2026-11-30 11:54:00.095748'),(29,'learn','0001_initial','2026-11-30 11:54:00.190541'),(30,'leave','0001_initial','2026-11-30 11:54:00.476538'),(31,'performance','0001_initial','2026-11-30 11:54:01.587827'),(32,'psa','0001_initial','2026-11-30 11:54:01.926793'),(33,'sessions','0001_initial','2026-11-30 11:54:01.934602'),(34,'people','0002_welcomeanswer','2026-11-30 13:33:01.153595'),(35,'leave','0002_leavetype_policy_summary','2026-11-30 14:43:17.789896'),(36,'performance','0002_feedback_kind_agendatemplate','2026-11-30 14:50:40.693725'),(37,'performance','0003_goal_kra_fields','2026-11-30 15:03:20.008913'),(38,'attendance','0002_attendancepunch_review_status','2026-11-30 19:20:26.173404'),(39,'leave','0003_leaveencashment','2026-12-01 10:39:16.835854'),(40,'people','0003_profilechangerequest','2026-12-01 14:03:52.663384'),(41,'organization','0002_companydocument_size','2026-12-01 14:20:46.365081'),(42,'assets','0002_org_asset_workspace','2026-12-02 13:44:25.088607'),(43,'payroll','0002_my_pay','2026-12-03 09:52:00.057723'),(44,'payroll','0003_house_and_other_income','2026-12-03 13:37:18.230053'),(45,'performance','0004_meeting_action_and_competency_request','2026-12-04 08:12:46.593786'),(46,'engage','0002_poll_posted_on_wall','2026-12-04 09:12:34.871200'),(47,'chat','0001_initial','2026-12-04 10:00:01.748846');
/*!40000 ALTER TABLE `django_migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `django_session`
--

DROP TABLE IF EXISTS `django_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_session` (
  `session_key` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `session_data` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expire_date` datetime(6) NOT NULL,
  PRIMARY KEY (`session_key`),
  KEY `django_session_expire_date_a5c62663` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_session`
--

LOCK TABLES `django_session` WRITE;
/*!40000 ALTER TABLE `django_session` DISABLE KEYS */;
INSERT INTO `django_session` VALUES ('0331yzgcfvrkzth7um6o7ne65pryxdn5','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2v6:GEqqmL5HBJ83M8O6muYQv62LTmJCtMKsj3Vv7s-rNqc','2026-12-14 15:03:56.249881'),('038albiqo4t19vx2qas6f5fse6pdo20x','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ7Jl:EjgNazQKnZk6aFefTjgNyDcGEYN8IIMGsbwzs7eYm5Q','2026-12-17 13:57:49.983603'),('08j3yrb6kmccgf5h7aaaco7l6ztv5x4b','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8Vr:1JeZY1nyyCnMqROsD2_e3AZhwYBE_BqtcD9ktL9kTQs','2026-12-17 15:14:23.377608'),('0d6f17xqa7fpmzw74d6y3et5fbf0ad5k','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYOlK:Nuvm5KYLrdvcLWKZjsYE8KQRQAKSpNmCyXlQQTxo-QU','2026-12-15 14:23:18.050440'),('0e0m5o2qspfkywls9m6nz216r165mz13','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1VH:NPbOnzxDq82nb14rdBpsUyBbS1WUg3YCeDne00Nuhoo','2026-12-14 13:33:11.941457'),('0hsxltebip5i0aetplk0972jv6woaoxb','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1v2:TFvDw1KiXu2ubjn3Y3Of0gpiu8y67rIGV1Y9o4Zv1jo','2026-12-14 13:59:48.640431'),('0k74h7ai6r6ith8e2gx9utujf3oaoeiw','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2jH:a85RyJleIwwfy34GKsAL0SsqdtULQG91viexnIaUOkg','2026-12-14 14:51:43.932767'),('0ksmcg1okux2vp8rrbpmbzoov02hzrka','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOSn:00Hw3h0QXAmF1uu7L-NvSAlHBg6PXd0gpVfFcpKnygk','2026-12-15 14:04:09.288512'),('0m7xazdpgmmvctwly10migxrezspotme','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOoT:X1aawnomSFFq41YaWQV5I-pQ5nEtHuCT06JkvCFWNSw','2026-12-18 08:38:41.504952'),('0tl4grsldi3b7rjo073f4x5fsk0tvm5y','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYLh0:-Eu0STDtXR5ATZx0jiJgFv3DfH33b0U3xg4GziN4hCo','2026-12-15 11:06:38.221256'),('11jen7so1qqh24aj9wnrwb0gxxryflzu','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZB4A:maByeedgEbnXqK9NQE7vmXJa10-PFX6zeCVgbsG5EoU','2026-12-17 17:57:58.326500'),('17gfkmkaumckkl1swqne4o6x9670z2qt','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2QH:I_1ChOxgAdm5cdMGRO4CEpid0597_N0cB75u6xcHans','2026-12-14 14:32:05.295065'),('1cenh9fok317dk0pbimvk4zjaffts95z','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYMHT:81_bWtvGHk0K777LFP-YvZTGbJiYwCQSJhIxraSJGqk','2026-12-15 11:44:19.235732'),('1p0sa0g9z69liwjkgqrlvumalqs6ju2c','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2vt:LFnVV7O3MQat6eB3C_8EgDqdtL9nLhaZdWVFoNogrWU','2026-12-14 15:04:45.493190'),('20vybwgepsrla6ptpm9ux2hqko1fa2li','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1PR:Cj5fQbvulyTbqF5yJa5LUtYxb9Yr7HDMfmBy6kpy08Y','2026-12-14 13:27:09.564830'),('20zs7vgekise5zjiozsuuzmqmj22aube','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYihB:0Z7Eqg5YtbHKzLg_HuMBXuAanoH5NLkt0PzPVEkH4GA','2026-12-16 11:40:21.401523'),('247bnsmvqyj7rm92yc2i6ve2lvylbkmt','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYOj2:w3o6dOg0OT1p2C1CWWhUeU3EzgZE1L_EIuDFDuI-Kdo','2026-12-15 14:20:56.266989'),('24b3cxh396ab0p1cf1njtryuh8nvzs6e','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1I7:qiKh1aOe1803gbyH958X3MjJW-VgdVCQM_WLHMsvgv4','2026-12-14 13:19:35.130334'),('2e15emdq2js77yrahihq404tao1lrmpl','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYipg:NN7Szq6CnmFx5lYItPCUrwJBliT7CcZtLgGdnDd3H08','2026-12-16 11:49:08.047603'),('2f9gdyty5b94paxwvacm5tb68nzmt5i5','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ44F:k69ciYsJI7K_7BWAmmElqZM_PZBWaoq4r2dVs584mXs','2026-12-17 10:29:35.000181'),('2johrbkbo77jr1fa5cb3rt3yknallkbx','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4aN:ggyWRWFGSKoZ6h-JdJ3clYF4eQYUtQoYR7pf8kOATY4','2026-12-17 11:02:47.398226'),('35pxeawi4vxa2fts58inhxrc9l736tog','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPNn:u44A1vXf0qOavrY2TJcwDcAQT6RnrM1msi7KtbqBmMo','2026-12-18 09:15:11.757139'),('361u5gygfxz9fqhtyi8u8l5w0xwzzlf4','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPhw:05objydE_TmJIJOlSvnN9bYP9HD1j4wPejDbdVNdZI4','2026-12-18 09:36:00.352548'),('3kp6tp9pmz2nlb223l6blz0eb7krhcvz','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ6lG:aBCZVqEBM3ESO1viGWBn5F35_W1DcYPK90qUbUzJKwM','2026-12-17 13:22:10.493683'),('3ujmfpt0cmpkdro1bojzph5j60dbd14s','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlef:Aa6a3pRHbvf5NrXRnzzf5g5qj73S1R4rw1k1lFDngPw','2026-12-16 14:49:57.966317'),('47idysgfqulkpvvygmxzhksnbro01ywe','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4jC:Cc0k0FEX9nC0cdvUJbefy42Yc8i2UmMzlkR2uryeGFk','2026-12-17 11:11:54.301691'),('4i1h3ytitmss73r79vg37xaiszpudxpr','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZPmi:oLgAkQ8X0jqpdmDr-KhOlUJxXMC127ibfmInVnZYUXs','2026-12-18 09:40:56.390792'),('4mt5g5aoa1zy4ckrvak0lraalodqbtdu','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ82L:jkgU4gAZOB-GcDleAsssYctPIexb6hx2nRAsoRMyGcI','2026-12-17 14:43:53.156670'),('4rb4lhuye6ymrxeia5ooog2m79os6owf','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ70T:g4cilMTXoctUeEZE9dUTMpdbn83RG0MzNsseV0b4yBE','2026-12-17 13:37:53.973298'),('4rpgcxn5cgt0zb6e7ewfx97zxvnhlhgr','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYLh1:vbSEFnaqqlE9BUIOyHCo3OmQ5jvKFDWBm1J6egqPtHA','2026-12-15 11:06:39.103055'),('5d3jdze8r3fe747vl1xw23ejg8do7im5','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOjV:q34Y2rbWFSmvETp9xal9Xuiy71-GG1JJGsZfB6d8I7o','2026-12-18 08:33:33.689393'),('5dwut7umj4gqiwqvz05b40vezzww4d47','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYMBY:dP5SCm6Hutp1UFxzvBhD_ijfEIGiexdx23KLjiGz2nk','2026-12-15 11:38:12.469721'),('5gzu9w5mqye1sew641d4ltip1os8e60g','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlWM:YDA2o4zu84xLJ1DO9SqWaREJlyfnYQsDjPr2BAT2Iu0','2026-12-16 14:41:22.827155'),('5krd6nivtgzebrv5ba9nzyidurkukfb7','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOGy:n0kPOvqDr6lOWi39dRxINMWsape4SyqW9Qmy0d_7uo4','2026-12-15 13:51:56.918621'),('5ncwjiouaiqten6l2cuyh6mwlgrw99wq','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8DR:rVUuYjV2dyNuFriJ-MEzoNn_eTLj7acWQZEp235I7Bc','2026-12-17 14:55:21.009353'),('5uzb6i96gjnpakc6i95csq3q48a5qcfc','.eJxVjDsOwjAQBe_iGlnymvhDSc8ZrF3vBgeQLcVJFXF3iJQC2jczb1MJ16WktcucJlYXZdXpdyPMT6k74AfWe9O51WWeSO-KPmjXt8byuh7u30HBXr41ULZD9ALRsiNjXc7kYshyBkJABInBsA9GAIwfBWiMBsVbxwN7F9X7A-sROBE:1xZPmq:aysHRC9Qs7A2PfMujjRhP971r7cC6M2giAKdvUdaNnU','2026-12-18 09:41:04.529636'),('61fdr5d84h2zhf2glussq5sfl94adt5z','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ3UB:Pj9w8yxH81ag3zUJhBrXz2fCjQyDwT0fy31FntHSIuc','2026-12-17 09:52:19.607015'),('632h653i32llfg1skql2stgt25v13vpe','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZP3O:CxqfVE6XPshLtE_EwVQzWJdkgcokIHcjGtqmps6tWak','2026-12-18 08:54:06.396089'),('6639furlzsoyiwgscg6uom9fpvc1a65q','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOQ7:NssnQeS47osZ2ozMJUjFd39sbv5bZ9vlHu9raiCqVIw','2026-12-18 08:13:31.123015'),('6mk31satv0uyk7udcg4zl9ml9juv8smi','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlem:OV47cwhdhb_-Sn9LKSf0Lmm9QqILglmNoyvfb1CxxKU','2026-12-16 14:50:04.524421'),('6n47a993ese1yh8flccz0hsd8r2bal4z','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYkdN:Zy-5QJxzBu-OuAzgykPrfYTC9ub6Qr2Dk18R4-AE1-w','2026-12-16 13:44:33.756145'),('6pm47prblw1mfmhij6reqbi0bfxwsmde','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xXzxq:jox5aIzFaIXlJSkhS9lsROFxm437zGgX69ocn1DmBGA','2026-12-14 11:54:34.051475'),('6r3i9slzu0egam00m1notunjl13njon2','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYMHT:mNv-a-yCCQ4Qcbop31cIPRqD21BOu0aZYDO7CjuBBZ8','2026-12-15 11:44:19.293624'),('705q7bhhporpreevypz3m1pmwro9ofo9','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlBb:pRC7IFdQSWMG1XcEWsD2FSMrML-J9NkS9KYo5RRh2mc','2026-12-16 14:19:55.281720'),('78bd7efsy27txwnzwplxhdm9ezpp49so','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY35V:gnfljAQmiz3KqOTRJw87qZDT6ciuhKxR0snIR3PfIQ4','2026-12-14 15:14:41.175432'),('7bhf9lqei9hoqos0bd9go32333itykdz','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYihA:8OjvAnXVdT_o3kb_HYR7v_lH4c1mJZIA40zKzoxzWjA','2026-12-16 11:40:20.412756'),('7dshnuvon9wwhbhu0pp1fwg6lz1cv0nw','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZORE:SlRIrOJajnVSKWqmcgeQYsT2V_t8RlqMQEdRI988uV0','2026-12-18 08:14:40.040063'),('7iy12xww6pxj8vd02tn739g7cb2x1y2j','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2iH:CU5E_ANNNnHz-riqgYCN9XHPRysrb4lA0LXx5iBBCts','2026-12-14 14:50:41.097777'),('7n42okosfo9j64f91q0c0s1tfzvhfy18','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOuc:4SlJVhO7jzUG7WE9PCE1bkLp8CJXB5EJLq8ccSz_lQI','2026-12-15 14:32:54.479647'),('7ybseogremq2dc70dhjv73bi6pywpjdu','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOPf:-awKcdHPUL3xWhKKTC98Hq4SXgFmQu8-z5kBVYMZ2iM','2026-12-18 08:13:03.194720'),('812zii5uz1xare2322qidsbiyyv9d49x','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ42G:fgW-TY2k4MLTMzy1MDDKyDMP3uoCvlJsFdVEFM6Aj6k','2026-12-17 10:27:32.205831'),('82931aihghnphewq9bq7rpglel4l2d8i','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYPcU:d-lF28050HSnX35jXo6bD26aKdP31S21QY4RgA43FTg','2026-12-15 15:18:14.855757'),('835b80a5hqlhlck6dz9ojcujjgyyfnxv','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4es:3KmcmzjQdGe52YWbTEyRXfHa8A0UY55XnpCQg6khv04','2026-12-17 11:07:26.359966'),('85u67ytpovr9uowan053qrmkz25pefly','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY366:zu0Ta6pw-z5josY0J6DYoblZEY8922p38lZz8SAPb5M','2026-12-14 15:15:18.142016'),('8873liabxp8o07w93x0s5s9bqo6zansq','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8XX:BvhGG7h60Wl8d_y1WfAWBf_LDtNg4kPWgQDZOjmrvEI','2026-12-17 15:16:07.940020'),('89j7gv8dhnjcufquiyfe5j0bfk6e4h07','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOro:CMoePSfUnUeF0GJiQOB31-s2Gt152-rlParPMrnScxs','2026-12-18 08:42:08.497839'),('8cj6q9g5hm2c0uj6oqmodaqgp204cptx','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYl8l:j-r30Thx9-_U_qDxuqLAWK7SmUDm9EtNfso9LQahMnQ','2026-12-16 14:16:59.990798'),('8lptjw98yoo3bupl52dk7tod845fcqm7','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY34R:0E1_hn3GOkyiM42YIAXIajz0fAkiKsVUPO8aDK2r4qw','2026-12-14 15:13:35.418798'),('8mwd2cq67s91gvsfm5rrdwbuvypppjxe','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8WD:40YhyUX0VIz7uKBEiHWVZteP-7BhvcgTy8TM8Qid9-k','2026-12-17 15:14:45.195541'),('8vrr7235sivkfzrzrb826ecdvgp2dcw6','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPc8:6KwwNvVsT5vliD2tV04aqt7cvfCUBSGLvEr49YZJE40','2026-12-18 09:30:00.062580'),('8x5ff82thpc89zv2ncrkv1r0p6f3tgxa','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8PL:fdqflBDqQk7ZzkdXuzlnf2izPjgKwPtb1Ehtl6EebOU','2026-12-17 15:07:39.044053'),('969358xmme49r00ghi43cecrysdu9zwl','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4Um:qd5yaoOpHT8Y0EO8W8xPVl5djptJskwdisWycUMcJYQ','2026-12-17 10:57:00.780755'),('96ibh26ipd5k0kp892pz8stzukzjig5c','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPLQ:Kcw1z-ebpgdBZYeMMEhtzEuHIPDoVRNDZSfM9NmcHGI','2026-12-18 09:12:44.618544'),('9a6khx8pnofpj1vlyr9pfxokyk8ceogo','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOSd:eqMrm7e-rFPHPJlCJPu4AvHr86prI-KnOWkOJMTA0s8','2026-12-15 14:03:59.541908'),('9ds84491a9vgwqyg4kv6jg51dgb3638b','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYOj2:IKLzALHYYPAiwaibfv7bmAQKDFXGSDTVhyKOFIzhbUI','2026-12-15 14:20:56.208735'),('9gg57x4p58som4f4959gn472negbo84j','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZPhk:SLhouWU5Jtr1yoXJIQcw-NSb-tKzFWcDkODcHgkv1qk','2026-12-18 09:35:48.394502'),('a29lild4ahk5ntivgqiggt5w8eaepm79','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZPhw:XOTZJwtuKdefq0IVkrq_WFb6StWsHo_oeMPCjKiUFEw','2026-12-18 09:36:00.055773'),('a3cujcjoyqucw3cgat9b39hjx18vyzse','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlB5:0r315ffoBNuYCTMuU8zRCAL0GKDgSsrVKmyfbbxypKo','2026-12-16 14:19:23.798334'),('aiqndcqb65ft5jibe19gohr1zty2qind','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZQ6e:EC9GqQmOwgAjHXqdi0vmTC7KDbGZXOdm4AKVdNAq38s','2026-12-18 10:01:32.363121'),('bd9dk74z8761u0465isspzd7vutzpd06','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZUhb:IOSIEey3bjV_oQR4msdjr8x_LRkQuvplt1Skt_VALzs','2026-12-18 14:55:59.887298'),('bqca5gyvwxvypibxc9l21rnm780qb8bj','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZAkv:xlC4vghuTE05lPb0GADgUIwuqwiI61Jp1SZaoGv-QD0','2026-12-17 17:38:05.215417'),('bqsiyf0s1erxleczrokpmw3h4jos3ukr','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYLGp:WH2Z2R38jxwRDQ79dVckcz9VbKJE8TfpPtLv4hx5aL0','2026-12-15 10:39:35.160878'),('bv9jd8ytmokb6altveecbv7ph8r4vbfs','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZQFN:sefh_EDBQZpWfZZ36MM2z_HBNvv_fZnEtllS3gZOZvk','2026-12-18 10:10:33.276851'),('bx8l5g87lae0rp4guzk535xet2rd3y0t','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYLGX:yTAxjPHed2UUxpegYlyooZ7A-Ib5acBv8wheINitXxk','2026-12-15 10:39:17.200361'),('bxszkdj2tn1jfx7kxrg2oyxzdbu2v7sd','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ6zu:gH3DCJRnTmMilHJBSYoTC8aKMPqJHFukZWHafO43vdM','2026-12-17 13:37:18.633525'),('c8fwq1t4puxgc0odz5acfbpyzbj4tg1w','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPmq:2lmV00IGcyM8Bs4fJ2TOUMOAKbOO2l4-74r1NH9mpxo','2026-12-18 09:41:04.766800'),('cq48c72173q0cim4b3tufbjs7xpjww76','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2Y0:vMxtQIR3dmCUCliOMCdGE7riKuAHdhfDf5niuuxu1PQ','2026-12-14 14:40:04.280416'),('cz1lfn08uujar4gc4al9mln3240o2y8c','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2j1:VGO632ophsNKynFkodb53YI7iOtRN-T6Giujfl8IyLw','2026-12-14 14:51:27.026144'),('d5onakk6ce8231bwdsh6krctfeuhdc1o','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYLb2:FHm8Fj3F07A_w9-ZL1naKTcmJJpm8vUI2THROaetlv4','2026-12-15 11:00:28.579452'),('d7bwz7ln1b9xqryxmimxamqulp080bd6','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlRN:ACokvDJR549sOhF0LesSytmANbDWlI7cKYEjAJaMQuQ','2026-12-16 14:36:13.458649'),('dabadkg79stgar92zqcj72liiiy9rady','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYONF:CHfza2klaJa3ezQm1RbcSBxmj8usQKBheQGWY_iluJ0','2026-12-15 13:58:25.846321'),('dfk0z94bvx6bn98gnkz9p0ke29sb4pia','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZP46:kmqu9t3cnDqvL44q_4dPFLAzGc3XefKG35ypPBEW2Wk','2026-12-18 08:54:50.052899'),('dr52s59906w8kkiwojkn9c5k5d61lo26','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlgY:kNzdMz0RY3b0aedNqAJTIX4CCAMLUXTmT6tXZzQcMq4','2026-12-16 14:51:54.504579'),('dud73gpb7918brsrd8ko54mrnwp6sptt','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1g4:lO7jBD4lzVafRMoQxEZUqeWatCuIbb6E9s6QWTQUUSw','2026-12-14 13:44:20.345279'),('e2mi0vgxfdw93nrgskv6cipf2hz3jn4m','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2cy:v-HyxuTRlGLBcJMdAUH4schyschZ0D3lmdghClHO38k','2026-12-14 14:45:12.773306'),('e62z7wjre6koa0ccpl90v75mcqv8zolo','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZQ5k:jntR9Gp6wX52cuPn5gmAYU2gqHbQUpXX9KMARtC6de8','2026-12-18 10:00:36.833904'),('ebaemt0mcv7atbt61lsdtbx9ahqd4z7h','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlAl:nIuEC2F2xjmTeEl-66s0nqUSvOKvztr30alrkEumd9c','2026-12-16 14:19:03.150091'),('ebuc9ar6gz294y5jiw4ntnrlwf6kh83t','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZ4FY:VWvtPdZSKb2umShVqj9OFtBnRw6j7OqipT6hOzJn6AY','2026-12-17 10:41:16.948507'),('ed2p4jyfk0geso7sa0lrm0fyyzr9uupe','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYOGz:QtXY05t1TgEhHlSZfDu_oT0U-WEDRIUBKb3-g_O_BoE','2026-12-15 13:51:57.179189'),('egx6c74jd1kmdp55iz0s059ry17exuyg','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY34Z:TNHqtnirX8LJXz9to866bU_ltKXpdsfYZQwzGv6iVcI','2026-12-14 15:13:43.961821'),('elsof1ztgd5cxdwyla6iu52n69vvmmek','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYkdN:Hllmq_KZzEbS7sOCl4aZAprEWJMoSLQjQFy3eOkEhiM','2026-12-16 13:44:33.488629'),('eqizef6c54bahxr8emq9x3oxoct1zss4','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYOSd:j8hs1VvOQ6gzsUpqbutm2tPkQihgENJ0UkR0V6yQJDQ','2026-12-15 14:03:59.595775'),('etr8s3m0disvzcxz1tkmua5vv2cm8q7n','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOSd:eqMrm7e-rFPHPJlCJPu4AvHr86prI-KnOWkOJMTA0s8','2026-12-15 14:03:59.467167'),('ez9nwg37yeag9fb0b64xiajgavvb6mx1','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2ue:Vg-N8vZlt4qX6WEu56Oq8Ocrnw9LjdxPK2YnDn3pvdM','2026-12-14 15:03:28.545491'),('fhvqv93x8g27s28eo7orwfeiaq5ra0to','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZQ6t:ygfXW7sTzkCplIqIEdLc8rXmMYSohAlDniVLn7zgd8I','2026-12-18 10:01:47.771507'),('fpafxakhmfgviwl1fe4ekszmtiir2b3m','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOhd:QAFxXJl2IGGtJ3UOGguIBkTrihHKiFlKxX-si6MeNWs','2026-12-15 14:19:29.068461'),('fprj0f5wkpckdckm4cqtqmt6sxm0awtx','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYPcU:M_iKZTJTwkZo00a8fGg73kxDvH_UO9gJ62MJVHRIdLQ','2026-12-15 15:18:14.843851'),('frlq9y0zy61zk4cfcs493vnfcmu7ibw5','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZAkp:vIZgNweg6y-4xkGwsu13BwkvkZcgpkFFgZ0eD6rNxIo','2026-12-17 17:37:59.479860'),('fvas8dvn0pu7p1mhph4ocgw96uvi6is5','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY0wo:USRwu-MV8WrOPJGWewmWEKaBxVBy1fZaiOcMg20buUk','2026-12-14 12:57:34.711937'),('g8c3bxahd0zpkpyaij9c7vwsg3xuv8xp','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4a8:44kHqhGlN6oaKf-fe-6mYFIKJ8h7nqotVjN7_pU-bVM','2026-12-17 11:02:32.968299'),('gb740xt7kffs69qsb7o7pff5240aiag5','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ706:jPriTfahV5q_asx612DEdV_Eog6I8p0rAZpcFb2OWrA','2026-12-17 13:37:30.923470'),('gfraoe5srpjuplnqrwmgiglp1l375res','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZQ5S:fxSx9jNan1wygvBwHV_XI0F5BJvyh653ZvV15Tng_ac','2026-12-18 10:00:18.871255'),('ggpxwabcja9h4xg1em9cji2h5ssb27ny','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1DG:RkqA9XzJefL8MWIhik5cRiZD9IHIu8hty9vTlfPTbSw','2026-12-14 13:14:34.762928'),('gm2noqqf05d9vqgs8u2dd20n7w6tcdps','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ7d8:6YpHq2LJDLKtodTiXuD8g-yl7yApiuDneV6lOHZgPOM','2026-12-17 14:17:50.960666'),('gvdox32x68k6r9jtwgp86hj1n6sf099o','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2QC:vioM97StCN6soZQlKpC7BS6STXsEuR-SpA83CNnNrn4','2026-12-14 14:32:00.222927'),('h2ped025uh7l2ped77j370p6lqekykdn','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZQGC:UpurT8VMquIu16QedGUUl_dcIZvFwDAhcslqBXbV2ME','2026-12-18 10:11:24.857145'),('h8w39n3hk6jwa4ghk8xpfg6li7wtc2md','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYihA:mvdbw7qi2Z6ks116BENpQRaluDExDa_4eig1gjtykLc','2026-12-16 11:40:20.331418'),('hmdqeobmwj2r67qx4m5yyylcotdxpdtv','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlAb:unt2u7Ujl1BL97Uf1sHOnBYofiWRWUmfNZJs7Ooz69Y','2026-12-16 14:18:53.572128'),('ho3yhwmjhvu9bbaaldf2obow0x6i44i4','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYOn5:5Rf-UUBMFtANmhsO08D1cVy6jYlK_VZvc6RYz9MvnnQ','2026-12-15 14:25:07.687711'),('hrojqr0isblnpuxtxmqlmmgm95kyl8a1','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYMHa:6I0f__lyYVxmeAI9VHPmgsng0dDOyUHy3V5ta51uCxo','2026-12-15 11:44:26.704866'),('hz5kgwnpi8l4fh9txutda69b265vcweo','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlWF:71RnuL-9sCzxWSlutBDqAvpg0njedJyoW-3EVJL7A6Y','2026-12-16 14:41:15.635618'),('i5rvj9nnxhhz1is2f8m2453xvbgu4025','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZAv9:I0YlzH_adxG2gl0dVUzEfOcb3Pt-vEXAg7vL4OFQYWQ','2026-12-17 17:48:39.919210'),('i5syt1dqsnhqe1m5exbpiggf7zqszt40','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYONF:1AlHMyZ6QeAX7Xo4iqMXPiHH3vrIesRkj0lsl4hGSNo','2026-12-15 13:58:25.939337'),('i638bq75ernfadaagnj83lcljours0ul','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY16t:fNrFofTsWPkwMPTpDyG2R_HJSiGvfWdlN-9sCDCSOAw','2026-12-14 13:07:59.969549'),('il7kpg0y4raedzcrwjoq6olkktj39nen','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY0yO:QGpoKpBW_d_9bqiTHMlxJEJhfG2WFD0C1rrd9DqazAQ','2026-12-14 12:59:12.186329'),('ilbqj1886x4fwnjwo4vvk4pz8802zdij','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY0x4:R758TGIAyhV6lEGRLEiiXoQ3ZYX1Gsy3SOxYAmNtsro','2026-12-14 12:57:50.614747'),('j1mtr3au0n6dp9g6bb9482p0jdbz5qfl','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2BV:LFsRqWA7rcOPAztiD3QT1mjhwGcqqZkgXDhJhb1pbDo','2026-12-14 14:16:49.554046'),('j48x6lv5fu0pla9zcgxao75xt8gw0kiv','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYMBM:t_jeznL9b0oGaEN3ozckgqw1fikqGjrL0ZwIF6Bv2K8','2026-12-15 11:38:00.553107'),('j599qvhx9b3ibgdh19econdn60cyd33o','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY6S9:ye39Dmuss7mT-l7nfoTfHKo4zHDiK45EK0Kx1DGbofY','2026-12-14 18:50:17.756992'),('jrr64ri7dx6zxngw2c8bbz3bkdcgzx4k','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPmi:e1pYvDyvmFoGuA3OowDLl0NAeL1t7Gsd73o9VDG3swg','2026-12-18 09:40:56.658826'),('jx1yfaiqh347gdvbir4ptr5fu4tjxfyt','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY33K:oQaUNOhXMV3YH3k9_7HtSjec4VuoiYO_5lSRtWdFT7k','2026-12-14 15:12:26.678089'),('kdrojzi5ei867mihq96fgjj9n3j5ghg1','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYl5a:mqa2WaNxf0lJM-iz-A3lXXQ984Zszrpp42Vs4HvqzuI','2026-12-16 14:13:42.600154'),('kfcecayhakpwvqb461gx9zpha9kjm2sx','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4Ke:BgL0LUSknjEViTyxwqRYE4xcMn28h_eIJEggT7AaPKU','2026-12-17 10:46:32.839479'),('kkh0jvcbgftfxpy4lldck9dzmnz43xed','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZPmq:Psq9Ro8J2WXbFQko5VBfkuaytIOv_50RMsrJbyqZ7-0','2026-12-18 09:41:04.244730'),('ku7qgv7l6asqhkle7u051b2ycchswlun','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlDb:Z0Yef8XzP-1grPg0WGcOhAEgOfeGinJQ2YtyFbCOHyg','2026-12-16 14:21:59.847145'),('kwm2d4aw3yvwhqbz8o8sdn38jyvlgjoy','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2b8:ut5Ug1TBPzt-AdB_WYk36vbqrSX5rw6y-HqTInV9dyY','2026-12-14 14:43:18.193632'),('l35erne47ya7ppmqruvw8nhnn4nwy65w','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPGS:RXDD0oHCSUjDIn45NuTcNNH7BzuxnMgcHI4eVjtDHCE','2026-12-18 09:07:36.946187'),('l8cbgf8hxa25xuckjtqe36b3h98pjuc7','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4OD:u2S__Mv8HiIDdEvHmlD4pyQWSdJOkV9sHfZp9T74nFY','2026-12-17 10:50:13.287940'),('la5mwmzpzkh479o0ehjipkvuambbpxvk','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8O2:Gr0O8Jc66XKzTwzVQ00CmRNEF_hy1m5jmgC0kuougrs','2026-12-17 15:06:18.659020'),('lhcwnho1ux093chhkiip5ap60mxpnb94','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY3GY:NariWDxdMyQ4yL33nDfX5xk19MryHzJiXQobGXm_-r4','2026-12-14 15:26:06.630861'),('lspojdpig3mkv5034fcxv0fnwwxfvzd9','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYkeB:7f7uM1kp47JQLSXNYSW8mrDtqeysG1HWmw2plVpNh94','2026-12-16 13:45:23.528752'),('ltf8dpj3tx5kv9zw3uh2qma4lvo8bfpj','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYMHT:f_lqW6CbDplWy1fC9nx7LCvp5-VnIyhB0S3GsHhyEtw','2026-12-15 11:44:19.105158'),('lw2ecpmq6237lix7wd8in4zxz7v1eu8r','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY33f:z2WHtx35107bZbQvQ6yoqViufmyCp-he9Bn6ign-9lw','2026-12-14 15:12:47.576326'),('m6tyr70fem7lwuuk2coy0g5rtpwxrwx4','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8Zz:KSIonhXVPKHj7dUClrESsgn9QCaPchsB5_V0onKWbMI','2026-12-17 15:18:39.169105'),('mg4cfo0040txpu8zrx17192126w19qh9','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZObE:fOqRkuSnNRQyKjIQPeYHxNXfqFT4h0_6mBpOFLC3B6Y','2026-12-18 08:25:00.677763'),('mnpf694jxya18lfujlm5p0kdvmirqsqm','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ7TH:wHYt1YvcIebIo77RZUhvPr3afsU_OB1GcV-v43yIP5k','2026-12-17 14:07:39.967396'),('mu2vmjkboj3ox5khacs0tbjz6jl318au','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY34u:z8QkH8BGyJLmugFZvD4JswYJ-WnG3f2mCIlcasVbGto','2026-12-14 15:14:04.410926'),('mxgbqzbqsa5upc63uo7wzqftdeu36sp3','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4FY:Lwo140ul5T0ZOWrmhaIKWvr5z5gu79fTZcLYJ3wXbsw','2026-12-17 10:41:16.798174'),('n0065anwf74adebslr5on1w5jtk8wj3c','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ7BA:ggJKLR51bB22iPUTQP2hLyMVlgTyIp-1A8ssCKhU1Bc','2026-12-17 13:48:56.654770'),('n38xotpapu2v1hxbvxvy3z6crwu04zpe','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYMBM:fXtb8I0R6LsV3uZ5dN4u6gtDFOczgiFxQVk7FCj_Jao','2026-12-15 11:38:00.189038'),('ncpu0fii6qg1tww3d5if5dso7aa720z5','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ70H:Gt00ZNUAuM3unO7oHIENnkiGgJ-UbhMkZr4eFQemCzo','2026-12-17 13:37:41.323010'),('nix42xv0erznonswuxjjv95iv7945u0j','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOhO:JZg1hhjGPQ2kIqQhtJ6esHsunhuN8N2DkYIJzASpHGs','2026-12-15 14:19:14.024930'),('ntjetb71glhzjwanw9x7nmrzalb2ticb','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY0yE:BqiTn6kuVXl9_0BWFrdHdgPMBQPBD0_wW1Sp0QRoxvc','2026-12-14 12:59:02.381672'),('ogfl71ug4c5ri38d0605e8ww0re0o98s','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOSd:eqMrm7e-rFPHPJlCJPu4AvHr86prI-KnOWkOJMTA0s8','2026-12-15 14:03:59.495130'),('p11bdocqn0bdypg3scoo8h8wkdxynuts','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYOGz:x6C4eUR1df8kz8one1eeDgNDtHq_gNhlNSbRYr6UatY','2026-12-15 13:51:57.240766'),('p52pbp1sh4gd2385880xjqtzu6meol7c','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8Q7:9WzBbBXQjHvvXBh3cIvYqi4v9gjczbevSOmlFdYmbEI','2026-12-17 15:08:27.920050'),('p8bv2qop8nckjhj2ahs2zug86pitghxb','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY6SH:FcagyeTGhYQDYAZ0u_ZDCnCL3GDSOJMxXhcfeLu3k_s','2026-12-14 18:50:25.024782'),('pa8uiklqdmyvvlbzbifgxf4thz233089','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ88c:kxtgICK6cSKOlEu-n_qttWDYdIHjzeJuygXOvQi-_nU','2026-12-17 14:50:22.436364'),('ppi2f9y0u928fvuwxlxa7zg5bpdgkedy','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZPjE:6DrHmvc4jwYtna2yU2zkYAMv0YW7dS2pRzAS02kHab0','2026-12-18 09:37:20.186851'),('ptvtf11i9z7wi26c9jr9axiujloq7883','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOH6:r2_SDZsAM9AxqRc2Ias1h14qPxR6TdnwTqc4p5Y26yE','2026-12-15 13:52:04.630939'),('qa2jbkcbbnprb3rigdhp92r1mtl1y4fr','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY0wd:Y2jyfVSKGDNJYjQo-Ektee5Mgy3KDRybi_av10pYXJA','2026-12-14 12:57:23.965791'),('qjvi83fzcfabyrar2x6ppa13jkcc7wjg','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY6vg:LS0qtCzHq5U-KuHi6GAUmH5OiXItLwwOKeVgUaj8yaM','2026-12-14 19:20:48.546581'),('qm0x63bglquyexvdhjd6upbgyt7eowoo','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY6vK:KEK_-1_4OPj5DCv2vrlVsJOUnZQeIWJtZr_VQ-J7pkA','2026-12-14 19:20:26.599538'),('r8jy0ttmv8qjcfrflxlsyb7b4n02r31y','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOjd:hK61GkxhjSuR4z14sjX9jZJv3lzUnUZdCk0_ERa5a_o','2026-12-18 08:33:41.333510'),('ra311kqzp5f1zv6slwix5c1wvlap8ufs','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ70O:CRulmSkQOC_PYsJPJMv5ha4mQAI3mZz8Q3KU8zjxV54','2026-12-17 13:37:48.526864'),('raut7enf8fejzslf1iscygjolnf1v8y4','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4Ff:NlyaeFjQ-FfHBdamNr7zzttvl9hY2-njY7Aln2YOSKQ','2026-12-17 10:41:23.355649'),('rc3nhy0p9hz8wooumhzl2xcsucm7muhk','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2w8:ZSfdF-0G2vIYPBsziUy4RrE3Lz3xdFi39bYlNtuf8IQ','2026-12-14 15:05:00.978716'),('rdh9h2wip83czy0tnsnf74ng5iptmrb0','.eJxVjDsOwjAQBe_iGlnymvhDSc8ZrF3vBgeQLcVJFXF3iJQC2jczb1MJ16WktcucJlYXZdXpdyPMT6k74AfWe9O51WWeSO-KPmjXt8byuh7u30HBXr41ULZD9ALRsiNjXc7kYshyBkJABInBsA9GAIwfBWiMBsVbxwN7F9X7A-sROBE:1xZPhw:NvZ4HnvYt9zpPyHy8j4-LWCeiUgBtiggB614IbEsgp0','2026-12-18 09:36:00.598322'),('rkxt2b6qlwge4es5lv15ogw6cmi74caf','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOdR:LJkWO3hGj1lJBR5BNuqNLbFPjNEhl7axcHZOrqNASvQ','2026-12-18 08:27:17.977900'),('rzkobjzmp1j3e8cqaeihqgemv2vid9ge','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYMBM:-3RRc1Kblrbes9o8I9MkSlErk2O5mZNQK7siNc7eglQ','2026-12-15 11:38:00.035931'),('rzo2oa7u4x4he8a19huns9u2hxj9fbep','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPMF:zVqMSbfVE1oK2ss6C0GTCUylChBiKR7UcmLmzXQzX5U','2026-12-18 09:13:35.310077'),('s8jr5u0q41xhd17uwh76i7ra1mktp22c','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYLgr:rPRy7v3QJsbd9cetiyjfQv0qnvkMkSKkvUI3S2EfDNA','2026-12-15 11:06:29.342527'),('sssycxhs4g87zm9dm434ddeotmvao44j','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2un:bKBlNO12UrSHqmzf88TYUTLn-onr77qqzof9o763aRg','2026-12-14 15:03:37.287476'),('sv9p7vf18hvf5go2hhucf5rgiorg5m36','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xZQ5i:AAu3zWkm7HPgVQWqI3SiRN2TwCArxnxgldmf5EnDnGE','2026-12-18 10:00:34.361598'),('syrap015qpjo7mkzcg4krse64i3vyqjy','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ7wZ:krKvrkeC2xElIS-a0Kc8pUQFrSikmEW-ig2FGjK2qZ8','2026-12-17 14:37:55.727948'),('t3o4baw5450w8b2hhpycodml4bv1hl4j','.eJxVjEEOwiAQRe_C2hA6RQZcuu8ZyDCAVA0kpV0Z765NutDtf-_9l_C0rcVvPS1-juIizuL0uwXiR6o7iHeqtya51XWZg9wVedAupxbT83q4fweFevnWiVVEsDrwYILODiFbdohR0ziGMWubjdHAjg0ETBmcQg3KJCYGNIN4fwDpize3:1xYMBM:VyKA3jFDk-QghBvWm-ReHUcM_59Rb-5R4QX1lf8Cws0','2026-12-15 11:38:00.438855'),('t754a44gk96wlai2r71j7nbrjy7ozcw1','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOw5:a9OQWZL1pWGq9fnewNcSqn98SOT5cggA-11aBIETiqE','2026-12-18 08:46:33.340889'),('tc9mj0wd1dcbjwm0r1xxh3alw3pk5rw9','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYOgy:bUAXDGaLtfEgRrwDebzVGanNufQ72u3wI85pTi3psM4','2026-12-15 14:18:48.348338'),('tdtvf6cei7mrctiehcdcdc6v0y5p0uzp','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY6wj:eAd4rIjU7CUSTjI-0lgsEi_4sTi_BCZtioSgX-IGv5E','2026-12-14 19:21:53.376908'),('tjfj7zech8el14vp8rsfh8gefomsijsq','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4Z1:mKmzN60LMQt_KeMv-WDc9w6jmTgmlXZQb0KKznLAgQ8','2026-12-17 11:01:23.379174'),('tjxmb5v4naugkl39e7jz8ifo1cwwugtt','.eJxVjDsOwjAQBe_iGlnymvhDSc8ZrF3vBgeQLcVJFXF3iJQC2jczb1MJ16WktcucJlYXZdXpdyPMT6k74AfWe9O51WWeSO-KPmjXt8byuh7u30HBXr41ULZD9ALRsiNjXc7kYshyBkJABInBsA9GAIwfBWiMBsVbxwN7F9X7A-sROBE:1xZPmi:upPQl7DpVD-gEzWdNeyVUiMhTeddl7dGbfcwb2mN0EI','2026-12-18 09:40:56.922916'),('tpvk7akg21dqu5vyqxwgxp5nmy3sezcj','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYla2:_drxYHuNQP-OHljJiMLViqpZXEcGK6J1_17_VXpXNvQ','2026-12-16 14:45:10.978311'),('tqlqytw0j5jwdnyclxp7wkp7v1d63r34','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2w1:D5ecVIvipv3OqHGndIHxsPUyV91ngMwTIHa1GY2VSr8','2026-12-14 15:04:53.316091'),('tzltze5otzcqakafokptlbhm6m11e0m2','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYlAw:Kdr3AcEmFA9MezktLHvRmho6GnhFiTzCdXnPmVE0tAM','2026-12-16 14:19:14.978051'),('u59nah6b2jz4bf2u9a3cx817g5owyxjf','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY143:pK8ZD-61nKGvUR22OWZeyuT8tTlTDx7bwwrUQQPb9FA','2026-12-14 13:05:03.534958'),('uap2grw22fkqd3ilb2ir8ck4ueb0t5gp','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYik3:OQ7A4XdJsrZG4C8kWOz8KFijqXAY3yDjB67USjkw-Sg','2026-12-16 11:43:19.617175'),('ui1csary2uff2hbtoo9vqq0hytl49du1','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYOSd:Rw-_hP-PcbDwqBWffysQV_Bi_ZwgKyxbHCWLNv4g7hg','2026-12-15 14:03:59.566706'),('ujfrzi9si7i1hry5uqgcgl6lsri68waa','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZ3Ts:le1CDB13IUwio8utVsVXupvbOCoLc8vww6ceF12rYoM','2026-12-17 09:52:00.510454'),('uji3t6ppe64prxylby6lto99g0qdzib6','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8FD:8UOsXC9AR7o9ix9oiM7yiElucjcpg7MoZbY85GdUiBE','2026-12-17 14:57:11.733193'),('uqwip29w1lhhs53rnjo117b8rpcjh9xb','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ7wT:Fu1yOx8KWZDqz-YtHDVq9RoyIo-XTvIH4AdHRjeV8cg','2026-12-17 14:37:49.887914'),('urmhf61qw72rrc0p6el3d0tqhlidexcv','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1vL:-RVGWufN_OOYY-T_9kx4F-pwZI6BHus8_a1v3wyDCYY','2026-12-14 14:00:07.021779'),('uy44uq1ygtw4x25j3eex0kraz79uj0lr','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYLbA:aA8WhOtKH5nwW4aRCSa0JpkeK-i3MN6RM934QPGhEYY','2026-12-15 11:00:36.283292'),('uzpwnv50ppoujmgugce4r1cj824logsp','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ88k:yWkLFnkeWILIamVltTghre5ibESzZl4owIv7r1K_Vas','2026-12-17 14:50:30.202161'),('v16m4yuoreg3go76inxtq6jblf46h1rh','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYOix:jq1puRBBtMSdEGn-vc1lHuDQuA9hK7Pe6al9lRkjj34','2026-12-15 14:20:51.738365'),('v46g6fxcgnwx102xwtxrbphckgcguhjr','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ75u:c5egGdXbiv4QRRxCQYLuq7IPb8XdAW4BeX1hVPATl_c','2026-12-17 13:43:30.154365'),('v6yea6zxzrpjylbyw5l7jgmiolejl7be','.eJxVjEEOwiAQAP_C2RALC4JH730D2WVBqgaS0p6MfzckPeh1ZjJvEXDfSth7WsPC4ipAnH4ZYXymOgQ_sN6bjK1u60JyJPKwXc6N0-t2tH-Dgr2MLWS2k4opZ_YMCjTYzOhVJHRn0GTYe-cICQzplEhZdGzixbKDKZP4fAEEbzjR:1xYMBM:Ow1tOhpN1umkkfnBIGVKjpIz9ImZ6lk8zU2Nv5gzRLM','2026-12-15 11:38:00.323823'),('v89h5iznknl16k7omc4i9lflatsch5kz','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYONc:i3XFeC5S3M16OXU9dTlUOpj-XIY1ZzlqBi7CrM3gRPk','2026-12-15 13:58:48.720637'),('vk8r7st1eq4eqxjxlx6nsqq1f1v6aay8','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYOuX:bC2FEZFD79blgQmeV9sf-4QsXfLes3GHly-k3OX3obw','2026-12-15 14:32:49.053896'),('vqdmn957swdf1kitmipmpr0t9tfssxps','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1PZ:CA0QZeIqOyS5zZuPQARDDK07AiT-QkfrMnyfFFf8uU8','2026-12-14 13:27:17.445096'),('vugm4sd97bqmgxiajnn3n07g7afnlz8t','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1VD:vL43k75dxOFUThUOxws7nFwVPmIQuNFBhzWLYx1cIcU','2026-12-14 13:33:07.068883'),('w3fyfd2qa9bzio5a9ckfn1s8eywz7s5c','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4gC:0wg-OL4bvDMaudzd5rolck62teUfGrmu75jrjXeelck','2026-12-17 11:08:48.964490'),('w88s8tbhaomnkvk8ulevf8n0vv2nzrmh','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xYipl:cjMzMsnMo6px2xQlFc_EYHla0mPSgC6BIOn8FwRx0ZI','2026-12-16 11:49:13.300222'),('w97u3296458naucabqdop8qmm4fud5b7','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYLgr:jmMzTxNhs_cI1jcxHwTmERUhfIwlIlk1csuETVzR1lU','2026-12-15 11:06:29.497544'),('wg2h6jf5ipo89xu4pxwyp4s2m0qstjfo','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4Zz:GinbMkiQH5QtLPDQbbCmTBnU5cCVY6FgKUGYDbeu-uo','2026-12-17 11:02:23.980371'),('x2ffrk9jwfljp9f6g4jqz5bw86edd19n','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYOuW:xJXJEO2402YwiG4gk4ItI7J_C_jN46RVPBmXwpOluvU','2026-12-15 14:32:48.993428'),('xapmlupjpde55h9x85qfvmel2u5zjt4c','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4Zd:y4udIzowaFpt-SurVLBFADycJYbEGnn-nes6N4KFL6U','2026-12-17 11:02:01.275992'),('xdzf8zuq2m7eee0u4cvucccbur7q069v','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xYONi:Bbgowrh1mtIeVgDR4riBGue8g04qCRTQG12_p7hVNDk','2026-12-15 13:58:54.422276'),('xndd06fm16kv38mt4ea9a68et6qadk8o','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY16Z:17F8Shs6ByP20hFH1ubOFQ8AVaXXcM850RoECyew2W4','2026-12-14 13:07:39.332165'),('xvshuaqmz5hd71zg8plpzj55smo5f1f8','.eJxVjDsOwjAQBe_iGlnymvhDSc8ZrF3vBgeQLcVJFXF3iJQC2jczb1MJ16WktcucJlYXZdXpdyPMT6k74AfWe9O51WWeSO-KPmjXt8byuh7u30HBXr41ULZD9ALRsiNjXc7kYshyBkJABInBsA9GAIwfBWiMBsVbxwN7F9X7A-sROBE:1xZPhp:Iz5--_FNViLpL6l3Lyc9bsd7RQq-soDtXO_ybGSydK8','2026-12-18 09:35:53.734777'),('xwyj6xsr2h1vgv5ukbd71bay7ez5g3d3','.eJxVjDsOwjAQBe_iGlnxxj8o6XMGa71e4wCypTipEHeHSCmgfTPzXiLgtpawdV7CnMRFOHH63SLSg-sO0h3rrUlqdV3mKHdFHrTLqSV-Xg_376BgL9_6zDpno0aIOXIawHgE9qP17FLWSD4DWuIIrMlqQDKDV8pZbyKoREa8PwXzOGY:1xZUkT:uncqayj7KURT09B_Tp0ArrnJbJjctpmtEdScDbBGVaE','2026-12-18 14:58:57.607491'),('yaq73lbbo4a4kr1rtcgnibuoftp6utwl','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ8PB:-pHcUtbqy7Ie02oHla4Ow9WVUOzif50aFAPOA4SU8fo','2026-12-17 15:07:29.365657'),('yko2tmn09n9m652h2zn0ipaboj779rz1','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xZQ6N:xYpdwgrpOsEoAMqsO8f5GVhN66DdNq6spBh696HPziQ','2026-12-18 10:01:15.234378'),('yl9whqjz79vrv9yfyfqgu01c9ygoai4p','.eJxVjEEOwiAQRe_C2pBOaWfApXvP0DAwSNVAUtqV8e7apAvd_vfef6nJb2uetibLNEd1Vladfjf24SFlB_Huy63qUMu6zKx3RR-06WuN8rwc7t9B9i1_684Ad-DYUSQckgPqEwXn0KIZICU7Yk_s2XRoI4odxbI3QQiAGATV-wO-qjc1:1xYOh4:dpcgkJdGEukDtp_xdXfGep2gdomFOCQgIxk8skjL1r0','2026-12-15 14:18:54.968036'),('ynnfzji4383w0f0atcganwv52w547wy3','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY2uv:sBqxa6jWQnr2m2xUzpTmwdglGESEDhjEildRMgbbx_A','2026-12-14 15:03:45.127231'),('z3gv20eszrcei13jb59whay3dk3yiu4e','.eJxVjEEOwiAQAP_C2RALC4JH730D2WVBqgaS0p6MfzckPeh1ZjJvEXDfSth7WsPC4ipAnH4ZYXymOgQ_sN6bjK1u60JyJPKwXc6N0-t2tH-Dgr2MLWS2k4opZ_YMCjTYzOhVJHRn0GTYe-cICQzplEhZdGzixbKDKZP4fAEEbzjR:1xYLgr:NOJNCh_IsWHGS13ArKvUsDKhLDfvIKFaiHTxbkURMaY','2026-12-15 11:06:29.435797'),('zaq934inyynp3wsgwwnzjbd5j8jevwds','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ3Ts:U5imxDRoxm7nP7MvrfNtlNXnbPPWJ1XTvoy3UoQkRvc','2026-12-17 09:52:00.500833'),('zbl19u3q1a5bf4706meloyst4hlp1yzd','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZPhn:5fcT0lEzvuJU4k4lu_WJwJdqhRswktRbCugbK5caG34','2026-12-18 09:35:51.096366'),('zbzov6b22o0kr6nfug9r72ke4kch0seb','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOQH:IkD3cqk78BrQz8zFT7xoMcHks4zbNxreDwmFCH0YRNY','2026-12-18 08:13:41.696400'),('zddn84lujx1jf4g8ltvq6mwhism5oc36','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ4Zt:fhrPgX9-7wr23AL0PIucaj5AVNEy4H5fOKYFrdlP2Zs','2026-12-17 11:02:17.265117'),('zhod4v0oe90elik7ey6pf2u5gdj49zz0','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xY1Fx:fzNBS13B5EO-chxSEvK3vfNZ6XlO6kmh-CFqqZz_xlk','2026-12-14 13:17:21.038832'),('zj7wqh5chuka4ewlywtad1i3kny6vt8l','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZ6md:l5Gv_FkkD8M30nIqiJKn53HamKL33FoOkJDPFiixwDg','2026-12-17 13:23:35.679794'),('zmks153uizzoi9cpvmttskxo1tj50kkk','.eJxVjEsOwjAMBe-SNYrqFDcNS_Y9Q2XHNimgVupnhbg7VOoCtm9m3sv1tK2l3xad-0HcxQV3-t2Y8kPHHcidxtvk8zSu88B-V_xBF99Nos_r4f4dFFrKtzbWGAHawNYg1pRRIlTIlrmmJuQWtIpmKqkVjBCAk6A1CWuogp3VvT_yQTgI:1xZOvk:zsT5dZCW2vrK_QGPigKiQmCe__-L4LOnnuo1Sxo30G8','2026-12-18 08:46:12.275659');
/*!40000 ALTER TABLE `django_session` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_badge`
--

DROP TABLE IF EXISTS `engage_badge`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_badge` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_badge`
--

LOCK TABLES `engage_badge` WRITE;
/*!40000 ALTER TABLE `engage_badge` DISABLE KEYS */;
INSERT INTO `engage_badge` VALUES (1,'Ship it','Delivered something people can use'),(2,'Kindness','Made the week easier'),(3,'Craft','Raised the quality bar');
/*!40000 ALTER TABLE `engage_badge` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_poll`
--

DROP TABLE IF EXISTS `engage_poll`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_poll` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `question` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `closes_on` date NOT NULL,
  `author_id` bigint NOT NULL,
  `posted_on_wall` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `engage_poll_author_id_c54c19dc_fk_people_employee_id` (`author_id`),
  CONSTRAINT `engage_poll_author_id_c54c19dc_fk_people_employee_id` FOREIGN KEY (`author_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_poll`
--

LOCK TABLES `engage_poll` WRITE;
/*!40000 ALTER TABLE `engage_poll` DISABLE KEYS */;
INSERT INTO `engage_poll` VALUES (1,'2026-11-30 11:54:05.893493','2026-11-30 11:54:05.893502','Team lunch this Friday?','2026-11-28',2,1);
/*!40000 ALTER TABLE `engage_poll` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_polloption`
--

DROP TABLE IF EXISTS `engage_polloption`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_polloption` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `label` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` smallint unsigned NOT NULL,
  `poll_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `engage_polloption_poll_id_389bce8d_fk_engage_poll_id` (`poll_id`),
  CONSTRAINT `engage_polloption_poll_id_389bce8d_fk_engage_poll_id` FOREIGN KEY (`poll_id`) REFERENCES `engage_poll` (`id`),
  CONSTRAINT `engage_polloption_chk_1` CHECK ((`sort_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_polloption`
--

LOCK TABLES `engage_polloption` WRITE;
/*!40000 ALTER TABLE `engage_polloption` DISABLE KEYS */;
INSERT INTO `engage_polloption` VALUES (1,'Yes, Hyderabad office',1,1),(2,'I am remote that day',2,1);
/*!40000 ALTER TABLE `engage_polloption` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_pollvote`
--

DROP TABLE IF EXISTS `engage_pollvote`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_pollvote` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `employee_id` bigint NOT NULL,
  `option_id` bigint NOT NULL,
  `poll_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_poll_vote` (`poll_id`,`employee_id`),
  KEY `engage_pollvote_employee_id_3232a6ba_fk_people_employee_id` (`employee_id`),
  KEY `engage_pollvote_option_id_3215d2d7_fk_engage_polloption_id` (`option_id`),
  CONSTRAINT `engage_pollvote_employee_id_3232a6ba_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `engage_pollvote_option_id_3215d2d7_fk_engage_polloption_id` FOREIGN KEY (`option_id`) REFERENCES `engage_polloption` (`id`),
  CONSTRAINT `engage_pollvote_poll_id_a3766766_fk_engage_poll_id` FOREIGN KEY (`poll_id`) REFERENCES `engage_poll` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_pollvote`
--

LOCK TABLES `engage_pollvote` WRITE;
/*!40000 ALTER TABLE `engage_pollvote` DISABLE KEYS */;
/*!40000 ALTER TABLE `engage_pollvote` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_post`
--

DROP TABLE IF EXISTS `engage_post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_post` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_pinned` tinyint(1) NOT NULL,
  `author_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `engage_post_author_id_b8e647a9_fk_people_employee_id` (`author_id`),
  CONSTRAINT `engage_post_author_id_b8e647a9_fk_people_employee_id` FOREIGN KEY (`author_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_post`
--

LOCK TABLES `engage_post` WRITE;
/*!40000 ALTER TABLE `engage_post` DISABLE KEYS */;
INSERT INTO `engage_post` VALUES (1,'2026-11-30 11:54:05.891959','2026-11-30 11:54:05.891968','Foundation Day is a holiday on 11 November. The Hyderabad office reopens on the 12th.',1,2),(2,'2026-11-30 11:54:05.892622','2026-11-30 11:54:05.892630','Release support last Saturday was quiet because Vikram stayed on it. Thank you.',0,7);
/*!40000 ALTER TABLE `engage_post` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_postcomment`
--

DROP TABLE IF EXISTS `engage_postcomment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_postcomment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `author_id` bigint NOT NULL,
  `post_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `engage_postcomment_author_id_65dafb5b_fk_people_employee_id` (`author_id`),
  KEY `engage_postcomment_post_id_298054d5_fk_engage_post_id` (`post_id`),
  CONSTRAINT `engage_postcomment_author_id_65dafb5b_fk_people_employee_id` FOREIGN KEY (`author_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `engage_postcomment_post_id_298054d5_fk_engage_post_id` FOREIGN KEY (`post_id`) REFERENCES `engage_post` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_postcomment`
--

LOCK TABLES `engage_postcomment` WRITE;
/*!40000 ALTER TABLE `engage_postcomment` DISABLE KEYS */;
INSERT INTO `engage_postcomment` VALUES (1,'2026-11-30 11:54:05.892890','2026-11-30 11:54:05.892897','Happy to. The rollback notes are in the project.',10,2);
/*!40000 ALTER TABLE `engage_postcomment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_postreaction`
--

DROP TABLE IF EXISTS `engage_postreaction`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_postreaction` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `post_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_post_reaction` (`post_id`,`employee_id`),
  KEY `engage_postreaction_employee_id_f36b247f_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `engage_postreaction_employee_id_f36b247f_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `engage_postreaction_post_id_4635e13e_fk_engage_post_id` FOREIGN KEY (`post_id`) REFERENCES `engage_post` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_postreaction`
--

LOCK TABLES `engage_postreaction` WRITE;
/*!40000 ALTER TABLE `engage_postreaction` DISABLE KEYS */;
/*!40000 ALTER TABLE `engage_postreaction` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_praise`
--

DROP TABLE IF EXISTS `engage_praise`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_praise` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `message` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `author_id` bigint NOT NULL,
  `badge_id` bigint DEFAULT NULL,
  `recipient_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `engage_praise_author_id_796f8c15_fk_people_employee_id` (`author_id`),
  KEY `engage_praise_badge_id_f0efd17e_fk_engage_badge_id` (`badge_id`),
  KEY `engage_praise_recipient_id_17760140_fk_people_employee_id` (`recipient_id`),
  CONSTRAINT `engage_praise_author_id_796f8c15_fk_people_employee_id` FOREIGN KEY (`author_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `engage_praise_badge_id_f0efd17e_fk_engage_badge_id` FOREIGN KEY (`badge_id`) REFERENCES `engage_badge` (`id`),
  CONSTRAINT `engage_praise_recipient_id_17760140_fk_people_employee_id` FOREIGN KEY (`recipient_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_praise`
--

LOCK TABLES `engage_praise` WRITE;
/*!40000 ALTER TABLE `engage_praise` DISABLE KEYS */;
INSERT INTO `engage_praise` VALUES (1,'2026-11-30 11:54:05.893153','2026-11-30 11:54:05.893160','The payslip screen is the first one finance did not send back.',7,3,8);
/*!40000 ALTER TABLE `engage_praise` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_survey`
--

DROP TABLE IF EXISTS `engage_survey`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_survey` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `closes_on` date NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_survey`
--

LOCK TABLES `engage_survey` WRITE;
/*!40000 ALTER TABLE `engage_survey` DISABLE KEYS */;
INSERT INTO `engage_survey` VALUES (1,'2026-11-30 11:54:05.894930','2026-11-30 11:54:05.894940','November pulse','Five minutes on the month. Scores are 1 to 5.','open','2026-12-05');
/*!40000 ALTER TABLE `engage_survey` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_surveyanswer`
--

DROP TABLE IF EXISTS `engage_surveyanswer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_surveyanswer` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `score` smallint unsigned NOT NULL,
  `comment` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `question_id` bigint NOT NULL,
  `response_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_survey_answer` (`response_id`,`question_id`),
  KEY `engage_surveyanswer_question_id_87506fc8_fk_engage_su` (`question_id`),
  CONSTRAINT `engage_surveyanswer_question_id_87506fc8_fk_engage_su` FOREIGN KEY (`question_id`) REFERENCES `engage_surveyquestion` (`id`),
  CONSTRAINT `engage_surveyanswer_response_id_bcbdc9a1_fk_engage_su` FOREIGN KEY (`response_id`) REFERENCES `engage_surveyresponse` (`id`),
  CONSTRAINT `engage_surveyanswer_chk_1` CHECK ((`score` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_surveyanswer`
--

LOCK TABLES `engage_surveyanswer` WRITE;
/*!40000 ALTER TABLE `engage_surveyanswer` DISABLE KEYS */;
/*!40000 ALTER TABLE `engage_surveyanswer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_surveyquestion`
--

DROP TABLE IF EXISTS `engage_surveyquestion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_surveyquestion` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `prompt` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` smallint unsigned NOT NULL,
  `survey_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `engage_surveyquestion_survey_id_aa9cd8db_fk_engage_survey_id` (`survey_id`),
  CONSTRAINT `engage_surveyquestion_survey_id_aa9cd8db_fk_engage_survey_id` FOREIGN KEY (`survey_id`) REFERENCES `engage_survey` (`id`),
  CONSTRAINT `engage_surveyquestion_chk_1` CHECK ((`sort_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_surveyquestion`
--

LOCK TABLES `engage_surveyquestion` WRITE;
/*!40000 ALTER TABLE `engage_surveyquestion` DISABLE KEYS */;
INSERT INTO `engage_surveyquestion` VALUES (1,'I know what is expected of me',1,1),(2,'I can get help when I am stuck',2,1);
/*!40000 ALTER TABLE `engage_surveyquestion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `engage_surveyresponse`
--

DROP TABLE IF EXISTS `engage_surveyresponse`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `engage_surveyresponse` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `employee_id` bigint NOT NULL,
  `survey_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_survey_response` (`survey_id`,`employee_id`),
  KEY `engage_surveyresponse_employee_id_5d27de83_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `engage_surveyresponse_employee_id_5d27de83_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `engage_surveyresponse_survey_id_a3c7795e_fk_engage_survey_id` FOREIGN KEY (`survey_id`) REFERENCES `engage_survey` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `engage_surveyresponse`
--

LOCK TABLES `engage_surveyresponse` WRITE;
/*!40000 ALTER TABLE `engage_surveyresponse` DISABLE KEYS */;
/*!40000 ALTER TABLE `engage_surveyresponse` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses_advancerequest`
--

DROP TABLE IF EXISTS `expenses_advancerequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses_advancerequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `outstanding` decimal(12,2) NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `needed_by` date NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `expenses_advancerequ_employee_id_8717c871_fk_people_em` (`employee_id`),
  CONSTRAINT `expenses_advancerequ_employee_id_8717c871_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses_advancerequest`
--

LOCK TABLES `expenses_advancerequest` WRITE;
/*!40000 ALTER TABLE `expenses_advancerequest` DISABLE KEYS */;
INSERT INTO `expenses_advancerequest` VALUES (1,'2026-11-30 11:54:05.876296','2026-11-30 11:54:05.876305',20000.00,'Bengaluru client week',20000.00,'pending','2026-12-02',13);
/*!40000 ALTER TABLE `expenses_advancerequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses_expensecategory`
--

DROP TABLE IF EXISTS `expenses_expensecategory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses_expensecategory` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses_expensecategory`
--

LOCK TABLES `expenses_expensecategory` WRITE;
/*!40000 ALTER TABLE `expenses_expensecategory` DISABLE KEYS */;
INSERT INTO `expenses_expensecategory` VALUES (1,'2026-11-30 11:54:05.873445','2026-11-30 11:54:05.873461','Travel','travel'),(2,'2026-11-30 11:54:05.874392','2026-11-30 11:54:05.874407','Meals','meals');
/*!40000 ALTER TABLE `expenses_expensecategory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses_expenseclaim`
--

DROP TABLE IF EXISTS `expenses_expenseclaim`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses_expenseclaim` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(140) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `submitted_on` date NOT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  `pay_cycle_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `expenses_expenseclaim_approver_id_7e3a5f1d_fk_people_employee_id` (`approver_id`),
  KEY `expenses_expenseclaim_employee_id_7acbed91_fk_people_employee_id` (`employee_id`),
  KEY `expenses_expenseclai_pay_cycle_id_3f306da2_fk_payroll_p` (`pay_cycle_id`),
  CONSTRAINT `expenses_expenseclai_pay_cycle_id_3f306da2_fk_payroll_p` FOREIGN KEY (`pay_cycle_id`) REFERENCES `payroll_payrollcycle` (`id`),
  CONSTRAINT `expenses_expenseclaim_approver_id_7e3a5f1d_fk_people_employee_id` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `expenses_expenseclaim_employee_id_7acbed91_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses_expenseclaim`
--

LOCK TABLES `expenses_expenseclaim` WRITE;
/*!40000 ALTER TABLE `expenses_expenseclaim` DISABLE KEYS */;
INSERT INTO `expenses_expenseclaim` VALUES (1,'2026-11-30 11:54:05.875289','2026-11-30 11:54:05.875296','Client visit to Pune','approved','','2026-11-06',7,8,NULL),(2,'2026-11-30 11:54:05.875836','2026-12-01 11:44:19.262674','Team lunch','pending','','2026-11-22',7,11,NULL);
/*!40000 ALTER TABLE `expenses_expenseclaim` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses_expenseitem`
--

DROP TABLE IF EXISTS `expenses_expenseitem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses_expenseitem` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `spent_on` date NOT NULL,
  `merchant` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `note` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receipt` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` bigint NOT NULL,
  `claim_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `expenses_expenseitem_category_id_131b4192_fk_expenses_` (`category_id`),
  KEY `expenses_expenseitem_claim_id_5aed9929_fk_expenses_` (`claim_id`),
  CONSTRAINT `expenses_expenseitem_category_id_131b4192_fk_expenses_` FOREIGN KEY (`category_id`) REFERENCES `expenses_expensecategory` (`id`),
  CONSTRAINT `expenses_expenseitem_claim_id_5aed9929_fk_expenses_` FOREIGN KEY (`claim_id`) REFERENCES `expenses_expenseclaim` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses_expenseitem`
--

LOCK TABLES `expenses_expenseitem` WRITE;
/*!40000 ALTER TABLE `expenses_expenseitem` DISABLE KEYS */;
INSERT INTO `expenses_expenseitem` VALUES (1,'2026-11-04','IndiGo',6400.00,'Hyderabad to Pune','',1,1),(2,'2026-11-21','Chutneys',720.00,'','',2,2);
/*!40000 ALTER TABLE `expenses_expenseitem` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses_expensepolicy`
--

DROP TABLE IF EXISTS `expenses_expensepolicy`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses_expensepolicy` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `max_amount` decimal(10,2) NOT NULL,
  `receipt_required` tinyint(1) NOT NULL,
  `description` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `category_id` (`category_id`),
  CONSTRAINT `expenses_expensepoli_category_id_983aac56_fk_expenses_` FOREIGN KEY (`category_id`) REFERENCES `expenses_expensecategory` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses_expensepolicy`
--

LOCK TABLES `expenses_expensepolicy` WRITE;
/*!40000 ALTER TABLE `expenses_expensepolicy` DISABLE KEYS */;
INSERT INTO `expenses_expensepolicy` VALUES (1,'2026-11-30 11:54:05.874760','2026-11-30 11:54:05.874770',15000.00,1,'Client travel inside India.',1),(2,'2026-11-30 11:54:05.875044','2026-11-30 11:54:05.875052',800.00,0,'Team meals.',2);
/*!40000 ALTER TABLE `expenses_expensepolicy` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses_travelrequest`
--

DROP TABLE IF EXISTS `expenses_travelrequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses_travelrequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `origin` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `destination` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `depart_on` date NOT NULL,
  `return_on` date NOT NULL,
  `mode` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `estimate` decimal(12,2) NOT NULL,
  `purpose` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `expenses_travelreque_employee_id_46bd2ae2_fk_people_em` (`employee_id`),
  CONSTRAINT `expenses_travelreque_employee_id_46bd2ae2_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses_travelrequest`
--

LOCK TABLES `expenses_travelrequest` WRITE;
/*!40000 ALTER TABLE `expenses_travelrequest` DISABLE KEYS */;
INSERT INTO `expenses_travelrequest` VALUES (1,'2026-11-30 11:54:05.876667','2026-11-30 11:54:05.876674','Hyderabad','Bengaluru','2026-12-03','2026-12-05','flight',18000.00,'Quarterly review with Northwind Retail','pending',13);
/*!40000 ALTER TABLE `expenses_travelrequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `helpdesk_ticket`
--

DROP TABLE IF EXISTS `helpdesk_ticket`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `helpdesk_ticket` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `number` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `subject` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `priority` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `assignee_id` bigint DEFAULT NULL,
  `requester_id` bigint NOT NULL,
  `category_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `number` (`number`),
  KEY `helpdesk_ticket_assignee_id_fd8858a9_fk_people_employee_id` (`assignee_id`),
  KEY `helpdesk_ticket_requester_id_5facb4dc_fk_people_employee_id` (`requester_id`),
  KEY `helpdesk_ticket_category_id_f691e911_fk_helpdesk_` (`category_id`),
  CONSTRAINT `helpdesk_ticket_assignee_id_fd8858a9_fk_people_employee_id` FOREIGN KEY (`assignee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `helpdesk_ticket_category_id_f691e911_fk_helpdesk_` FOREIGN KEY (`category_id`) REFERENCES `helpdesk_ticketcategory` (`id`),
  CONSTRAINT `helpdesk_ticket_requester_id_5facb4dc_fk_people_employee_id` FOREIGN KEY (`requester_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `helpdesk_ticket`
--

LOCK TABLES `helpdesk_ticket` WRITE;
/*!40000 ALTER TABLE `helpdesk_ticket` DISABLE KEYS */;
INSERT INTO `helpdesk_ticket` VALUES (1,'2026-11-30 11:54:05.882043','2026-11-30 11:54:05.882054','TKT-1001','TDS looks higher than last month','October TDS jumped. Can someone walk me through the slab?','medium','open',5,11,1),(2,'2026-11-30 11:54:05.883177','2026-11-30 11:54:05.883184','TKT-1002','Laptop battery under an hour','The assigned laptop dies before lunch.','high','in_progress',4,10,2);
/*!40000 ALTER TABLE `helpdesk_ticket` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `helpdesk_ticketcategory`
--

DROP TABLE IF EXISTS `helpdesk_ticketcategory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `helpdesk_ticketcategory` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sla_hours` smallint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  CONSTRAINT `helpdesk_ticketcategory_chk_1` CHECK ((`sla_hours` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `helpdesk_ticketcategory`
--

LOCK TABLES `helpdesk_ticketcategory` WRITE;
/*!40000 ALTER TABLE `helpdesk_ticketcategory` DISABLE KEYS */;
INSERT INTO `helpdesk_ticketcategory` VALUES (1,'Payroll',16),(2,'IT',8),(3,'HR policy',24);
/*!40000 ALTER TABLE `helpdesk_ticketcategory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `helpdesk_ticketcomment`
--

DROP TABLE IF EXISTS `helpdesk_ticketcomment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `helpdesk_ticketcomment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_internal` tinyint(1) NOT NULL,
  `author_id` bigint NOT NULL,
  `ticket_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `helpdesk_ticketcomment_author_id_4f313b97_fk_people_employee_id` (`author_id`),
  KEY `helpdesk_ticketcomment_ticket_id_db78abb4_fk_helpdesk_ticket_id` (`ticket_id`),
  CONSTRAINT `helpdesk_ticketcomment_author_id_4f313b97_fk_people_employee_id` FOREIGN KEY (`author_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `helpdesk_ticketcomment_ticket_id_db78abb4_fk_helpdesk_ticket_id` FOREIGN KEY (`ticket_id`) REFERENCES `helpdesk_ticket` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `helpdesk_ticketcomment`
--

LOCK TABLES `helpdesk_ticketcomment` WRITE;
/*!40000 ALTER TABLE `helpdesk_ticketcomment` DISABLE KEYS */;
INSERT INTO `helpdesk_ticketcomment` VALUES (1,'2026-11-30 11:54:05.882890','2026-11-30 11:54:05.882898','Checking the new-regime estimate on your payslip.',0,5,1);
/*!40000 ALTER TABLE `helpdesk_ticketcomment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hiring_candidate`
--

DROP TABLE IF EXISTS `hiring_candidate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hiring_candidate` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `full_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `source` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `current_company` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `experience_years` decimal(4,1) NOT NULL,
  `notice_days` smallint unsigned NOT NULL,
  `in_talent_pool` tinyint(1) NOT NULL,
  `job_id` bigint DEFAULT NULL,
  `stage_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `hiring_candidate_job_id_2e9da3f5_fk_hiring_jobopening_id` (`job_id`),
  KEY `hiring_candidate_stage_id_2a488f96_fk_hiring_pipelinestage_id` (`stage_id`),
  CONSTRAINT `hiring_candidate_job_id_2e9da3f5_fk_hiring_jobopening_id` FOREIGN KEY (`job_id`) REFERENCES `hiring_jobopening` (`id`),
  CONSTRAINT `hiring_candidate_stage_id_2a488f96_fk_hiring_pipelinestage_id` FOREIGN KEY (`stage_id`) REFERENCES `hiring_pipelinestage` (`id`),
  CONSTRAINT `hiring_candidate_chk_1` CHECK ((`notice_days` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hiring_candidate`
--

LOCK TABLES `hiring_candidate` WRITE;
/*!40000 ALTER TABLE `hiring_candidate` DISABLE KEYS */;
INSERT INTO `hiring_candidate` VALUES (1,'2026-11-30 11:54:05.888505','2026-11-30 11:54:05.888513','Aditi Rao','aditi.rao@example.com','+91 9811110001','Referral','Northwind',4.5,30,0,1,3),(2,'2026-11-30 11:54:05.889387','2026-12-03 15:33:23.176516','Nikhil Verma','nikhil.verma@example.com','','LinkedIn','',3.0,60,0,1,2),(3,'2026-11-30 11:54:05.889680','2026-11-30 11:54:05.889687','Sana Iqbal','sana.iqbal@example.com','','Naukri','',6.0,30,0,2,4),(4,'2026-11-30 11:54:05.889883','2026-11-30 11:54:05.889889','Omar Farooq','omar.farooq@example.com','','Talent pool','',8.0,30,1,NULL,1),(6,'2026-12-03 17:40:26.270514','2026-12-03 17:40:36.779546','Ankit','ankit.abc@gmail.com','9999999999','LinkedIn','Accenture',2.0,30,0,3,2);
/*!40000 ALTER TABLE `hiring_candidate` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hiring_interview`
--

DROP TABLE IF EXISTS `hiring_interview`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hiring_interview` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `round_name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `scheduled_at` datetime(6) NOT NULL,
  `mode` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `score` decimal(3,1) DEFAULT NULL,
  `feedback` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `candidate_id` bigint NOT NULL,
  `interviewer_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `hiring_interview_candidate_id_b7cea2cd_fk_hiring_candidate_id` (`candidate_id`),
  KEY `hiring_interview_interviewer_id_415acdac_fk_people_employee_id` (`interviewer_id`),
  CONSTRAINT `hiring_interview_candidate_id_b7cea2cd_fk_hiring_candidate_id` FOREIGN KEY (`candidate_id`) REFERENCES `hiring_candidate` (`id`),
  CONSTRAINT `hiring_interview_interviewer_id_415acdac_fk_people_employee_id` FOREIGN KEY (`interviewer_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hiring_interview`
--

LOCK TABLES `hiring_interview` WRITE;
/*!40000 ALTER TABLE `hiring_interview` DISABLE KEYS */;
INSERT INTO `hiring_interview` VALUES (1,'2026-11-30 11:54:05.890130','2026-11-30 11:54:05.890138','Hiring manager','2026-11-28 05:30:00.000000','video','scheduled',NULL,'',1,7);
/*!40000 ALTER TABLE `hiring_interview` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hiring_jobopening`
--

DROP TABLE IF EXISTS `hiring_jobopening`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hiring_jobopening` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employment_type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `openings` smallint unsigned NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `closes_on` date DEFAULT NULL,
  `department_id` bigint NOT NULL,
  `hiring_manager_id` bigint NOT NULL,
  `location_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `hiring_jobopening_department_id_18e8e699_fk_organizat` (`department_id`),
  KEY `hiring_jobopening_hiring_manager_id_60a7f9f4_fk_people_em` (`hiring_manager_id`),
  KEY `hiring_jobopening_location_id_d0910c5c_fk_organizat` (`location_id`),
  CONSTRAINT `hiring_jobopening_department_id_18e8e699_fk_organizat` FOREIGN KEY (`department_id`) REFERENCES `organization_department` (`id`),
  CONSTRAINT `hiring_jobopening_hiring_manager_id_60a7f9f4_fk_people_em` FOREIGN KEY (`hiring_manager_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `hiring_jobopening_location_id_d0910c5c_fk_organizat` FOREIGN KEY (`location_id`) REFERENCES `organization_location` (`id`),
  CONSTRAINT `hiring_jobopening_chk_1` CHECK ((`openings` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hiring_jobopening`
--

LOCK TABLES `hiring_jobopening` WRITE;
/*!40000 ALTER TABLE `hiring_jobopening` DISABLE KEYS */;
INSERT INTO `hiring_jobopening` VALUES (1,'2026-11-30 11:54:05.887915','2026-11-30 11:54:05.887928','Backend engineer','full_time',2,'open','Django and MySQL. You will build the internal tools the people team actually uses.',NULL,4,7,1),(2,'2026-11-30 11:54:05.888241','2026-11-30 11:54:05.888249','HR generalist','full_time',1,'open','Full-cycle hiring plus employee relations for a 20-person company.',NULL,2,4,1),(3,'2026-12-03 15:32:04.101400','2026-12-03 15:32:04.101418','SEO manager','full_time',1,'open','SEO',NULL,4,2,2);
/*!40000 ALTER TABLE `hiring_jobopening` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hiring_offer`
--

DROP TABLE IF EXISTS `hiring_offer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hiring_offer` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `annual_ctc` decimal(12,2) NOT NULL,
  `joining_date` date NOT NULL,
  `offered_on` date DEFAULT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `candidate_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `candidate_id` (`candidate_id`),
  CONSTRAINT `hiring_offer_candidate_id_d777aeec_fk_hiring_candidate_id` FOREIGN KEY (`candidate_id`) REFERENCES `hiring_candidate` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hiring_offer`
--

LOCK TABLES `hiring_offer` WRITE;
/*!40000 ALTER TABLE `hiring_offer` DISABLE KEYS */;
INSERT INTO `hiring_offer` VALUES (1,'2026-11-30 11:54:05.890973','2026-11-30 11:54:05.890983',1500000.00,'2027-01-05',NULL,'pending','',3);
/*!40000 ALTER TABLE `hiring_offer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hiring_pipelinestage`
--

DROP TABLE IF EXISTS `hiring_pipelinestage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `hiring_pipelinestage` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` smallint unsigned NOT NULL,
  `is_terminal` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`),
  CONSTRAINT `hiring_pipelinestage_chk_1` CHECK ((`sort_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hiring_pipelinestage`
--

LOCK TABLES `hiring_pipelinestage` WRITE;
/*!40000 ALTER TABLE `hiring_pipelinestage` DISABLE KEYS */;
INSERT INTO `hiring_pipelinestage` VALUES (1,'Sourced','sourced',1,0),(2,'Screening','screening',2,0),(3,'Interview','interview',3,0),(4,'Offer','offer',4,0),(5,'Hired','hired',5,1),(6,'Rejected','rejected',6,1);
/*!40000 ALTER TABLE `hiring_pipelinestage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `learn_course`
--

DROP TABLE IF EXISTS `learn_course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `learn_course` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `summary` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `duration_hours` decimal(5,1) NOT NULL,
  `level` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `learn_course_category_id_3fa11f44_fk_learn_coursecategory_id` (`category_id`),
  CONSTRAINT `learn_course_category_id_3fa11f44_fk_learn_coursecategory_id` FOREIGN KEY (`category_id`) REFERENCES `learn_coursecategory` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `learn_course`
--

LOCK TABLES `learn_course` WRITE;
/*!40000 ALTER TABLE `learn_course` DISABLE KEYS */;
INSERT INTO `learn_course` VALUES (1,'2026-11-30 11:54:05.907988','2026-11-30 11:54:05.908002','POSH at TIF','What to do when a colleague raises a concern, and what never to do.',1.5,'core',1),(2,'2026-11-30 11:54:05.908445','2026-11-30 11:54:05.908454','Writing a useful status','A Friday note that a manager can act on.',1.0,'intro',2);
/*!40000 ALTER TABLE `learn_course` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `learn_coursecategory`
--

DROP TABLE IF EXISTS `learn_coursecategory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `learn_coursecategory` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `learn_coursecategory`
--

LOCK TABLES `learn_coursecategory` WRITE;
/*!40000 ALTER TABLE `learn_coursecategory` DISABLE KEYS */;
INSERT INTO `learn_coursecategory` VALUES (1,'Compliance'),(2,'Craft');
/*!40000 ALTER TABLE `learn_coursecategory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `learn_enrollment`
--

DROP TABLE IF EXISTS `learn_enrollment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `learn_enrollment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `progress_percent` smallint unsigned NOT NULL,
  `completed_on` date DEFAULT NULL,
  `course_id` bigint NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_enrollment` (`employee_id`,`course_id`),
  KEY `learn_enrollment_course_id_e44894b1_fk_learn_course_id` (`course_id`),
  CONSTRAINT `learn_enrollment_course_id_e44894b1_fk_learn_course_id` FOREIGN KEY (`course_id`) REFERENCES `learn_course` (`id`),
  CONSTRAINT `learn_enrollment_employee_id_ab5b4fee_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `learn_enrollment_chk_1` CHECK ((`progress_percent` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `learn_enrollment`
--

LOCK TABLES `learn_enrollment` WRITE;
/*!40000 ALTER TABLE `learn_enrollment` DISABLE KEYS */;
INSERT INTO `learn_enrollment` VALUES (1,'2026-11-30 11:54:05.908704','2026-11-30 11:54:05.908714','in_progress',50,NULL,1,10),(2,'2026-11-30 11:54:05.908965','2026-11-30 11:54:05.908972','completed',100,'2026-04-12',1,2);
/*!40000 ALTER TABLE `learn_enrollment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_compoffcredit`
--

DROP TABLE IF EXISTS `leave_compoffcredit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_compoffcredit` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `worked_date` date NOT NULL,
  `days` decimal(4,2) NOT NULL,
  `expires_on` date NOT NULL,
  `reason` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `leave_compoffcredit_employee_id_8ddbde27_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `leave_compoffcredit_employee_id_8ddbde27_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_compoffcredit`
--

LOCK TABLES `leave_compoffcredit` WRITE;
/*!40000 ALTER TABLE `leave_compoffcredit` DISABLE KEYS */;
/*!40000 ALTER TABLE `leave_compoffcredit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_leavebalance`
--

DROP TABLE IF EXISTS `leave_leavebalance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_leavebalance` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `year` smallint unsigned NOT NULL,
  `opening` decimal(6,2) NOT NULL,
  `accrued` decimal(6,2) NOT NULL,
  `used` decimal(6,2) NOT NULL,
  `pending` decimal(6,2) NOT NULL,
  `employee_id` bigint NOT NULL,
  `leave_type_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_leave_balance` (`employee_id`,`leave_type_id`,`year`),
  KEY `leave_leavebalance_leave_type_id_a8da0788_fk_leave_leavetype_id` (`leave_type_id`),
  CONSTRAINT `leave_leavebalance_employee_id_6aa4c408_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `leave_leavebalance_leave_type_id_a8da0788_fk_leave_leavetype_id` FOREIGN KEY (`leave_type_id`) REFERENCES `leave_leavetype` (`id`),
  CONSTRAINT `leave_leavebalance_chk_1` CHECK ((`year` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=102 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_leavebalance`
--

LOCK TABLES `leave_leavebalance` WRITE;
/*!40000 ALTER TABLE `leave_leavebalance` DISABLE KEYS */;
INSERT INTO `leave_leavebalance` VALUES (1,'2026-11-30 11:54:02.664406','2026-11-30 11:54:02.664415',2026,8.00,0.00,0.00,0.00,1,1),(2,'2026-11-30 11:54:02.664900','2026-11-30 11:54:02.664917',2026,7.00,0.00,0.00,0.00,1,2),(3,'2026-11-30 11:54:02.665227','2026-11-30 11:54:02.665236',2026,18.00,0.00,0.00,0.00,1,3),(5,'2026-11-30 11:54:02.846368','2026-11-30 11:54:02.846380',2026,8.00,0.00,0.00,0.00,2,1),(6,'2026-11-30 11:54:02.846669','2026-11-30 11:54:02.846680',2026,7.00,0.00,0.00,0.00,2,2),(7,'2026-11-30 11:54:02.846996','2026-11-30 11:54:02.847012',2026,18.00,0.00,0.00,0.00,2,3),(9,'2026-11-30 11:54:03.026463','2026-11-30 11:54:03.026474',2026,8.00,0.00,0.00,0.00,3,1),(10,'2026-11-30 11:54:03.026707','2026-11-30 11:54:03.026718',2026,7.00,0.00,0.00,0.00,3,2),(11,'2026-11-30 11:54:03.026924','2026-11-30 11:54:03.026932',2026,18.00,0.00,0.00,0.00,3,3),(13,'2026-11-30 11:54:03.206290','2026-12-01 10:39:17.397424',2026,8.00,0.00,0.00,0.00,4,1),(14,'2026-11-30 11:54:03.206502','2026-11-30 11:54:03.206511',2026,7.00,0.00,0.00,0.00,4,2),(15,'2026-11-30 11:54:03.206694','2026-11-30 11:54:03.206701',2026,18.00,0.00,0.00,0.00,4,3),(17,'2026-11-30 11:54:03.386299','2026-11-30 11:54:03.386306',2026,8.00,0.00,0.00,0.00,5,1),(18,'2026-11-30 11:54:03.386510','2026-11-30 11:54:03.386519',2026,7.00,0.00,0.00,0.00,5,2),(19,'2026-11-30 11:54:03.386710','2026-11-30 11:54:03.386717',2026,18.00,0.00,0.00,0.00,5,3),(21,'2026-11-30 11:54:03.566312','2026-11-30 11:54:03.566319',2026,8.00,0.00,0.00,0.00,6,1),(22,'2026-11-30 11:54:03.566539','2026-11-30 11:54:03.566548',2026,7.00,0.00,0.00,0.00,6,2),(23,'2026-11-30 11:54:03.566753','2026-11-30 11:54:03.566761',2026,18.00,0.00,0.00,0.00,6,3),(25,'2026-11-30 11:54:03.746205','2026-11-30 11:54:03.746213',2026,8.00,0.00,0.00,0.00,7,1),(26,'2026-11-30 11:54:03.746389','2026-11-30 11:54:03.746396',2026,7.00,0.00,0.00,0.00,7,2),(27,'2026-11-30 11:54:03.746610','2026-11-30 11:54:03.746617',2026,18.00,0.00,0.00,0.00,7,3),(29,'2026-11-30 11:54:03.925407','2026-11-30 11:54:03.925415',2026,8.00,0.00,1.00,0.00,8,1),(30,'2026-11-30 11:54:03.925636','2026-11-30 11:54:03.925643',2026,7.00,0.00,0.00,0.00,8,2),(31,'2026-11-30 11:54:03.925804','2026-11-30 11:54:03.925810',2026,18.00,0.00,0.00,0.00,8,3),(33,'2026-11-30 11:54:04.104190','2026-11-30 11:54:04.104196',2026,8.00,0.00,0.00,0.00,9,1),(34,'2026-11-30 11:54:04.104372','2026-11-30 11:54:04.104379',2026,7.00,0.00,0.00,0.00,9,2),(35,'2026-11-30 11:54:04.104534','2026-11-30 11:54:04.104540',2026,18.00,0.00,0.00,0.00,9,3),(37,'2026-11-30 11:54:04.286014','2026-11-30 11:54:04.286021',2026,8.00,0.00,0.00,0.00,10,1),(38,'2026-11-30 11:54:04.286231','2026-11-30 11:54:04.286237',2026,7.00,0.00,0.00,0.00,10,2),(39,'2026-11-30 11:54:04.286406','2026-11-30 11:54:04.286432',2026,18.00,0.00,0.00,0.00,10,3),(41,'2026-11-30 11:54:04.465004','2026-11-30 11:54:04.465012',2026,8.00,0.00,0.00,2.00,11,1),(42,'2026-11-30 11:54:04.465179','2026-11-30 11:54:04.465186',2026,7.00,0.00,0.00,0.00,11,2),(43,'2026-11-30 11:54:04.465337','2026-11-30 11:54:04.465343',2026,18.00,0.00,0.00,0.00,11,3),(45,'2026-11-30 11:54:04.643479','2026-11-30 11:54:04.643487',2026,8.00,0.00,0.00,0.00,12,1),(46,'2026-11-30 11:54:04.643660','2026-11-30 11:54:04.643667',2026,7.00,0.00,0.00,0.00,12,2),(47,'2026-11-30 11:54:04.643828','2026-11-30 11:54:04.643834',2026,18.00,0.00,0.00,0.00,12,3),(49,'2026-11-30 11:54:04.823556','2026-11-30 11:54:04.823563',2026,8.00,0.00,0.00,0.00,13,1),(50,'2026-11-30 11:54:04.823737','2026-11-30 11:54:04.823744',2026,7.00,0.00,0.00,0.00,13,2),(51,'2026-11-30 11:54:04.823929','2026-11-30 11:54:04.823936',2026,18.00,0.00,0.00,0.00,13,3),(53,'2026-11-30 11:54:05.003298','2026-11-30 11:54:05.003306',2026,8.00,0.00,0.00,0.00,14,1),(54,'2026-11-30 11:54:05.003480','2026-11-30 11:54:05.003486',2026,7.00,0.00,0.00,0.00,14,2),(55,'2026-11-30 11:54:05.003639','2026-11-30 11:54:05.003646',2026,18.00,0.00,0.00,0.00,14,3),(57,'2026-11-30 11:54:05.182602','2026-11-30 11:54:05.182609',2026,8.00,0.00,0.00,0.00,15,1),(58,'2026-11-30 11:54:05.182777','2026-11-30 11:54:05.182784',2026,7.00,0.00,0.00,0.00,15,2),(59,'2026-11-30 11:54:05.182936','2026-11-30 11:54:05.182942',2026,18.00,0.00,0.00,0.00,15,3),(61,'2026-11-30 11:54:05.362721','2026-11-30 11:54:05.362728',2026,8.00,0.00,0.00,0.00,16,1),(62,'2026-11-30 11:54:05.362919','2026-11-30 11:54:05.362927',2026,7.00,0.00,0.00,0.00,16,2),(63,'2026-11-30 11:54:05.363100','2026-11-30 11:54:05.363107',2026,18.00,0.00,0.00,0.00,16,3),(65,'2026-11-30 11:54:05.543312','2026-11-30 11:54:05.543319',2026,8.00,0.00,0.00,0.00,17,1),(66,'2026-11-30 11:54:05.543488','2026-11-30 11:54:05.543495',2026,7.00,0.00,0.00,0.00,17,2),(67,'2026-11-30 11:54:05.543649','2026-11-30 11:54:05.543655',2026,18.00,0.00,0.00,0.00,17,3),(69,'2026-11-30 13:27:05.545309','2026-11-30 13:27:05.545323',2026,5.00,0.00,0.00,0.00,1,6),(70,'2026-11-30 13:27:05.547023','2026-11-30 13:27:05.547043',2026,5.00,0.00,0.00,0.00,2,6),(71,'2026-11-30 13:27:05.549235','2026-11-30 13:27:05.549246',2026,5.00,0.00,0.00,0.00,3,6),(72,'2026-11-30 13:27:05.551683','2026-11-30 13:27:05.551694',2026,5.00,0.00,0.00,0.00,4,6),(73,'2026-11-30 13:27:05.553555','2026-11-30 13:27:05.553566',2026,5.00,0.00,0.00,0.00,5,6),(74,'2026-11-30 13:27:05.554526','2026-11-30 13:27:05.554536',2026,5.00,0.00,0.00,0.00,6,6),(75,'2026-11-30 13:27:05.555471','2026-11-30 13:27:05.555481',2026,5.00,0.00,0.00,0.00,7,6),(76,'2026-11-30 13:27:05.556669','2026-11-30 13:27:05.556682',2026,5.00,0.00,0.00,0.00,8,6),(77,'2026-11-30 13:27:05.558286','2026-11-30 13:27:05.558296',2026,5.00,0.00,0.00,0.00,9,6),(78,'2026-11-30 13:27:05.559888','2026-11-30 13:27:05.559899',2026,5.00,0.00,0.00,0.00,10,6),(79,'2026-11-30 13:27:05.561799','2026-11-30 13:27:05.561814',2026,5.00,0.00,0.00,0.00,11,6),(80,'2026-11-30 13:27:05.562783','2026-11-30 13:27:05.562793',2026,5.00,0.00,0.00,0.00,12,6),(81,'2026-11-30 13:27:05.563816','2026-11-30 13:27:05.563827',2026,5.00,0.00,0.00,0.00,13,6),(82,'2026-11-30 13:27:05.564934','2026-11-30 13:27:05.564946',2026,5.00,0.00,0.00,0.00,14,6),(83,'2026-11-30 13:27:05.565871','2026-11-30 13:27:05.565881',2026,5.00,0.00,0.00,0.00,15,6),(84,'2026-11-30 13:27:05.567550','2026-11-30 13:27:05.567570',2026,5.00,0.00,0.00,0.00,16,6),(85,'2026-11-30 13:27:05.570133','2026-11-30 13:27:05.570146',2026,5.00,0.00,0.00,0.00,17,6);
/*!40000 ALTER TABLE `leave_leavebalance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_leaveencashment`
--

DROP TABLE IF EXISTS `leave_leaveencashment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_leaveencashment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `days` decimal(5,2) NOT NULL,
  `note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decided_at` datetime(6) DEFAULT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  `leave_type_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `leave_leaveencashment_approver_id_fedeb620_fk_people_employee_id` (`approver_id`),
  KEY `leave_leaveencashment_employee_id_3d3c017b_fk_people_employee_id` (`employee_id`),
  KEY `leave_leaveencashmen_leave_type_id_5cd6a213_fk_leave_lea` (`leave_type_id`),
  CONSTRAINT `leave_leaveencashmen_leave_type_id_5cd6a213_fk_leave_lea` FOREIGN KEY (`leave_type_id`) REFERENCES `leave_leavetype` (`id`),
  CONSTRAINT `leave_leaveencashment_approver_id_fedeb620_fk_people_employee_id` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `leave_leaveencashment_employee_id_3d3c017b_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_leaveencashment`
--

LOCK TABLES `leave_leaveencashment` WRITE;
/*!40000 ALTER TABLE `leave_leaveencashment` DISABLE KEYS */;
/*!40000 ALTER TABLE `leave_leaveencashment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_leavenotify`
--

DROP TABLE IF EXISTS `leave_leavenotify`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_leavenotify` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `employee_id` bigint NOT NULL,
  `leave_request_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_leave_notify` (`leave_request_id`,`employee_id`),
  KEY `leave_leavenotify_employee_id_cceeb581_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `leave_leavenotify_employee_id_cceeb581_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `leave_leavenotify_leave_request_id_0a05349a_fk_leave_lea` FOREIGN KEY (`leave_request_id`) REFERENCES `leave_leaverequest` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_leavenotify`
--

LOCK TABLES `leave_leavenotify` WRITE;
/*!40000 ALTER TABLE `leave_leavenotify` DISABLE KEYS */;
/*!40000 ALTER TABLE `leave_leavenotify` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_leaverequest`
--

DROP TABLE IF EXISTS `leave_leaverequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_leaverequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `days` decimal(5,2) NOT NULL,
  `session` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decided_at` datetime(6) DEFAULT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  `leave_type_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `leave_leaverequest_approver_id_da4ff7ad_fk_people_employee_id` (`approver_id`),
  KEY `leave_leaverequest_employee_id_bf5f2be5_fk_people_employee_id` (`employee_id`),
  KEY `leave_leaverequest_leave_type_id_956c23f8_fk_leave_leavetype_id` (`leave_type_id`),
  CONSTRAINT `leave_leaverequest_approver_id_da4ff7ad_fk_people_employee_id` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `leave_leaverequest_employee_id_bf5f2be5_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `leave_leaverequest_leave_type_id_956c23f8_fk_leave_leavetype_id` FOREIGN KEY (`leave_type_id`) REFERENCES `leave_leavetype` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_leaverequest`
--

LOCK TABLES `leave_leaverequest` WRITE;
/*!40000 ALTER TABLE `leave_leaverequest` DISABLE KEYS */;
INSERT INTO `leave_leaverequest` VALUES (1,'2026-11-30 11:54:05.553478','2026-11-30 11:54:05.553485','2026-11-16','2026-11-16',1.00,'full','Family function','approved','','2026-11-30 11:54:05.553362',7,8,1),(2,'2026-11-30 11:54:05.555332','2026-11-30 11:54:05.555344','2026-11-30','2026-12-01',2.00,'full','Travel home','pending','',NULL,7,11,1);
/*!40000 ALTER TABLE `leave_leaverequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_leavetype`
--

DROP TABLE IF EXISTS `leave_leavetype`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_leavetype` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_paid` tinyint(1) NOT NULL,
  `annual_quota` decimal(5,2) NOT NULL,
  `color` varchar(7) COLLATE utf8mb4_unicode_ci NOT NULL,
  `allow_half_day` tinyint(1) NOT NULL,
  `requires_approval` tinyint(1) NOT NULL,
  `policy_summary` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_leavetype`
--

LOCK TABLES `leave_leavetype` WRITE;
/*!40000 ALTER TABLE `leave_leavetype` DISABLE KEYS */;
INSERT INTO `leave_leavetype` VALUES (1,'2026-11-30 11:54:02.473193','2026-11-30 11:54:02.473208','Casual Leave','casual',1,8.00,'#c4552a',1,1,''),(2,'2026-11-30 11:54:02.473940','2026-11-30 11:54:02.473949','Sick Leave','sick',1,7.00,'#3aa6c9',1,1,''),(3,'2026-11-30 11:54:02.474183','2026-11-30 11:54:02.474190','Paid Leave','paid',1,18.00,'#1d6b45',1,1,''),(5,'2026-11-30 11:54:02.474516','2026-11-30 11:54:02.474523','Unpaid Leave','unpaid',0,0.00,'#9d2430',1,1,''),(6,'2026-11-30 13:27:05.539709','2026-11-30 13:27:05.541829','Paternity Leave','paternity',1,5.00,'#7dae2f',1,1,'');
/*!40000 ALTER TABLE `leave_leavetype` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_businessunit`
--

DROP TABLE IF EXISTS `organization_businessunit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_businessunit` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `head_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_businessunit`
--

LOCK TABLES `organization_businessunit` WRITE;
/*!40000 ALTER TABLE `organization_businessunit` DISABLE KEYS */;
INSERT INTO `organization_businessunit` VALUES (1,'2026-11-30 11:54:02.431123','2026-11-30 11:54:02.431139','Product','PROD','Arjun Deshmukh'),(2,'2026-11-30 11:54:02.431642','2026-11-30 11:54:02.431652','Go to market','GTM','Lakshmi Menon'),(3,'2026-11-30 11:54:02.431982','2026-11-30 11:54:02.431995','Corporate','CORP','Meera Iyer');
/*!40000 ALTER TABLE `organization_businessunit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_capturesetting`
--

DROP TABLE IF EXISTS `organization_capturesetting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_capturesetting` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `web_clock_enabled` tinyint(1) NOT NULL,
  `remote_clock_enabled` tinyint(1) NOT NULL,
  `require_remote_note` tinyint(1) NOT NULL,
  `allow_partial_day` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_capturesetting`
--

LOCK TABLES `organization_capturesetting` WRITE;
/*!40000 ALTER TABLE `organization_capturesetting` DISABLE KEYS */;
INSERT INTO `organization_capturesetting` VALUES (1,'2026-11-30 11:54:02.442911','2026-11-30 11:54:02.442918',1,1,1,1);
/*!40000 ALTER TABLE `organization_capturesetting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_company`
--

DROP TABLE IF EXISTS `organization_company`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_company` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `legal_name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cin` varchar(21) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pan` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tan` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gstin` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `website` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address_line1` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address_line2` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `state` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `postal_code` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fiscal_year_start_month` smallint unsigned NOT NULL,
  `founded_on` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `organization_company_chk_1` CHECK ((`fiscal_year_start_month` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_company`
--

LOCK TABLES `organization_company` WRITE;
/*!40000 ALTER TABLE `organization_company` DISABLE KEYS */;
INSERT INTO `organization_company` VALUES (1,'2026-11-30 11:54:02.429354','2026-12-01 15:00:39.883031','TIF Technologies','TIF Technologies Private Limited','U72900TG2016PTC109441','AAGCT1234F','HYDT12345E','36AAGCT1234F1Z8','people@tiftechnologies.com','+91 40 4000 2200','https://tiftechnologies.com','13th floor, SkymarkOne, sector 98','','Noida','Uttar Pradesh','201301','India',4,'2016-11-11');
/*!40000 ALTER TABLE `organization_company` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_companydocument`
--

DROP TABLE IF EXISTS `organization_companydocument`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_companydocument` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `file` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `published_on` date NOT NULL,
  `expires_on` date DEFAULT NULL,
  `size_bytes` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `organization_companydocument_chk_1` CHECK ((`size_bytes` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_companydocument`
--

LOCK TABLES `organization_companydocument` WRITE;
/*!40000 ALTER TABLE `organization_companydocument` DISABLE KEYS */;
INSERT INTO `organization_companydocument` VALUES (3,'2026-12-01 14:20:46.752682','2026-12-01 14:20:46.752707','Leave Policy','Policies','Casual, sick, and paid leave for the year.','','2023-02-15',NULL,58030),(4,'2026-12-01 14:20:46.754509','2026-12-01 14:20:46.754525','Exit Policy','Policies','Notice, handover, and full-and-final settlement.','','2023-02-15',NULL,53678),(5,'2026-12-01 14:20:46.755059','2026-12-01 14:20:46.755069','Referral Policy','Policies','How to refer someone, and when the bonus is paid.','','2023-02-15',NULL,44954),(6,'2026-12-01 14:20:46.755514','2026-12-01 14:20:46.755522','Work From Home Policy','Policies','When remote work is allowed and how to record it.','','2023-02-15',NULL,50248),(7,'2026-12-01 14:20:46.756320','2026-12-01 14:20:46.756332','Employee Referral Policy','Policies','Eligibility and the payout timeline for referrals.','','2023-11-09',NULL,45169),(8,'2026-12-01 14:20:46.756966','2026-12-01 14:20:46.756974','Remote Work Policy','Policies','Equipment, hours, and availability while working remotely.','','2023-11-09',NULL,65679),(9,'2026-12-01 14:20:46.757637','2026-12-01 14:20:46.757646','POSH Policy','Policies','How to raise a concern and how it is investigated.','','2024-04-22',NULL,238715),(10,'2026-12-01 14:20:46.759185','2026-12-01 14:20:46.759194','Salary Advance Policy','Policies','Who can request an advance and how it is recovered.','','2026-03-12',NULL,16205005);
/*!40000 ALTER TABLE `organization_companydocument` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_costcenter`
--

DROP TABLE IF EXISTS `organization_costcenter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_costcenter` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_costcenter`
--

LOCK TABLES `organization_costcenter` WRITE;
/*!40000 ALTER TABLE `organization_costcenter` DISABLE KEYS */;
INSERT INTO `organization_costcenter` VALUES (1,'2026-11-30 11:54:02.439196','2026-11-30 11:54:02.439205','Engineering','CC-ENG'),(2,'2026-11-30 11:54:02.439562','2026-11-30 11:54:02.439569','Go to market','CC-GTM'),(3,'2026-11-30 11:54:02.439729','2026-11-30 11:54:02.439736','Corporate','CC-CORP');
/*!40000 ALTER TABLE `organization_costcenter` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_department`
--

DROP TABLE IF EXISTS `organization_department`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_department` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `business_unit_id` bigint NOT NULL,
  `parent_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`),
  KEY `organization_departm_business_unit_id_665c4b51_fk_organizat` (`business_unit_id`),
  KEY `organization_departm_parent_id_26506ab2_fk_organizat` (`parent_id`),
  CONSTRAINT `organization_departm_business_unit_id_665c4b51_fk_organizat` FOREIGN KEY (`business_unit_id`) REFERENCES `organization_businessunit` (`id`),
  CONSTRAINT `organization_departm_parent_id_26506ab2_fk_organizat` FOREIGN KEY (`parent_id`) REFERENCES `organization_department` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_department`
--

LOCK TABLES `organization_department` WRITE;
/*!40000 ALTER TABLE `organization_department` DISABLE KEYS */;
INSERT INTO `organization_department` VALUES (1,'2026-11-30 11:54:02.432583','2026-11-30 11:54:02.432599','Leadership','LED',3,NULL),(2,'2026-11-30 11:54:02.433731','2026-11-30 11:54:02.433742','People','PPL',3,NULL),(3,'2026-11-30 11:54:02.434214','2026-11-30 11:54:02.434221','Finance','FIN',3,NULL),(4,'2026-11-30 11:54:02.434694','2026-11-30 11:54:02.434721','Engineering','ENG',1,NULL),(5,'2026-11-30 11:54:02.435012','2026-11-30 11:54:02.435021','Design','DES',1,NULL),(6,'2026-11-30 11:54:02.435388','2026-11-30 11:54:02.435399','Sales','SAL',2,NULL);
/*!40000 ALTER TABLE `organization_department` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_designation`
--

DROP TABLE IF EXISTS `organization_designation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_designation` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `band` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_designation`
--

LOCK TABLES `organization_designation` WRITE;
/*!40000 ALTER TABLE `organization_designation` DISABLE KEYS */;
INSERT INTO `organization_designation` VALUES (1,'2026-11-30 11:54:02.435639','2026-11-30 11:54:02.435646','Chief Executive Officer','L'),(2,'2026-11-30 11:54:02.436086','2026-11-30 11:54:02.436094','Chief People Officer','L'),(3,'2026-11-30 11:54:02.436273','2026-11-30 11:54:02.436280','VP Engineering','L'),(4,'2026-11-30 11:54:02.436410','2026-11-30 11:54:02.436418','HR Manager','M'),(5,'2026-11-30 11:54:02.436781','2026-11-30 11:54:02.436789','Payroll Manager','M'),(6,'2026-11-30 11:54:02.436968','2026-11-30 11:54:02.436975','Finance Manager','M'),(7,'2026-11-30 11:54:02.437135','2026-11-30 11:54:02.437141','Engineering Manager','M'),(8,'2026-11-30 11:54:02.437273','2026-11-30 11:54:02.437279','Sales Lead','M'),(9,'2026-11-30 11:54:02.437400','2026-11-30 11:54:02.437405','Senior Engineer','IC3'),(10,'2026-11-30 11:54:02.437522','2026-11-30 11:54:02.437528','Engineer','IC2'),(11,'2026-11-30 11:54:02.437659','2026-11-30 11:54:02.437665','Product Designer','IC3'),(12,'2026-11-30 11:54:02.437795','2026-11-30 11:54:02.437801','Sales Executive','IC2'),(13,'2026-11-30 11:54:02.437921','2026-11-30 11:54:02.437927','Intern','IC1');
/*!40000 ALTER TABLE `organization_designation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_holiday`
--

DROP TABLE IF EXISTS `organization_holiday`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_holiday` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `holiday_date` date NOT NULL,
  `is_optional` tinyint(1) NOT NULL,
  `calendar_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_holiday` (`calendar_id`,`holiday_date`,`name`),
  CONSTRAINT `organization_holiday_calendar_id_237aa33e_fk_organizat` FOREIGN KEY (`calendar_id`) REFERENCES `organization_holidaycalendar` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_holiday`
--

LOCK TABLES `organization_holiday` WRITE;
/*!40000 ALTER TABLE `organization_holiday` DISABLE KEYS */;
INSERT INTO `organization_holiday` VALUES (1,'2026-11-30 11:54:02.444369','2026-11-30 11:54:02.444385','Republic Day','2026-01-26',0,1),(2,'2026-11-30 11:54:02.444775','2026-11-30 11:54:02.444784','Independence Day','2026-08-15',0,1),(3,'2026-11-30 11:54:02.445019','2026-11-30 11:54:02.445026','Gandhi Jayanti','2026-10-02',0,1),(4,'2026-11-30 11:54:02.445197','2026-11-30 11:54:02.445203','TIF Foundation Day','2026-11-11',0,1),(5,'2026-11-30 11:54:02.445350','2026-11-30 11:54:02.445356','Christmas','2026-12-25',1,1);
/*!40000 ALTER TABLE `organization_holiday` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_holidaycalendar`
--

DROP TABLE IF EXISTS `organization_holidaycalendar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_holidaycalendar` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `year` smallint unsigned NOT NULL,
  `location_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `uniq_holiday_calendar_year` (`name`,`year`),
  KEY `organization_holiday_location_id_5cdd60a1_fk_organizat` (`location_id`),
  CONSTRAINT `organization_holiday_location_id_5cdd60a1_fk_organizat` FOREIGN KEY (`location_id`) REFERENCES `organization_location` (`id`),
  CONSTRAINT `organization_holidaycalendar_chk_1` CHECK ((`year` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_holidaycalendar`
--

LOCK TABLES `organization_holidaycalendar` WRITE;
/*!40000 ALTER TABLE `organization_holidaycalendar` DISABLE KEYS */;
INSERT INTO `organization_holidaycalendar` VALUES (1,'2026-11-30 11:54:02.443463','2026-11-30 11:54:02.443470','Telangana',2026,1);
/*!40000 ALTER TABLE `organization_holidaycalendar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_location`
--

DROP TABLE IF EXISTS `organization_location`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_location` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `state` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `timezone` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_headquarters` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_location`
--

LOCK TABLES `organization_location` WRITE;
/*!40000 ALTER TABLE `organization_location` DISABLE KEYS */;
INSERT INTO `organization_location` VALUES (1,'2026-11-30 11:54:02.438095','2026-11-30 11:54:02.438101','Hyderabad HQ','HYD','Hyderabad','Telangana','India','Asia/Kolkata','HITEC City',1),(2,'2026-11-30 11:54:02.438888','2026-11-30 11:54:02.438897','Bengaluru','BLR','Bengaluru','Karnataka','India','Asia/Kolkata','Indiranagar',0);
/*!40000 ALTER TABLE `organization_location` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_overtimepolicy`
--

DROP TABLE IF EXISTS `organization_overtimepolicy`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_overtimepolicy` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `multiplier` decimal(4,2) NOT NULL,
  `minimum_minutes` smallint unsigned NOT NULL,
  `is_default` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  CONSTRAINT `organization_overtimepolicy_chk_1` CHECK ((`minimum_minutes` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_overtimepolicy`
--

LOCK TABLES `organization_overtimepolicy` WRITE;
/*!40000 ALTER TABLE `organization_overtimepolicy` DISABLE KEYS */;
INSERT INTO `organization_overtimepolicy` VALUES (1,'2026-11-30 11:54:02.442280','2026-11-30 11:54:02.442287','1.5x after 30 minutes',1.50,30,1);
/*!40000 ALTER TABLE `organization_overtimepolicy` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_penalizationpolicy`
--

DROP TABLE IF EXISTS `organization_penalizationpolicy`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_penalizationpolicy` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `late_grace_minutes` smallint unsigned NOT NULL,
  `late_incidents_before_lop` smallint unsigned NOT NULL,
  `lop_days` decimal(4,2) NOT NULL,
  `is_default` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  CONSTRAINT `organization_penalizationpolicy_chk_1` CHECK ((`late_grace_minutes` >= 0)),
  CONSTRAINT `organization_penalizationpolicy_chk_2` CHECK ((`late_incidents_before_lop` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_penalizationpolicy`
--

LOCK TABLES `organization_penalizationpolicy` WRITE;
/*!40000 ALTER TABLE `organization_penalizationpolicy` DISABLE KEYS */;
INSERT INTO `organization_penalizationpolicy` VALUES (1,'2026-11-30 11:54:02.441830','2026-11-30 11:54:02.441839','Standard late policy',10,3,0.50,1);
/*!40000 ALTER TABLE `organization_penalizationpolicy` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_shift`
--

DROP TABLE IF EXISTS `organization_shift`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_shift` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_time` time(6) NOT NULL,
  `end_time` time(6) NOT NULL,
  `break_minutes` smallint unsigned NOT NULL,
  `grace_minutes` smallint unsigned NOT NULL,
  `is_night` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`),
  CONSTRAINT `organization_shift_chk_1` CHECK ((`break_minutes` >= 0)),
  CONSTRAINT `organization_shift_chk_2` CHECK ((`grace_minutes` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_shift`
--

LOCK TABLES `organization_shift` WRITE;
/*!40000 ALTER TABLE `organization_shift` DISABLE KEYS */;
INSERT INTO `organization_shift` VALUES (1,'2026-11-30 11:54:02.439928','2026-11-30 11:54:02.439934','General','GEN','09:30:00.000000','18:30:00.000000',60,10,0),(2,'2026-11-30 11:54:02.440619','2026-11-30 11:54:02.440626','Flexible','FLEX','08:00:00.000000','17:00:00.000000',60,15,0);
/*!40000 ALTER TABLE `organization_shift` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_weeklyoffday`
--

DROP TABLE IF EXISTS `organization_weeklyoffday`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_weeklyoffday` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `weekday` smallint unsigned NOT NULL,
  `pattern_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_weekly_off_day` (`pattern_id`,`weekday`),
  CONSTRAINT `organization_weeklyo_pattern_id_ee00156a_fk_organizat` FOREIGN KEY (`pattern_id`) REFERENCES `organization_weeklyoffpattern` (`id`),
  CONSTRAINT `organization_weeklyoffday_chk_1` CHECK ((`weekday` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_weeklyoffday`
--

LOCK TABLES `organization_weeklyoffday` WRITE;
/*!40000 ALTER TABLE `organization_weeklyoffday` DISABLE KEYS */;
INSERT INTO `organization_weeklyoffday` VALUES (1,5,1),(2,6,1);
/*!40000 ALTER TABLE `organization_weeklyoffday` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organization_weeklyoffpattern`
--

DROP TABLE IF EXISTS `organization_weeklyoffpattern`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organization_weeklyoffpattern` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organization_weeklyoffpattern`
--

LOCK TABLES `organization_weeklyoffpattern` WRITE;
/*!40000 ALTER TABLE `organization_weeklyoffpattern` DISABLE KEYS */;
INSERT INTO `organization_weeklyoffpattern` VALUES (1,'2026-11-30 11:54:02.440847','2026-11-30 11:54:02.440854','Saturday and Sunday');
/*!40000 ALTER TABLE `organization_weeklyoffpattern` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_adhoctransaction`
--

DROP TABLE IF EXISTS `payroll_adhoctransaction`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_adhoctransaction` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `comment` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `cycle_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_adhoctransac_employee_id_10145436_fk_people_em` (`employee_id`),
  KEY `payroll_adhoctransac_cycle_id_eac4cd75_fk_payroll_p` (`cycle_id`),
  CONSTRAINT `payroll_adhoctransac_cycle_id_eac4cd75_fk_payroll_p` FOREIGN KEY (`cycle_id`) REFERENCES `payroll_payrollcycle` (`id`),
  CONSTRAINT `payroll_adhoctransac_employee_id_10145436_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_adhoctransaction`
--

LOCK TABLES `payroll_adhoctransaction` WRITE;
/*!40000 ALTER TABLE `payroll_adhoctransaction` DISABLE KEYS */;
INSERT INTO `payroll_adhoctransaction` VALUES (1,'2026-11-30 11:54:05.872054','2026-11-30 11:54:05.872063','Night shift allowance','earning',2500.00,'7 Nov release',10,2);
/*!40000 ALTER TABLE `payroll_adhoctransaction` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_bonuspayout`
--

DROP TABLE IF EXISTS `payroll_bonuspayout`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_bonuspayout` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `bonus_type` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `comment` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `cycle_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_bonuspayout_employee_id_d8790415_fk_people_employee_id` (`employee_id`),
  KEY `payroll_bonuspayout_cycle_id_e73c3043_fk_payroll_payrollcycle_id` (`cycle_id`),
  CONSTRAINT `payroll_bonuspayout_cycle_id_e73c3043_fk_payroll_payrollcycle_id` FOREIGN KEY (`cycle_id`) REFERENCES `payroll_payrollcycle` (`id`),
  CONSTRAINT `payroll_bonuspayout_employee_id_d8790415_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_bonuspayout`
--

LOCK TABLES `payroll_bonuspayout` WRITE;
/*!40000 ALTER TABLE `payroll_bonuspayout` DISABLE KEYS */;
INSERT INTO `payroll_bonuspayout` VALUES (1,'2026-11-30 11:54:05.870691','2026-11-30 11:54:05.870702','Spot bonus',25000.00,'due','',8,2);
/*!40000 ALTER TABLE `payroll_bonuspayout` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_componentclaim`
--

DROP TABLE IF EXISTS `payroll_componentclaim`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_componentclaim` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `fiscal_year` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `component_type` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `annual_amount` decimal(12,2) NOT NULL,
  `accrued` decimal(12,2) NOT NULL,
  `claimed` decimal(12,2) NOT NULL,
  `note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `claimed_on` date DEFAULT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_componentcla_employee_id_78be20c1_fk_people_em` (`employee_id`),
  CONSTRAINT `payroll_componentcla_employee_id_78be20c1_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_componentclaim`
--

LOCK TABLES `payroll_componentclaim` WRITE;
/*!40000 ALTER TABLE `payroll_componentclaim` DISABLE KEYS */;
/*!40000 ALTER TABLE `payroll_componentclaim` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_employeesalary`
--

DROP TABLE IF EXISTS `payroll_employeesalary`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_employeesalary` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `annual_ctc` decimal(12,2) NOT NULL,
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL,
  `is_current` tinyint(1) NOT NULL,
  `employee_id` bigint NOT NULL,
  `pay_group_id` bigint NOT NULL,
  `structure_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_salary_current` (`employee_id`,`is_current`),
  KEY `payroll_employeesala_pay_group_id_e372144d_fk_payroll_p` (`pay_group_id`),
  KEY `payroll_employeesala_structure_id_063770ca_fk_payroll_s` (`structure_id`),
  CONSTRAINT `payroll_employeesala_employee_id_5ecbf139_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `payroll_employeesala_pay_group_id_e372144d_fk_payroll_p` FOREIGN KEY (`pay_group_id`) REFERENCES `payroll_paygroup` (`id`),
  CONSTRAINT `payroll_employeesala_structure_id_063770ca_fk_payroll_s` FOREIGN KEY (`structure_id`) REFERENCES `payroll_salarystructure` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_employeesalary`
--

LOCK TABLES `payroll_employeesalary` WRITE;
/*!40000 ALTER TABLE `payroll_employeesalary` DISABLE KEYS */;
INSERT INTO `payroll_employeesalary` VALUES (1,'2026-11-30 11:54:02.659328','2026-11-30 11:54:02.659342',3600000.00,'2016-11-11',NULL,1,1,1,1),(2,'2026-11-30 11:54:02.842940','2026-11-30 11:54:02.842957',2400000.00,'2018-01-08',NULL,1,2,1,1),(3,'2026-11-30 11:54:03.023561','2026-11-30 11:54:03.023573',3000000.00,'2017-06-01',NULL,1,3,1,1),(4,'2026-11-30 11:54:03.203847','2026-11-30 11:54:03.203860',1400000.00,'2019-04-15',NULL,1,4,1,1),(5,'2026-11-30 11:54:03.383403','2026-11-30 11:54:03.383415',1200000.00,'2020-08-03',NULL,1,5,1,1),(6,'2026-11-30 11:54:03.563880','2026-11-30 11:54:03.563892',1300000.00,'2019-02-11',NULL,1,6,1,1),(7,'2026-11-30 11:54:03.742780','2026-11-30 11:54:03.742793',2200000.00,'2019-09-16',NULL,1,7,1,1),(8,'2026-11-30 11:54:03.921845','2026-11-30 11:54:03.921857',1800000.00,'2021-03-01',NULL,1,8,1,1),(9,'2026-11-30 11:54:04.101704','2026-11-30 11:54:04.101716',1600000.00,'2021-07-12',NULL,1,9,1,1),(10,'2026-11-30 11:54:04.282713','2026-11-30 11:54:04.282726',1100000.00,'2023-01-09',NULL,1,10,1,1),(11,'2026-11-30 11:54:04.462536','2026-11-30 11:54:04.462547',1000000.00,'2022-11-21',NULL,1,11,1,1),(12,'2026-11-30 11:54:04.640966','2026-11-30 11:54:04.640978',1400000.00,'2020-05-04',NULL,1,12,1,1),(13,'2026-11-30 11:54:04.821085','2026-11-30 11:54:04.821097',1600000.00,'2018-10-01',NULL,1,13,1,1),(14,'2026-11-30 11:54:04.999983','2026-11-30 11:54:04.999994',900000.00,'2024-02-19',NULL,1,14,1,1),(15,'2026-11-30 11:54:05.179807','2026-11-30 11:54:05.179819',420000.00,'2026-11-09',NULL,1,15,1,1),(16,'2026-11-30 11:54:05.358899','2026-11-30 11:54:05.358911',1500000.00,'2022-04-04',NULL,1,16,1,1),(17,'2026-11-30 11:54:05.540192','2026-11-30 11:54:05.540204',1200000.00,'2020-01-06',NULL,1,17,1,1);
/*!40000 ALTER TABLE `payroll_employeesalary` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_employeesalaryline`
--

DROP TABLE IF EXISTS `payroll_employeesalaryline`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_employeesalaryline` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `monthly_amount` decimal(12,2) NOT NULL,
  `sort_order` smallint unsigned NOT NULL,
  `salary_id` bigint NOT NULL,
  `component_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_salary_component` (`salary_id`,`component_id`),
  KEY `payroll_employeesala_component_id_4cc82648_fk_payroll_s` (`component_id`),
  CONSTRAINT `payroll_employeesala_component_id_4cc82648_fk_payroll_s` FOREIGN KEY (`component_id`) REFERENCES `payroll_salarycomponent` (`id`),
  CONSTRAINT `payroll_employeesala_salary_id_8c424069_fk_payroll_e` FOREIGN KEY (`salary_id`) REFERENCES `payroll_employeesalary` (`id`),
  CONSTRAINT `payroll_employeesalaryline_chk_1` CHECK ((`sort_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=154 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_employeesalaryline`
--

LOCK TABLES `payroll_employeesalaryline` WRITE;
/*!40000 ALTER TABLE `payroll_employeesalaryline` DISABLE KEYS */;
INSERT INTO `payroll_employeesalaryline` VALUES (69,17500.00,1,15,1),(70,8750.00,2,15,2),(71,1680.00,3,15,14),(72,1120.00,4,15,15),(73,5950.00,5,15,3),(74,37500.00,1,14,1),(75,18750.00,2,14,2),(76,3600.00,3,14,14),(77,2400.00,4,14,15),(78,12750.00,5,14,3),(79,45833.34,1,10,1),(80,22916.67,2,10,2),(81,4400.00,3,10,14),(82,2933.33,4,10,15),(83,15583.33,5,10,3),(84,41666.67,1,11,1),(85,20833.33,2,11,2),(86,4000.00,3,11,14),(87,2666.67,4,11,15),(88,14166.66,5,11,3),(89,62500.00,1,16,1),(90,31250.00,2,16,2),(91,6000.00,3,16,14),(92,4000.00,4,16,15),(93,21250.00,5,16,3),(94,66666.67,1,9,1),(95,33333.33,2,9,2),(96,6400.00,3,9,14),(97,4266.67,4,9,15),(98,22666.66,5,9,3),(99,75000.00,1,8,1),(100,37500.00,2,8,2),(101,7200.00,3,8,14),(102,4800.00,4,8,15),(103,25500.00,5,8,3),(104,50000.00,1,5,1),(105,25000.00,2,5,2),(106,4800.00,3,5,14),(107,3200.00,4,5,15),(108,17000.00,5,5,3),(109,58333.34,1,12,1),(110,29166.67,2,12,2),(111,5600.00,3,12,14),(112,3733.33,4,12,15),(113,19833.33,5,12,3),(114,50000.00,1,17,1),(115,25000.00,2,17,2),(116,4800.00,3,17,14),(117,3200.00,4,17,15),(118,17000.00,5,17,3),(119,91666.67,1,7,1),(120,45833.33,2,7,2),(121,8800.00,3,7,14),(122,5866.67,4,7,15),(123,31166.66,5,7,3),(124,58333.34,1,4,1),(125,29166.67,2,4,2),(126,5600.00,3,4,14),(127,3733.33,4,4,15),(128,19833.33,5,4,3),(129,54166.67,1,6,1),(130,27083.33,2,6,2),(131,5200.00,3,6,14),(132,3466.67,4,6,15),(133,18416.66,5,6,3),(134,66666.67,1,13,1),(135,33333.33,2,13,2),(136,6400.00,3,13,14),(137,4266.67,4,13,15),(138,22666.66,5,13,3),(139,100000.00,1,2,1),(140,50000.00,2,2,2),(141,9600.00,3,2,14),(142,6400.00,4,2,15),(143,34000.00,5,2,3),(144,125000.00,1,3,1),(145,62500.00,2,3,2),(146,12000.00,3,3,14),(147,8000.00,4,3,15),(148,42500.00,5,3,3),(149,150000.00,1,1,1),(150,75000.00,2,1,2),(151,14400.00,3,1,14),(152,9600.00,4,1,15),(153,51000.00,5,1,3);
/*!40000 ALTER TABLE `payroll_employeesalaryline` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_form16release`
--

DROP TABLE IF EXISTS `payroll_form16release`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_form16release` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `fiscal_year` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `uploaded_by_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_form16_release` (`employee_id`,`fiscal_year`),
  KEY `payroll_form16releas_uploaded_by_id_dc428820_fk_accounts_` (`uploaded_by_id`),
  CONSTRAINT `payroll_form16releas_uploaded_by_id_dc428820_fk_accounts_` FOREIGN KEY (`uploaded_by_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `payroll_form16release_employee_id_9ff3bc00_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_form16release`
--

LOCK TABLES `payroll_form16release` WRITE;
/*!40000 ALTER TABLE `payroll_form16release` DISABLE KEYS */;
/*!40000 ALTER TABLE `payroll_form16release` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_houseresidence`
--

DROP TABLE IF EXISTS `payroll_houseresidence`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_houseresidence` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `fiscal_year` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address_line` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `annual_amount` decimal(12,2) NOT NULL,
  `holder_name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_houseresiden_employee_id_5d576798_fk_people_em` (`employee_id`),
  CONSTRAINT `payroll_houseresiden_employee_id_5d576798_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_houseresidence`
--

LOCK TABLES `payroll_houseresidence` WRITE;
/*!40000 ALTER TABLE `payroll_houseresidence` DISABLE KEYS */;
/*!40000 ALTER TABLE `payroll_houseresidence` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_incometaxslab`
--

DROP TABLE IF EXISTS `payroll_incometaxslab`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_incometaxslab` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `regime` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fiscal_year` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `upto_amount` decimal(14,2) NOT NULL,
  `rate_percent` decimal(5,2) NOT NULL,
  `sort_order` smallint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `payroll_incometaxslab_chk_1` CHECK ((`sort_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_incometaxslab`
--

LOCK TABLES `payroll_incometaxslab` WRITE;
/*!40000 ALTER TABLE `payroll_incometaxslab` DISABLE KEYS */;
INSERT INTO `payroll_incometaxslab` VALUES (1,'new','2026-27',400000.00,0.00,1),(2,'new','2026-27',800000.00,5.00,2),(3,'new','2026-27',1200000.00,10.00,3),(4,'new','2026-27',1600000.00,15.00,4),(5,'new','2026-27',2000000.00,20.00,5),(6,'new','2026-27',2400000.00,25.00,6),(7,'new','2026-27',999999999.00,30.00,7);
/*!40000 ALTER TABLE `payroll_incometaxslab` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_loan`
--

DROP TABLE IF EXISTS `payroll_loan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_loan` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `purpose` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `principal` decimal(12,2) NOT NULL,
  `interest_rate` decimal(5,2) NOT NULL,
  `emi_amount` decimal(12,2) NOT NULL,
  `tenure_months` smallint unsigned NOT NULL,
  `outstanding` decimal(12,2) NOT NULL,
  `start_date` date NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_loan_employee_id_6e6ce69b_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `payroll_loan_employee_id_6e6ce69b_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `payroll_loan_chk_1` CHECK ((`tenure_months` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_loan`
--

LOCK TABLES `payroll_loan` WRITE;
/*!40000 ALTER TABLE `payroll_loan` DISABLE KEYS */;
INSERT INTO `payroll_loan` VALUES (1,'2026-11-30 11:54:05.871650','2026-11-30 11:54:05.871672','Home deposit',120000.00,0.00,10000.00,12,80000.00,'2026-06-01','active',12);
/*!40000 ALTER TABLE `payroll_loan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_loaninstallment`
--

DROP TABLE IF EXISTS `payroll_loaninstallment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_loaninstallment` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `paid_on` date DEFAULT NULL,
  `loan_id` bigint NOT NULL,
  `cycle_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_loaninstallment_loan_id_b73ee353_fk_payroll_loan_id` (`loan_id`),
  KEY `payroll_loaninstallm_cycle_id_820abcc4_fk_payroll_p` (`cycle_id`),
  CONSTRAINT `payroll_loaninstallm_cycle_id_820abcc4_fk_payroll_p` FOREIGN KEY (`cycle_id`) REFERENCES `payroll_payrollcycle` (`id`),
  CONSTRAINT `payroll_loaninstallment_loan_id_b73ee353_fk_payroll_loan_id` FOREIGN KEY (`loan_id`) REFERENCES `payroll_loan` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_loaninstallment`
--

LOCK TABLES `payroll_loaninstallment` WRITE;
/*!40000 ALTER TABLE `payroll_loaninstallment` DISABLE KEYS */;
/*!40000 ALTER TABLE `payroll_loaninstallment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_othersourceincome`
--

DROP TABLE IF EXISTS `payroll_othersourceincome`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_othersourceincome` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `fiscal_year` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `particulars` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `tds_amount` decimal(12,2) NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_othersourcei_employee_id_6c357317_fk_people_em` (`employee_id`),
  CONSTRAINT `payroll_othersourcei_employee_id_6c357317_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_othersourceincome`
--

LOCK TABLES `payroll_othersourceincome` WRITE;
/*!40000 ALTER TABLE `payroll_othersourceincome` DISABLE KEYS */;
/*!40000 ALTER TABLE `payroll_othersourceincome` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_paygroup`
--

DROP TABLE IF EXISTS `payroll_paygroup`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_paygroup` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_for_pt` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fixed_working_days` smallint unsigned DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  CONSTRAINT `payroll_paygroup_chk_1` CHECK ((`fixed_working_days` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_paygroup`
--

LOCK TABLES `payroll_paygroup` WRITE;
/*!40000 ALTER TABLE `payroll_paygroup` DISABLE KEYS */;
INSERT INTO `payroll_paygroup` VALUES (1,'2026-11-30 11:54:02.468560','2026-11-30 11:54:02.468575','TIF Monthly','Telangana',NULL,1);
/*!40000 ALTER TABLE `payroll_paygroup` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_payrollcycle`
--

DROP TABLE IF EXISTS `payroll_payrollcycle`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_payrollcycle` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `year` smallint unsigned NOT NULL,
  `month` smallint unsigned NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `working_days` smallint unsigned NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `current_step` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `finalized_at` datetime(6) DEFAULT NULL,
  `finalized_by_id` bigint DEFAULT NULL,
  `pay_group_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_pay_cycle` (`pay_group_id`,`year`,`month`),
  KEY `payroll_payrollcycle_finalized_by_id_29acaa18_fk_accounts_` (`finalized_by_id`),
  CONSTRAINT `payroll_payrollcycle_finalized_by_id_29acaa18_fk_accounts_` FOREIGN KEY (`finalized_by_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `payroll_payrollcycle_pay_group_id_c7e7731e_fk_payroll_p` FOREIGN KEY (`pay_group_id`) REFERENCES `payroll_paygroup` (`id`),
  CONSTRAINT `payroll_payrollcycle_chk_1` CHECK ((`year` >= 0)),
  CONSTRAINT `payroll_payrollcycle_chk_2` CHECK ((`month` >= 0)),
  CONSTRAINT `payroll_payrollcycle_chk_3` CHECK ((`working_days` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_payrollcycle`
--

LOCK TABLES `payroll_payrollcycle` WRITE;
/*!40000 ALTER TABLE `payroll_payrollcycle` DISABLE KEYS */;
INSERT INTO `payroll_payrollcycle` VALUES (1,'2026-11-30 11:54:05.551599','2026-11-30 11:54:05.551609',2026,10,'2026-10-01','2026-10-31',21,'finalized','review','2026-11-30 11:54:05.551467',NULL,1),(2,'2026-11-30 11:54:05.552581','2026-11-30 11:54:05.552589',2026,11,'2026-11-01','2026-11-30',20,'current','leave',NULL,NULL,1),(3,'2026-11-30 11:54:05.553153','2026-11-30 11:54:05.553162',2026,12,'2026-12-01','2026-12-31',23,'upcoming','leave',NULL,NULL,1);
/*!40000 ALTER TABLE `payroll_payrollcycle` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_payrollinput`
--

DROP TABLE IF EXISTS `payroll_payrollinput`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_payrollinput` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `pay_action` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL,
  `lop_days` decimal(5,2) NOT NULL,
  `lop_reversal_days` decimal(5,2) NOT NULL,
  `overtime_amount` decimal(10,2) NOT NULL,
  `payable_units` decimal(8,2) DEFAULT NULL,
  `comment` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cycle_id` bigint NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_payroll_input` (`cycle_id`,`employee_id`),
  KEY `payroll_payrollinput_employee_id_a53f2ad5_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `payroll_payrollinput_cycle_id_69cd841d_fk_payroll_p` FOREIGN KEY (`cycle_id`) REFERENCES `payroll_payrollcycle` (`id`),
  CONSTRAINT `payroll_payrollinput_employee_id_a53f2ad5_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_payrollinput`
--

LOCK TABLES `payroll_payrollinput` WRITE;
/*!40000 ALTER TABLE `payroll_payrollinput` DISABLE KEYS */;
INSERT INTO `payroll_payrollinput` VALUES (1,'2026-11-30 11:54:05.725941','2026-11-30 11:54:05.725949','process',0.00,0.00,0.00,NULL,'',1,1),(2,'2026-11-30 11:54:05.737519','2026-11-30 11:54:05.737536','process',0.00,0.00,0.00,NULL,'',2,1),(3,'2026-11-30 11:54:05.738142','2026-11-30 11:54:05.738157','process',0.00,0.00,0.00,NULL,'',1,2),(4,'2026-11-30 11:54:05.749471','2026-11-30 11:54:05.749481','process',0.00,0.00,0.00,NULL,'',2,2),(5,'2026-11-30 11:54:05.749709','2026-11-30 11:54:05.749721','process',0.00,0.00,0.00,NULL,'',1,3),(6,'2026-11-30 11:54:05.757468','2026-11-30 11:54:05.757477','process',0.00,0.00,0.00,NULL,'',2,3),(7,'2026-11-30 11:54:05.757672','2026-11-30 11:54:05.757679','process',0.00,0.00,0.00,NULL,'',1,4),(8,'2026-11-30 11:54:05.765585','2026-11-30 11:54:05.765595','process',0.00,0.00,0.00,NULL,'',2,4),(9,'2026-11-30 11:54:05.765798','2026-11-30 11:54:05.765805','process',0.00,0.00,0.00,NULL,'',1,5),(10,'2026-11-30 11:54:05.773500','2026-11-30 11:54:05.773509','process',0.00,0.00,0.00,NULL,'',2,5),(11,'2026-11-30 11:54:05.773710','2026-11-30 11:54:05.773718','process',0.00,0.00,0.00,NULL,'',1,6),(12,'2026-11-30 11:54:05.782350','2026-11-30 11:54:05.782360','process',0.00,0.00,0.00,NULL,'',2,6),(13,'2026-11-30 11:54:05.782567','2026-11-30 11:54:05.782574','process',0.00,0.00,0.00,NULL,'',1,7),(14,'2026-11-30 11:54:05.791807','2026-11-30 11:54:05.791817','process',0.00,0.00,0.00,NULL,'',2,7),(15,'2026-11-30 11:54:05.792029','2026-11-30 11:54:05.792036','process',0.00,0.00,0.00,NULL,'',1,8),(16,'2026-11-30 11:54:05.800289','2026-11-30 11:54:05.800299','process',0.00,0.00,0.00,NULL,'',2,8),(17,'2026-11-30 11:54:05.800651','2026-11-30 11:54:05.800658','process',0.00,0.00,0.00,NULL,'',1,9),(18,'2026-11-30 11:54:05.808480','2026-11-30 11:54:05.808491','process',0.00,0.00,0.00,NULL,'',2,9),(19,'2026-11-30 11:54:05.808986','2026-11-30 11:54:05.808994','process',0.00,0.00,0.00,NULL,'',1,10),(20,'2026-11-30 11:54:05.817188','2026-11-30 11:54:05.817199','process',0.00,0.00,1800.00,NULL,'',2,10),(21,'2026-11-30 11:54:05.817427','2026-11-30 11:54:05.817434','process',0.00,0.00,0.00,NULL,'',1,11),(22,'2026-11-30 11:54:05.825651','2026-11-30 11:54:05.825668','process',1.00,0.00,0.00,NULL,'No attendance on 20 Nov',2,11),(23,'2026-11-30 11:54:05.825905','2026-11-30 11:54:05.825913','process',0.00,0.00,0.00,NULL,'',1,12),(24,'2026-11-30 11:54:05.835167','2026-11-30 11:54:05.835177','process',0.00,0.00,0.00,NULL,'',2,12),(25,'2026-11-30 11:54:05.835377','2026-11-30 11:54:05.835384','process',0.00,0.00,0.00,NULL,'',1,13),(26,'2026-11-30 11:54:05.843676','2026-11-30 11:54:05.843686','process',0.00,0.00,0.00,NULL,'',2,13),(27,'2026-11-30 11:54:05.843900','2026-11-30 11:54:05.843908','process',0.00,0.00,0.00,NULL,'',1,14),(28,'2026-11-30 11:54:05.852048','2026-11-30 11:54:05.852059','process',0.00,0.00,0.00,NULL,'',2,14),(29,'2026-11-30 11:54:05.852434','2026-11-30 11:54:05.852455','process',5.00,0.00,0.00,NULL,'Joined 9 Nov',2,15),(30,'2026-11-30 11:54:05.852718','2026-11-30 11:54:05.852726','process',0.00,0.00,0.00,NULL,'',1,16),(31,'2026-11-30 11:54:05.861955','2026-11-30 11:54:05.861971','hold_payout',0.00,0.00,0.00,NULL,'',2,16),(32,'2026-11-30 11:54:05.862200','2026-11-30 11:54:05.862208','process',0.00,0.00,0.00,NULL,'',1,17);
/*!40000 ALTER TABLE `payroll_payrollinput` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_payslip`
--

DROP TABLE IF EXISTS `payroll_payslip`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_payslip` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL,
  `working_days` smallint unsigned NOT NULL,
  `lop_days` decimal(5,2) NOT NULL,
  `gross_earnings` decimal(12,2) NOT NULL,
  `total_deductions` decimal(12,2) NOT NULL,
  `net_pay` decimal(12,2) NOT NULL,
  `employer_contributions` decimal(12,2) NOT NULL,
  `cycle_id` bigint NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_payslip` (`employee_id`,`cycle_id`,`kind`),
  KEY `payroll_payslip_cycle_id_8fd03e16_fk_payroll_payrollcycle_id` (`cycle_id`),
  CONSTRAINT `payroll_payslip_cycle_id_8fd03e16_fk_payroll_payrollcycle_id` FOREIGN KEY (`cycle_id`) REFERENCES `payroll_payrollcycle` (`id`),
  CONSTRAINT `payroll_payslip_employee_id_ebd9ca04_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `payroll_payslip_chk_1` CHECK ((`working_days` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_payslip`
--

LOCK TABLES `payroll_payslip` WRITE;
/*!40000 ALTER TABLE `payroll_payslip` DISABLE KEYS */;
INSERT INTO `payroll_payslip` VALUES (1,'2026-11-30 11:54:05.736081','2026-11-30 11:54:05.736094','salary','finalized',21,0.00,298200.00,56064.40,242135.60,1800.00,1,1),(2,'2026-11-30 11:54:05.748733','2026-11-30 11:54:05.748747','salary','finalized',21,0.00,198200.00,25387.00,172813.00,1800.00,1,2),(3,'2026-11-30 11:54:05.756760','2026-11-30 11:54:05.756776','salary','finalized',21,0.00,248200.00,40464.40,207735.60,1800.00,1,3),(4,'2026-11-30 11:54:05.764891','2026-11-30 11:54:05.764904','salary','finalized',21,0.00,114866.67,8232.20,106634.47,1800.00,1,4),(5,'2026-11-30 11:54:05.772843','2026-11-30 11:54:05.772855','salary','finalized',21,0.00,98200.00,6154.80,92045.20,1800.00,1,5),(6,'2026-11-30 11:54:05.781651','2026-11-30 11:54:05.781665','salary','finalized',21,0.00,106533.33,7021.47,99511.86,1800.00,1,6),(7,'2026-11-30 11:54:05.791065','2026-11-30 11:54:05.791078','salary','finalized',21,0.00,181533.33,21053.67,160479.66,1800.00,1,7),(8,'2026-11-30 11:54:05.799586','2026-11-30 11:54:05.799599','salary','finalized',21,0.00,148200.00,13776.27,134423.73,1800.00,1,8),(9,'2026-11-30 11:54:05.807763','2026-11-30 11:54:05.807776','salary','finalized',21,0.00,131533.33,10832.20,120701.13,1800.00,1,9),(10,'2026-11-30 11:54:05.816223','2026-11-30 11:54:05.816236','salary','finalized',21,0.00,89866.67,5288.13,84578.54,1800.00,1,10),(11,'2026-11-30 11:54:05.824859','2026-11-30 11:54:05.824872','salary','finalized',21,0.00,81533.33,4421.47,77111.86,1800.00,1,11),(12,'2026-11-30 11:54:05.834452','2026-11-30 11:54:05.834466','salary','finalized',21,0.00,114866.67,8232.20,106634.47,1800.00,1,12),(13,'2026-11-30 11:54:05.843006','2026-11-30 11:54:05.843020','salary','finalized',21,0.00,131533.33,10832.20,120701.13,1800.00,1,13),(14,'2026-11-30 11:54:05.851355','2026-11-30 11:54:05.851368','salary','finalized',21,0.00,73200.00,3644.07,69555.93,1800.00,1,14),(15,'2026-11-30 11:54:05.860820','2026-11-30 11:54:05.860834','salary','finalized',21,0.00,123200.00,9532.20,113667.80,1800.00,1,16),(16,'2026-11-30 11:54:05.869961','2026-11-30 11:54:05.869975','salary','finalized',21,0.00,98200.00,6154.80,92045.20,1800.00,1,17);
/*!40000 ALTER TABLE `payroll_payslip` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_payslipline`
--

DROP TABLE IF EXISTS `payroll_payslipline`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_payslipline` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `sort_order` smallint unsigned NOT NULL,
  `payslip_id` bigint NOT NULL,
  `component_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_payslipline_payslip_id_dff0bc38_fk_payroll_payslip_id` (`payslip_id`),
  KEY `payroll_payslipline_component_id_9aa6951e_fk_payroll_s` (`component_id`),
  CONSTRAINT `payroll_payslipline_component_id_9aa6951e_fk_payroll_s` FOREIGN KEY (`component_id`) REFERENCES `payroll_salarycomponent` (`id`),
  CONSTRAINT `payroll_payslipline_payslip_id_dff0bc38_fk_payroll_payslip_id` FOREIGN KEY (`payslip_id`) REFERENCES `payroll_payslip` (`id`),
  CONSTRAINT `payroll_payslipline_chk_1` CHECK ((`sort_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=113 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_payslipline`
--

LOCK TABLES `payroll_payslipline` WRITE;
/*!40000 ALTER TABLE `payroll_payslipline` DISABLE KEYS */;
INSERT INTO `payroll_payslipline` VALUES (1,'Basic','earning',119280.00,1,1,1),(2,'House rent allowance','earning',47712.00,2,1,2),(3,'Special allowance','earning',131208.00,3,1,3),(4,'Provident fund (employee)','deduction',1800.00,70,1,NULL),(5,'Professional tax','deduction',200.00,72,1,NULL),(6,'Tax deducted at source','deduction',54064.40,73,1,10),(7,'Provident fund (employer)','employer',1800.00,90,1,NULL),(8,'Basic','earning',79280.00,1,2,1),(9,'House rent allowance','earning',31712.00,2,2,2),(10,'Special allowance','earning',87208.00,3,2,3),(11,'Provident fund (employee)','deduction',1800.00,70,2,NULL),(12,'Professional tax','deduction',200.00,72,2,NULL),(13,'Tax deducted at source','deduction',23387.00,73,2,10),(14,'Provident fund (employer)','employer',1800.00,90,2,NULL),(15,'Basic','earning',99280.00,1,3,1),(16,'House rent allowance','earning',39712.00,2,3,2),(17,'Special allowance','earning',109208.00,3,3,3),(18,'Provident fund (employee)','deduction',1800.00,70,3,NULL),(19,'Professional tax','deduction',200.00,72,3,NULL),(20,'Tax deducted at source','deduction',38464.40,73,3,10),(21,'Provident fund (employer)','employer',1800.00,90,3,NULL),(22,'Basic','earning',45946.67,1,4,1),(23,'House rent allowance','earning',18378.67,2,4,2),(24,'Special allowance','earning',50541.33,3,4,3),(25,'Provident fund (employee)','deduction',1800.00,70,4,NULL),(26,'Professional tax','deduction',200.00,72,4,NULL),(27,'Tax deducted at source','deduction',6232.20,73,4,10),(28,'Provident fund (employer)','employer',1800.00,90,4,NULL),(29,'Basic','earning',39280.00,1,5,1),(30,'House rent allowance','earning',15712.00,2,5,2),(31,'Special allowance','earning',43208.00,3,5,3),(32,'Provident fund (employee)','deduction',1800.00,70,5,NULL),(33,'Professional tax','deduction',200.00,72,5,NULL),(34,'Tax deducted at source','deduction',4154.80,73,5,10),(35,'Provident fund (employer)','employer',1800.00,90,5,NULL),(36,'Basic','earning',42613.33,1,6,1),(37,'House rent allowance','earning',17045.33,2,6,2),(38,'Special allowance','earning',46874.67,3,6,3),(39,'Provident fund (employee)','deduction',1800.00,70,6,NULL),(40,'Professional tax','deduction',200.00,72,6,NULL),(41,'Tax deducted at source','deduction',5021.47,73,6,10),(42,'Provident fund (employer)','employer',1800.00,90,6,NULL),(43,'Basic','earning',72613.33,1,7,1),(44,'House rent allowance','earning',29045.33,2,7,2),(45,'Special allowance','earning',79874.67,3,7,3),(46,'Provident fund (employee)','deduction',1800.00,70,7,NULL),(47,'Professional tax','deduction',200.00,72,7,NULL),(48,'Tax deducted at source','deduction',19053.67,73,7,10),(49,'Provident fund (employer)','employer',1800.00,90,7,NULL),(50,'Basic','earning',59280.00,1,8,1),(51,'House rent allowance','earning',23712.00,2,8,2),(52,'Special allowance','earning',65208.00,3,8,3),(53,'Provident fund (employee)','deduction',1800.00,70,8,NULL),(54,'Professional tax','deduction',200.00,72,8,NULL),(55,'Tax deducted at source','deduction',11776.27,73,8,10),(56,'Provident fund (employer)','employer',1800.00,90,8,NULL),(57,'Basic','earning',52613.33,1,9,1),(58,'House rent allowance','earning',21045.33,2,9,2),(59,'Special allowance','earning',57874.67,3,9,3),(60,'Provident fund (employee)','deduction',1800.00,70,9,NULL),(61,'Professional tax','deduction',200.00,72,9,NULL),(62,'Tax deducted at source','deduction',8832.20,73,9,10),(63,'Provident fund (employer)','employer',1800.00,90,9,NULL),(64,'Basic','earning',35946.67,1,10,1),(65,'House rent allowance','earning',14378.67,2,10,2),(66,'Special allowance','earning',39541.33,3,10,3),(67,'Provident fund (employee)','deduction',1800.00,70,10,NULL),(68,'Professional tax','deduction',200.00,72,10,NULL),(69,'Tax deducted at source','deduction',3288.13,73,10,10),(70,'Provident fund (employer)','employer',1800.00,90,10,NULL),(71,'Basic','earning',32613.33,1,11,1),(72,'House rent allowance','earning',13045.33,2,11,2),(73,'Special allowance','earning',35874.67,3,11,3),(74,'Provident fund (employee)','deduction',1800.00,70,11,NULL),(75,'Professional tax','deduction',200.00,72,11,NULL),(76,'Tax deducted at source','deduction',2421.47,73,11,10),(77,'Provident fund (employer)','employer',1800.00,90,11,NULL),(78,'Basic','earning',45946.67,1,12,1),(79,'House rent allowance','earning',18378.67,2,12,2),(80,'Special allowance','earning',50541.33,3,12,3),(81,'Provident fund (employee)','deduction',1800.00,70,12,NULL),(82,'Professional tax','deduction',200.00,72,12,NULL),(83,'Tax deducted at source','deduction',6232.20,73,12,10),(84,'Provident fund (employer)','employer',1800.00,90,12,NULL),(85,'Basic','earning',52613.33,1,13,1),(86,'House rent allowance','earning',21045.33,2,13,2),(87,'Special allowance','earning',57874.67,3,13,3),(88,'Provident fund (employee)','deduction',1800.00,70,13,NULL),(89,'Professional tax','deduction',200.00,72,13,NULL),(90,'Tax deducted at source','deduction',8832.20,73,13,10),(91,'Provident fund (employer)','employer',1800.00,90,13,NULL),(92,'Basic','earning',29280.00,1,14,1),(93,'House rent allowance','earning',11712.00,2,14,2),(94,'Special allowance','earning',32208.00,3,14,3),(95,'Provident fund (employee)','deduction',1800.00,70,14,NULL),(96,'Professional tax','deduction',200.00,72,14,NULL),(97,'Tax deducted at source','deduction',1644.07,73,14,10),(98,'Provident fund (employer)','employer',1800.00,90,14,NULL),(99,'Basic','earning',49280.00,1,15,1),(100,'House rent allowance','earning',19712.00,2,15,2),(101,'Special allowance','earning',54208.00,3,15,3),(102,'Provident fund (employee)','deduction',1800.00,70,15,NULL),(103,'Professional tax','deduction',200.00,72,15,NULL),(104,'Tax deducted at source','deduction',7532.20,73,15,10),(105,'Provident fund (employer)','employer',1800.00,90,15,NULL),(106,'Basic','earning',39280.00,1,16,1),(107,'House rent allowance','earning',15712.00,2,16,2),(108,'Special allowance','earning',43208.00,3,16,3),(109,'Provident fund (employee)','deduction',1800.00,70,16,NULL),(110,'Professional tax','deduction',200.00,72,16,NULL),(111,'Tax deducted at source','deduction',4154.80,73,16,10),(112,'Provident fund (employer)','employer',1800.00,90,16,NULL);
/*!40000 ALTER TABLE `payroll_payslipline` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_previousincome`
--

DROP TABLE IF EXISTS `payroll_previousincome`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_previousincome` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `fiscal_year` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `month` smallint unsigned NOT NULL,
  `gross` decimal(12,2) NOT NULL,
  `basic` decimal(12,2) NOT NULL,
  `hra` decimal(12,2) NOT NULL,
  `employee_pf` decimal(12,2) NOT NULL,
  `esi` decimal(12,2) NOT NULL,
  `professional_tax` decimal(12,2) NOT NULL,
  `income_tax` decimal(12,2) NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_previous_income` (`employee_id`,`fiscal_year`,`month`),
  CONSTRAINT `payroll_previousinco_employee_id_7572c7d1_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `payroll_previousincome_chk_1` CHECK ((`month` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_previousincome`
--

LOCK TABLES `payroll_previousincome` WRITE;
/*!40000 ALTER TABLE `payroll_previousincome` DISABLE KEYS */;
/*!40000 ALTER TABLE `payroll_previousincome` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_professionaltaxslab`
--

DROP TABLE IF EXISTS `payroll_professionaltaxslab`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_professionaltaxslab` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `state` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `min_gross` decimal(12,2) NOT NULL,
  `max_gross` decimal(12,2) NOT NULL,
  `monthly_tax` decimal(8,2) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_professionaltaxslab`
--

LOCK TABLES `payroll_professionaltaxslab` WRITE;
/*!40000 ALTER TABLE `payroll_professionaltaxslab` DISABLE KEYS */;
INSERT INTO `payroll_professionaltaxslab` VALUES (1,'Telangana',0.00,15000.00,0.00),(2,'Telangana',15000.01,20000.00,150.00),(3,'Telangana',20000.01,99999999.00,200.00);
/*!40000 ALTER TABLE `payroll_professionaltaxslab` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_salarycomponent`
--

DROP TABLE IF EXISTS `payroll_salarycomponent`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_salarycomponent` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_taxable` tinyint(1) NOT NULL,
  `display_order` smallint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`),
  CONSTRAINT `payroll_salarycomponent_chk_1` CHECK ((`display_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_salarycomponent`
--

LOCK TABLES `payroll_salarycomponent` WRITE;
/*!40000 ALTER TABLE `payroll_salarycomponent` DISABLE KEYS */;
INSERT INTO `payroll_salarycomponent` VALUES (1,'2026-11-30 11:54:02.464312','2026-12-03 15:06:11.245698','basic','Basic','earning',1,1),(2,'2026-11-30 11:54:02.464768','2026-12-03 15:06:11.255717','hra','HRA','earning',1,2),(3,'2026-11-30 11:54:02.465061','2026-12-03 15:06:11.270992','special','Other Allowance','earning',1,5),(6,'2026-11-30 11:54:02.465569','2026-12-03 15:06:11.276124','reimburse','Miscellaneous expenses','reimbursement',0,7),(10,'2026-11-30 11:54:02.466205','2026-12-03 15:06:11.274730','tds','Income tax','deduction',0,6),(14,'2026-12-03 15:06:11.260801','2026-12-03 15:06:11.260818','medical','Medical Allowance','earning',1,3),(15,'2026-12-03 15:06:11.265657','2026-12-03 15:06:11.265672','conveyance','Conveyance Allowance','earning',1,4);
/*!40000 ALTER TABLE `payroll_salarycomponent` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_salaryrevision`
--

DROP TABLE IF EXISTS `payroll_salaryrevision`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_salaryrevision` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `old_ctc` decimal(12,2) NOT NULL,
  `new_ctc` decimal(12,2) NOT NULL,
  `effective_from` date NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reason` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `comment` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cycle_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_salaryrevisi_cycle_id_4a71c37f_fk_payroll_p` (`cycle_id`),
  KEY `payroll_salaryrevisi_employee_id_84c55427_fk_people_em` (`employee_id`),
  CONSTRAINT `payroll_salaryrevisi_cycle_id_4a71c37f_fk_payroll_p` FOREIGN KEY (`cycle_id`) REFERENCES `payroll_payrollcycle` (`id`),
  CONSTRAINT `payroll_salaryrevisi_employee_id_84c55427_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_salaryrevision`
--

LOCK TABLES `payroll_salaryrevision` WRITE;
/*!40000 ALTER TABLE `payroll_salaryrevision` DISABLE KEYS */;
INSERT INTO `payroll_salaryrevision` VALUES (1,'2026-11-30 11:54:05.870958','2026-11-30 11:54:05.870966',1600000.00,1900000.00,'2026-11-01','held','Annual increment','',2,9),(2,'2026-11-30 11:54:05.871228','2026-11-30 11:54:05.871236',1650000.00,1800000.00,'2026-10-01','released','Role change','',1,8);
/*!40000 ALTER TABLE `payroll_salaryrevision` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_salarystructure`
--

DROP TABLE IF EXISTS `payroll_salarystructure`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_salarystructure` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_salarystructure`
--

LOCK TABLES `payroll_salarystructure` WRITE;
/*!40000 ALTER TABLE `payroll_salarystructure` DISABLE KEYS */;
INSERT INTO `payroll_salarystructure` VALUES (1,'2026-11-30 11:54:02.466868','2026-12-03 15:06:11.312370','Standard CTC','Basic 50%, HRA 25%, medical allowance 4.80%, conveyance allowance 3.20%, and other allowance 17% of monthly salary.',1);
/*!40000 ALTER TABLE `payroll_salarystructure` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_salarystructureline`
--

DROP TABLE IF EXISTS `payroll_salarystructureline`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_salarystructureline` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `percent_of_ctc` decimal(6,2) DEFAULT NULL,
  `sort_order` smallint unsigned NOT NULL,
  `component_id` bigint NOT NULL,
  `structure_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_structure_component` (`structure_id`,`component_id`),
  KEY `payroll_salarystruct_component_id_ce28f53d_fk_payroll_s` (`component_id`),
  CONSTRAINT `payroll_salarystruct_component_id_ce28f53d_fk_payroll_s` FOREIGN KEY (`component_id`) REFERENCES `payroll_salarycomponent` (`id`),
  CONSTRAINT `payroll_salarystruct_structure_id_bfce7e1a_fk_payroll_s` FOREIGN KEY (`structure_id`) REFERENCES `payroll_salarystructure` (`id`),
  CONSTRAINT `payroll_salarystructureline_chk_1` CHECK ((`sort_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_salarystructureline`
--

LOCK TABLES `payroll_salarystructureline` WRITE;
/*!40000 ALTER TABLE `payroll_salarystructureline` DISABLE KEYS */;
INSERT INTO `payroll_salarystructureline` VALUES (5,50.00,1,1,1),(6,25.00,2,2,1),(7,4.80,3,14,1),(8,3.20,4,15,1),(9,17.00,5,3,1);
/*!40000 ALTER TABLE `payroll_salarystructureline` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_settlement`
--

DROP TABLE IF EXISTS `payroll_settlement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_settlement` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `unpaid_salary` decimal(12,2) NOT NULL,
  `leave_encashment` decimal(12,2) NOT NULL,
  `other_earnings` decimal(12,2) NOT NULL,
  `deductions` decimal(12,2) NOT NULL,
  `net` decimal(12,2) NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `notes` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `cycle_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  `resignation_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_settlement_cycle_id_fe9315fb_fk_payroll_payrollcycle_id` (`cycle_id`),
  KEY `payroll_settlement_employee_id_b29f2304_fk_people_employee_id` (`employee_id`),
  KEY `payroll_settlement_resignation_id_34cea6c7_fk_people_re` (`resignation_id`),
  CONSTRAINT `payroll_settlement_cycle_id_fe9315fb_fk_payroll_payrollcycle_id` FOREIGN KEY (`cycle_id`) REFERENCES `payroll_payrollcycle` (`id`),
  CONSTRAINT `payroll_settlement_employee_id_b29f2304_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `payroll_settlement_resignation_id_34cea6c7_fk_people_re` FOREIGN KEY (`resignation_id`) REFERENCES `people_resignation` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_settlement`
--

LOCK TABLES `payroll_settlement` WRITE;
/*!40000 ALTER TABLE `payroll_settlement` DISABLE KEYS */;
INSERT INTO `payroll_settlement` VALUES (1,'2026-11-30 11:54:05.872792','2026-11-30 11:54:05.872803',0.00,18500.00,0.00,0.00,18500.00,'pending','Privilege leave encashment.',2,17,3);
/*!40000 ALTER TABLE `payroll_settlement` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_sliprelease`
--

DROP TABLE IF EXISTS `payroll_sliprelease`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_sliprelease` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `year` smallint unsigned NOT NULL,
  `month` smallint unsigned NOT NULL,
  `approved_from_mock` tinyint(1) NOT NULL,
  `file` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `uploaded_by_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_slip_release` (`employee_id`,`year`,`month`),
  KEY `payroll_sliprelease_uploaded_by_id_bc279a12_fk_accounts_user_id` (`uploaded_by_id`),
  CONSTRAINT `payroll_sliprelease_employee_id_9e75fecc_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `payroll_sliprelease_uploaded_by_id_bc279a12_fk_accounts_user_id` FOREIGN KEY (`uploaded_by_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `payroll_sliprelease_chk_1` CHECK ((`year` >= 0)),
  CONSTRAINT `payroll_sliprelease_chk_2` CHECK ((`month` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_sliprelease`
--

LOCK TABLES `payroll_sliprelease` WRITE;
/*!40000 ALTER TABLE `payroll_sliprelease` DISABLE KEYS */;
INSERT INTO `payroll_sliprelease` VALUES (3,'2026-12-03 10:59:02.778049','2026-12-03 10:59:02.778100',2026,10,1,'',2,2);
/*!40000 ALTER TABLE `payroll_sliprelease` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_statutoryconfig`
--

DROP TABLE IF EXISTS `payroll_statutoryconfig`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_statutoryconfig` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `pf_employee_percent` decimal(5,2) NOT NULL,
  `pf_wage_ceiling` decimal(12,2) NOT NULL,
  `esi_employee_percent` decimal(5,2) NOT NULL,
  `esi_employer_percent` decimal(5,2) NOT NULL,
  `esi_wage_ceiling` decimal(12,2) NOT NULL,
  `tax_cess_percent` decimal(5,2) NOT NULL,
  `standard_deduction` decimal(12,2) NOT NULL,
  `fiscal_year` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_statutoryconfig`
--

LOCK TABLES `payroll_statutoryconfig` WRITE;
/*!40000 ALTER TABLE `payroll_statutoryconfig` DISABLE KEYS */;
INSERT INTO `payroll_statutoryconfig` VALUES (1,'2026-11-30 11:54:02.469303','2026-11-30 11:54:02.469311',12.00,15000.00,0.75,3.25,21000.00,4.00,75000.00,'2026-27');
/*!40000 ALTER TABLE `payroll_statutoryconfig` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payroll_taxdeclaration`
--

DROP TABLE IF EXISTS `payroll_taxdeclaration`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payroll_taxdeclaration` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `fiscal_year` varchar(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `section` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount_declared` decimal(12,2) NOT NULL,
  `proof_submitted` smallint unsigned NOT NULL,
  `amount_rejected` decimal(12,2) NOT NULL,
  `amount_accepted` decimal(12,2) NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_tax_declaration` (`employee_id`,`fiscal_year`,`section`),
  CONSTRAINT `payroll_taxdeclarati_employee_id_9d235fec_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `payroll_taxdeclaration_chk_1` CHECK ((`proof_submitted` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payroll_taxdeclaration`
--

LOCK TABLES `payroll_taxdeclaration` WRITE;
/*!40000 ALTER TABLE `payroll_taxdeclaration` DISABLE KEYS */;
INSERT INTO `payroll_taxdeclaration` VALUES (5,'2026-12-03 14:16:50.192427','2026-12-03 14:16:52.111861','2026-27','80c-ppf',150000.00,1,0.00,150000.00,2);
/*!40000 ALTER TABLE `payroll_taxdeclaration` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_documenttype`
--

DROP TABLE IF EXISTS `people_documenttype`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_documenttype` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `requires_expiry` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_documenttype`
--

LOCK TABLES `people_documenttype` WRITE;
/*!40000 ALTER TABLE `people_documenttype` DISABLE KEYS */;
INSERT INTO `people_documenttype` VALUES (1,'pan','PAN',0),(2,'aadhaar','Aadhaar',0),(3,'offer','Offer letter',0),(4,'education','Education',0);
/*!40000 ALTER TABLE `people_documenttype` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_emergencycontact`
--

DROP TABLE IF EXISTS `people_emergencycontact`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_emergencycontact` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `relation` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_primary` tinyint(1) NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `people_emergencycont_employee_id_b0dc12bd_fk_people_em` (`employee_id`),
  CONSTRAINT `people_emergencycont_employee_id_b0dc12bd_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_emergencycontact`
--

LOCK TABLES `people_emergencycontact` WRITE;
/*!40000 ALTER TABLE `people_emergencycontact` DISABLE KEYS */;
INSERT INTO `people_emergencycontact` VALUES (1,'2026-11-30 11:54:02.656577','2026-11-30 11:54:02.656585','Meera\'s contact','Parent','+91 9000001122',1,1),(2,'2026-11-30 11:54:02.840643','2026-11-30 11:54:02.840651','Sunny\'s contact','Parent','+91 9000001122',1,2),(3,'2026-11-30 11:54:03.022427','2026-11-30 11:54:03.022434','Arjun\'s contact','Parent','+91 9000001122',1,3),(4,'2026-11-30 11:54:03.202802','2026-11-30 11:54:03.202808','Rohan\'s contact','Parent','+91 9000001122',1,4),(5,'2026-11-30 11:54:03.382025','2026-11-30 11:54:03.382031','Priya\'s contact','Parent','+91 9000001122',1,5),(6,'2026-11-30 11:54:03.562810','2026-11-30 11:54:03.562817','Dev\'s contact','Parent','+91 9000001122',1,6),(7,'2026-11-30 11:54:03.741258','2026-11-30 11:54:03.741264','Aisha\'s contact','Parent','+91 9000001122',1,7),(8,'2026-11-30 11:54:03.920776','2026-11-30 11:54:03.920783','Kabir\'s contact','Parent','+91 9000001122',1,8),(9,'2026-11-30 11:54:04.100369','2026-11-30 11:54:04.100376','Neha\'s contact','Parent','+91 9000001122',1,9),(10,'2026-11-30 11:54:04.281652','2026-11-30 11:54:04.281659','Vikram\'s contact','Parent','+91 9000001122',1,10),(11,'2026-11-30 11:54:04.460858','2026-11-30 11:54:04.460864','Sara\'s contact','Parent','+91 9000001122',1,11),(12,'2026-11-30 11:54:04.639721','2026-11-30 11:54:04.639727','Imran\'s contact','Parent','+91 9000001122',1,12),(13,'2026-11-30 11:54:04.819738','2026-11-30 11:54:04.819744','Lakshmi\'s contact','Parent','+91 9000001122',1,13),(14,'2026-11-30 11:54:04.998979','2026-11-30 11:54:04.998986','Ananya\'s contact','Parent','+91 9000001122',1,14),(15,'2026-11-30 11:54:05.178499','2026-11-30 11:54:05.178506','Harsh\'s contact','Parent','+91 9000001122',1,15),(16,'2026-11-30 11:54:05.357088','2026-11-30 11:54:05.357094','Fatima\'s contact','Parent','+91 9000001122',1,16),(17,'2026-11-30 11:54:05.538854','2026-11-30 11:54:05.538860','Ravi\'s contact','Parent','+91 9000001122',1,17);
/*!40000 ALTER TABLE `people_emergencycontact` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_employee`
--

DROP TABLE IF EXISTS `people_employee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_employee` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `employee_code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `work_email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `personal_email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gender` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date_of_birth` date DEFAULT NULL,
  `date_of_joining` date NOT NULL,
  `date_of_exit` date DEFAULT NULL,
  `probation_end` date DEFAULT NULL,
  `employment_status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employment_type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `notice_days` smallint unsigned NOT NULL,
  `business_unit_id` bigint NOT NULL,
  `cost_center_id` bigint NOT NULL,
  `department_id` bigint NOT NULL,
  `designation_id` bigint NOT NULL,
  `location_id` bigint NOT NULL,
  `manager_id` bigint DEFAULT NULL,
  `penalization_policy_id` bigint DEFAULT NULL,
  `user_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `employee_code` (`employee_code`),
  UNIQUE KEY `work_email` (`work_email`),
  UNIQUE KEY `user_id` (`user_id`),
  KEY `people_employee_business_unit_id_e5439588_fk_organizat` (`business_unit_id`),
  KEY `people_employee_cost_center_id_8f77ea2d_fk_organizat` (`cost_center_id`),
  KEY `people_employee_department_id_ee2fb15c_fk_organizat` (`department_id`),
  KEY `people_employee_designation_id_97ed459d_fk_organizat` (`designation_id`),
  KEY `people_employee_location_id_8b048175_fk_organization_location_id` (`location_id`),
  KEY `people_employee_manager_id_d7ba862f_fk_people_employee_id` (`manager_id`),
  KEY `people_employee_penalization_policy__a24efc86_fk_organizat` (`penalization_policy_id`),
  CONSTRAINT `people_employee_business_unit_id_e5439588_fk_organizat` FOREIGN KEY (`business_unit_id`) REFERENCES `organization_businessunit` (`id`),
  CONSTRAINT `people_employee_cost_center_id_8f77ea2d_fk_organizat` FOREIGN KEY (`cost_center_id`) REFERENCES `organization_costcenter` (`id`),
  CONSTRAINT `people_employee_department_id_ee2fb15c_fk_organizat` FOREIGN KEY (`department_id`) REFERENCES `organization_department` (`id`),
  CONSTRAINT `people_employee_designation_id_97ed459d_fk_organizat` FOREIGN KEY (`designation_id`) REFERENCES `organization_designation` (`id`),
  CONSTRAINT `people_employee_location_id_8b048175_fk_organization_location_id` FOREIGN KEY (`location_id`) REFERENCES `organization_location` (`id`),
  CONSTRAINT `people_employee_manager_id_d7ba862f_fk_people_employee_id` FOREIGN KEY (`manager_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `people_employee_penalization_policy__a24efc86_fk_organizat` FOREIGN KEY (`penalization_policy_id`) REFERENCES `organization_penalizationpolicy` (`id`),
  CONSTRAINT `people_employee_user_id_ebfd3f40_fk_accounts_user_id` FOREIGN KEY (`user_id`) REFERENCES `accounts_user` (`id`),
  CONSTRAINT `people_employee_chk_1` CHECK ((`notice_days` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_employee`
--

LOCK TABLES `people_employee` WRITE;
/*!40000 ALTER TABLE `people_employee` DISABLE KEYS */;
INSERT INTO `people_employee` VALUES (1,'2026-11-30 11:54:02.654291','2026-11-30 11:54:02.654307','TIF001','Meera','Iyer','meera.iyer@tiftechnologies.com','','+91 980010001','undisclosed','1982-03-14','2016-11-11',NULL,NULL,'active','full_time',30,3,3,1,1,1,NULL,NULL,1),(2,'2026-11-30 11:54:02.839400','2026-11-30 11:54:02.839408','TIF002','Sunny','Rao','sunny@tiftechnologies.com','','+91 980020002','undisclosed','1986-11-02','2018-01-08',NULL,NULL,'active','full_time',30,3,3,2,2,1,1,NULL,2),(3,'2026-11-30 11:54:03.019801','2026-11-30 11:54:03.019809','TIF003','Arjun','Deshmukh','arjun.deshmukh@tiftechnologies.com','','+91 980030003','undisclosed','1984-07-19','2017-06-01',NULL,NULL,'active','full_time',30,1,1,4,3,1,1,NULL,3),(4,'2026-11-30 11:54:03.201056','2026-11-30 19:20:26.811341','TIF004','Rohan','Gupta','rohan.gupta@tiftechnologies.com','','+91 980040004','undisclosed','1990-01-23','2019-04-15',NULL,NULL,'active','full_time',30,3,3,2,4,1,2,NULL,4),(5,'2026-11-30 11:54:03.379657','2026-11-30 11:54:03.379664','TIF005','Priya','Nair','priya.nair@tiftechnologies.com','','+91 980050005','undisclosed','1991-09-09','2020-08-03',NULL,NULL,'active','full_time',30,3,3,3,5,1,2,NULL,5),(6,'2026-11-30 11:54:03.561075','2026-11-30 11:54:03.561083','TIF006','Dev','Patel','dev.patel@tiftechnologies.com','','+91 980060006','undisclosed','1988-12-05','2019-02-11',NULL,NULL,'active','full_time',30,3,3,3,6,1,1,NULL,6),(7,'2026-11-30 11:54:03.739604','2026-11-30 11:54:03.739611','TIF007','Aisha','Khan','aisha.khan@tiftechnologies.com','','+91 980070007','undisclosed','1992-05-28','2019-09-16',NULL,NULL,'active','full_time',30,1,1,4,7,1,3,NULL,7),(8,'2026-11-30 11:54:03.919366','2026-11-30 11:54:03.919374','TIF008','Kabir','Shah','kabir.shah@tiftechnologies.com','','+91 980080008','undisclosed','1994-11-18','2021-03-01',NULL,NULL,'active','full_time',30,1,1,4,9,1,7,NULL,8),(9,'2026-11-30 11:54:04.099118','2026-11-30 11:54:04.099126','TIF009','Neha','Reddy','neha.reddy@tiftechnologies.com','','+91 980090009','undisclosed','1995-02-02','2021-07-12',NULL,NULL,'active','full_time',30,1,1,4,9,2,7,NULL,9),(10,'2026-11-30 11:54:04.279954','2026-11-30 11:54:04.279962','TIF010','Vikram','Joshi','vikram.joshi@tiftechnologies.com','','+91 980100010','undisclosed','1997-06-06','2023-01-09',NULL,NULL,'active','full_time',30,1,1,4,10,1,7,NULL,10),(11,'2026-11-30 11:54:04.459670','2026-11-30 11:54:04.459677','TIF011','Sara','D\'Souza','sara.dsouza@tiftechnologies.com','','+91 980110011','undisclosed','1996-08-30','2022-11-21',NULL,NULL,'active','full_time',30,1,1,4,10,2,7,NULL,11),(12,'2026-11-30 11:54:04.638867','2026-11-30 11:54:04.638874','TIF012','Imran','Qureshi','imran.qureshi@tiftechnologies.com','','+91 980120012','undisclosed','1993-04-11','2020-05-04',NULL,NULL,'active','full_time',30,1,1,5,11,1,3,NULL,12),(13,'2026-11-30 11:54:04.818276','2026-11-30 11:54:04.818284','TIF013','Lakshmi','Menon','lakshmi.menon@tiftechnologies.com','','+91 980130013','undisclosed','1989-10-17','2018-10-01',NULL,NULL,'active','full_time',30,2,2,6,8,1,1,NULL,13),(14,'2026-11-30 11:54:04.997857','2026-11-30 11:54:04.997864','TIF014','Ananya','Bose','ananya.bose@tiftechnologies.com','','+91 980140014','undisclosed','1998-01-08','2024-02-19',NULL,NULL,'active','full_time',30,2,2,6,12,1,13,NULL,14),(15,'2026-11-30 11:54:05.176718','2026-11-30 11:54:05.176726','TIF015','Harsh','Vardhan','harsh.vardhan@tiftechnologies.com','','+91 980150015','undisclosed','2003-09-14','2026-11-09',NULL,NULL,'probation','intern',30,1,1,4,13,1,7,NULL,15),(16,'2026-11-30 11:54:05.355336','2026-11-30 11:54:05.355344','TIF016','Fatima','Ali','fatima.ali@tiftechnologies.com','','+91 980160016','undisclosed','1996-12-12','2022-04-04',NULL,NULL,'notice','full_time',30,1,1,4,10,1,7,NULL,16),(17,'2026-11-30 11:54:05.537095','2026-11-30 11:54:05.537103','TIF017','Ravi','Kumar','ravi.kumar@tiftechnologies.com','','+91 980170017','undisclosed','1992-03-03','2020-01-06','2026-10-31',NULL,'exited','full_time',30,1,1,4,10,1,7,NULL,17);
/*!40000 ALTER TABLE `people_employee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_employeeaddress`
--

DROP TABLE IF EXISTS `people_employeeaddress`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_employeeaddress` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `line1` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `line2` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `state` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `postal_code` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_employee_address_kind` (`employee_id`,`kind`),
  CONSTRAINT `people_employeeaddre_employee_id_611b3a2b_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_employeeaddress`
--

LOCK TABLES `people_employeeaddress` WRITE;
/*!40000 ALTER TABLE `people_employeeaddress` DISABLE KEYS */;
INSERT INTO `people_employeeaddress` VALUES (1,'2026-11-30 11:54:02.655577','2026-11-30 11:54:02.655584','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',1),(2,'2026-11-30 11:54:02.839954','2026-11-30 11:54:02.839961','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',2),(3,'2026-11-30 11:54:03.021421','2026-11-30 11:54:03.021437','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',3),(4,'2026-11-30 11:54:03.202108','2026-11-30 11:54:03.202115','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',4),(5,'2026-11-30 11:54:03.381018','2026-11-30 11:54:03.381027','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',5),(6,'2026-11-30 11:54:03.562084','2026-11-30 11:54:03.562091','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',6),(7,'2026-11-30 11:54:03.740350','2026-11-30 11:54:03.740357','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',7),(8,'2026-11-30 11:54:03.919854','2026-11-30 11:54:03.919860','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',8),(9,'2026-11-30 11:54:04.099645','2026-11-30 11:54:04.099652','current','12 Lake View Apartments','','Bengaluru','Karnataka','560038','India',9),(10,'2026-11-30 11:54:04.280968','2026-11-30 11:54:04.280975','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',10),(11,'2026-11-30 11:54:04.460173','2026-11-30 11:54:04.460179','current','12 Lake View Apartments','','Bengaluru','Karnataka','560038','India',11),(12,'2026-11-30 11:54:04.639361','2026-11-30 11:54:04.639368','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',12),(13,'2026-11-30 11:54:04.819309','2026-11-30 11:54:04.819316','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',13),(14,'2026-11-30 11:54:04.998579','2026-11-30 11:54:04.998586','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',14),(15,'2026-11-30 11:54:05.177819','2026-11-30 11:54:05.177825','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',15),(16,'2026-11-30 11:54:05.355847','2026-11-30 11:54:05.355855','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',16),(17,'2026-11-30 11:54:05.538138','2026-11-30 11:54:05.538144','current','12 Lake View Apartments','','Hyderabad','Telangana','500081','India',17);
/*!40000 ALTER TABLE `people_employeeaddress` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_employeebank`
--

DROP TABLE IF EXISTS `people_employeebank`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_employeebank` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `bank_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_number` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ifsc` varchar(11) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_primary` tinyint(1) NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_employee_account` (`employee_id`,`account_number`),
  CONSTRAINT `people_employeebank_employee_id_482a23d4_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_employeebank`
--

LOCK TABLES `people_employeebank` WRITE;
/*!40000 ALTER TABLE `people_employeebank` DISABLE KEYS */;
INSERT INTO `people_employeebank` VALUES (1,'2026-11-30 11:54:02.655905','2026-11-30 11:54:02.655914','HDFC Bank','50100IF001','HDFC0001234','savings',1,1),(2,'2026-11-30 11:54:02.840374','2026-11-30 11:54:02.840390','HDFC Bank','50100IF002','HDFC0001234','savings',1,2),(3,'2026-11-30 11:54:03.021953','2026-11-30 11:54:03.021963','HDFC Bank','50100IF003','HDFC0001234','savings',1,3),(4,'2026-11-30 11:54:03.202585','2026-11-30 11:54:03.202591','HDFC Bank','50100IF004','HDFC0001234','savings',1,4),(5,'2026-11-30 11:54:03.381485','2026-11-30 11:54:03.381492','HDFC Bank','50100IF005','HDFC0001234','savings',1,5),(6,'2026-11-30 11:54:03.562587','2026-11-30 11:54:03.562594','HDFC Bank','50100IF006','HDFC0001234','savings',1,6),(7,'2026-11-30 11:54:03.740776','2026-11-30 11:54:03.740782','HDFC Bank','50100IF007','HDFC0001234','savings',1,7),(8,'2026-11-30 11:54:03.920323','2026-11-30 11:54:03.920329','HDFC Bank','50100IF008','HDFC0001234','savings',1,8),(9,'2026-11-30 11:54:04.099844','2026-11-30 11:54:04.099851','HDFC Bank','50100IF009','HDFC0001234','savings',1,9),(10,'2026-11-30 11:54:04.281409','2026-11-30 11:54:04.281416','HDFC Bank','50100IF010','HDFC0001234','savings',1,10),(11,'2026-11-30 11:54:04.460345','2026-11-30 11:54:04.460351','HDFC Bank','50100IF011','HDFC0001234','savings',1,11),(12,'2026-11-30 11:54:04.639543','2026-11-30 11:54:04.639550','HDFC Bank','50100IF012','HDFC0001234','savings',1,12),(13,'2026-11-30 11:54:04.819547','2026-11-30 11:54:04.819554','HDFC Bank','50100IF013','HDFC0001234','savings',1,13),(14,'2026-11-30 11:54:04.998801','2026-11-30 11:54:04.998807','HDFC Bank','50100IF014','HDFC0001234','savings',1,14),(15,'2026-11-30 11:54:05.178285','2026-11-30 11:54:05.178292','HDFC Bank','50100IF015','HDFC0001234','savings',1,15),(16,'2026-11-30 11:54:05.356363','2026-11-30 11:54:05.356370','HDFC Bank','50100IF016','HDFC0001234','savings',1,16),(17,'2026-11-30 11:54:05.538634','2026-11-30 11:54:05.538640','HDFC Bank','50100IF017','HDFC0001234','savings',1,17);
/*!40000 ALTER TABLE `people_employeebank` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_employeedocument`
--

DROP TABLE IF EXISTS `people_employeedocument`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_employeedocument` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `issued_on` date DEFAULT NULL,
  `expires_on` date DEFAULT NULL,
  `identifier` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `document_type_id` bigint NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `people_employeedocum_document_type_id_2fc046b1_fk_people_do` (`document_type_id`),
  KEY `people_employeedocum_employee_id_8ccb99c5_fk_people_em` (`employee_id`),
  CONSTRAINT `people_employeedocum_document_type_id_2fc046b1_fk_people_do` FOREIGN KEY (`document_type_id`) REFERENCES `people_documenttype` (`id`),
  CONSTRAINT `people_employeedocum_employee_id_8ccb99c5_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_employeedocument`
--

LOCK TABLES `people_employeedocument` WRITE;
/*!40000 ALTER TABLE `people_employeedocument` DISABLE KEYS */;
/*!40000 ALTER TABLE `people_employeedocument` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_employeepersonal`
--

DROP TABLE IF EXISTS `people_employeepersonal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_employeepersonal` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `father_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `blood_group` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `marital_status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nationality` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pan_number` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `aadhaar_last4` varchar(4) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `employee_id` (`employee_id`),
  CONSTRAINT `people_employeeperso_employee_id_2a432c8f_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_employeepersonal`
--

LOCK TABLES `people_employeepersonal` WRITE;
/*!40000 ALTER TABLE `people_employeepersonal` DISABLE KEYS */;
INSERT INTO `people_employeepersonal` VALUES (1,'2026-11-30 11:54:02.655222','2026-11-30 11:54:02.655231','Iyer Sr.','O+','single','Indian','ABCDEF001F','F001',1),(2,'2026-11-30 11:54:02.839736','2026-11-30 11:54:02.839745','Rao Sr.','O+','single','Indian','ABCDEF002F','F002',2),(3,'2026-11-30 11:54:03.020625','2026-11-30 11:54:03.020641','Deshmukh Sr.','O+','single','Indian','ABCDEF003F','F003',3),(4,'2026-11-30 11:54:03.201653','2026-11-30 11:54:03.201660','Gupta Sr.','O+','single','Indian','ABCDEF004F','F004',4),(5,'2026-11-30 11:54:03.380353','2026-11-30 11:54:03.380369','Nair Sr.','O+','single','Indian','ABCDEF005F','F005',5),(6,'2026-11-30 11:54:03.561664','2026-11-30 11:54:03.561671','Patel Sr.','O+','single','Indian','ABCDEF006F','F006',6),(7,'2026-11-30 11:54:03.739908','2026-11-30 11:54:03.739915','Khan Sr.','O+','single','Indian','ABCDEF007F','F007',7),(8,'2026-11-30 11:54:03.919662','2026-12-01 14:03:59.677688','Shah Sr.','O+','single','Indian','ABCDEF008F','F008',8),(9,'2026-11-30 11:54:04.099445','2026-11-30 11:54:04.099453','Reddy Sr.','O+','single','Indian','ABCDEF009F','F009',9),(10,'2026-11-30 11:54:04.280488','2026-11-30 11:54:04.280495','Joshi Sr.','O+','single','Indian','ABCDEF010F','F010',10),(11,'2026-11-30 11:54:04.459985','2026-11-30 11:54:04.459992','D\'Souza Sr.','O+','single','Indian','ABCDEF011F','F011',11),(12,'2026-11-30 11:54:04.639169','2026-11-30 11:54:04.639176','Qureshi Sr.','O+','single','Indian','ABCDEF012F','F012',12),(13,'2026-11-30 11:54:04.818855','2026-11-30 11:54:04.818863','Menon Sr.','O+','single','Indian','ABCDEF013F','F013',13),(14,'2026-11-30 11:54:04.998147','2026-11-30 11:54:04.998155','Bose Sr.','O+','single','Indian','ABCDEF014F','F014',14),(15,'2026-11-30 11:54:05.177362','2026-11-30 11:54:05.177369','Vardhan Sr.','O+','single','Indian','ABCDEF015F','F015',15),(16,'2026-11-30 11:54:05.355639','2026-11-30 11:54:05.355647','Ali Sr.','O+','single','Indian','ABCDEF016F','F016',16),(17,'2026-11-30 11:54:05.537668','2026-11-30 11:54:05.537675','Kumar Sr.','O+','single','Indian','ABCDEF017F','F017',17);
/*!40000 ALTER TABLE `people_employeepersonal` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_exittask`
--

DROP TABLE IF EXISTS `people_exittask`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_exittask` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_done` tinyint(1) NOT NULL,
  `due_on` date DEFAULT NULL,
  `owner_id` bigint DEFAULT NULL,
  `resignation_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `people_exittask_owner_id_704baca9_fk_people_employee_id` (`owner_id`),
  KEY `people_exittask_resignation_id_a56706ae_fk_people_resignation_id` (`resignation_id`),
  CONSTRAINT `people_exittask_owner_id_704baca9_fk_people_employee_id` FOREIGN KEY (`owner_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `people_exittask_resignation_id_a56706ae_fk_people_resignation_id` FOREIGN KEY (`resignation_id`) REFERENCES `people_resignation` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_exittask`
--

LOCK TABLES `people_exittask` WRITE;
/*!40000 ALTER TABLE `people_exittask` DISABLE KEYS */;
/*!40000 ALTER TABLE `people_exittask` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_jobhistory`
--

DROP TABLE IF EXISTS `people_jobhistory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_jobhistory` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL,
  `note` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `department_id` bigint NOT NULL,
  `designation_id` bigint NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `people_jobhistory_department_id_69dd78f1_fk_organizat` (`department_id`),
  KEY `people_jobhistory_designation_id_ac4b7d66_fk_organizat` (`designation_id`),
  KEY `people_jobhistory_employee_id_b790ec37_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `people_jobhistory_department_id_69dd78f1_fk_organizat` FOREIGN KEY (`department_id`) REFERENCES `organization_department` (`id`),
  CONSTRAINT `people_jobhistory_designation_id_ac4b7d66_fk_organizat` FOREIGN KEY (`designation_id`) REFERENCES `organization_designation` (`id`),
  CONSTRAINT `people_jobhistory_employee_id_b790ec37_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_jobhistory`
--

LOCK TABLES `people_jobhistory` WRITE;
/*!40000 ALTER TABLE `people_jobhistory` DISABLE KEYS */;
INSERT INTO `people_jobhistory` VALUES (1,'2026-11-30 11:54:02.657190','2026-11-30 11:54:02.657198','2016-11-11',NULL,'Joined',1,1,1),(2,'2026-11-30 11:54:02.840848','2026-11-30 11:54:02.840855','2018-01-08',NULL,'Joined',2,2,2),(3,'2026-11-30 11:54:03.022661','2026-11-30 11:54:03.022667','2017-06-01',NULL,'Joined',4,3,3),(4,'2026-11-30 11:54:03.203004','2026-11-30 11:54:03.203011','2019-04-15',NULL,'Joined',2,4,4),(5,'2026-11-30 11:54:03.382499','2026-11-30 11:54:03.382506','2020-08-03',NULL,'Joined',3,5,5),(6,'2026-11-30 11:54:03.563022','2026-11-30 11:54:03.563029','2019-02-11',NULL,'Joined',3,6,6),(7,'2026-11-30 11:54:03.741693','2026-11-30 11:54:03.741699','2019-09-16',NULL,'Joined',4,7,7),(8,'2026-11-30 11:54:03.920989','2026-11-30 11:54:03.920995','2021-03-01',NULL,'Joined',4,9,8),(9,'2026-11-30 11:54:04.100796','2026-11-30 11:54:04.100802','2021-07-12',NULL,'Joined',4,9,9),(10,'2026-11-30 11:54:04.281851','2026-11-30 11:54:04.281858','2023-01-09',NULL,'Joined',4,10,10),(11,'2026-11-30 11:54:04.461368','2026-11-30 11:54:04.461374','2022-11-21',NULL,'Joined',4,10,11),(12,'2026-11-30 11:54:04.639907','2026-11-30 11:54:04.639913','2020-05-04',NULL,'Joined',5,11,12),(13,'2026-11-30 11:54:04.819925','2026-11-30 11:54:04.819931','2018-10-01',NULL,'Joined',6,8,13),(14,'2026-11-30 11:54:04.999156','2026-11-30 11:54:04.999163','2024-02-19',NULL,'Joined',6,12,14),(15,'2026-11-30 11:54:05.178696','2026-11-30 11:54:05.178704','2026-11-09',NULL,'Joined',4,13,15),(16,'2026-11-30 11:54:05.357607','2026-11-30 11:54:05.357614','2022-04-04',NULL,'Joined',4,10,16),(17,'2026-11-30 11:54:05.539301','2026-11-30 11:54:05.539308','2020-01-06',NULL,'Joined',4,10,17);
/*!40000 ALTER TABLE `people_jobhistory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_onboardingtask`
--

DROP TABLE IF EXISTS `people_onboardingtask`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_onboardingtask` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `due_on` date DEFAULT NULL,
  `is_done` tinyint(1) NOT NULL,
  `employee_id` bigint NOT NULL,
  `owner_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `people_onboardingtask_employee_id_388956f5_fk_people_employee_id` (`employee_id`),
  KEY `people_onboardingtask_owner_id_e8abf645_fk_people_employee_id` (`owner_id`),
  CONSTRAINT `people_onboardingtask_employee_id_388956f5_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `people_onboardingtask_owner_id_e8abf645_fk_people_employee_id` FOREIGN KEY (`owner_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_onboardingtask`
--

LOCK TABLES `people_onboardingtask` WRITE;
/*!40000 ALTER TABLE `people_onboardingtask` DISABLE KEYS */;
INSERT INTO `people_onboardingtask` VALUES (1,'Collect ID proof','2026-11-12',0,15,4),(2,'Issue laptop','2026-11-10',1,15,4),(3,'Last 3 months bank statement','2024-09-23',0,2,4),(4,'Complete your profile','2024-09-19',0,2,2),(5,'PAN card','2024-09-23',0,2,4);
/*!40000 ALTER TABLE `people_onboardingtask` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_profilechangerequest`
--

DROP TABLE IF EXISTS `people_profilechangerequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_profilechangerequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `field` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `old_value` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `new_value` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decided_at` datetime(6) DEFAULT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `people_profilechange_approver_id_c9e0f051_fk_people_em` (`approver_id`),
  KEY `people_profilechange_employee_id_56afc0c8_fk_people_em` (`employee_id`),
  CONSTRAINT `people_profilechange_approver_id_c9e0f051_fk_people_em` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `people_profilechange_employee_id_56afc0c8_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_profilechangerequest`
--

LOCK TABLES `people_profilechangerequest` WRITE;
/*!40000 ALTER TABLE `people_profilechangerequest` DISABLE KEYS */;
INSERT INTO `people_profilechangerequest` VALUES (1,'2026-12-01 14:03:59.433922','2026-12-01 14:03:59.433943','phone','+91 980080008','+91 9848012345','pending','',NULL,NULL,8),(2,'2026-12-01 14:03:59.437717','2026-12-01 14:03:59.437733','blood_group','O+','B+','rejected','Keep the value already on the personal record.','2026-11-18 06:00:00.000000',7,9);
/*!40000 ALTER TABLE `people_profilechangerequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_resignation`
--

DROP TABLE IF EXISTS `people_resignation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_resignation` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `submitted_on` date NOT NULL,
  `requested_last_day` date NOT NULL,
  `approved_last_day` date DEFAULT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `people_resignation_approver_id_4ff93a21_fk_people_employee_id` (`approver_id`),
  KEY `people_resignation_employee_id_1efecbc0_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `people_resignation_approver_id_4ff93a21_fk_people_employee_id` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `people_resignation_employee_id_1efecbc0_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_resignation`
--

LOCK TABLES `people_resignation` WRITE;
/*!40000 ALTER TABLE `people_resignation` DISABLE KEYS */;
INSERT INTO `people_resignation` VALUES (1,'2026-11-30 11:54:05.549346','2026-11-30 11:54:05.549359','2026-10-20','2026-12-15','2026-12-15','Moving cities.','approved','',7,16),(2,'2026-11-30 11:54:05.550241','2026-11-30 11:54:05.550250','2026-11-20','2027-01-15',NULL,'Higher studies.','pending','',13,14),(3,'2026-11-30 11:54:05.550662','2026-11-30 11:54:05.550682','2026-09-01','2026-10-31','2026-10-31','Career break.','completed','',7,17);
/*!40000 ALTER TABLE `people_resignation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `people_welcomeanswer`
--

DROP TABLE IF EXISTS `people_welcomeanswer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `people_welcomeanswer` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_welcome_answer` (`employee_id`,`code`),
  CONSTRAINT `people_welcomeanswer_employee_id_a8d4900a_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `people_welcomeanswer`
--

LOCK TABLES `people_welcomeanswer` WRITE;
/*!40000 ALTER TABLE `people_welcomeanswer` DISABLE KEYS */;
/*!40000 ALTER TABLE `people_welcomeanswer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_agendatemplate`
--

DROP TABLE IF EXISTS `performance_agendatemplate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_agendatemplate` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(140) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_agendate_owner_id_fd225690_fk_people_em` (`owner_id`),
  CONSTRAINT `performance_agendate_owner_id_fd225690_fk_people_em` FOREIGN KEY (`owner_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_agendatemplate`
--

LOCK TABLES `performance_agendatemplate` WRITE;
/*!40000 ALTER TABLE `performance_agendatemplate` DISABLE KEYS */;
/*!40000 ALTER TABLE `performance_agendatemplate` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_careerlevel`
--

DROP TABLE IF EXISTS `performance_careerlevel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_careerlevel` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rank` smallint unsigned NOT NULL,
  `description` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `path_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_career_rank` (`path_id`,`rank`),
  CONSTRAINT `performance_careerle_path_id_9f1a5727_fk_performan` FOREIGN KEY (`path_id`) REFERENCES `performance_careerpath` (`id`),
  CONSTRAINT `performance_careerlevel_chk_1` CHECK ((`rank` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_careerlevel`
--

LOCK TABLES `performance_careerlevel` WRITE;
/*!40000 ALTER TABLE `performance_careerlevel` DISABLE KEYS */;
INSERT INTO `performance_careerlevel` VALUES (1,'Intern',1,'',1),(2,'Engineer',2,'',1),(3,'Senior engineer',3,'',1),(4,'Engineering manager',4,'',1),(5,'VP Engineering',5,'',1);
/*!40000 ALTER TABLE `performance_careerlevel` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_careerpath`
--

DROP TABLE IF EXISTS `performance_careerpath`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_careerpath` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `department_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `performance_careerpa_department_id_9c06e920_fk_organizat` (`department_id`),
  CONSTRAINT `performance_careerpa_department_id_9c06e920_fk_organizat` FOREIGN KEY (`department_id`) REFERENCES `organization_department` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_careerpath`
--

LOCK TABLES `performance_careerpath` WRITE;
/*!40000 ALTER TABLE `performance_careerpath` DISABLE KEYS */;
INSERT INTO `performance_careerpath` VALUES (1,'2026-11-30 11:54:05.905677','2026-11-30 11:54:05.905690','Engineering',4);
/*!40000 ALTER TABLE `performance_careerpath` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_competencyrequest`
--

DROP TABLE IF EXISTS `performance_competencyrequest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_competencyrequest` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `requested_level` smallint unsigned NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `reviewer_id` bigint DEFAULT NULL,
  `skill_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_competen_employee_id_63ff3713_fk_people_em` (`employee_id`),
  KEY `performance_competen_reviewer_id_461fa0f6_fk_people_em` (`reviewer_id`),
  KEY `performance_competen_skill_id_fa12668b_fk_performan` (`skill_id`),
  CONSTRAINT `performance_competen_employee_id_63ff3713_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_competen_reviewer_id_461fa0f6_fk_people_em` FOREIGN KEY (`reviewer_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_competen_skill_id_fa12668b_fk_performan` FOREIGN KEY (`skill_id`) REFERENCES `performance_skill` (`id`),
  CONSTRAINT `performance_competencyrequest_chk_1` CHECK ((`requested_level` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_competencyrequest`
--

LOCK TABLES `performance_competencyrequest` WRITE;
/*!40000 ALTER TABLE `performance_competencyrequest` DISABLE KEYS */;
/*!40000 ALTER TABLE `performance_competencyrequest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_employeeskill`
--

DROP TABLE IF EXISTS `performance_employeeskill`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_employeeskill` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `level` smallint unsigned NOT NULL,
  `assessed_on` date NOT NULL,
  `employee_id` bigint NOT NULL,
  `skill_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_employee_skill` (`employee_id`,`skill_id`),
  KEY `performance_employee_skill_id_8fc2af85_fk_performan` (`skill_id`),
  CONSTRAINT `performance_employee_employee_id_281874bc_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_employee_skill_id_8fc2af85_fk_performan` FOREIGN KEY (`skill_id`) REFERENCES `performance_skill` (`id`),
  CONSTRAINT `performance_employeeskill_chk_1` CHECK ((`level` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_employeeskill`
--

LOCK TABLES `performance_employeeskill` WRITE;
/*!40000 ALTER TABLE `performance_employeeskill` DISABLE KEYS */;
INSERT INTO `performance_employeeskill` VALUES (1,4,'2026-10-01',8,2),(2,5,'2026-09-01',5,5);
/*!40000 ALTER TABLE `performance_employeeskill` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_feedback`
--

DROP TABLE IF EXISTS `performance_feedback`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_feedback` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_internal_note` tinyint(1) NOT NULL,
  `author_id` bigint NOT NULL,
  `recipient_id` bigint NOT NULL,
  `kind` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_feedback_author_id_1d593db9_fk_people_employee_id` (`author_id`),
  KEY `performance_feedback_recipient_id_678d26a0_fk_people_employee_id` (`recipient_id`),
  CONSTRAINT `performance_feedback_author_id_1d593db9_fk_people_employee_id` FOREIGN KEY (`author_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_feedback_recipient_id_678d26a0_fk_people_employee_id` FOREIGN KEY (`recipient_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_feedback`
--

LOCK TABLES `performance_feedback` WRITE;
/*!40000 ALTER TABLE `performance_feedback` DISABLE KEYS */;
INSERT INTO `performance_feedback` VALUES (1,'2026-11-30 11:54:05.900560','2026-11-30 11:54:05.900568','Your release notes are the reason support stopped guessing.',0,3,7,'feedback');
/*!40000 ALTER TABLE `performance_feedback` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_goal`
--

DROP TABLE IF EXISTS `performance_goal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_goal` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `metric` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `due_date` date NOT NULL,
  `progress_percent` smallint unsigned NOT NULL,
  `weight` decimal(5,2) NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `parent_id` bigint DEFAULT NULL,
  `kra_type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `timeframe_year` smallint unsigned NOT NULL,
  `include_in_reviews` tinyint(1) NOT NULL,
  `progress_type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_value` decimal(10,2) NOT NULL,
  `end_value` decimal(10,2) NOT NULL,
  `direction` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `auto_update` tinyint(1) NOT NULL,
  `tags` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_private` tinyint(1) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_goal_employee_id_29787fff_fk_people_employee_id` (`employee_id`),
  KEY `performance_goal_parent_id_6fa86e85_fk_performance_goal_id` (`parent_id`),
  CONSTRAINT `performance_goal_employee_id_29787fff_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_goal_parent_id_6fa86e85_fk_performance_goal_id` FOREIGN KEY (`parent_id`) REFERENCES `performance_goal` (`id`),
  CONSTRAINT `performance_goal_chk_1` CHECK ((`progress_percent` >= 0)),
  CONSTRAINT `performance_goal_chk_2` CHECK ((`timeframe_year` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_goal`
--

LOCK TABLES `performance_goal` WRITE;
/*!40000 ALTER TABLE `performance_goal` DISABLE KEYS */;
INSERT INTO `performance_goal` VALUES (1,'2026-11-30 11:54:05.899105','2026-11-30 11:54:05.899114','Close the payroll worksheet','','November payroll finalized without a manual sheet','2026-11-01','2026-11-30',70,40.00,'active',8,NULL,'individual',2026,1,'percentage',0.00,100.00,'increase',0,'',0),(2,'2026-11-30 11:54:05.899966','2026-11-30 11:54:05.899974','Keep the team unblocked','','Open requests older than 5 days','2026-10-01','2026-12-31',40,30.00,'active',7,NULL,'individual',2026,1,'percentage',0.00,100.00,'increase',0,'',0);
/*!40000 ALTER TABLE `performance_goal` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_growthitem`
--

DROP TABLE IF EXISTS `performance_growthitem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_growthitem` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `due_date` date DEFAULT NULL,
  `is_done` tinyint(1) NOT NULL,
  `plan_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_growthit_plan_id_6ccd043b_fk_performan` (`plan_id`),
  CONSTRAINT `performance_growthit_plan_id_6ccd043b_fk_performan` FOREIGN KEY (`plan_id`) REFERENCES `performance_growthplan` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_growthitem`
--

LOCK TABLES `performance_growthitem` WRITE;
/*!40000 ALTER TABLE `performance_growthitem` DISABLE KEYS */;
INSERT INTO `performance_growthitem` VALUES (1,'Lead one design review','2026-12-18',0,1);
/*!40000 ALTER TABLE `performance_growthitem` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_growthplan`
--

DROP TABLE IF EXISTS `performance_growthplan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_growthplan` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_growthpl_employee_id_a17eb226_fk_people_em` (`employee_id`),
  CONSTRAINT `performance_growthpl_employee_id_a17eb226_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_growthplan`
--

LOCK TABLES `performance_growthplan` WRITE;
/*!40000 ALTER TABLE `performance_growthplan` DISABLE KEYS */;
INSERT INTO `performance_growthplan` VALUES (1,'2026-11-30 11:54:05.902375','2026-11-30 11:54:05.902383','Staff-level communication','active','2026-11-01','2027-03-31',9);
/*!40000 ALTER TABLE `performance_growthplan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_keyresult`
--

DROP TABLE IF EXISTS `performance_keyresult`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_keyresult` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `target_value` decimal(10,2) NOT NULL,
  `current_value` decimal(10,2) NOT NULL,
  `unit` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `goal_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_keyresult_goal_id_2c3414c8_fk_performance_goal_id` (`goal_id`),
  CONSTRAINT `performance_keyresult_goal_id_2c3414c8_fk_performance_goal_id` FOREIGN KEY (`goal_id`) REFERENCES `performance_goal` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_keyresult`
--

LOCK TABLES `performance_keyresult` WRITE;
/*!40000 ALTER TABLE `performance_keyresult` DISABLE KEYS */;
INSERT INTO `performance_keyresult` VALUES (1,'Inbox cleared twice a week',8.00,5.00,'weeks',2);
/*!40000 ALTER TABLE `performance_keyresult` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_meetingaction`
--

DROP TABLE IF EXISTS `performance_meetingaction`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_meetingaction` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `due_date` date DEFAULT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `meeting_id` bigint DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_meetinga_employee_id_72c1c557_fk_people_em` (`employee_id`),
  KEY `performance_meetinga_meeting_id_90e09b00_fk_performan` (`meeting_id`),
  CONSTRAINT `performance_meetinga_employee_id_72c1c557_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_meetinga_meeting_id_90e09b00_fk_performan` FOREIGN KEY (`meeting_id`) REFERENCES `performance_oneonone` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_meetingaction`
--

LOCK TABLES `performance_meetingaction` WRITE;
/*!40000 ALTER TABLE `performance_meetingaction` DISABLE KEYS */;
/*!40000 ALTER TABLE `performance_meetingaction` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_oneonone`
--

DROP TABLE IF EXISTS `performance_oneonone`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_oneonone` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `scheduled_at` datetime(6) NOT NULL,
  `agenda` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `notes` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `manager_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_oneonone_employee_id_89dde086_fk_people_employee_id` (`employee_id`),
  KEY `performance_oneonone_manager_id_5f3af57a_fk_people_employee_id` (`manager_id`),
  CONSTRAINT `performance_oneonone_employee_id_89dde086_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_oneonone_manager_id_5f3af57a_fk_people_employee_id` FOREIGN KEY (`manager_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_oneonone`
--

LOCK TABLES `performance_oneonone` WRITE;
/*!40000 ALTER TABLE `performance_oneonone` DISABLE KEYS */;
INSERT INTO `performance_oneonone` VALUES (1,'2026-11-30 11:54:05.900856','2026-11-30 11:54:05.900864','2026-11-27 10:30:00.000000','Delivery cadence and the Saturday support rota','','scheduled',10,7);
/*!40000 ALTER TABLE `performance_oneonone` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_performanceplan`
--

DROP TABLE IF EXISTS `performance_performanceplan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_performanceplan` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `title` varchar(160) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reason` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `owner_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_performa_employee_id_d5cec800_fk_people_em` (`employee_id`),
  KEY `performance_performa_owner_id_bebae8b0_fk_people_em` (`owner_id`),
  CONSTRAINT `performance_performa_employee_id_d5cec800_fk_people_em` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_performa_owner_id_bebae8b0_fk_people_em` FOREIGN KEY (`owner_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_performanceplan`
--

LOCK TABLES `performance_performanceplan` WRITE;
/*!40000 ALTER TABLE `performance_performanceplan` DISABLE KEYS */;
INSERT INTO `performance_performanceplan` VALUES (1,'2026-11-30 11:54:05.901150','2026-11-30 11:54:05.901157','Delivery cadence','Two releases slipped in October. This plan is about making the next three predictable.','2026-11-01','2027-01-31','in_progress',10,7);
/*!40000 ALTER TABLE `performance_performanceplan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_plantask`
--

DROP TABLE IF EXISTS `performance_plantask`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_plantask` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `due_date` date DEFAULT NULL,
  `is_done` tinyint(1) NOT NULL,
  `plan_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_plantask_plan_id_4ca26b24_fk_performan` (`plan_id`),
  CONSTRAINT `performance_plantask_plan_id_4ca26b24_fk_performan` FOREIGN KEY (`plan_id`) REFERENCES `performance_performanceplan` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_plantask`
--

LOCK TABLES `performance_plantask` WRITE;
/*!40000 ALTER TABLE `performance_plantask` DISABLE KEYS */;
INSERT INTO `performance_plantask` VALUES (1,'Publish a Friday status before 4 pm','2026-12-04',0,1),(2,'Pair on the next rollout checklist','2026-12-11',1,1);
/*!40000 ALTER TABLE `performance_plantask` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_review`
--

DROP TABLE IF EXISTS `performance_review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_review` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `self_rating` decimal(3,1) DEFAULT NULL,
  `manager_rating` decimal(3,1) DEFAULT NULL,
  `potential_rating` decimal(3,1) DEFAULT NULL,
  `self_summary` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `manager_summary` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `reviewer_id` bigint DEFAULT NULL,
  `cycle_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_review` (`cycle_id`,`employee_id`),
  KEY `performance_review_employee_id_b735dca0_fk_people_employee_id` (`employee_id`),
  KEY `performance_review_reviewer_id_895082fc_fk_people_employee_id` (`reviewer_id`),
  CONSTRAINT `performance_review_cycle_id_ba151c9d_fk_performan` FOREIGN KEY (`cycle_id`) REFERENCES `performance_reviewcycle` (`id`),
  CONSTRAINT `performance_review_employee_id_b735dca0_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_review_reviewer_id_895082fc_fk_people_employee_id` FOREIGN KEY (`reviewer_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_review`
--

LOCK TABLES `performance_review` WRITE;
/*!40000 ALTER TABLE `performance_review` DISABLE KEYS */;
INSERT INTO `performance_review` VALUES (1,'2026-11-30 11:54:05.898519','2026-11-30 11:54:05.898534','manager_done',4.0,4.5,4.0,'Shipped payroll worksheets.','Ready for larger product bets.',8,7,1);
/*!40000 ALTER TABLE `performance_review` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_reviewanswer`
--

DROP TABLE IF EXISTS `performance_reviewanswer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_reviewanswer` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `rating` decimal(3,1) DEFAULT NULL,
  `comments` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `author_id` bigint NOT NULL,
  `review_id` bigint NOT NULL,
  `question_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_review_answer` (`review_id`,`question_id`,`author_id`),
  KEY `performance_reviewan_author_id_7fe9860a_fk_people_em` (`author_id`),
  KEY `performance_reviewan_question_id_fb825532_fk_performan` (`question_id`),
  CONSTRAINT `performance_reviewan_author_id_7fe9860a_fk_people_em` FOREIGN KEY (`author_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `performance_reviewan_question_id_fb825532_fk_performan` FOREIGN KEY (`question_id`) REFERENCES `performance_reviewquestion` (`id`),
  CONSTRAINT `performance_reviewan_review_id_390a9dc1_fk_performan` FOREIGN KEY (`review_id`) REFERENCES `performance_review` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_reviewanswer`
--

LOCK TABLES `performance_reviewanswer` WRITE;
/*!40000 ALTER TABLE `performance_reviewanswer` DISABLE KEYS */;
/*!40000 ALTER TABLE `performance_reviewanswer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_reviewcycle`
--

DROP TABLE IF EXISTS `performance_reviewcycle`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_reviewcycle` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_reviewcycle`
--

LOCK TABLES `performance_reviewcycle` WRITE;
/*!40000 ALTER TABLE `performance_reviewcycle` DISABLE KEYS */;
INSERT INTO `performance_reviewcycle` VALUES (1,'2026-11-30 11:54:05.896547','2026-11-30 11:54:05.896562','H1 FY27','2026-10-01','2026-12-15','active');
/*!40000 ALTER TABLE `performance_reviewcycle` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_reviewquestion`
--

DROP TABLE IF EXISTS `performance_reviewquestion`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_reviewquestion` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `prompt` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `who` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` smallint unsigned NOT NULL,
  `cycle_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  KEY `performance_reviewqu_cycle_id_e29cc309_fk_performan` (`cycle_id`),
  CONSTRAINT `performance_reviewqu_cycle_id_e29cc309_fk_performan` FOREIGN KEY (`cycle_id`) REFERENCES `performance_reviewcycle` (`id`),
  CONSTRAINT `performance_reviewquestion_chk_1` CHECK ((`sort_order` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_reviewquestion`
--

LOCK TABLES `performance_reviewquestion` WRITE;
/*!40000 ALTER TABLE `performance_reviewquestion` DISABLE KEYS */;
INSERT INTO `performance_reviewquestion` VALUES (1,'What did you ship?','self',1,1),(2,'Where should they grow next?','manager',2,1);
/*!40000 ALTER TABLE `performance_reviewquestion` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `performance_skill`
--

DROP TABLE IF EXISTS `performance_skill`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `performance_skill` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `performance_skill`
--

LOCK TABLES `performance_skill` WRITE;
/*!40000 ALTER TABLE `performance_skill` DISABLE KEYS */;
INSERT INTO `performance_skill` VALUES (1,'Python','Engineering'),(2,'Django','Engineering'),(3,'MySQL','Engineering'),(4,'Recruiting','People'),(5,'Payroll','Finance'),(6,'Figma','Design');
/*!40000 ALTER TABLE `performance_skill` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `psa_client`
--

DROP TABLE IF EXISTS `psa_client`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `psa_client` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact_email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `psa_client`
--

LOCK TABLES `psa_client` WRITE;
/*!40000 ALTER TABLE `psa_client` DISABLE KEYS */;
INSERT INTO `psa_client` VALUES (1,'2026-11-30 11:54:05.877006','2026-11-30 11:54:05.877013','Northwind Retail','NW','Lina George','lina@northwind.example'),(2,'2026-11-30 11:54:05.877591','2026-11-30 11:54:05.877611','TIF Internal','INT','','');
/*!40000 ALTER TABLE `psa_client` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `psa_project`
--

DROP TABLE IF EXISTS `psa_project`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `psa_project` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `name` varchar(140) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date DEFAULT NULL,
  `client_id` bigint NOT NULL,
  `manager_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`),
  KEY `psa_project_client_id_e5e0c66a_fk_psa_client_id` (`client_id`),
  KEY `psa_project_manager_id_36ba46e8_fk_people_employee_id` (`manager_id`),
  CONSTRAINT `psa_project_client_id_e5e0c66a_fk_psa_client_id` FOREIGN KEY (`client_id`) REFERENCES `psa_client` (`id`),
  CONSTRAINT `psa_project_manager_id_36ba46e8_fk_people_employee_id` FOREIGN KEY (`manager_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `psa_project`
--

LOCK TABLES `psa_project` WRITE;
/*!40000 ALTER TABLE `psa_project` DISABLE KEYS */;
INSERT INTO `psa_project` VALUES (1,'2026-11-30 11:54:05.877958','2026-11-30 11:54:05.877974','People portal','PPL-1','active','2026-10-01',NULL,2,7),(2,'2026-11-30 11:54:05.878774','2026-11-30 11:54:05.878782','Store rollout','NW-4','active','2026-09-01',NULL,1,3);
/*!40000 ALTER TABLE `psa_project` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `psa_projectmember`
--

DROP TABLE IF EXISTS `psa_projectmember`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `psa_projectmember` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role_name` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `employee_id` bigint NOT NULL,
  `project_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_project_member` (`project_id`,`employee_id`),
  KEY `psa_projectmember_employee_id_2afea1f6_fk_people_employee_id` (`employee_id`),
  CONSTRAINT `psa_projectmember_employee_id_2afea1f6_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `psa_projectmember_project_id_0cdf3cef_fk_psa_project_id` FOREIGN KEY (`project_id`) REFERENCES `psa_project` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `psa_projectmember`
--

LOCK TABLES `psa_projectmember` WRITE;
/*!40000 ALTER TABLE `psa_projectmember` DISABLE KEYS */;
INSERT INTO `psa_projectmember` VALUES (1,'Engineer',8,1),(2,'Manager',7,1),(3,'Engineer',10,2);
/*!40000 ALTER TABLE `psa_projectmember` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `psa_timesheet`
--

DROP TABLE IF EXISTS `psa_timesheet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `psa_timesheet` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `week_start` date NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision_note` varchar(240) COLLATE utf8mb4_unicode_ci NOT NULL,
  `approver_id` bigint DEFAULT NULL,
  `employee_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_timesheet_week` (`employee_id`,`week_start`),
  KEY `psa_timesheet_approver_id_41cb661d_fk_people_employee_id` (`approver_id`),
  CONSTRAINT `psa_timesheet_approver_id_41cb661d_fk_people_employee_id` FOREIGN KEY (`approver_id`) REFERENCES `people_employee` (`id`),
  CONSTRAINT `psa_timesheet_employee_id_49db4ec8_fk_people_employee_id` FOREIGN KEY (`employee_id`) REFERENCES `people_employee` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `psa_timesheet`
--

LOCK TABLES `psa_timesheet` WRITE;
/*!40000 ALTER TABLE `psa_timesheet` DISABLE KEYS */;
INSERT INTO `psa_timesheet` VALUES (1,'2026-11-30 11:54:05.879648','2026-11-30 11:54:05.879658','2026-11-23','pending','',7,8),(2,'2026-11-30 12:38:35.746097','2026-12-01 10:55:46.521558','2026-11-30','pending','',1,2),(3,'2026-12-01 11:06:29.443665','2026-12-01 11:06:29.443677','2026-11-30','draft','',2,4),(4,'2026-12-01 11:06:29.503738','2026-12-01 11:06:29.503751','2026-11-30','draft','',7,8),(5,'2026-12-01 11:38:00.226240','2026-12-01 11:38:00.226254','2026-11-30','draft','',3,7),(6,'2026-12-01 11:38:00.473520','2026-12-01 11:38:00.473545','2026-11-30','draft','',2,5);
/*!40000 ALTER TABLE `psa_timesheet` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `psa_timesheetentry`
--

DROP TABLE IF EXISTS `psa_timesheetentry`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `psa_timesheetentry` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `work_date` date NOT NULL,
  `hours` decimal(4,2) NOT NULL,
  `note` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `project_id` bigint NOT NULL,
  `timesheet_id` bigint NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_timesheet_entry` (`timesheet_id`,`project_id`,`work_date`),
  KEY `psa_timesheetentry_project_id_2808f8fb_fk_psa_project_id` (`project_id`),
  CONSTRAINT `psa_timesheetentry_project_id_2808f8fb_fk_psa_project_id` FOREIGN KEY (`project_id`) REFERENCES `psa_project` (`id`),
  CONSTRAINT `psa_timesheetentry_timesheet_id_0949de54_fk_psa_timesheet_id` FOREIGN KEY (`timesheet_id`) REFERENCES `psa_timesheet` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `psa_timesheetentry`
--

LOCK TABLES `psa_timesheetentry` WRITE;
/*!40000 ALTER TABLE `psa_timesheetentry` DISABLE KEYS */;
INSERT INTO `psa_timesheetentry` VALUES (1,'2026-11-23',8.00,'Payslip screen',1,1),(2,'2026-11-24',7.50,'Leave balances',1,1),(3,'2026-11-30',8.00,'test',1,2);
/*!40000 ALTER TABLE `psa_timesheetentry` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'tif_hrms'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-04 15:00:06
