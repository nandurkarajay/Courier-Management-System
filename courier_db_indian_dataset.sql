-- ============================================================================
-- Courier Management System (courier_db) - Simulated Indian Dataset
-- Compatible with MySQL 8.0
-- Schema matched strictly to provided ER Diagram
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `courier_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `courier_db`;

-- ============================================================================
-- 1. Schema Definition (IF NOT EXISTS to preserve existing structure)
-- ============================================================================

CREATE TABLE IF NOT EXISTS `city` (
  `city_id` INT NOT NULL AUTO_INCREMENT,
  `cname` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`city_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `branch` (
  `bid` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(150) NOT NULL,
  `address` VARCHAR(255) NOT NULL,
  `pin` VARCHAR(10) NOT NULL,
  `cityid` INT NOT NULL,
  PRIMARY KEY (`bid`),
  CONSTRAINT `fk_branch_city` FOREIGN KEY (`cityid`) REFERENCES `city` (`city_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `mode` (
  `mid` INT NOT NULL AUTO_INCREMENT,
  `mname` VARCHAR(50) NOT NULL,
  PRIMARY KEY (`mid`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `customer` (
  `cid` INT NOT NULL AUTO_INCREMENT,
  `cname` VARCHAR(150) NOT NULL,
  `ph` VARCHAR(15) NOT NULL,
  `cadd` VARCHAR(255) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `city_id` INT NOT NULL,
  PRIMARY KEY (`cid`),
  UNIQUE KEY `uq_customer_ph` (`ph`),
  UNIQUE KEY `uq_customer_email` (`email`),
  CONSTRAINT `fk_customer_city` FOREIGN KEY (`city_id`) REFERENCES `city` (`city_id`)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS `courier` (
  `courier_id` INT NOT NULL AUTO_INCREMENT,
  `cid` INT NOT NULL,
  `s_bid` INT NOT NULL,
  `d_bid` INT NOT NULL,
  `pay_amt` DECIMAL(10, 2) NOT NULL,
  `mode_id` INT NOT NULL,
  `date` DATE NOT NULL,
  `receiver_name` VARCHAR(150) NOT NULL,
  `receiver_ph` VARCHAR(15) NOT NULL,
  `status` VARCHAR(30) NOT NULL,
  `delivery_date` DATE NOT NULL,
  PRIMARY KEY (`courier_id`),
  CONSTRAINT `fk_courier_customer` FOREIGN KEY (`cid`) REFERENCES `customer` (`cid`),
  CONSTRAINT `fk_courier_sbranch` FOREIGN KEY (`s_bid`) REFERENCES `branch` (`bid`),
  CONSTRAINT `fk_courier_dbranch` FOREIGN KEY (`d_bid`) REFERENCES `branch` (`bid`),
  CONSTRAINT `fk_courier_mode` FOREIGN KEY (`mode_id`) REFERENCES `mode` (`mid`),
  CONSTRAINT `chk_courier_status` CHECK (`status` IN ('Delivered', 'In Transit', 'Booked', 'Cancelled', 'Returned')),
  CONSTRAINT `chk_courier_branches` CHECK (`s_bid` <> `d_bid`),
  CONSTRAINT `chk_courier_amt` CHECK (`pay_amt` > 0),
  CONSTRAINT `chk_courier_dates` CHECK (`delivery_date` >= `date`)
) ENGINE=InnoDB;

-- ============================================================================
-- 2. Seed Master Tables (Retains existing master data if already populated)
-- ============================================================================

INSERT IGNORE INTO `city` (`city_id`, `cname`) VALUES
(1, 'Mumbai'),
(2, 'Delhi'),
(3, 'Bengaluru'),
(4, 'Hyderabad'),
(5, 'Pune'),
(6, 'Chennai'),
(7, 'Kolkata'),
(8, 'Ahmedabad'),
(9, 'Jaipur'),
(10, 'Lucknow');

INSERT IGNORE INTO `branch` (`bid`, `name`, `address`, `pin`, `cityid`) VALUES
(1, 'Andheri West Hub', 'Plot 14, Link Road, Andheri West, Mumbai', '400053', 1),
(2, 'Dadar Central Office', 'Shop 5, Gokhale Road, Dadar West, Mumbai', '400028', 1),
(3, 'Connaught Place Hub', 'Block B-12, Inner Circle, Connaught Place, New Delhi', '110001', 2),
(4, 'Saket Express Center', 'Plot 45, Press Enclave Road, Saket, New Delhi', '110017', 2),
(5, 'Koramangala Hub', '80 Feet Road, 4th Block, Koramangala, Bengaluru', '560034', 3),
(6, 'Whitefield Logistics Center', 'ITPL Main Road, Whitefield, Bengaluru', '560066', 3),
(7, 'Banjara Hills Hub', 'Road No 12, Banjara Hills, Hyderabad', '500034', 4),
(8, 'Hitech City Branch', 'Madhapur Main Road, Hitech City, Hyderabad', '500081', 4),
(9, 'Shivajinagar Hub', 'JM Road, Shivajinagar, Pune', '411005', 5),
(10, 'Hinjawadi IT Park Branch', 'Phase 1, Rajiv Gandhi Infotech Park, Hinjawadi, Pune', '411057', 5),
(11, 'T Nagar Hub', 'Usman Road, T Nagar, Chennai', '600017', 6),
(12, 'Salt Lake Sector V Hub', 'Block EP, Sector V, Salt Lake, Kolkata', '700091', 7),
(13, 'Navrangpura Hub', 'CG Road, Navrangpura, Ahmedabad', '380009', 8),
(14, 'Malviya Nagar Hub', 'JLN Marg, Malviya Nagar, Jaipur', '302017', 9),
(15, 'Gomti Nagar Hub', 'Vibhuti Khand, Gomti Nagar, Lucknow', '226010', 10);

INSERT IGNORE INTO `mode` (`mid`, `mname`) VALUES
(1, 'Air'),
(2, 'Express'),
(3, 'Rail'),
(4, 'Road');

-- ============================================================================
-- 3. Replace Existing Customer and Courier Records
-- ============================================================================

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE `courier`;
TRUNCATE TABLE `customer`;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- 4. Insert 120 Simulated Indian Customer Records
-- ============================================================================

INSERT INTO `customer` (`cid`, `cname`, `ph`, `cadd`, `email`, `city_id`) VALUES
(1, 'Navya Kulkarni', '9843321819', 'Flat 133, Shanti Niwas, Borivali West, Mumbai - 400092', 'navya.kulkarni@gmail.com', 1),
(2, 'Pranav Singh', '8290838637', 'Flat 385, Shanti Niwas, Janakpuri, Delhi - 110058', 'pranav.singh@yahoo.co.in', 2),
(3, 'Neha Mukherjee', '8942351161', 'Flat 453, Vasant Vihar, HSR Layout Sector 2, Bengaluru - 560102', 'neha.mukherjee@outlook.com', 3),
(4, 'Nandini Patel', '7578161849', 'Flat 692, Greenview Residency, Kondapur, Hyderabad - 500084', 'nandini.patel@gmail.com', 4),
(5, 'Aditya Goyal', '9141316475', 'Flat 480, Surya Enclave, Viman Nagar, Pune - 411014', 'aditya.goyal@yahoo.co.in', 5),
(6, 'Shreya Chauhan', '7619283276', 'Flat 756, Metro Heights, Velachery, Chennai - 600042', 'shreya.chauhan@yahoo.co.in', 6),
(7, 'Pooja Pandey', '7203056413', 'Flat 836, Surya Enclave, Dum Dum, Kolkata - 700074', 'pooja.pandey@yahoo.co.in', 7),
(8, 'Kavya Murthy', '8672423884', 'Flat 539, Vasant Vihar, Prahlad Nagar, Ahmedabad - 380015', 'kavya.murthy@rediffmail.com', 8),
(9, 'Rahul Singh', '9587101226', 'Flat 166, Lotus Apartments, Tonk Road, Jaipur - 302018', 'rahul.singh@rediffmail.com', 9),
(10, 'Riya Bose', '8248018451', 'Flat 546, Sai Krupa, Hazratganj, Lucknow - 226001', 'riya.bose@rediffmail.com', 10),
(11, 'Aarav Rastogi', '7548281489', 'Flat 257, Surya Enclave, Bandra West, Mumbai - 400050', 'aarav.rastogi@yahoo.co.in', 1),
(12, 'Kiara Shinde', '8209570154', 'Flat 160, Greenview Residency, Dwarka Sector 10, Delhi - 110075', 'kiara.shinde@hotmail.com', 2),
(13, 'Sai Iyer', '7571822782', 'Flat 641, Vasant Vihar, HSR Layout Sector 2, Bengaluru - 560102', 'sai.iyer@rediffmail.com', 3),
(14, 'Pranav Malhotra', '7434657871', 'Flat 331, Gokul Dham, Jubilee Hills, Hyderabad - 500033', 'pranav.malhotra@outlook.com', 4),
(15, 'Vivaan Bhatia', '8139301031', 'Flat 439, Gokul Dham, Kothrud, Pune - 411038', 'vivaan.bhatia@hotmail.com', 5),
(16, 'Aarush Chauhan', '7773829973', 'Flat 517, Greenview Residency, Mylapore, Chennai - 600004', 'aarush.chauhan@gmail.com', 6),
(17, 'Reyansh Goyal', '8556670106', 'Flat 212, Greenview Residency, Behala, Kolkata - 700034', 'reyansh.goyal@yahoo.co.in', 7),
(18, 'Advik Malhotra', '8426247317', 'Flat 201, Shanti Niwas, Prahlad Nagar, Ahmedabad - 380015', 'advik.malhotra@hotmail.com', 8),
(19, 'Aditi Sharma', '9732677360', 'Flat 489, Shanti Niwas, Mansarovar, Jaipur - 302020', 'aditi.sharma@rediffmail.com', 9),
(20, 'Kabir Bose', '8868723430', 'Flat 854, Metro Heights, Alambagh, Lucknow - 226005', 'kabir.bose@gmail.com', 10),
(21, 'Divya Pandey', '9909788208', 'Flat 291, Gokul Dham, Andheri East, Mumbai - 400069', 'divya.pandey@hotmail.com', 1),
(22, 'Arjun Bansal', '7036193990', 'Flat 184, Lotus Apartments, Janakpuri, Delhi - 110058', 'arjun.bansal@hotmail.com', 2),
(23, 'Myra Choudhury', '8943534624', 'Flat 424, Gokul Dham, Marathahalli, Bengaluru - 560037', 'myra.choudhury@gmail.com', 3),
(24, 'Amit Gill', '8011838425', 'Flat 351, Surya Enclave, Gachibowli, Hyderabad - 500032', 'amit.gill@outlook.com', 4),
(25, 'Shaurya Das', '7284980841', 'Flat 371, Gokul Dham, Viman Nagar, Pune - 411014', 'shaurya.das@gmail.com', 5),
(26, 'Divya Kapoor', '9544935348', 'Flat 358, Shanti Niwas, Mylapore, Chennai - 600004', 'divya.kapoor@gmail.com', 6),
(27, 'Navya Mukherjee', '7240052427', 'Flat 823, Lotus Apartments, Dum Dum, Kolkata - 700074', 'navya.mukherjee@hotmail.com', 7),
(28, 'Aarav Kulkarni', '9728059826', 'Flat 143, Royal Palms, Bopal, Ahmedabad - 380058', 'aarav.kulkarni@outlook.com', 8),
(29, 'Deepak Patel', '8733158692', 'Flat 267, Sai Krupa, Mansarovar, Jaipur - 302020', 'deepak.patel@rediffmail.com', 9),
(30, 'Vivaan Agarwal', '7556342160', 'Flat 328, Greenview Residency, Mahanagar, Lucknow - 226006', 'vivaan.agarwal@rediffmail.com', 10),
(31, 'Siddharth Tiwari', '7233036541', 'Flat 460, Metro Heights, Powai, Mumbai - 400076', 'siddharth.tiwari@rediffmail.com', 1),
(32, 'Pooja Malhotra', '8901429401', 'Flat 545, Surya Enclave, Janakpuri, Delhi - 110058', 'pooja.malhotra@outlook.com', 2),
(33, 'Rajesh Sethi', '8216934060', 'Flat 652, Greenview Residency, Malleshwaram, Bengaluru - 560003', 'rajesh.sethi@outlook.com', 3),
(34, 'Rajesh Nair', '7759514846', 'Flat 513, Royal Palms, Kondapur, Hyderabad - 500084', 'rajesh.nair@hotmail.com', 4),
(35, 'Krishna Mehta', '8562994680', 'Flat 394, Greenview Residency, Baner, Pune - 411045', 'krishna.mehta@rediffmail.com', 5),
(36, 'Tanvi Bhatia', '7957773872', 'Flat 391, Metro Heights, Adyar, Chennai - 600020', 'tanvi.bhatia@hotmail.com', 6),
(37, 'Karthik Iyer', '7234332003', 'Flat 726, Gokul Dham, Park Street, Kolkata - 700016', 'karthik.iyer@rediffmail.com', 7),
(38, 'Suresh Jain', '8036763201', 'Flat 325, Sai Krupa, Vastrapur, Ahmedabad - 380015', 'suresh.jain@hotmail.com', 8),
(39, 'Amit Reddy', '8131727889', 'Flat 874, Silver Oak, C Scheme, Jaipur - 302001', 'amit.reddy@hotmail.com', 9),
(40, 'Ishita Rastogi', '8268727743', 'Flat 885, Metro Heights, Hazratganj, Lucknow - 226001', 'ishita.rastogi@rediffmail.com', 10),
(41, 'Navya Kumar', '9071434558', 'Flat 242, Sai Krupa, Andheri East, Mumbai - 400069', 'navya.kumar@yahoo.co.in', 1),
(42, 'Vikram Singhal', '9531665876', 'Flat 312, Lotus Apartments, Lajpat Nagar, Delhi - 110024', 'vikram.singhal@rediffmail.com', 2),
(43, 'Deepak Shinde', '8009670546', 'Flat 652, Metro Heights, Marathahalli, Bengaluru - 560037', 'deepak.shinde@hotmail.com', 3),
(44, 'Deepak Singh', '8334670656', 'Flat 579, Sai Krupa, Jubilee Hills, Hyderabad - 500033', 'deepak.singh@hotmail.com', 4),
(45, 'Kiara Verma', '8699016272', 'Flat 367, Lotus Apartments, Kothrud, Pune - 411038', 'kiara.verma@outlook.com', 5),
(46, 'Pranav Bose', '8956464170', 'Flat 154, Surya Enclave, Tambaram, Chennai - 600045', 'pranav.bose@yahoo.co.in', 6),
(47, 'Kavya Nair', '7400330923', 'Flat 585, Gokul Dham, New Town, Kolkata - 700156', 'kavya.nair@hotmail.com', 7),
(48, 'Pranav Bose', '7645299124', 'Flat 693, Shanti Niwas, Satellite, Ahmedabad - 380015', 'pranav.bose@outlook.com', 8),
(49, 'Myra Bansal', '8663193149', 'Flat 680, Shanti Niwas, Vaishali Nagar, Jaipur - 302021', 'myra.bansal@outlook.com', 9),
(50, 'Kiara Mukherjee', '7751850671', 'Flat 471, Silver Oak, Mahanagar, Lucknow - 226006', 'kiara.mukherjee@yahoo.co.in', 10),
(51, 'Rajesh Agarwal', '7584987769', 'Flat 431, Greenview Residency, Powai, Mumbai - 400076', 'rajesh.agarwal@gmail.com', 1),
(52, 'Ritvik Das', '9179965075', 'Flat 600, Greenview Residency, Dwarka Sector 10, Delhi - 110075', 'ritvik.das@outlook.com', 2),
(53, 'Nandini Yadav', '8949480831', 'Flat 838, Lotus Apartments, Jayanagar 4th Block, Bengaluru - 560041', 'nandini.yadav@rediffmail.com', 3),
(54, 'Pari Pawar', '9177701436', 'Flat 414, Vasant Vihar, Jubilee Hills, Hyderabad - 500033', 'pari.pawar@outlook.com', 4),
(55, 'Ananya Kapoor', '8256855744', 'Flat 337, Gokul Dham, Baner, Pune - 411045', 'ananya.kapoor@yahoo.co.in', 5),
(56, 'Rohan Kulkarni', '7582337498', 'Flat 390, Gokul Dham, Tambaram, Chennai - 600045', 'rohan.kulkarni@yahoo.co.in', 6),
(57, 'Anirudh Singh', '8724082400', 'Flat 400, Sai Krupa, Dum Dum, Kolkata - 700074', 'anirudh.singh@rediffmail.com', 7),
(58, 'Reyansh Sharma', '8047775204', 'Flat 217, Gokul Dham, Vastrapur, Ahmedabad - 380015', 'reyansh.sharma@rediffmail.com', 8),
(59, 'Diya Nair', '8002294131', 'Flat 883, Lotus Apartments, Tonk Road, Jaipur - 302018', 'diya.nair@hotmail.com', 9),
(60, 'Riya Gill', '9186774964', 'Flat 736, Shanti Niwas, Alambagh, Lucknow - 226005', 'riya.gill@hotmail.com', 10),
(61, 'Divya Menon', '7433412328', 'Flat 261, Shanti Niwas, Andheri East, Mumbai - 400069', 'divya.menon@rediffmail.com', 1),
(62, 'Mahesh Singhal', '7974034471', 'Flat 371, Vasant Vihar, Dwarka Sector 10, Delhi - 110075', 'mahesh.singhal@yahoo.co.in', 2),
(63, 'Rajesh Kulkarni', '8132421024', 'Flat 867, Vasant Vihar, Malleshwaram, Bengaluru - 560003', 'rajesh.kulkarni@outlook.com', 3),
(64, 'Mahesh Kulkarni', '8446488771', 'Flat 141, Lotus Apartments, Kukatpally, Hyderabad - 500072', 'mahesh.kulkarni@outlook.com', 4),
(65, 'Riya Yadav', '9813990490', 'Flat 582, Metro Heights, Viman Nagar, Pune - 411014', 'riya.yadav@rediffmail.com', 5),
(66, 'Gaurav Chauhan', '9496717565', 'Flat 787, Gokul Dham, Velachery, Chennai - 600042', 'gaurav.chauhan@yahoo.co.in', 6),
(67, 'Karthik Chatterjee', '7674680715', 'Flat 432, Gokul Dham, Behala, Kolkata - 700034', 'karthik.chatterjee@rediffmail.com', 7),
(68, 'Pallavi Naidu', '7208760385', 'Flat 875, Silver Oak, Prahlad Nagar, Ahmedabad - 380015', 'pallavi.naidu@rediffmail.com', 8),
(69, 'Meera Reddy', '9348247710', 'Flat 346, Sai Krupa, Tonk Road, Jaipur - 302018', 'meera.reddy@outlook.com', 9),
(70, 'Pari Sharma', '8161317127', 'Flat 622, Royal Palms, Hazratganj, Lucknow - 226001', 'pari.sharma@rediffmail.com', 10),
(71, 'Aditi Rao', '8337826398', 'Flat 172, Royal Palms, Bandra West, Mumbai - 400050', 'aditi.rao@rediffmail.com', 1),
(72, 'Karthik Naidu', '9004499727', 'Flat 596, Surya Enclave, Janakpuri, Delhi - 110058', 'karthik.naidu@outlook.com', 2),
(73, 'Pari Pawar', '8167533963', 'Flat 145, Surya Enclave, Marathahalli, Bengaluru - 560037', 'pari.pawar@rediffmail.com', 3),
(74, 'Sneha Saxena', '8627028951', 'Flat 203, Metro Heights, Secunderabad, Hyderabad - 500003', 'sneha.saxena@rediffmail.com', 4),
(75, 'Aarav Rastogi', '9562174596', 'Flat 437, Metro Heights, Kothrud, Pune - 411038', 'aarav.rastogi@rediffmail.com', 5),
(76, 'Rohan Jain', '7678091343', 'Flat 545, Gokul Dham, Adyar, Chennai - 600020', 'rohan.jain@gmail.com', 6),
(77, 'Mahesh Gupta', '7640050455', 'Flat 250, Greenview Residency, Park Street, Kolkata - 700016', 'mahesh.gupta@hotmail.com', 7),
(78, 'Suresh Khanna', '7722219693', 'Flat 698, Sai Krupa, Vastrapur, Ahmedabad - 380015', 'suresh.khanna@yahoo.co.in', 8),
(79, 'Amit Jain', '9074074821', 'Flat 454, Vasant Vihar, Raja Park, Jaipur - 302004', 'amit.jain@outlook.com', 9),
(80, 'Navya Mukherjee', '7647436713', 'Flat 686, Surya Enclave, Mahanagar, Lucknow - 226006', 'navya.mukherjee1@hotmail.com', 10),
(81, 'Anirudh Singhal', '8806409097', 'Flat 895, Greenview Residency, Powai, Mumbai - 400076', 'anirudh.singhal@hotmail.com', 1),
(82, 'Nandini Dubey', '9139421047', 'Flat 694, Surya Enclave, Lajpat Nagar, Delhi - 110024', 'nandini.dubey@yahoo.co.in', 2),
(83, 'Sai Rajput', '8962328588', 'Flat 269, Royal Palms, HSR Layout Sector 2, Bengaluru - 560102', 'sai.rajput@rediffmail.com', 3),
(84, 'Nandini Rajput', '7551712368', 'Flat 193, Lotus Apartments, Kondapur, Hyderabad - 500084', 'nandini.rajput@gmail.com', 4),
(85, 'Kabir Malhotra', '9675496513', 'Flat 126, Vasant Vihar, Wakad, Pune - 411057', 'kabir.malhotra@hotmail.com', 5),
(86, 'Rohan Gill', '9117461200', 'Flat 605, Gokul Dham, Velachery, Chennai - 600042', 'rohan.gill@gmail.com', 6),
(87, 'Aarush Malhotra', '9567586926', 'Flat 602, Vasant Vihar, Ballygunge, Kolkata - 700019', 'aarush.malhotra@rediffmail.com', 7),
(88, 'Ritvik Patel', '7653773515', 'Flat 761, Surya Enclave, Prahlad Nagar, Ahmedabad - 380015', 'ritvik.patel@gmail.com', 8),
(89, 'Nikhil Chauhan', '9317139005', 'Flat 229, Vasant Vihar, Mansarovar, Jaipur - 302020', 'nikhil.chauhan@yahoo.co.in', 9),
(90, 'Arjun Pawar', '8139335290', 'Flat 249, Sai Krupa, Hazratganj, Lucknow - 226001', 'arjun.pawar@hotmail.com', 10),
(91, 'Kabir Agarwal', '9602053950', 'Flat 372, Shanti Niwas, Bandra West, Mumbai - 400050', 'kabir.agarwal@yahoo.co.in', 1),
(92, 'Divya Chatterjee', '8211775891', 'Flat 616, Greenview Residency, Vasant Kunj, Delhi - 110070', 'divya.chatterjee@hotmail.com', 2),
(93, 'Aditya Rastogi', '7384700766', 'Flat 603, Silver Oak, Indiranagar, Bengaluru - 560038', 'aditya.rastogi@gmail.com', 3),
(94, 'Deepak Iyer', '8992124998', 'Flat 491, Vasant Vihar, Kondapur, Hyderabad - 500084', 'deepak.iyer@hotmail.com', 4),
(95, 'Anirudh Bose', '8296118367', 'Flat 524, Surya Enclave, Viman Nagar, Pune - 411014', 'anirudh.bose@rediffmail.com', 5),
(96, 'Nikhil Chatterjee', '7515654527', 'Flat 194, Gokul Dham, Adyar, Chennai - 600020', 'nikhil.chatterjee@gmail.com', 6),
(97, 'Rajesh Menon', '7552809885', 'Flat 521, Surya Enclave, Ballygunge, Kolkata - 700019', 'rajesh.menon@rediffmail.com', 7),
(98, 'Pallavi Rastogi', '9949451983', 'Flat 773, Silver Oak, Bopal, Ahmedabad - 380058', 'pallavi.rastogi@yahoo.co.in', 8),
(99, 'Shruti Menon', '8785149368', 'Flat 729, Metro Heights, Tonk Road, Jaipur - 302018', 'shruti.menon@gmail.com', 9),
(100, 'Riya Goyal', '7240244550', 'Flat 247, Vasant Vihar, Aliganj, Lucknow - 226024', 'riya.goyal@rediffmail.com', 10),
(101, 'Arjun Joshi', '7501836675', 'Flat 479, Royal Palms, Bandra West, Mumbai - 400050', 'arjun.joshi@outlook.com', 1),
(102, 'Swati Khanna', '7910229014', 'Flat 778, Lotus Apartments, Vasant Kunj, Delhi - 110070', 'swati.khanna@rediffmail.com', 2),
(103, 'Riya Das', '8543815614', 'Flat 599, Metro Heights, Malleshwaram, Bengaluru - 560003', 'riya.das@outlook.com', 3),
(104, 'Aditya Singh', '8690034324', 'Flat 436, Gokul Dham, Kondapur, Hyderabad - 500084', 'aditya.singh@gmail.com', 4),
(105, 'Diya Thakur', '8522683885', 'Flat 507, Shanti Niwas, Kothrud, Pune - 411038', 'diya.thakur@rediffmail.com', 5),
(106, 'Vivaan Bose', '9759696641', 'Flat 122, Surya Enclave, Mylapore, Chennai - 600004', 'vivaan.bose@yahoo.co.in', 6),
(107, 'Nandini Gill', '8451613696', 'Flat 181, Lotus Apartments, Dum Dum, Kolkata - 700074', 'nandini.gill@outlook.com', 7),
(108, 'Divya Mishra', '9152181883', 'Flat 460, Sai Krupa, Maninagar, Ahmedabad - 380008', 'divya.mishra@yahoo.co.in', 8),
(109, 'Reyansh Joshi', '9032921277', 'Flat 879, Vasant Vihar, Tonk Road, Jaipur - 302018', 'reyansh.joshi@rediffmail.com', 9),
(110, 'Pooja Khanna', '7895527177', 'Flat 382, Vasant Vihar, Hazratganj, Lucknow - 226001', 'pooja.khanna@gmail.com', 10),
(111, 'Siddharth Naidu', '9747700541', 'Flat 730, Vasant Vihar, Andheri East, Mumbai - 400069', 'siddharth.naidu@hotmail.com', 1),
(112, 'Vikram Bose', '8080793597', 'Flat 255, Shanti Niwas, Janakpuri, Delhi - 110058', 'vikram.bose@rediffmail.com', 2),
(113, 'Reyansh Mishra', '7618203778', 'Flat 725, Sai Krupa, Malleshwaram, Bengaluru - 560003', 'reyansh.mishra@outlook.com', 3),
(114, 'Rahul Rajput', '8665905151', 'Flat 795, Lotus Apartments, Kukatpally, Hyderabad - 500072', 'rahul.rajput@outlook.com', 4),
(115, 'Kabir Rastogi', '7092519254', 'Flat 233, Vasant Vihar, Wakad, Pune - 411057', 'kabir.rastogi@gmail.com', 5),
(116, 'Dhruv Kapoor', '8652816850', 'Flat 417, Sai Krupa, Velachery, Chennai - 600042', 'dhruv.kapoor@yahoo.co.in', 6),
(117, 'Karthik Shinde', '8333221418', 'Flat 857, Metro Heights, Dum Dum, Kolkata - 700074', 'karthik.shinde@gmail.com', 7),
(118, 'Shreya Mishra', '7492962229', 'Flat 839, Silver Oak, Bopal, Ahmedabad - 380058', 'shreya.mishra@gmail.com', 8),
(119, 'Suresh Srivastava', '7737947383', 'Flat 904, Silver Oak, C Scheme, Jaipur - 302001', 'suresh.srivastava@yahoo.co.in', 9),
(120, 'Rahul Bansal', '8077468862', 'Flat 720, Sai Krupa, Aliganj, Lucknow - 226024', 'rahul.bansal@outlook.com', 10);

-- ============================================================================
-- 5. Insert 150 Simulated Courier Booking Records
-- ============================================================================

INSERT INTO `courier` (`courier_id`, `cid`, `s_bid`, `d_bid`, `pay_amt`, `mode_id`, `date`, `receiver_name`, `receiver_ph`, `status`, `delivery_date`) VALUES
(1, 111, 2, 3, 575.02, 4, '2026-11-24', 'Deepak Saxena', '8927758416', 'Booked', '2026-11-30'),
(2, 11, 1, 10, 378.25, 2, '2026-11-24', 'Dhruv Das', '7962757059', 'Booked', '2026-11-27'),
(3, 56, 11, 2, 457.15, 3, '2026-11-08', 'Ishaan Sethi', '7770213556', 'Returned', '2026-11-18'),
(4, 73, 5, 12, 713.71, 2, '2026-10-03', 'Arjun Khanna', '9585654310', 'Delivered', '2026-10-06'),
(5, 95, 10, 9, 2271.17, 1, '2026-10-23', 'Pranav Gill', '8873121727', 'Delivered', '2026-10-26'),
(6, 12, 14, 6, 708.92, 3, '2026-11-22', 'Anirudh Tiwari', '7022583132', 'In Transit', '2026-11-29'),
(7, 31, 1, 7, 711.14, 2, '2026-11-12', 'Aarohi Iyer', '9746786691', 'Delivered', '2026-11-16'),
(8, 17, 11, 2, 1100.14, 2, '2026-11-12', 'Manish Shinde', '8192268018', 'Delivered', '2026-11-15'),
(9, 20, 15, 6, 340.27, 4, '2026-11-24', 'Shruti Iyer', '9038424981', 'Booked', '2026-12-01'),
(10, 65, 9, 3, 718.13, 3, '2026-10-30', 'Aditi Khanna', '9901094396', 'Delivered', '2026-11-06'),
(11, 80, 15, 11, 1052.38, 2, '2026-11-24', 'Aarush Bansal', '8647102767', 'Booked', '2026-11-27'),
(12, 60, 15, 6, 444.44, 4, '2026-11-23', 'Krishna Pawar', '8788153714', 'In Transit', '2026-11-28'),
(13, 58, 13, 1, 730.19, 2, '2026-11-23', 'Aarush Gupta', '7259532787', 'In Transit', '2026-11-27'),
(14, 64, 8, 1, 1374.12, 1, '2026-11-03', 'Anvi Dubey', '9904797480', 'Returned', '2026-11-09'),
(15, 109, 14, 5, 754.00, 3, '2026-11-25', 'Nikhil Reddy', '8083584168', 'Booked', '2026-11-30'),
(16, 58, 5, 15, 845.24, 4, '2026-11-12', 'Reyansh Banerjee', '8758523986', 'Delivered', '2026-11-15'),
(17, 65, 9, 3, 787.29, 3, '2026-10-22', 'Ishaan Sethi', '8225952694', 'Delivered', '2026-10-29'),
(18, 76, 11, 13, 843.62, 2, '2026-11-23', 'Karthik Bansal', '9669409749', 'In Transit', '2026-11-26'),
(19, 74, 7, 11, 905.29, 2, '2026-10-12', 'Swati Saxena', '9530913075', 'Delivered', '2026-10-16'),
(20, 54, 7, 8, 1014.35, 2, '2026-09-26', 'Shruti Thakur', '7502838578', 'Delivered', '2026-09-29'),
(21, 49, 14, 8, 469.98, 4, '2026-10-08', 'Swati Rastogi', '7749733484', 'Delivered', '2026-10-13'),
(22, 29, 5, 14, 509.10, 2, '2026-11-23', 'Rohan Rao', '8784419866', 'In Transit', '2026-11-27'),
(23, 105, 9, 5, 2694.99, 1, '2026-10-27', 'Kavya Yadav', '7573384842', 'Returned', '2026-11-03'),
(24, 14, 7, 4, 2577.18, 1, '2026-10-11', 'Advaith Reddy', '9665712082', 'Delivered', '2026-10-12'),
(25, 53, 6, 9, 747.41, 3, '2026-11-03', 'Anirudh Agrawal', '9919380262', 'Cancelled', '2026-11-08'),
(26, 120, 14, 7, 296.81, 4, '2026-09-26', 'Varun Rajput', '9904991547', 'Delivered', '2026-10-04'),
(27, 83, 6, 3, 609.50, 4, '2026-09-30', 'Ayaan Mishra', '9474205493', 'Delivered', '2026-10-04'),
(28, 23, 6, 15, 659.91, 2, '2026-10-09', 'Reyansh Agarwal', '9575304637', 'Delivered', '2026-10-12'),
(29, 97, 12, 5, 966.10, 2, '2026-10-10', 'Rahul Singhal', '9101742684', 'Delivered', '2026-10-13'),
(30, 89, 14, 6, 301.88, 3, '2026-10-19', 'Amit Thakur', '7956878339', 'Returned', '2026-10-27'),
(31, 112, 9, 8, 702.23, 2, '2026-11-24', 'Vihaan Kapoor', '8239822587', 'In Transit', '2026-11-28'),
(32, 15, 10, 2, 584.49, 4, '2026-10-22', 'Krishna Naidu', '8579087406', 'Delivered', '2026-10-25'),
(33, 33, 12, 4, 306.61, 2, '2026-10-07', 'Arjun Malhotra', '9917046226', 'Delivered', '2026-10-10'),
(34, 48, 7, 9, 1096.51, 4, '2026-11-24', 'Pooja Goyal', '7082512868', 'In Transit', '2026-11-30'),
(35, 17, 4, 15, 503.43, 1, '2026-11-24', 'Pooja Rastogi', '8168633752', 'Booked', '2026-11-26'),
(36, 36, 11, 1, 555.36, 4, '2026-11-08', 'Pranav Nair', '9690790306', 'Cancelled', '2026-11-11'),
(37, 57, 12, 14, 152.65, 4, '2026-11-23', 'Advaith Rastogi', '8059953428', 'In Transit', '2026-11-30'),
(38, 29, 14, 1, 989.58, 2, '2026-11-07', 'Pari Murthy', '9956856624', 'Returned', '2026-11-17'),
(39, 49, 14, 4, 423.82, 4, '2026-11-24', 'Nandini Bose', '9986688263', 'In Transit', '2026-12-02'),
(40, 33, 5, 9, 192.64, 4, '2026-11-25', 'Vihaan Chauhan', '8699013983', 'Booked', '2026-12-03'),
(41, 62, 4, 6, 107.02, 4, '2026-11-11', 'Gaurav Kumar', '7693638546', 'Returned', '2026-11-21'),
(42, 60, 15, 5, 891.02, 2, '2026-11-23', 'Reyansh Rastogi', '8353556093', 'In Transit', '2026-11-26'),
(43, 95, 10, 9, 732.85, 4, '2026-11-02', 'Ishaan Mehta', '8936937854', 'Delivered', '2026-11-08'),
(44, 98, 12, 11, 502.49, 3, '2026-11-25', 'Krishna Rastogi', '8172808010', 'Booked', '2026-11-30'),
(45, 98, 13, 15, 176.41, 3, '2026-11-20', 'Pranav Naidu', '8450997700', 'Delivered', '2026-11-24'),
(46, 69, 14, 1, 593.43, 2, '2026-11-19', 'Saanvi Singhal', '7762118233', 'Delivered', '2026-11-22'),
(47, 80, 15, 5, 177.71, 4, '2026-10-22', 'Myra Kumar', '7634101666', 'Delivered', '2026-10-28'),
(48, 71, 1, 13, 1624.67, 1, '2026-10-10', 'Tanvi Mishra', '8018033974', 'Delivered', '2026-10-12'),
(49, 6, 11, 5, 715.50, 4, '2026-11-09', 'Varun Pandey', '9839261429', 'Delivered', '2026-11-12'),
(50, 31, 2, 12, 458.22, 4, '2026-11-25', 'Tanvi Singhal', '7518501631', 'Booked', '2026-12-03'),
(51, 44, 8, 14, 1042.65, 2, '2026-10-20', 'Advaith Dubey', '8166296194', 'Delivered', '2026-10-23'),
(52, 103, 5, 2, 725.00, 2, '2026-11-11', 'Divya Saxena', '8951104754', 'Delivered', '2026-11-15'),
(53, 14, 7, 8, 943.43, 2, '2026-11-14', 'Vivaan Iyer', '8781995604', 'Delivered', '2026-11-17'),
(54, 53, 5, 13, 1094.78, 4, '2026-10-15', 'Aadhya Gupta', '7762244472', 'Delivered', '2026-10-19'),
(55, 9, 14, 7, 1228.33, 2, '2026-11-04', 'Aarush Rastogi', '7879937124', 'Delivered', '2026-11-07'),
(56, 1, 6, 15, 787.38, 3, '2026-11-23', 'Karthik Mukherjee', '7292459375', 'In Transit', '2026-11-28'),
(57, 23, 6, 5, 645.31, 3, '2026-10-01', 'Aarush Pandey', '8646519398', 'Delivered', '2026-10-08'),
(58, 24, 7, 13, 1135.46, 2, '2026-10-31', 'Ishita Chatterjee', '7772434266', 'Returned', '2026-11-06'),
(59, 10, 15, 10, 883.27, 2, '2026-10-25', 'Kiara Patel', '7358911352', 'Delivered', '2026-10-29'),
(60, 83, 6, 14, 1245.29, 2, '2026-11-20', 'Reyansh Yadav', '9188899375', 'Delivered', '2026-11-22'),
(61, 51, 1, 7, 625.88, 4, '2026-11-24', 'Gaurav Iyer', '9625457387', 'Booked', '2026-11-29'),
(62, 45, 10, 13, 384.69, 3, '2026-11-25', 'Nandini Mittal', '9605123828', 'Booked', '2026-11-30'),
(63, 21, 2, 9, 1401.86, 1, '2026-11-09', 'Navya Goyal', '8560937966', 'Delivered', '2026-11-10'),
(64, 1, 4, 6, 987.69, 4, '2026-11-22', 'Reyansh Malhotra', '9455371478', 'In Transit', '2026-11-26'),
(65, 82, 4, 11, 392.79, 2, '2026-10-25', 'Aarohi Agarwal', '7249912513', 'Cancelled', '2026-10-28'),
(66, 40, 15, 12, 1362.89, 1, '2026-11-24', 'Myra Saxena', '8527828274', 'In Transit', '2026-11-27'),
(67, 18, 13, 10, 1293.74, 1, '2026-10-18', 'Advik Saxena', '8187676772', 'Returned', '2026-10-23'),
(68, 11, 1, 6, 978.38, 1, '2026-11-10', 'Swati Bose', '8078819148', 'Delivered', '2026-11-12'),
(69, 106, 9, 15, 933.60, 4, '2026-11-22', 'Pranav Mukherjee', '9634074517', 'In Transit', '2026-11-28'),
(70, 111, 13, 14, 2355.15, 1, '2026-11-22', 'Siddharth Mittal', '7962923309', 'In Transit', '2026-11-26'),
(71, 45, 9, 6, 414.82, 4, '2026-11-06', 'Shruti Naidu', '7712604223', 'Cancelled', '2026-11-13'),
(72, 19, 14, 4, 840.62, 4, '2026-11-14', 'Myra Jain', '9066711684', 'Cancelled', '2026-11-20'),
(73, 89, 6, 9, 453.29, 4, '2026-11-22', 'Sai Rastogi', '8451863637', 'In Transit', '2026-11-26'),
(74, 35, 10, 6, 413.24, 2, '2026-10-01', 'Karthik Bansal', '7400170127', 'Delivered', '2026-10-04'),
(75, 59, 14, 4, 1099.44, 4, '2026-11-23', 'Shaurya Chauhan', '9754152064', 'In Transit', '2026-12-01'),
(76, 93, 5, 8, 704.07, 3, '2026-11-07', 'Ananya Nair', '9593870051', 'Delivered', '2026-11-10'),
(77, 111, 1, 9, 1350.21, 1, '2026-09-30', 'Reyansh Menon', '8954262218', 'Delivered', '2026-10-03'),
(78, 73, 5, 9, 516.32, 2, '2026-11-24', 'Gaurav Chatterjee', '7973112196', 'In Transit', '2026-11-28'),
(79, 45, 6, 14, 1100.87, 1, '2026-11-05', 'Pari Sethi', '7994043898', 'Delivered', '2026-11-06'),
(80, 25, 5, 12, 2560.09, 1, '2026-10-20', 'Vikram Kulkarni', '9179180552', 'Delivered', '2026-10-21'),
(81, 50, 10, 7, 1103.68, 2, '2026-11-24', 'Vivaan Bhatia', '9704300684', 'In Transit', '2026-11-27'),
(82, 81, 13, 7, 752.85, 2, '2026-10-17', 'Kiara Gill', '9541418328', 'Delivered', '2026-10-21'),
(83, 42, 3, 6, 725.87, 3, '2026-11-24', 'Aarush Iyer', '8517990421', 'In Transit', '2026-11-28'),
(84, 2, 12, 1, 2689.59, 1, '2026-10-21', 'Tanvi Rastogi', '9025241056', 'Cancelled', '2026-10-24'),
(85, 35, 10, 13, 786.56, 4, '2026-10-22', 'Saanvi Srivastava', '9979252419', 'Delivered', '2026-10-28'),
(86, 87, 4, 13, 305.05, 2, '2026-11-05', 'Aditya Rao', '8762208635', 'Delivered', '2026-11-07'),
(87, 32, 4, 6, 724.40, 4, '2026-11-25', 'Atharv Singh', '7380617445', 'Booked', '2026-11-28'),
(88, 12, 3, 7, 1774.95, 1, '2026-11-25', 'Amit Srivastava', '8073832060', 'Booked', '2026-11-27'),
(89, 30, 15, 6, 1994.66, 1, '2026-10-05', 'Dhruv Menon', '9383670241', 'Delivered', '2026-10-08'),
(90, 6, 15, 14, 1126.06, 2, '2026-10-22', 'Divya Iyer', '8018261990', 'Delivered', '2026-10-25'),
(91, 56, 11, 4, 1313.64, 2, '2026-10-07', 'Aditi Thakur', '8957431329', 'Delivered', '2026-10-10'),
(92, 14, 7, 9, 758.14, 2, '2026-10-29', 'Swati Shah', '8447411249', 'Delivered', '2026-11-02'),
(93, 6, 11, 3, 1033.31, 1, '2026-10-26', 'Saanvi Reddy', '7744206788', 'Delivered', '2026-10-28'),
(94, 32, 3, 14, 224.81, 4, '2026-09-28', 'Swati Singh', '9536519941', 'Delivered', '2026-10-01'),
(95, 3, 4, 12, 410.99, 2, '2026-11-13', 'Aditya Bose', '9929667066', 'Delivered', '2026-11-16'),
(96, 23, 5, 6, 1354.28, 2, '2026-10-12', 'Aarohi Gill', '9147687014', 'Delivered', '2026-10-14'),
(97, 50, 15, 11, 673.65, 4, '2026-09-30', 'Kiara Verma', '8657875985', 'Delivered', '2026-10-08'),
(98, 50, 15, 6, 286.63, 2, '2026-11-25', 'Nandini Rao', '8259321334', 'Booked', '2026-11-28'),
(99, 69, 15, 12, 2791.52, 1, '2026-10-15', 'Shruti Saxena', '8722395590', 'Delivered', '2026-10-16'),
(100, 91, 10, 11, 2678.67, 1, '2026-11-22', 'Dhruv Agarwal', '8301039308', 'In Transit', '2026-11-26'),
(101, 62, 3, 14, 2134.80, 1, '2026-11-17', 'Vivaan Joshi', '8021851569', 'Delivered', '2026-11-19'),
(102, 13, 6, 3, 902.91, 4, '2026-11-24', 'Kavya Pandey', '9489539264', 'Booked', '2026-11-30'),
(103, 94, 7, 3, 907.49, 3, '2026-11-23', 'Shruti Shinde', '8002959391', 'In Transit', '2026-11-30'),
(104, 120, 15, 12, 1265.00, 1, '2026-11-24', 'Navya Iyer', '7257043315', 'In Transit', '2026-11-26'),
(105, 33, 12, 1, 1479.82, 1, '2026-11-25', 'Manish Chatterjee', '8365861793', 'Booked', '2026-11-27'),
(106, 21, 1, 6, 1063.65, 1, '2026-11-19', 'Karthik Gupta', '8621815997', 'Cancelled', '2026-11-20'),
(107, 91, 1, 11, 264.39, 4, '2026-10-30', 'Pranav Mehta', '8588444310', 'Delivered', '2026-11-02'),
(108, 51, 2, 4, 458.97, 1, '2026-11-24', 'Ishita Goyal', '7897310324', 'Booked', '2026-11-25'),
(109, 11, 1, 6, 612.75, 4, '2026-11-04', 'Sai Agrawal', '8162565270', 'Delivered', '2026-11-12'),
(110, 34, 8, 4, 716.31, 4, '2026-10-03', 'Neha Goyal', '9615869380', 'Delivered', '2026-10-07'),
(111, 108, 13, 9, 897.18, 3, '2026-11-05', 'Ananya Tiwari', '9760898992', 'Delivered', '2026-11-12'),
(112, 16, 8, 3, 275.55, 4, '2026-09-30', 'Advik Deshmukh', '9961632945', 'Delivered', '2026-10-04'),
(113, 117, 13, 2, 1757.46, 1, '2026-11-24', 'Shruti Chauhan', '8270998616', 'Booked', '2026-11-27'),
(114, 20, 15, 2, 376.24, 2, '2026-09-26', 'Kiara Dubey', '8546799702', 'Delivered', '2026-09-29'),
(115, 36, 11, 1, 1348.70, 2, '2026-11-24', 'Vihaan Thakur', '8345054447', 'In Transit', '2026-11-28'),
(116, 110, 15, 14, 1156.13, 1, '2026-11-23', 'Swati Pandey', '9069137367', 'In Transit', '2026-11-26'),
(117, 98, 13, 15, 2310.00, 1, '2026-11-23', 'Sneha Naidu', '8628902330', 'In Transit', '2026-11-26'),
(118, 32, 3, 7, 347.40, 3, '2026-10-19', 'Nikhil Jain', '9603579727', 'Delivered', '2026-10-25'),
(119, 76, 11, 3, 377.11, 4, '2026-11-15', 'Anirudh Verma', '8602933334', 'Delivered', '2026-11-23'),
(120, 84, 7, 15, 942.01, 4, '2026-10-21', 'Gaurav Deshmukh', '7829034944', 'Delivered', '2026-10-24'),
(121, 55, 14, 6, 522.76, 2, '2026-10-08', 'Aadhya Gill', '8691085899', 'Delivered', '2026-10-11'),
(122, 37, 12, 8, 2772.65, 1, '2026-11-24', 'Pallavi Chauhan', '9043283096', 'Booked', '2026-11-27'),
(123, 85, 9, 13, 1618.83, 1, '2026-11-04', 'Gaurav Chatterjee', '8660993538', 'Delivered', '2026-11-06'),
(124, 82, 15, 11, 625.24, 2, '2026-09-28', 'Shreya Kapoor', '9441724825', 'Delivered', '2026-09-30'),
(125, 84, 8, 4, 374.88, 3, '2026-10-28', 'Kabir Bhatia', '8871709991', 'Delivered', '2026-11-02'),
(126, 61, 9, 2, 513.65, 4, '2026-10-25', 'Vihaan Joshi', '9535697252', 'Delivered', '2026-10-30'),
(127, 100, 15, 11, 437.89, 4, '2026-11-20', 'Mahesh Chauhan', '9329271296', 'Delivered', '2026-11-23'),
(128, 82, 4, 9, 297.16, 2, '2026-11-22', 'Rahul Sharma', '8983003354', 'In Transit', '2026-11-26'),
(129, 17, 12, 3, 557.44, 1, '2026-10-20', 'Rajesh Bansal', '9557532603', 'Returned', '2026-10-27'),
(130, 29, 3, 5, 609.45, 3, '2026-11-24', 'Rahul Mittal', '7806489090', 'In Transit', '2026-11-28'),
(131, 85, 9, 1, 465.92, 3, '2026-11-13', 'Pari Yadav', '8323046184', 'Delivered', '2026-11-19'),
(132, 80, 15, 7, 206.45, 4, '2026-11-22', 'Ayaan Rajput', '9617393483', 'In Transit', '2026-11-30'),
(133, 46, 5, 3, 1616.43, 1, '2026-10-24', 'Karthik Kumar', '9801197218', 'Cancelled', '2026-10-25'),
(134, 10, 2, 6, 499.10, 3, '2026-11-04', 'Amit Reddy', '9620455611', 'Delivered', '2026-11-09'),
(135, 109, 1, 2, 826.32, 4, '2026-10-30', 'Siddharth Das', '7941552166', 'Delivered', '2026-11-03'),
(136, 59, 14, 12, 977.89, 4, '2026-11-25', 'Ayaan Deshmukh', '7602169797', 'Booked', '2026-12-03'),
(137, 24, 8, 11, 2058.49, 1, '2026-11-12', 'Ananya Murthy', '9667014508', 'Delivered', '2026-11-15'),
(138, 99, 12, 10, 2696.04, 1, '2026-10-21', 'Aadhya Singhal', '7691637562', 'Cancelled', '2026-10-23'),
(139, 108, 15, 10, 1961.99, 1, '2026-11-24', 'Shruti Murthy', '7021753540', 'Booked', '2026-11-25'),
(140, 65, 10, 7, 177.50, 4, '2026-09-30', 'Myra Das', '9777517016', 'Delivered', '2026-10-06'),
(141, 53, 5, 15, 1869.88, 1, '2026-10-11', 'Dhruv Naidu', '8137550375', 'Delivered', '2026-10-14'),
(142, 72, 10, 8, 421.53, 3, '2026-11-13', 'Reyansh Pawar', '7730554885', 'Delivered', '2026-11-19'),
(143, 90, 15, 8, 2134.61, 1, '2026-10-25', 'Reyansh Yadav', '7933163735', 'Delivered', '2026-10-28'),
(144, 14, 1, 12, 743.58, 4, '2026-10-22', 'Shreya Bhatia', '8227080869', 'Delivered', '2026-10-28'),
(145, 62, 13, 3, 264.13, 3, '2026-11-17', 'Vikram Goyal', '7995866934', 'Cancelled', '2026-11-21'),
(146, 51, 5, 9, 243.38, 4, '2026-10-07', 'Manish Thakur', '8248583339', 'Delivered', '2026-10-14'),
(147, 92, 4, 12, 2119.43, 1, '2026-10-17', 'Sneha Kulkarni', '7458799684', 'Returned', '2026-10-23'),
(148, 113, 13, 1, 281.59, 2, '2026-11-24', 'Shreya Reddy', '9342442043', 'In Transit', '2026-11-26'),
(149, 97, 12, 15, 1020.14, 2, '2026-11-25', 'Divya Agrawal', '8163840666', 'Booked', '2026-11-29'),
(150, 101, 6, 10, 2197.62, 1, '2026-10-12', 'Pallavi Shinde', '7073598933', 'Delivered', '2026-10-13');

-- ============================================================================
-- 6. Validation & Verification Queries
-- ============================================================================

-- 6.1 Record Counts
SELECT 'city' AS table_name, COUNT(*) AS total_records FROM `city`
UNION ALL
SELECT 'branch', COUNT(*) FROM `branch`
UNION ALL
SELECT 'mode', COUNT(*) FROM `mode`
UNION ALL
SELECT 'customer', COUNT(*) FROM `customer`
UNION ALL
SELECT 'courier', COUNT(*) FROM `courier`;

-- 6.2 NULL Value Check (Should return 0 for all)
SELECT 
  SUM(CASE WHEN cname IS NULL OR ph IS NULL OR cadd IS NULL OR email IS NULL OR city_id IS NULL THEN 1 ELSE 0 END) AS customer_null_rows
FROM `customer`;

SELECT 
  SUM(CASE WHEN cid IS NULL OR s_bid IS NULL OR d_bid IS NULL OR pay_amt IS NULL OR mode_id IS NULL OR date IS NULL OR receiver_name IS NULL OR receiver_ph IS NULL OR status IS NULL OR delivery_date IS NULL THEN 1 ELSE 0 END) AS courier_null_rows
FROM `courier`;

-- 6.3 Status Distribution
SELECT `status`, COUNT(*) AS total_bookings, ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM `courier`), 2) AS percentage
FROM `courier`
GROUP BY `status`
ORDER BY total_bookings DESC;

-- 6.4 Constraint & Data Integrity Checks (Should return 0 rows)
SELECT * FROM `courier` WHERE `s_bid` = `d_bid` OR `pay_amt` <= 0 OR `delivery_date` < `date`;
