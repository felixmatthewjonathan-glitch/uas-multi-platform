-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jul 13, 2026 at 05:37 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_inventaris_it`
--

-- --------------------------------------------------------

--
-- Table structure for table `tbasset`
--

CREATE TABLE `tbasset` (
  `id` int(11) NOT NULL,
  `type_id` int(11) NOT NULL,
  `nama_aset` varchar(255) NOT NULL,
  `spesifikasi` text DEFAULT NULL,
  `tahun_beli` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tbasset`
--

INSERT INTO `tbasset` (`id`, `type_id`, `nama_aset`, `spesifikasi`, `tahun_beli`) VALUES
(1, 1, 'Laptop Dell Inspiron', 'Intel Core i5, 8GB RAM, 256GB SSD', 2022),
(2, 1, 'Laptop HP Pavilion', 'Intel Core i7, 16GB RAM, 512GB SSD', 2023),
(3, 2, 'Desktop Lenovo ThinkCentre', 'Intel Core i5, 16GB RAM, 1TB HDD', 2021),
(4, 2, 'Desktop ASUS ROG', 'Intel Core i9, 32GB RAM, 1TB SSD', 2023),
(5, 3, 'Printer Epson L3150', 'Inkjet, Wireless, Scanner', 2022),
(6, 3, 'Printer Canon PIXMA', 'Inkjet, USB, Color', 2021),
(7, 4, 'Monitor Samsung 24\"', '1920x1080, IPS, 75Hz', 2023),
(8, 4, 'Monitor LG 27\"', '2560x1440, IPS, 144Hz', 2024),
(9, 5, 'Keyboard Logitech K380', 'Bluetooth, Multi-device', 2022),
(10, 5, 'Keyboard Mechanical Redragon', 'RGB, Mechanical Switches', 2023),
(11, 6, 'Mouse Logitech MX Master 3', 'Wireless, Ergonomic', 2023),
(12, 6, 'Mouse Razer DeathAdder', 'Wired, Gaming', 2022);

-- --------------------------------------------------------

--
-- Table structure for table `tbtype`
--

CREATE TABLE `tbtype` (
  `id` int(11) NOT NULL,
  `nama_tipe` varchar(100) NOT NULL,
  `keterangan` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tbtype`
--

INSERT INTO `tbtype` (`id`, `nama_tipe`, `keterangan`) VALUES
(1, 'Laptop', 'Perangkat komputer portabel'),
(2, 'Desktop', 'Komputer meja'),
(3, 'Printer', 'Mesin cetak'),
(4, 'Monitor', 'Layar komputer'),
(5, 'Keyboard', 'Papan ketik'),
(6, 'Mouse', 'Perangkat penunjuk');

-- --------------------------------------------------------

--
-- Table structure for table `tbuser`
--

CREATE TABLE `tbuser` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tbuser`
--

INSERT INTO `tbuser` (`id`, `username`, `password`) VALUES
(1, 'admin', 'admin123'),
(3, 'user', 'user123');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `tbasset`
--
ALTER TABLE `tbasset`
  ADD PRIMARY KEY (`id`),
  ADD KEY `type_id` (`type_id`);

--
-- Indexes for table `tbtype`
--
ALTER TABLE `tbtype`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `tbuser`
--
ALTER TABLE `tbuser`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `tbasset`
--
ALTER TABLE `tbasset`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `tbtype`
--
ALTER TABLE `tbtype`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `tbuser`
--
ALTER TABLE `tbuser`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `tbasset`
--
ALTER TABLE `tbasset`
  ADD CONSTRAINT `tbasset_ibfk_1` FOREIGN KEY (`type_id`) REFERENCES `tbtype` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
