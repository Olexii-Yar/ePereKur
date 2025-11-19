-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Хост: localhost:3306
-- Час створення: Лис 13 2025 р., 22:25
-- Версія сервера: 10.6.23-MariaDB-cll-lve
-- Версія PHP: 8.4.14

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- База даних: `tabex_db`
--

-- --------------------------------------------------------

--
-- Структура таблиці `promo_queue`
--

CREATE TABLE `promo_queue` (
  `id` int(11) NOT NULL,
  `message_type` varchar(10) NOT NULL DEFAULT 'text',
  `text` text DEFAULT NULL,
  `media_url` text DEFAULT NULL,
  `status` enum('on','off','archive') NOT NULL DEFAULT 'on',
  `uid_name` varchar(50) NOT NULL DEFAULT '',
  `user_key` bigint(20) DEFAULT NULL,
  `queue_state` enum('pending','active','consumed') DEFAULT 'pending',
  `debug_number` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `space_queue_id` bigint(20) DEFAULT NULL,
  `uidprev_state` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Дамп даних таблиці `promo_queue`
--

INSERT INTO `promo_queue` (`id`, `message_type`, `text`, `media_url`, `status`, `uid_name`, `user_key`, `queue_state`, `debug_number`, `created_at`, `updated_at`, `space_queue_id`, `uidprev_state`) VALUES
(1, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-29 12:01:33', '2025-09-29 12:20:07', NULL, 'off/consumed'),
(2, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-29 12:20:07', '2025-09-29 15:18:02', NULL, 'off/pending'),
(3, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-29 12:23:42', '2025-09-29 15:17:53', NULL, 'off/consumed'),
(4, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-29 12:23:47', '2025-09-29 15:34:53', NULL, 'on/pending'),
(5, 'text', NULL, NULL, 'off', 'Aero_62', 147421462, '', NULL, '2025-09-29 12:36:03', '2025-09-29 12:36:32', NULL, 'off/consumed'),
(6, 'text', NULL, NULL, 'off', 'Aero_62', 147421462, '', NULL, '2025-09-29 12:36:49', '2025-09-29 12:37:17', NULL, 'off/consumed'),
(7, 'text', NULL, NULL, 'off', 'Aero_62', 147421462, '', NULL, '2025-09-29 12:37:25', '2025-09-29 15:34:53', NULL, 'on/pending'),
(8, 'text', NULL, NULL, 'off', 'Aero_62', 147421462, '', '1', '2025-09-29 15:41:09', '2025-09-29 15:41:55', NULL, 'off/consumed'),
(9, 'text', NULL, NULL, 'off', 'Aero_62', 147421462, '', '1', '2025-09-29 15:41:55', '2025-09-29 15:46:11', NULL, 'on/pending'),
(10, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-29 15:43:08', '2025-09-29 15:46:11', NULL, 'on/pending'),
(11, 'text', NULL, NULL, 'off', 'Lumi_89', 1344521370, '', NULL, '2025-09-29 15:46:53', '2025-09-29 15:55:02', NULL, 'on/pending'),
(12, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-29 15:50:51', '2025-09-29 15:55:02', NULL, 'on/pending'),
(13, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-29 16:02:01', '2025-09-29 16:03:14', NULL, 'off/consumed'),
(14, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-29 16:03:17', '2025-09-30 04:30:03', NULL, 'on/pending'),
(15, 'text', NULL, NULL, 'off', 'Quantum_61', 1008244469, '', '0', '2025-09-29 16:07:12', '2025-09-29 16:07:45', NULL, 'off/consumed'),
(16, 'text', NULL, NULL, 'off', 'Aero_55', 6407611269, '', '0', '2025-09-29 16:09:04', '2025-09-30 04:30:03', NULL, 'off/pending'),
(17, 'text', NULL, NULL, 'off', 'Quantum_61', 1008244469, '', '0', '2025-09-29 18:52:47', '2025-09-29 18:52:54', NULL, 'off/pending'),
(18, 'text', NULL, NULL, 'off', 'Quantum_61', 1008244469, '', '0', '2025-09-29 18:52:54', '2025-09-30 04:30:03', NULL, 'off/consumed'),
(19, 'text', NULL, NULL, 'off', 'Quantum_95', 676375702, '', NULL, '2025-09-30 04:37:35', '2025-10-01 04:30:03', NULL, 'on/pending'),
(20, 'text', NULL, NULL, 'off', 'Lumi_91', 1770381653, '', '0', '2025-09-30 05:50:58', '2025-09-30 05:54:47', NULL, 'off/consumed'),
(21, 'text', NULL, NULL, 'off', 'Star_13', 267776830, '', '0', '2025-09-30 05:50:58', '2025-09-30 05:53:11', NULL, 'off/pending'),
(22, 'text', NULL, NULL, 'off', 'Quantum_61', 1008244469, '', '0', '2025-09-30 05:53:09', '2025-10-01 04:30:03', NULL, 'on/pending'),
(23, 'text', NULL, NULL, 'off', 'Star_13', 267776830, '', '0', '2025-09-30 05:53:11', '2025-10-01 04:30:03', NULL, 'on/pending'),
(24, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-30 05:56:21', '2025-09-30 09:21:50', NULL, 'off/pending'),
(25, 'text', NULL, NULL, 'off', 'Aero_81', 6573797666, '', '0', '2025-09-30 05:59:06', '2025-09-30 06:09:42', NULL, 'off/pending'),
(26, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-30 09:21:50', '2025-09-30 09:23:42', NULL, 'off/consumed'),
(27, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-09-30 09:24:54', '2025-10-01 04:30:03', NULL, 'off/pending'),
(28, 'text', NULL, NULL, 'off', 'Lumi_91', 1770381653, '', '0', '2025-09-30 12:52:50', '2025-10-01 04:30:03', NULL, 'off/pending'),
(29, 'text', NULL, NULL, 'off', 'Lumi_91', 1770381653, '', '0', '2025-10-01 06:00:10', '2025-10-02 04:30:02', NULL, 'off/pending'),
(30, 'text', NULL, NULL, 'off', 'Aero_81', 6573797666, '', '0', '2025-10-01 06:02:18', '2025-10-02 04:30:02', NULL, 'on/pending'),
(31, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-10-01 06:02:21', '2025-10-02 08:28:49', NULL, 'off/consumed'),
(32, 'text', NULL, NULL, 'off', 'Lumi_91', 1770381653, '', '0', '2025-10-02 06:03:36', '2025-10-02 06:07:04', NULL, 'off/consumed'),
(33, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-10-02 08:28:49', '2025-10-03 04:30:03', NULL, 'off/consumed'),
(34, 'text', NULL, NULL, 'off', 'Aero_81', 6573797666, '', '0', '2025-10-06 11:05:09', '2025-10-06 11:05:13', NULL, 'off/pending'),
(35, 'text', NULL, NULL, 'off', 'Aero_81', 6573797666, '', '0', '2025-10-06 11:05:13', '2025-10-07 04:30:03', NULL, 'off/pending'),
(36, 'text', NULL, NULL, 'off', 'Neo_45', 860637831, '', NULL, '2025-10-06 11:11:59', '2025-10-07 04:30:03', NULL, 'on/pending'),
(37, 'text', NULL, NULL, 'off', 'Lumi_98', 459639631, '', '1', '2025-10-06 11:50:23', '2025-10-08 07:06:07', NULL, 'off/consumed'),
(38, 'text', NULL, NULL, 'off', 'Lumi_91', 1770381653, '', '0', '2025-10-06 11:54:47', '2025-10-07 04:30:03', NULL, 'off/pending'),
(39, 'text', NULL, NULL, 'off', 'Lumi_91', 1770381653, '', '0', '2025-10-07 08:04:50', '2025-10-08 04:30:02', NULL, 'off/pending'),
(40, 'text', NULL, NULL, 'off', 'Quantum_61', 1008244469, '', '0', '2025-10-07 08:58:01', '2025-10-08 04:30:02', NULL, 'off/pending'),
(41, 'text', NULL, NULL, 'off', 'Aero_81', 6573797666, '', '0', '2025-10-08 06:04:22', '2025-10-09 04:30:03', NULL, 'on/pending');

--
-- Індекси збережених таблиць
--

--
-- Індекси таблиці `promo_queue`
--
ALTER TABLE `promo_queue`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_status` (`user_key`,`status`,`created_at`),
  ADD KEY `idx_user_queue_state` (`user_key`,`queue_state`,`created_at`);

--
-- AUTO_INCREMENT для збережених таблиць
--

--
-- AUTO_INCREMENT для таблиці `promo_queue`
--
ALTER TABLE `promo_queue`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=42;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
