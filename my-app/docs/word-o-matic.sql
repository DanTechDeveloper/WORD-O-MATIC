-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Nov 30, 2026 at 02:59 PM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `word-o-matic`
--

-- --------------------------------------------------------

--
-- Table structure for table `badges`
--

CREATE TABLE `badges` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `icon` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `metric` varchar(255) DEFAULT NULL,
  `mode` varchar(16) NOT NULL DEFAULT 'shared',
  `threshold_score` decimal(8,2) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `badges`
--

INSERT INTO `badges` (`id`, `name`, `slug`, `icon`, `description`, `metric`, `mode`, `threshold_score`, `created_at`, `updated_at`) VALUES
(1, 'First Steps', 'first-steps', 'eco', 'Great start! You have accumulated your first 5 total points.', 'total_points', 'shared', 5.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(2, 'Word Master', 'word-master', 'emoji_events', 'Recognized for mastering words across modules by earning 50 total points.', 'total_points', 'shared', 50.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(3, 'Halfway Hero', 'halfway-hero', 'flag', 'Halfway there! Completed 5 Word Blast levels.', 'word_completion', 'word', 50.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(4, 'Story Explorer', 'story-explorer', 'explore', 'Exploring stories! Completed 5 Story Quest levels.', 'paragraph_completion', 'paragraph', 50.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(5, 'Story Master', 'story-master', 'auto_stories', 'Finished every Story Quest level. A true story master!', 'paragraph_completion', 'paragraph', 100.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(6, 'Word Blast Finisher', 'word-blast-finisher', 'sports_esports', 'All word modules done.', 'word_completion', 'word', 100.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(7, 'Sentence Star', 'sentence-star', 'star', 'Brilliant! Got 4 correct in a single sentence.', 'best_sentence', 'paragraph', 4.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(8, 'On Fire', 'on-fire', 'local_fire_department', 'Nice! Got 3 correct in a row.', 'streak', 'word', 3.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(9, 'Blazing Streak', 'blazing-streak', 'whatshot', 'On a roll! Got 5 correct in a row.', 'streak', 'word', 5.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(10, 'Unstoppable', 'unstoppable', 'bolt', 'Incredible! Got 7 correct in a row.', 'streak', 'word', 7.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(11, 'Story Streak', 'story-streak', 'local_fire_department', 'Nice! Got 3 correct words in a row while reading a story.', 'story_streak', 'paragraph', 3.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(12, 'Story Streaker', 'story-streaker', 'whatshot', 'On a roll! Got 5 correct words in a row while reading a story.', 'story_streak', 'paragraph', 5.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(13, 'Story Legend', 'story-legend', 'bolt', 'Incredible! Got 7 correct words in a row while reading a story.', 'story_streak', 'paragraph', 7.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(14, 'Clear Speaker', 'clear-speaker', 'mic', 'Earned by achieving 80% accuracy in a single game.', 'accuracy', 'shared', 80.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(15, 'Perfect Round', 'perfect-round', 'workspace_premium', 'Flawless! Got 100% accuracy in a single game.', 'accuracy', 'shared', 100.00, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(16, 'Tutorial Complete', 'tutorial-complete', 'rocket_launch', 'Welcome aboard! Awarded for successfully completing the introductory guide.', 'action', 'shared', NULL, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(17, 'Profile Pioneer', 'profile-pioneer', 'person', 'Looking sharp! Awarded for successfully personalizing your profile with an avatar.', 'action', 'shared', NULL, '2026-11-29 14:36:11', '2026-11-29 14:36:11');

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('word-o-matic-cache-5c785c036466adea360111aa28563bfd556b5fba', 'i:1;', 1795963470),
('word-o-matic-cache-5c785c036466adea360111aa28563bfd556b5fba:timer', 'i:1795963470;', 1795963470),
('word-o-matic-cache-deepgram_token:au', 'a:3:{s:5:\"token\";s:485:\"eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJzdWIiOiI3MjIxNTlhNS0wYjAwLTQ5NmEtYmNiMC00MjdiOWMyNDBjY2MiLCJleHAiOjE3OTYwMTAwNTYsImp0aSI6ImNlN2E0MWQ2LWM1YzUtNDAzZS1hYjYxLTkwNDEzZTFmOTIzNyIsInN1YmplY3QiOiI3MjIxNTlhNS0wYjAwLTQ5NmEtYmNiMC00MjdiOWMyNDBjY2MiLCJzY29wZXMiOlsiYXNyOndyaXRlIl0sInByb2plY3RfY2xhaW1zIjpbInVzYWdlOndyaXRlIl0sImFjY2Vzc29yIjoiN2Q2N2E2ZTItMDQ5NS00ODJjLTliZGEtOGUwZjQ1OTMyNzQyIiwiY3JlYXRlZCI6IjIwMjYtMDYtMDdUMTI6MjE6MTEuMzE0MTE2WiJ9.cZJByhUJKD7JoHqTDySTXzhbnjJ3D2xR2o1kj53QFy8\";s:10:\"expires_in\";i:3600;s:7:\"baseUrl\";s:27:\"https://api.au.deepgram.com\";}', 1796009956),
('word-o-matic-cache-pending_token:2:1795963503472-8nq42', 'i:3;', 1795963623),
('word-o-matic-cache-pending_token:2:1795963539326-5cbqq', 'i:4;', 1795963659),
('word-o-matic-cache-pending_token:2:1795963565136-po88b', 'i:5;', 1795963685),
('word-o-matic-cache-pending_token:2:1795963586225-i9dra', 'i:6;', 1795963706),
('word-o-matic-cache-pending_token:2:1795963602136-k9fp8', 'i:7;', 1795963722),
('word-o-matic-cache-pending_token:2:1795963620781-xzwif', 'i:8;', 1795963740),
('word-o-matic-cache-pending_token:2:1795963639025-ntee5', 'i:9;', 1795963759),
('word-o-matic-cache-pending_token:2:1795963662687-427bx', 'i:10;', 1795963782),
('word-o-matic-cache-pending_token:2:1795963680386-ds8tz', 'i:11;', 1795963800),
('word-o-matic-cache-pending_token:2:1795964001607-s5ngj', 'i:12;', 1795964121),
('word-o-matic-cache-pending_token:2:1795964321868-1sq79', 'i:13;', 1795964441),
('word-o-matic-cache-pending_token:2:1795964338718-neyna', 'i:14;', 1795964458),
('word-o-matic-cache-pending_token:2:1795964388913-o6bl5', 'i:15;', 1795964508),
('word-o-matic-cache-pending_token:2:1795964461016-sz63d', 'i:16;', 1795964581),
('word-o-matic-cache-pending_token:2:1795964496599-ceb50', 'i:17;', 1795964616),
('word-o-matic-cache-pending_token:2:1795964600392-0iqnn', 'i:18;', 1795964720),
('word-o-matic-cache-pending_token:2:1795964620116-6or11', 'i:19;', 1795964740),
('word-o-matic-cache-pending_token:2:1795964758143-vhfzg', 'i:20;', 1795964878),
('word-o-matic-cache-pending_token:2:1795964784616-f4ieb', 'i:21;', 1795964904),
('word-o-matic-cache-pending_token:2:1795964816891-8x4v9', 'i:22;', 1795964936),
('word-o-matic-cache-pending_token:2:1795964844729-m9x6w', 'i:23;', 1795964964),
('word-o-matic-cache-pending_token:2:1795964871215-f8d45', 'i:24;', 1795964991),
('word-o-matic-cache-pending_token:2:1795964890215-wgbn5', 'i:25;', 1795965010),
('word-o-matic-cache-pending_token:2:1795964904119-98zno', 'i:26;', 1795965024),
('word-o-matic-cache-pending_token:2:1795964925115-k2k6n', 'i:27;', 1795965045),
('word-o-matic-cache-pending_token:2:1795964948730-m3925', 'i:28;', 1795965068),
('word-o-matic-cache-pending_token:2:1795964977937-mfhnw', 'i:29;', 1795965098),
('word-o-matic-cache-pending_token:2:1795965005609-m2uij', 'i:30;', 1795965125),
('word-o-matic-cache-pending_token:2:1795965231182-0cjk0', 'i:31;', 1795965351),
('word-o-matic-cache-pending_token:2:1795965254996-wmi5l', 'i:32;', 1795965375),
('word-o-matic-cache-pending_token:2:1795965269590-zev4o', 'i:33;', 1795965389),
('word-o-matic-cache-pending_token:2:1795965303656-40b5c', 'i:34;', 1795965423),
('word-o-matic-cache-pending_token:2:1795965450627-3iajd', 'i:35;', 1795965570),
('word-o-matic-cache-pending_token:2:1795965488922-t5eno', 'i:36;', 1795965608),
('word-o-matic-cache-pending_token:2:1795965524305-3lylt', 'i:37;', 1795965644),
('word-o-matic-cache-pending_token:2:1795965571060-3oxg8', 'i:38;', 1795965691),
('word-o-matic-cache-pending_token:2:1795965688266-ccvm4', 'i:39;', 1795965808),
('word-o-matic-cache-pending_token:2:1795965738693-9so5x', 'i:40;', 1795965858),
('word-o-matic-cache-pending_token:2:1795965807346-ju0xh', 'i:41;', 1795965927),
('word-o-matic-cache-pending_token:2:1795965873112-s5f6z', 'i:42;', 1795965993),
('word-o-matic-cache-pending_token:2:1795965924109-48gz4', 'i:43;', 1795966044),
('word-o-matic-cache-pending_token:2:1795965972925-8n28d', 'i:44;', 1795966092),
('word-o-matic-cache-pending_token:2:1795966017914-ulcw2', 'i:45;', 1795966137),
('word-o-matic-cache-pending_token:2:1795966053060-gndxl', 'i:46;', 1795966173),
('word-o-matic-cache-pending_token:2:1795966079191-6zgmw', 'i:47;', 1795966199),
('word-o-matic-cache-pending_token:2:1795966374397-wwgp4', 'i:48;', 1795966494),
('word-o-matic-cache-pending_token:2:1795967120606-0jnre', 'i:49;', 1795967240),
('word-o-matic-cache-pending_token:2:1795967212895-q9q48', 'i:50;', 1795967332),
('word-o-matic-cache-pending_token:2:1795967260257-xqdj7', 'i:51;', 1795967380),
('word-o-matic-cache-pending_token:2:1795967367004-hqydl', 'i:52;', 1795967487),
('word-o-matic-cache-pending_token:2:1795967409743-tqhl8', 'i:53;', 1795967529),
('word-o-matic-cache-pending_token:2:1795967458904-fatio', 'i:54;', 1795967578),
('word-o-matic-cache-pending_token:2:1795967514915-ykx18', 'i:55;', 1795967634),
('word-o-matic-cache-pending_token:2:1795967630505-07ctd', 'i:56;', 1795967750),
('word-o-matic-cache-pending_token:2:1795967786914-qm17v', 'i:57;', 1795967906),
('word-o-matic-cache-pending_token:2:1795967883113-vwwcm', 'i:58;', 1795968003),
('word-o-matic-cache-pending_token:2:1795968053889-i2mbw', 'i:59;', 1795968174),
('word-o-matic-cache-pending_token:2:1795968087520-i4fkh', 'i:60;', 1795968207),
('word-o-matic-cache-pending_token:2:1795968139832-s66m9', 'i:61;', 1795968259),
('word-o-matic-cache-pending_token:2:1795968197375-npwni', 'i:62;', 1795968317),
('word-o-matic-cache-pending_token:2:1795968249263-sqcm3', 'i:63;', 1795968369),
('word-o-matic-cache-pending_token:2:1795968317635-z9u3x', 'i:64;', 1795968437),
('word-o-matic-cache-pending_token:2:1795968417207-btfnt', 'i:65;', 1795968537),
('word-o-matic-cache-pending_token:2:1795968529326-pv54d', 'i:66;', 1795968649),
('word-o-matic-cache-pending_token:2:1795968577287-2k78z', 'i:67;', 1795968697),
('word-o-matic-cache-pending_token:2:1795968644131-aa2dq', 'i:68;', 1795968764),
('word-o-matic-cache-pending_token:2:1796006491303-i2h8u', 'i:69;', 1796006611),
('word-o-matic-cache-pending_token:2:1796006531984-5o78x', 'i:70;', 1796006652),
('word-o-matic-cache-pending_token:2:1796006562837-77wge', 'i:71;', 1796006682),
('word-o-matic-cache-pending_token:2:1796006655404-m8muf', 'i:72;', 1796006775),
('word-o-matic-cache-pending_token:2:1796006701889-2y6w3', 'i:73;', 1796006821),
('word-o-matic-cache-pending_token:2:1796006746919-utnmn', 'i:74;', 1796006866),
('word-o-matic-cache-pending_token:2:1796006888834-yv883', 'i:75;', 1796007008),
('word-o-matic-cache-pending_token:2:1796006972153-p4tht', 'i:76;', 1796007092),
('word-o-matic-cache-pending_token:2:1796007492058-v59zn', 'i:77;', 1796007612),
('word-o-matic-cache-pending_token:2:1796007541139-9b035', 'i:78;', 1796007661),
('word-o-matic-cache-pending_token:2:1796007626310-gk2p2', 'i:79;', 1796007746),
('word-o-matic-cache-pending_token:2:1796007677357-8yuue', 'i:80;', 1796007797),
('word-o-matic-cache-pending_token:2:1796007864508-nik8q', 'i:81;', 1796007984),
('word-o-matic-cache-pending_token:2:1796008612774-n95hf', 'i:82;', 1796008732),
('word-o-matic-cache-pending_token:2:1796008764128-ii1g8', 'i:83;', 1796008884);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `game_sessions`
--

CREATE TABLE `game_sessions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `module_id` bigint(20) UNSIGNED NOT NULL,
  `module_type` varchar(255) NOT NULL,
  `score` int(11) NOT NULL,
  `accuracy` decimal(5,2) NOT NULL,
  `streak` int(11) NOT NULL DEFAULT 0,
  `sentence_scores` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`sentence_scores`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `is_deadline_hit` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `game_sessions`
--

INSERT INTO `game_sessions` (`id`, `user_id`, `module_id`, `module_type`, `score`, `accuracy`, `streak`, `sentence_scores`, `created_at`, `updated_at`, `is_deadline_hit`) VALUES
(1, 2, 11, 'word', 5, 100.00, 0, NULL, '2026-11-29 14:44:02', '2026-11-29 14:44:02', 0),
(2, 2, 11, 'paragraph', 6, 86.00, 0, NULL, '2026-11-29 14:44:23', '2026-11-29 14:44:23', 0),
(3, 2, 1, 'word', 6, 60.00, 2, NULL, '2026-11-29 14:45:03', '2026-11-29 14:45:03', 0),
(4, 2, 1, 'word', 10, 100.00, 10, NULL, '2026-11-29 14:45:39', '2026-11-29 14:45:39', 0),
(5, 2, 1, 'paragraph', 6, 100.00, 6, '[3,3]', '2026-11-29 14:46:05', '2026-11-29 14:46:05', 0),
(6, 2, 2, 'paragraph', 5, 83.00, 3, '[3,2]', '2026-11-29 14:46:26', '2026-11-29 14:46:26', 0),
(7, 2, 3, 'paragraph', 6, 100.00, 6, '[3,3]', '2026-11-29 14:46:42', '2026-11-29 14:46:42', 0),
(8, 2, 4, 'paragraph', 5, 83.00, 3, '[3,2]', '2026-11-29 14:47:00', '2026-11-29 14:47:00', 0),
(9, 2, 5, 'paragraph', 5, 83.00, 3, '[2,3]', '2026-11-29 14:47:19', '2026-11-29 14:47:19', 0),
(10, 2, 6, 'paragraph', 3, 50.00, 3, '[2,1]', '2026-11-29 14:47:42', '2026-11-29 14:47:42', 0),
(11, 2, 7, 'paragraph', 5, 83.00, 3, '[3,2]', '2026-11-29 14:48:00', '2026-11-29 14:48:00', 0),
(12, 2, 2, 'word', 10, 100.00, 10, NULL, '2026-11-29 14:53:21', '2026-11-29 14:53:21', 0),
(13, 2, 8, 'paragraph', 4, 67.00, 3, '[2,2]', '2026-11-29 14:58:41', '2026-11-29 14:58:41', 0),
(14, 2, 9, 'paragraph', 6, 100.00, 6, '[3,3]', '2026-11-29 14:58:58', '2026-11-29 14:58:58', 0),
(15, 2, 8, 'paragraph', 5, 83.00, 3, '[2,3]', '2026-11-29 14:59:48', '2026-11-29 14:59:48', 0),
(16, 2, 8, 'paragraph', 2, 33.00, 1, '[1,1]', '2026-11-29 15:01:01', '2026-11-29 15:01:01', 0),
(17, 2, 10, 'paragraph', 4, 57.00, 3, '[1,3]', '2026-11-29 15:01:36', '2026-11-29 15:01:36', 0),
(18, 2, 2, 'paragraph', 3, 50.00, 3, '[3,0]', '2026-11-29 15:03:20', '2026-11-29 15:03:20', 0),
(19, 2, 2, 'paragraph', 3, 50.00, 3, '[3,0]', '2026-11-29 15:03:40', '2026-11-29 15:03:40', 0),
(20, 2, 7, 'paragraph', 5, 83.00, 3, '[2,3]', '2026-11-29 15:05:58', '2026-11-29 15:05:58', 0),
(21, 2, 7, 'paragraph', 4, 67.00, 2, '[2,2]', '2026-11-29 15:06:24', '2026-11-29 15:06:24', 0),
(22, 2, 2, 'paragraph', 5, 83.00, 5, '[3,2]', '2026-11-29 15:06:56', '2026-11-29 15:06:56', 0),
(23, 2, 3, 'paragraph', 3, 50.00, 1, '[2,1]', '2026-11-29 15:07:24', '2026-11-29 15:07:24', 0),
(24, 2, 3, 'paragraph', 2, 33.00, 1, '[2,0]', '2026-11-29 15:07:51', '2026-11-29 15:07:51', 0),
(25, 2, 4, 'paragraph', 5, 83.00, 3, '[3,2]', '2026-11-29 15:08:10', '2026-11-29 15:08:10', 0),
(26, 2, 4, 'paragraph', 6, 100.00, 6, '[3,3]', '2026-11-29 15:08:24', '2026-11-29 15:08:24', 0),
(27, 2, 5, 'paragraph', 5, 83.00, 5, '[2,3]', '2026-11-29 15:08:45', '2026-11-29 15:08:45', 0),
(28, 2, 10, 'paragraph', 3, 43.00, 3, '[0,3]', '2026-11-29 15:09:08', '2026-11-29 15:09:08', 0),
(29, 2, 10, 'paragraph', 4, 57.00, 3, '[1,3]', '2026-11-29 15:09:38', '2026-11-29 15:09:38', 0),
(30, 2, 2, 'paragraph', 6, 100.00, 6, '[3,3]', '2026-11-29 15:10:05', '2026-11-29 15:10:05', 0),
(31, 2, 2, 'paragraph', 5, 83.00, 3, '[3,2]', '2026-11-29 15:13:51', '2026-11-29 15:13:51', 0),
(32, 2, 2, 'paragraph', 4, 67.00, 4, '[3,1]', '2026-11-29 15:14:15', '2026-11-29 15:14:15', 0),
(33, 2, 2, 'paragraph', 6, 100.00, 6, '[3,3]', '2026-11-29 15:14:29', '2026-11-29 15:14:29', 0),
(34, 2, 2, 'word', 10, 100.00, 10, NULL, '2026-11-29 15:15:03', '2026-11-29 15:15:03', 0),
(35, 2, 3, 'word', 4, 40.00, 3, NULL, '2026-11-29 15:17:30', '2026-11-29 15:17:30', 0),
(36, 2, 4, 'word', 9, 90.00, 9, NULL, '2026-11-29 15:18:08', '2026-11-29 15:18:08', 0),
(37, 2, 4, 'word', 9, 90.00, 5, NULL, '2026-11-29 15:18:44', '2026-11-29 15:18:44', 0),
(38, 2, 4, 'word', 5, 50.00, 2, NULL, '2026-11-29 15:19:31', '2026-11-29 15:19:31', 0),
(39, 2, 5, 'word', 4, 40.00, 1, NULL, '2026-11-29 15:21:28', '2026-11-29 15:21:28', 0),
(40, 2, 6, 'word', 4, 40.00, 2, NULL, '2026-11-29 15:22:18', '2026-11-29 15:22:18', 0),
(41, 2, 7, 'word', 0, 0.00, 0, NULL, '2026-11-29 15:23:27', '2026-11-29 15:23:27', 0),
(42, 2, 7, 'word', 5, 50.00, 3, NULL, '2026-11-29 15:24:33', '2026-11-29 15:24:33', 0),
(43, 2, 8, 'word', 6, 60.00, 4, NULL, '2026-11-29 15:25:24', '2026-11-29 15:25:24', 0),
(44, 2, 3, 'word', 8, 80.00, 8, NULL, '2026-11-29 15:26:12', '2026-11-29 15:26:12', 0),
(45, 2, 3, 'word', 5, 50.00, 3, NULL, '2026-11-29 15:26:57', '2026-11-29 15:26:57', 0),
(46, 2, 3, 'word', 9, 90.00, 6, NULL, '2026-11-29 15:27:33', '2026-11-29 15:27:33', 0),
(47, 2, 7, 'paragraph', 4, 67.00, 2, '[2,2]', '2026-11-29 15:27:59', '2026-11-29 15:27:59', 0),
(48, 2, 8, 'paragraph', 5, 83.00, 3, '[3,2]', '2026-11-29 15:32:54', '2026-11-29 15:32:54', 0),
(49, 2, 6, 'word', 7, 70.00, 4, NULL, '2026-11-29 15:45:20', '2026-11-29 15:45:20', 0),
(50, 2, 7, 'word', 7, 70.00, 5, NULL, '2026-11-29 15:46:52', '2026-11-29 15:46:52', 0),
(51, 2, 10, 'paragraph', 5, 71.00, 3, '[2,3]', '2026-11-29 15:47:40', '2026-11-29 15:47:40', 0),
(52, 2, 10, 'paragraph', 4, 57.00, 4, '[0,4]', '2026-11-29 15:49:27', '2026-11-29 15:49:27', 0),
(53, 2, 10, 'paragraph', 2, 29.00, 2, '[0,2]', '2026-11-29 15:50:09', '2026-11-29 15:50:09', 0),
(54, 2, 10, 'paragraph', 0, 0.00, 0, '[0,0]', '2026-11-29 15:50:58', '2026-11-29 15:50:58', 0),
(55, 2, 10, 'paragraph', 0, 0.00, 0, '[0,0]', '2026-11-29 15:51:54', '2026-11-29 15:51:54', 0),
(56, 2, 10, 'paragraph', 4, 57.00, 3, '[1,3]', '2026-11-29 15:53:50', '2026-11-29 15:53:50', 0),
(57, 2, 10, 'paragraph', 1, 14.00, 1, '[0,1]', '2026-11-29 15:56:26', '2026-11-29 15:56:26', 0),
(58, 2, 10, 'paragraph', 6, 86.00, 4, '[2,4]', '2026-11-29 15:58:03', '2026-11-29 15:58:03', 0),
(59, 2, 10, 'paragraph', 5, 71.00, 4, '[1,4]', '2026-11-29 16:00:54', '2026-11-29 16:00:54', 0),
(60, 2, 10, 'paragraph', 7, 100.00, 7, '[3,4]', '2026-11-29 16:01:27', '2026-11-29 16:01:27', 0),
(61, 2, 9, 'word', 5, 50.00, 2, NULL, '2026-11-29 16:02:19', '2026-11-29 16:02:19', 0),
(62, 2, 10, 'word', 2, 20.00, 1, NULL, '2026-11-29 16:03:17', '2026-11-29 16:03:17', 0),
(63, 2, 10, 'word', 4, 40.00, 4, NULL, '2026-11-29 16:04:09', '2026-11-29 16:04:09', 0),
(64, 2, 10, 'word', 2, 20.00, 2, NULL, '2026-11-29 16:05:17', '2026-11-29 16:05:17', 0),
(65, 2, 10, 'word', 2, 20.00, 1, NULL, '2026-11-29 16:06:57', '2026-11-29 16:06:57', 0),
(66, 2, 10, 'word', 7, 70.00, 6, NULL, '2026-11-29 16:08:49', '2026-11-29 16:08:49', 0),
(67, 2, 10, 'word', 7, 70.00, 6, NULL, '2026-11-29 16:09:37', '2026-11-29 16:09:37', 0),
(68, 2, 10, 'word', 3, 30.00, 2, NULL, '2026-11-29 16:10:44', '2026-11-29 16:10:44', 0),
(69, 2, 9, 'word', 9, 90.00, 7, NULL, '2026-11-30 02:41:31', '2026-11-30 02:41:31', 0),
(70, 2, 9, 'word', 7, 70.00, 4, NULL, '2026-11-30 02:42:12', '2026-11-30 02:42:12', 0),
(71, 2, 9, 'word', 9, 90.00, 9, NULL, '2026-11-30 02:42:42', '2026-11-30 02:42:42', 0),
(72, 2, 9, 'word', 6, 60.00, 4, NULL, '2026-11-30 02:44:15', '2026-11-30 02:44:15', 0),
(73, 2, 10, 'word', 6, 60.00, 6, NULL, '2026-11-30 02:45:01', '2026-11-30 02:45:01', 0),
(74, 2, 10, 'word', 4, 40.00, 3, NULL, '2026-11-30 02:45:46', '2026-11-30 02:45:46', 0),
(75, 2, 9, 'word', 7, 70.00, 4, NULL, '2026-11-30 02:48:08', '2026-11-30 02:48:08', 0),
(76, 2, 9, 'word', 4, 40.00, 3, NULL, '2026-11-30 02:49:32', '2026-11-30 02:49:32', 0),
(77, 2, 7, 'word', 6, 60.00, 6, NULL, '2026-11-30 02:58:12', '2026-11-30 02:58:12', 0),
(78, 2, 7, 'word', 8, 80.00, 6, NULL, '2026-11-30 02:59:01', '2026-11-30 02:59:01', 0),
(79, 2, 7, 'word', 7, 70.00, 6, NULL, '2026-11-30 03:00:26', '2026-11-30 03:00:26', 0),
(80, 2, 7, 'word', 4, 40.00, 3, NULL, '2026-11-30 03:01:17', '2026-11-30 03:01:17', 0),
(81, 2, 9, 'word', 7, 70.00, 5, NULL, '2026-11-30 03:04:24', '2026-11-30 03:04:24', 0),
(82, 2, 10, 'word', 6, 60.00, 2, NULL, '2026-11-30 03:16:52', '2026-11-30 03:16:52', 0),
(83, 2, 10, 'word', 8, 80.00, 4, NULL, '2026-11-30 03:19:24', '2026-11-30 03:19:24', 0);

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2026_06_02_000001_create_word_modules_table', 1),
(2, '2026_06_02_000002_create_words_table', 1),
(3, '2026_06_02_025447_create_sessions_table', 1),
(4, '2026_06_02_025809_users', 1),
(5, '2026_06_02_025810_students', 1),
(6, '2026_06_03_000000_create_paragraph_modules_table', 1),
(7, '2026_06_03_000001_add_points_to_words_table', 1),
(8, '2026_06_05_030544_update_word_modules', 1),
(9, '2026_06_07_000000_create_student_paragraph_progress_table', 1),
(10, '2026_06_09_000000_add_accuracy_to_student_paragraph_progress_table', 1),
(11, '2026_06_13_000000_create_student_word_mastery_table', 1),
(12, '2026_06_13_000001_create_student_word_progress_table', 1),
(13, '2026_06_14_110501_create_student_badge', 1),
(14, '2026_06_14_111016_student_badge', 1),
(15, '2026_06_18_1313914_create_game_sessions_table', 1),
(16, '2026_06_19_030907_create_cache_table', 1),
(17, '2026_06_25_000001_add_email_to_users_and_parent_email_to_students', 1),
(18, '2026_06_25_000001_create_paragraph_words_table', 1),
(19, '2026_06_25_000002_create_student_paragraph_mastery_table', 1),
(20, '2026_06_28_061049_drop_total_points_columns_from_modules', 1),
(21, '2026_06_29_000001_create_settings_table', 1),
(22, '2026_06_29_000002_add_playing_to_students_status', 1),
(23, '2026_06_29_000003_drop_words_smashed_from_students', 1),
(24, '2026_06_29_000004_rename_playing_to_in_progress', 1),
(25, '2026_06_29_092830_add_gender_to_students', 1),
(26, '2026_06_30_135952_add_pin_plain_to_users_table', 1),
(27, '2026_07_06_132006_create_jobs_table', 1),
(28, '2026_07_08_000001_add_report_sent_at_to_students', 1),
(29, '2026_07_09_142215_drop_points_from_words_table', 1),
(30, '2026_07_28_174330_drop_practice_tables', 1),
(31, '2026_07_29_000001_add_is_tutorial_to_modules', 1),
(32, '2026_08_07_000001_add_is_deadline_hit_to_game_sessions_table', 1),
(33, '2026_08_10_120000_remove_pin_plain_from_users_table', 1),
(34, '2026_08_22_000001_add_failed_attempts_to_mastery_tables', 1),
(35, '2026_08_27_000001_drop_playing_from_status_enum', 1),
(36, '2026_09_02_000001_drop_badge_operator_requirement', 1),
(37, '2026_09_12_120000_add_indexes_for_prod_perf', 1),
(38, '2026_09_15_000001_add_index_to_game_sessions_for_finish_round', 1),
(39, '2026_09_19_000001_add_sentence_scores_to_game_sessions_table', 1),
(40, '2026_09_19_000002_add_mode_to_badges_table', 1),
(41, '2026_09_20_000001_add_composite_indexes_for_finish_round', 1),
(42, '2026_09_21_000001_add_tutorial_skipped_at_to_students', 1),
(43, '2026_11_28_000001_align_paragraph_badge_thresholds', 1);

-- --------------------------------------------------------

--
-- Table structure for table `paragraph_modules`
--

CREATE TABLE `paragraph_modules` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `level` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` text DEFAULT NULL,
  `is_tutorial` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `paragraph_modules`
--

INSERT INTO `paragraph_modules` (`id`, `level`, `title`, `content`, `is_tutorial`, `created_at`, `updated_at`) VALUES
(1, 1, 'Chapter 1: The Waterfall', 'Water drips down. Frog feels cold.', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(2, 2, 'Chapter 2: The River', 'River flows fast. Rabbit runs wide.', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(3, 3, 'Chapter 3: The Wind', 'Cloud glides soft. Wind blows hard.', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(4, 4, 'Chapter 4: The Deep Pond', 'Fish swims deep. Melon rolls down.', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(5, 5, 'Chapter 5: The Mango Tree', 'Rope pulls tight. Seed arrives safe.', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(6, 6, 'Chapter 6: The Golden Coin', 'Gold shines bright. Chest holds gold.', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(7, 7, 'Chapter 7: The Lock', 'Latch turns smooth. Knife slides apart.', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(8, 8, 'Chapter 8: The Wagon', 'Hand takes trophy. Basket fills up.', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(9, 9, 'Chapter 9: The Road Home', 'Child can walk. Road looks clear.', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(10, 10, 'Chapter 10: Campfire Night', 'Camp fire burns. We drop the gear.', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(11, 0, 'Tutorial', 'The game can start. Now we play.', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11');

-- --------------------------------------------------------

--
-- Table structure for table `paragraph_words`
--

CREATE TABLE `paragraph_words` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `paragraph_module_id` bigint(20) UNSIGNED NOT NULL,
  `word` varchar(255) NOT NULL,
  `position` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `paragraph_words`
--

INSERT INTO `paragraph_words` (`id`, `paragraph_module_id`, `word`, `position`, `created_at`, `updated_at`) VALUES
(1, 1, 'Water', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(2, 1, 'drips', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(3, 1, 'down.', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(4, 1, 'Frog', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(5, 1, 'feels', 5, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(6, 1, 'cold.', 6, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(7, 2, 'River', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(8, 2, 'flows', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(9, 2, 'fast.', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(10, 2, 'Rabbit', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(11, 2, 'runs', 5, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(12, 2, 'wide.', 6, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(13, 3, 'Cloud', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(14, 3, 'glides', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(15, 3, 'soft.', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(16, 3, 'Wind', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(17, 3, 'blows', 5, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(18, 3, 'hard.', 6, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(19, 4, 'Fish', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(20, 4, 'swims', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(21, 4, 'deep.', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(22, 4, 'Melon', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(23, 4, 'rolls', 5, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(24, 4, 'down.', 6, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(25, 5, 'Rope', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(26, 5, 'pulls', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(27, 5, 'tight.', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(28, 5, 'Seed', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(29, 5, 'arrives', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(30, 5, 'safe.', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(31, 6, 'Gold', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(32, 6, 'shines', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(33, 6, 'bright.', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(34, 6, 'Chest', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(35, 6, 'holds', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(36, 6, 'gold.', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(37, 7, 'Latch', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(38, 7, 'turns', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(39, 7, 'smooth.', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(40, 7, 'Knife', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(41, 7, 'slides', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(42, 7, 'apart.', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(43, 8, 'Hand', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(44, 8, 'takes', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(45, 8, 'trophy.', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(46, 8, 'Basket', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(47, 8, 'fills', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(48, 8, 'up.', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(49, 9, 'Child', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(50, 9, 'can', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(51, 9, 'walk.', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(52, 9, 'Road', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(53, 9, 'looks', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(54, 9, 'clear.', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(55, 10, 'Camp', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(56, 10, 'fire', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(57, 10, 'burns.', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(58, 10, 'We', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(59, 10, 'drop', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(60, 10, 'the', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(61, 10, 'gear.', 7, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(62, 11, 'The', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(63, 11, 'game', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(64, 11, 'can', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(65, 11, 'start.', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(66, 11, 'Now', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(67, 11, 'we', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(68, 11, 'play.', 7, '2026-11-29 14:36:11', '2026-11-29 14:36:11');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('0Dy5CNLTrWgV9PNYdX7Me6iQWCsbzyAnVGR3BpdN', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ5OE9nRVVpS0J1UER4Z01LRHM4cU1iSzFCTDQ3QlNORkV0Slh1YTZiIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967798),
('13aUJQ8yYzZIEIa8CCdAV4dI0X3qyRvcaY7G59kI', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJnU2hKWGxhQUdEZzRIMk5pYU93MWs5ajRLalpsWHBySXFZQ2x1bTZWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965364),
('169W4eFRZRefScrB1ZPyxXu7b3t57Br41LOaY23s', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJhTDBtck1ENER4REpGWGxvUGRHM0J3NWtRYzJIbnhRNXB1cGJ4YWxnIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968098),
('1u8Yyaz0tkE0sibwN6icRMJWRFh9dhUT20jy9EYp', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJSQWhGQThyMHhtSnh2bU9CNDNTQUR3VG54ZlY2Nzc4Z1RyMzZRTjlEIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964252),
('1xjIXTMDAO6WAqaJ71WvZ0hRzrVkoEAMlkJg1fgV', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJocFJVRFdyZ3NueHJ4Z3ltY05UeFNONzRWcmlqU1ZCZVM0ZjVweXhiIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007227),
('1z3CAbHk4u3khod9scbKZ1CJsoiCNzoRxlDz2xlL', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJrWDBucmxmNE02cldkdnNGbGdIVEJnQkhheUNUZGJVV2RTVGJsV3YzIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963802),
('282R9zohX1jbBLt5h4pNQ5x9PZpn7GkyDMyeHCh5', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ1RXVINDY2eW1mSVAzRzBoY2ZEWThIRmhMelg4MFZmUlZseHZFdGJZIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006837),
('2KfISc56kiUSY36ExIU74jZ67fnsUTE0pM7Ilv80', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJZZlZERHVhcXZmTnB3NjZzcndibXVhZ1B5YUVZNTdaVWpnRGlZUjZBIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007317),
('3a7EZecrIMwXvhPsGHp9iv21oM7Jt4uqTLEm2JXc', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ4djVIbHZnbjlsV2NsejRtSFJKUHozMEVXM0pXS2Rpd2VoU3JqQ1BpIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963561),
('3iwa0zw0sJ9at0j4G9ZZcjUJiy7tLYmL8UeJZyyM', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJPbTZ1Qk9ycXVRVUpBUGNmWXNUaWpHZU5sbVFYYzhsOFVWSFNkMlBOIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968189),
('3LlsgEmlT6o6voirqEHWPrN7xymvLFn9psOvWtzH', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJMSGZmZTZ2TTZDWGFmR2VZWlBjWXlWQTlSSFdNOTd6c3loUHNxdG14IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968609),
('3lQSj4v5y9UNxnzwi33mWKxs85tkf2cEhUkn8SQH', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJNbzROTk9ZeGQ1S2xzQnNlcDBIeUZzNEZkYXp6c0I4TFNIR2loOHlMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965544),
('3nVmZTfYB2hz5fKu2d8XGw1ptvUd9ACtjgOUFH0C', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJJQlJiRmpKb2lnVFRWdEMwUDlaRnN0dnZOUU5FUFFhRHFDVzZ5WnNJIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007498),
('4Lt2tZHsH1mPKriGKWCnUJPwHcTeIkaqaCcRs97o', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJBUjhwVnpKN2tnZHNHR3pReWhodGVTS2NSenZMRFJZMjBseG1KQ2ZYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967528),
('4YOHQzF1voI4VUE0Xxj03BLPp1UEoMsDbXalnTDZ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJNd09icm9YQW5JanVNRHZUdGdZTnpWaXBvNGJXS1hUUklNOVhEalFsIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963652),
('5g8JMfBzeQKr8HZ4SUZ9QiO4Zji98iT1bcsVolBz', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJjMnJVQkp6MjVDQk5SWGJoUVpYdGJsR01ydVFCQmJKUmJWd3pRdmFqIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964613),
('5HAGA8iqTJnNH7qhxFYUWaVzQj91Us49agMvpRG7', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI1Z1QwNkd0Y0t3QlRsM1ZTZXJyTkUxeDdzMmxhM2RhbEJnQ0tjUWhTIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967377),
('5l1n3Jeyw7hvcOkkVE3qxpC15dPp1OvHsCdbT324', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiIyTjUwNTRrcm16dlhYRzFmN2EwWjlXSUpKRnd3bjVVVmd4TGZpWURwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965604),
('5s3E1E7FsiDMxugWjtUAp21SVJuaoUJYqeTjluw7', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJVMUppZFYzdTBybU02ODIxbUw2U25kRmF2WHFCZzZyd2ZYR2pTdVY5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967738),
('5uW6IVNdxxrLWLPiQFvtQo60MJIdQE4VKYu1pOZA', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJQbWZNZXJ5VUR2TVZaaEp6UHp4WUJoaHVoRnBGcEUzQzdvMWtkVUh5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966205),
('5Zouzr8h7Kna4q6OLroqSb0VrniqArZY2XJNFkDw', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ1eDlCTHpHdGx6eTRnZTM3ZGtXV3VIMDlaTFNXUklUSXNrWGY3dHNHIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968309),
('62KnpPHLBbBYpA0Ytm0miDBTRO8JqYK46oeuFVtn', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ1Tng4TXJOVUlVSENnOGRzbjF2VXgwc2FnTDVQOEVxazV4NkhESnpaIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966446),
('6iYyXNJMGb2ydx5YIqc8LbzR4dDxXl91mLyzTGJI', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ2MTBMR1NrNGFuMEVncUpoZ1pxQkJIRk5qMTVQTFV5M3ZDbVpzbDZoIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964042),
('6opuLqNrjtJzGbzamTdD6r7poQfPhW65CkrQmiez', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJMZWVJcXpYRnEwR2UyNUtIQTR4MUZjU3FMalppdHFUZ3FCT3JtUll4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965664),
('6RZxkxWz4anMR7ziLhCMygSFGwlynUhjb9vWEBwI', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJFTUFQeWhtQnFWY0FDRnA2WUpTZzROUUdqYlE5Nzl5NENzajFXekdqIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966476),
('6swvLEKq9BFdXpbPPhMRhVVPoCzuulk1uF0y0Rna', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJCSmVDakdXYVlJTDVvenE1Y0FnQkJxNGtmNVFQZ2d6SEF5QnJqSEVEIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964342),
('6vFC6stdn9eLoiSNOsmozyzEkmSEAAcKNgxES3hq', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI4c0xZQXpUWTJld0pjdmxnVnY0VFFwWFBTaUlZUHNSYVVGUXZQS1BkIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009494),
('6yLxaYlUGzzpA8lfFpXio01s4fR7L7uNXUFpFVZE', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJXOVZvcDVsQzVRQ2JOYlhURzBaOFpPdm1xMWVRV0xCRE5IWVlTMXRyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009193),
('7g8o2qR7h3lRFNsKTeC2HMmqIevqdHdoZhuwE8qG', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ2VWk3QWJ3WVZLMk50Yk9WTzluM0VtUXdnSnVuUGVGaHhneXFwWnlUIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963261),
('7he4UfAfndhwsycjVqdlbEf6AK0Zql2giYLL1SXI', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI1OGc4WmVmY1g3OFhPWXB6aHBRYzR4U3dDMnhhYlowa3hicXVOY01pIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008880),
('844qd0WYvyUK9NtX367v37PEx734ldvyaPYic4wn', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJhWGNhWUVyZENyTlA5dEJMcmRJZ2pTaVNuaDZWa2UwcEtaQ3R0STVpIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009103),
('87nMAtN4zTf453eRwBAYXymoRuhmO4r69JR5tt6r', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJGMjdSam4yUjByOVJ5WG5UR285R2dYWEN1bWZoUGRobmowTG1RYkszIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968429),
('8hcvy4w22LCd3nXwqalvbNE1QXtJfogqyVx2eVLQ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJVbHZFNGFqdUp5NFhXaDBwdjJXb3BHNUNEbk1TYkoyVXdXWEs2Q1QxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967287),
('8NLPr1uOe5Fxc3QZlntG8eL03rUkp5kJsqovdIl2', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJGRmhRU2VrMnN2RHFEc2kyNWNXUzZWMUlFSW51SEpZQ0ZWRXE1NDRYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968699),
('8rXWfIuStlZTLQg7vKjfOMuNIKHU8T5EIqjgMFqG', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJIM2VhWmFUelkzWXY0QkczelBDUGt6R3FDMExsWGxiZHp1N29aanZTIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009464),
('8uIsdmRJEdg0DRBLOXPHIsAF75pYEDJ16fpqRb3A', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJSNjZWbHpkY2xydVJ2NXpGeDM1YzFzRkFkQmdGaUs5eFJEdVkxRkQ1IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964883),
('8vKz2lkBaqx9fhaE9Du543P5Umwo5IysQUPxfRoo', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJSWFF0OVVnUDZnTzJXblAxTGVtYkJsV2lURzZ1OFQweDVQZmp6UTNLIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008760),
('9wW8gV117WkZ3A0MOGZsGn8aUdOEQwUi8ud1A6iz', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJKMWZNMVQ0SmFqWXJFY25YVWlnZFU2eWh2VFU4TTNDakxCMFh0NmZaIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964974),
('9yjnOk8eEHsCRQsrTzEYk8gjQnsxuN2hnnFv0nf5', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJZeVVYV09XS1dPVlc2MXM2WmFOOW1kdWhtN2ZEZmNsVlhpblh6UUVWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008339),
('A0dV6lzrIHsHLZ3tGVktQgtBmQwu29DwLt52HVjy', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJIM0UwSlpkbUxrYnd6OEpla3o0enpLSGlCTnNjRDdSeE5mM2hacWE3IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968669),
('aaFuKZNVPFinlfAeybzu1q8DYEwQfmkDzD5O99x7', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJUS00wMVJ4RnozZmd6c2d3c2JYcWVLbXk4UEFEbFpJN0wzU3NRbEJsIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964282),
('aDm1Nf7ORGkir9dIrKK652iXjDxp7uuLptmFOjdc', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJKY0tWRU9sNHNEZGhYR3YzdTlQdGFuNEFXZ2owQlNIR0xxU1BCSTNoIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007708),
('adwPv6Kn5axmUWCDNHWe2vd4tFAbaeXzympdLaBC', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ4c1kzV1oyVnc0Q0s1RWRudVExeWp6ZTNyeEdMeXQwbjJnMzl5SEQ2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009614),
('aEnZJ14n9v0YQzMSRcJ21Y65qPvNPvbKTjIxX1AT', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJybHg3UE14cVRhYXBmWEdTYlVjc2NWS2VvVll5WXVVRklhejBWcFIwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965995),
('aHBE8gvwVW43crRApQ63L1rSy2xiDv4L4M8SiFIl', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJLUWRKOGhicGQyMlI3TEdXRmZ2RHhLZ2N1dTVnZEVLd0hOc2l3b2V3IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968639),
('aHQIII21cQJZBm43il4YCeOUHaLyQnJ4junYc0PG', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJOcmtHdUpkc0p4eVVpcGFPVm5IUkZGbnhsM3hEREdhYTFDZUlvSUFWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009343),
('aIVB33b3HvU03FRR0SvPQf7kvg2C7FbgGrIMA0Gv', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJkbVJycFhVbWNtSWdHekJRbkdtUnBQZ3JLYVdOeWhKbWRDTU1BcDQyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008159),
('aJ9wm87lUXbLSIh3CxcHAGeBw9AEeG9raKznOchP', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI4cFNFdDUzaTljMGJ0NDIzR3J0NGdNM3o4T3ZPTlVGRWl3R1M4azdSIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006747),
('AkdeP5EI80qYtvL6UyXDOuNpy7z5foV6dYKEOpN4', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJUVUZyaW93akpVdHRBUHJrU3R0YzBWaWJJUGlXOXFsWm5vRlNMdGw4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965004),
('AKZd2rr00tHCYRTfsK7x7GMLJkSayvJrGwtrPJVp', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJBbDJoM0ZmRVFyUERWb2hIQ1NxQ1BNZkFnR0prZ0liakVHYkZmb1JYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007828),
('aNllZM91z5KqZBQAA3ylFSoHQltgGZ58NTCHJkPq', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJkU2dYNmU3ME5wdjk3cTJpSm1mV3BpMEpPSjU4ejladWgwWWw2ZGp2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966265),
('APGPMgG18JodiEjEMW62rAJi9Nw7z3hgQJ3tZ6pm', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJjTHRlNEc4U0pybnViemtPWlFqUjQyQjE0QU9WVlhZbWZaeGtVeU1OIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963892),
('aYqXbuFn2tMItyhV8Nk06bwHb081zklTjqUDKF9z', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJDWllzTm1vblJaVUZDbVJiNmliRU9vZDRJd1gyTHdLaHRWNk9neW9BIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007378),
('B850jYvSvk6zG5vvSAXTY6JyehXzSac3jbcsOi2B', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJGNE9rZTNkRXFBSzVkNzBuTDlWQlZaYXFLZVVVaWY3b21MeWhnQU43IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963141),
('bBDSGIhOErIzjKKantrBUcL5b1WUlXH32qgSptpI', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ4d2NJMUE2V21aY0M5RFB0OFNJT014Mmdaa3VHcEpMaHR2dmx2RWR5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007047),
('BCapOmtF61DbHwvPFT4umXbFtfoRrpK6zbPbeY9c', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJyMlJxSm8xQjBCZnRxREdlWjJUQk9tMjNjQlNDeTE5amxaOXNRcVo1IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964102),
('bD1EB7mbw1luY6ZknU36JlB4dIuLvzYwO5N4vYYI', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJCWkxNMWNjZnFrdjZzSjBQUFNqR1U0V1doRGRTaVVXZHN3SjFnREtiIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006506),
('bHkcFL6aQEAOr0UzP7FcL31QDRPkuenvKgDkiX85', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJhdFMyclR4Tno4bDQ2OXNQUThPcEpJZ05GclRrUEVCU01ucVpJV2NEIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007528),
('bMFIg6KC1lVaj5nQj2vIjut0DGBZJe6VhxFjXh7m', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJPb3BzUloyYUxIeWpMZTNwQ2tkU0JkcGZ5d3Izd0RjSFdEbTRUbHZ1IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008910),
('bUdThnvcsbsb0SCwpp9ptJq9WuN0jmUWC61jX5gb', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ1cmk4TlRXVDE5empUMDkwUkJxTDlJNUVHWXI5SzF1Z0w1WWVzRGlQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964192),
('BYfTqk2ol8Uuh8YL2Qi2UbIsuEiXOlfhcQUWd5iM', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJvS0pIY1VIV3Z0Yms0NGxRaDluWUdLQWRNWm5iMFdXTFZWQTFWZU95IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007588),
('bzQwVwADezddPz0ErAifAx0loXCJM4kjI8v5S0op', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJlaGJnYTdKTmJpSWJ2VWlFclRselFRdXhuTEs2TW00UXVubXduekpxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963321),
('C4sY4FwcDRtWU7cHfMHrgZpYFxay6O09JWwhPslY', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJJTkJwekoyUERiVzdiQVdXYXhiNHM1VEp0Q1JXVDlNQnRrYTJYVlVYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965785),
('c9GrcmbKxqhevH2Whlh284GOGc9aTOflsrwHI7Fz', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ5clJuZGlYOTdZNmJGb2dPRVZaSkVBbW1ROWVkWmluTXIyeGdNYmJEIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964853),
('CBUEil1g8RLKtvb7rQxRlVPPtiJIJZuTxKxq1C9p', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJRdGR4elBweGhQN2xBV2RZT3ZQcWc3dEx4anl0VjJKVkJlTmpSZk9iIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963051),
('cjUwIgzYwkRJz2IutWxmphBkCFdIQCAJ8FAfjgtk', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJPTElOa3JIbE1pMVZYeEZSTmpBSFNWTWIzMEFkV21Hc3dHRUt1NzZLIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963832),
('cLumIXlXhFLNAWRZqVPa17lGlDGX2SPsnsEbENB8', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJrY0dtaTNzREVFZDV1QnpobjNoT1Q2TTdxeU9oQTJLVGkzUjlvT3VyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967077),
('cMyBJrMjNT3dVnp1iJz3GiZtm2WWJNwt0luvIWrx', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ3N1o1c2JnenFRZUliWTlhN2FNNnBjMXFmOE85T05kNXZudXJzanZ0IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963291),
('cNl4vptdCLBBiLAjKd5r6uhKxY68Z2ExjWDyL6TC', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI3NWxSOFVQS0pOcGZrSDRVTFk4OURURXM4eGsyVHMzeVFhSGhHVGw0IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968128),
('cTH7wm3IMqRq7OVRZqcMAXtcniIHTORCkH2oWXFW', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJqbVdpZ3FHSE81eWpEUzFaeWhPQ2pUZEN1Z3ZLYWNYYURWNlR0ZHpwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968038),
('cTJCDJIOzM8LNQPbX9ly34tMYiQLLYijYqwo1Ng3', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJRenFKNmdwWUQyalJQR29EemFIeWNya2FUVndQZDdVcEhEUThwVUJMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009524),
('CxSqEoHKIfbk3afWgknQzi1nsVa2MaU4aYIzzb3i', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJUYVc5ZWNUNDN2UVBhdzREelFtc05ZZ3V5ckREbDFKeXE0TjNobFgwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007558),
('cZfmUBxTU2ojellDeuGQiyvconnANP1KXVTqIi8t', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJJVUpsN001anFFeFBzWVNHWG1pZUtUQnF5Z0hlQXlMcjNnUlZIc0hQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967588),
('DgElqZKjPwWShCXYGAl82BfstYIElNMGDjNEqjIj', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ3NDAxTXFrYThFaUpsZ0kzMUZIRjlyN1RPY3ZScHZkRVhiaHRpMklpIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965154),
('dGZubbHAMcpIuj9TMd1ahUcMjFlUCoEcrXfO4t5z', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJnaldwOWd2WEFuMWVBSjhUcGk3ZDYxY0hzMUxkSlVDS0xyU2NEMHlmIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967948),
('DK750gq5l6LYGzcnh0iNileJOSwlA1IFzv2rA1dK', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ2Y1NoU3lxR2d4MTlHaDhlWWFrdFNFUkdvUFR6eEZFUkpjM3VPbXY1IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966596),
('dSbA9egKn5NtJw9Un6WK0swOpTChGUBDW1XGgkq7', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJIRHNudTRRRVhWU3hHVXgwSzd6SXlWemMyUTBiT1ZPMzlLa0xwcEcyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968579),
('dXmdn5YsYaVg9O0cUzOJ9K5LEDLHtudNKcAi6Ztt', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJxR0NQNXF5aENzbEl0S1lqSXp2YVlNeVp1YWlSUWdyd3N4bzBhZndEIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006716),
('e3f5wX1U8S3QxwGPVZYrWDpUVuG7DjLKgOwkGK1z', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiIzWXdHWXRyekRtWmJuVXBTcEswOVY3QU5LbWFhRjhjQVpaTEpwWUMwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964733),
('Eb0JFc6IwAmsPk0xon7oUSrW4yiVXDRhYmZPaSU1', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJSQ1NqRlg3ZnBld0U3c1BlM1NXcWpHRk1FTnZ6UzNKa2djVmJsM25KIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008640),
('EbgXMB3SBIASvJlshEe6YCuw7Qf6e6fS1SpDqAxX', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJKczJNWGFVWXhPR0dkc05wU2d5SGd1Qm1pV2FVWHZ4VVo2cWhtbGtCIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964823),
('EgGIGOMoqhtWbpJSR8wlW6p5DJJzCRZmP1omB2B1', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJUNkZIdkZmanFKSmJZWWpHSU1sb3RRZG1reklYWnU1VnZkNm5VaW5hIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967107),
('em28lIR5wtBkU7G0817xMKE9x4AIiCNXecN3Aoct', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJTbzIzRFVkcWdUY2hRWnFYcW1jMEtQNVFIOFpVS1ZjSGV0akdneGJ2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967257),
('ENFFSp4CskkKzifLybZnyYNQg3Lj82NJWPbdVVTV', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ5VDVuYTR2NHdEYXdhMzlSOE95TWE5cnB1V2hBbkhQaGx0cWNvbnFyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008069),
('EpvdKmlkKeMibVePJCWe3GO0qLhQMa0fETGLzhvY', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJhQndtaWg4UFZwTkZIeENld1Jjcmg1Rkh5bUhPMTZZQWVmNE4xNDEwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009073),
('ESh1IawcBjURqcjqhseGnvMxMaOZfMTuwdy22lHO', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJPV1R0R3BSWGhKVzZhUEJjN1RpNmZxdGJJNEJGRTczMFVRMFNSdkhtIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008399),
('F6C3w9GduySjJeDhpXxYSS9lxA8hI0x1icP3siQk', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJBOG51a1JvandjN0NTQ1ZBSVlhSG40T1FnNmFET0NtcW1PM1k2TnVVIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966776),
('F7FxD4vbRtNf71XfRwxRgyuXs6WdCOGdDk1Xtbbr', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJNSElmSGJPUjVmRU5tcUNjNXRMVTV3VlZnZVJ1UVVFT3RUaVppek5oIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963531),
('fdC82EufQRErLIhZGMtkRMILqXmV11W5eRUZeBiN', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJabXZ3VXlrMmQwZHpHejdPUjhyVU1kaURjZ09jcHF3TnozTmtZaHhzIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967648),
('FH2oVXywlhtPA2UUc1Of41UKvhWMCv0RKYhbq8j6', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJWVmFUOFVvaEozcDlRYUlIcUJoWUJnNGRsSGY2dm5vb0Q0YUxxdFlmIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968549),
('fJGo2akf75TPvCgfVRjmQssNo7uIb4FCscVNE1cv', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJCWG50NUZjV29JaWVTMGhGVGVVV3I0a0p0RHBSc0VYN3RCZEt4dXhIIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967017),
('FjxvOZSIicsvRbBzO36mScz4oYgfU79r9ZsPKlZn', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJScE5aQWxZNjduRVY5Qm9KYWpOZUdiWTNwTzI0RXVNbWsyNmU0aXFvIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006867),
('fLFi4dGgOXp4Ibvok0N6IouO9sAiNADAIRuQjR49', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJIZXFEbmxqOUtBZm11UnJJOG5uOWt2Rm1KOU5KSG54V1B6VFREZzFPIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006626),
('flndozT3nPyW6IJ2F3dzvT3MuMwrV6GcJTHMe1oP', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJxeUp1WFMwbllCT1RJZmZZVVR2ZTBsZHpsTFhxOXhjeG44QjZ5eVhSIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963351),
('FMiewOjgIOPOL8XsQMskRreGbQ7T5jLeBlDOWQfI', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJEWGUzYzNlanlURXh0cTdQVUJQSEZaOGtaUUVlNEJiTkFod2ZaeU1xIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964433),
('FMuNLg3yrsFtfPcXQOM4AFF7jDubXDYOJ850P00x', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI2VzJxd01zOHZzTllub1FUY2d0ejhSWlM3cUplekRucWZ5YUFUeDhpIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965064),
('fTStEKulzY3XKB9FMdLY16j2Fdnm83FpTo07ClAy', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJBUTJiSWFMVnN4N0pPd0hHaVlRYmJIejAwY1hvRExlOFBJeXJ5ZFBWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008039),
('FwgIcfeB3GSaq2eZw1klw8ZUDKuZz2drMzqrQjvk', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiIzSVVhY1c1ejUzSmxIYWt0d3dXUEd4RmJRT1Y3T2tFT1FlbzJQejJsIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006656),
('Fy3ZOOxpE0C0haVKuLQMDoDTsP6pFWW7rD8YXd2K', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ1ZGFRWUJ0ajdtUDRWejNxRHlxUWQwcXoxMHhJalZmM3Q2c1cwWmJMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964523),
('fYoIaaGrCKgPDiamE2OvP0Cjq8Guu4vqwJOCUvPH', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJyZGdtWE1Td2p0eUlzWHhtcWNFTFJjdFFUcmVkekJ0a3VWbFVhMmFwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967167),
('fz3TGgmTnKTDpUHba5gM0mDkz0KqKrzSyxhUaW58', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI0MUI3eXdaZmYwQ1VFNnk2OEc5NWs5Q0haZGtaMklhOE90VGxUSWNrIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967678),
('G5RvQ8URdsDtuDj50h1AgrtV6R8s9FvInqW260v9', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJNRU1EUzcwSU9VVXUyRlJmdUNWYnVvRjNmMzlrWndxSHBGc3FIMkwwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964643),
('g9HAZI4kc5ryqjgxT0AniBS3PAVHpSHMar3q7MOi', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJWOVlFUld0T2w1bmxhV1BQMzZMdzl3bm9HZHlmNzN2WW10NHlWVzgxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007348),
('GfGhavPu3X5gk1pIqGynywSvLlPSqUksPQrCbl8e', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJwM2szenFhcGx2SHJOYURBOUIzbGlGYU9FckdoWUZFOXJjTTRMM1l6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968219),
('gFOmMC1ghYkomJE3S6FIZYShLBNZ6j9ITrlGeqQj', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJCamNrNGRuYmJNbG9GY2pHMWVVVVowN0QyOVNTeDVTRWJWNnd1RDVYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963862),
('GnRGF2lXErnv8j9VY8k2o7WlUhtcyslXHsOGrcE4', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ2STFQb1R0aFlJbzd4UlBxTFMyaTBNVlhxTDBDWm1Wc0pleDlOS0g5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968068),
('gNZYc7b7GlB3z33uIjnVEe0CBqUAsR02D1DLJYru', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJTYlkzMGhWUDNRTWtQREphMjU1a0k2eE41a1VRcWVJM01WR0E5U0V2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967768),
('GOLLJrQCWvxJSvuXh4JdRFIsbDW7lnFgNXhdhkVS', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJDOG5WWDI5T1NHU1MzSFl4VDBtMkJCVzBST0lVbU5Tc0tLTlBzTmxxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963111),
('GzSv03mYHfCr3l6WiPpPrg1YMOD7iwSyDc2IjQST', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJHQ05qRXNFdjZ2aHQzSEpkd0Rob3owYzZxUHZMWjVoMXdzMUtwOVhVIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007948),
('h3yfV3LiUPF55oVEI6zhpt9hrbuxWJtRRcUskkzC', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJpOUZlQXF0aDR2WVJzaXVBcEg0R3Y2SzVYc0ZJU1RnTW9rbmxwcXZOIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966927),
('h5lG7bdQKR90ad4rSZaE6qV6MpbaTRNVaXjKfCNe', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI3bVJUYzlrRzRPR0pBOUo1Nk1YVHRjOUZqem1oYXl1NzFENjNEUlJWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008429),
('h5lPRAwe3iySPXtkWaeUBGm1Z1N56dtVWFfyXuqO', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJhaHM0NjZUbEpUZWFzZHlaN1Y5NmJhaFY1bnFPVVlIQkZPdHV4c2JyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007738),
('H6Q1zBw1883qTwA4MinwKt1eWRMmpErirhi4VhQi', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJoenFobklUUlA1R09ZQW1yZko2dkRiV25VUUVBNmsya29lR1B5c0dmIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006686),
('H7Yrgq6hDG6cWH2K6eYHmnTLmMjkf8L0RtJz5VO2', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJKdHMzYzRKU3oxYXpEZHBKRnlhSTJIcEZFWkZCaVJ5Z3gzaVA5aGlwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964162),
('HJf4NZ1oTvS7Po82dOfX6jmUPn1zX8qd8X832Vge', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI5Z2hYenpxRmtvMHEwaU1ZY0syT3pRcExodXI3d1NERkg2RUxtNGF1IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008790),
('HK8eZezbNGATYj1ED6tepPFcw3TAExT4nvL8klHc', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJHcGl5S1pzMjhxWkQ4WTFTemtOV1RVRmUwVEV0TmRnRGdGa01qRG84IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964072),
('hsTVZjshSrG3209cqMy3lfxaqDxMW8Nhae2SlgSV', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJvZldNQjZ0c05EZmo2cFgzNkpWYzVXUEdERWs0R3NYbUFnRWh0R1IxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966746),
('HVJU2i6GlxQTzsSp4ioT88GPLMIHnqfYLicVrAZJ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ6MGpRMjR0QWtZQTczYUlMbTBBYlRkaFo4SnhzZXlmWklXUXZncndkIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964673),
('i47xYBdnXqNdph06XkLfsYXYMuSsUT6PqH9M6XLP', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJwdno2Y1ZUYWlOT0o3d3dDajduN2luOWtaYXplOTNlMXNkSEJSNHNDIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965094),
('I89iy2qpJS9J2lr8zXRSlNUQoq2BoB4PAqsIpkMG', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJTUVE4cDFjSTlWSUFkVzJqcndGRGEwR1FobXl0RmliSkVsTTJCS050IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966386),
('ia3bAQqaABZEnNS3eNGI2q72GEI4bm7PmgHMEOtl', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJaOWJDbjl4M2V4aG9XemhoY3h6bjl2NnQzSjhzT216UUR6d01CRFhQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966235),
('IARLFJGUTOwTpvBTvdX3RxnqPmKxrk3vpFofrbei', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiIxZ1FLTTZWUkY2YTNVaEJHNUV5b1hETFFHM1dhYzAwUVZPZ3lHcGZCIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009373),
('icyqiE5nMH1c12Wix01H9VYeMRpD6l7dTmFS5mcs', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJkMDBsYTgzTEhBRHJ5bG1ZeFlLQ0l0V3lLd0phaXk3NFVPQjdCaE5CIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967708),
('IdiGk5NUtuTcXxb3YS4MzIye2hwrleqB39AJKLZy', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJaVlBMelg3N1hNSVZDRTNJMGx4bnFSSzY3OEI2bzZ5RElYWTBaNU5oIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964312),
('Ifj8zKD1WQq0qdHZoAv7E147Odw1r4XRK38WiqXa', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJRWTRLcHloSXFZdkJMWHNQbDZvUFF2SUVsRDcwaUpLSnFnSzgwR3liIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965905),
('iFjujFU9M3MS70XwkFZdAiCGoIfnX7IQlvds9uIN', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJFRFY3ckdOMnlOcnNweWFYeXVVMGRIdTNVTEZPWnl4WmFIQWxiQlJOIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009644),
('IGi7hGxzQtdf1fPeQIos1LMTRZMQoSiv1GSZnJDE', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI0SDFOMEduVURPYjhQUXVVZEwzZTZsYmdoaGx2QVVreDluT0hKQzJJIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967437),
('igqSENwnbg6gtA8xSQJQrk7Sc8Hd5qJJvAWqI3tw', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJLcnVFNjlzclNYMXoyVDJyaFV3Mk9la0Z4TUxyRkNscXprVEx5TVRWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007107),
('IIuUpXpk7s7dXz6ZMRwHULcj2SYMNOeggc2QMYYo', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJxVTRhYW1WVzE4ZUZaVEttc0dESGllcWZvWmxqQ2NmUXo2VmxidFBJIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009313),
('inLaxtkEU28pEjdylSQqAFLP7tierGO1c2XMGqMH', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJKcW05NllyaldlVWQ0VU83S05ya1hIeURhc2xoS05ZS1FNMG9rbEFQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967047),
('ipaplSSIzCJgqgCu7KU4nGBe5hRcbf2o29D2TNtn', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJpUEVYTUNvQmtRR1JmVTNlUk9XRjZqY0pGUENCZFVsYkNUM1paRDVwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968399),
('Iqstlw7J2Z10lhqRr0xp8WW1vRDpVebLbkkqh8Wf', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJVWUpSUEkxYXh6Q0pCSXY2ZFRsQjFTOU9IUUZ2SnZSRlRXUEhtWXRSIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966866),
('Irp9w9D3ztt3JJayCTEMxYgtY3hBe89iVCBgI30p', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJQUlNWQ29DTzBBSmY2MnlHbDRyUTlENVNMOTRUTE9IdmV2T3lRYzZMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007438),
('jDjVmJRifltmgnpP9Lb7aUxWexmBVvswBie3lKpU', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiIzaWdJY1pLYXk0Wlk0cHBscHl6Y0NYRVI1Q21DZkVrb2psRXh2MUtLIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965034),
('JFmx9bdoCGxUpltsJfc57YujQNad8ZfdrCvXMsXN', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJXd2ZUVDZaMG5GSkRuSlJVQVg1SnZWSm00SHhUVURaZmZXZUt2aDZaIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007408),
('jGhuBQBlEK9mvJkbeKn62Q5luDg6N5qrhp057AXX', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJHd3pZclZlM0xvemxPMDFJQ2ZHb1BMdHQzRW5EMGpYMkFhNVNGT2ZIIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007017),
('jILidiyvpr2JOzNnAHTc3zkqb4GNZTLlyFZxTEwx', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJOR2lzdGdxWjhTUVNEUU9talhCWlYzcVY5b3hrQWVNSTRzQ3JTdTV2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967828),
('Jo2Qz42l1DbVRzaz3CEA9dbSuRArqiicPojwG0cs', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJMTHJoVllnT3lwU3FaRXlsVzRuaE1LcFI1MktJRXFnQjdlR3VtajhYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008820),
('JUosUgBtWhAUeO13p5KeI7rlZsGyiVFZhYfFHAoc', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiIzNHpqR2cxc3F5elF5dXNEalEyVWQ5SFJRYTBMUlZ0NjMwb045WUdqIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963471),
('jWYcDsiMJbm9JhHKiIPqw6xHjulVuZVI5nknbplG', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJUcmRCSWZKbjdLZUd2SWdROE44OGRzdEtWenNZR3Z0aGNUQ3hMMlhRIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008850),
('JXR95snXfbSdp07zu89eCdy6OrH8ZrzSUuW25N4n', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ3QllDNlhySW5OckZ2bmhSR1RMSk5IYXBqWTNEOWkxUFppb0hSUVd0IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964402),
('jzCkoAiGFqBTLezIayJZgKGPhJbr9y82mu8r0p92', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJMMmRjVmRUZldKSG5adVJ2UVJKRWZZcTdZajRzUDhncTFqdllDaFE3IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964703),
('K1gPy28ZumZtkviQXWaBGW2A56qj6Dx4hbXl27CN', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ1QWdYVlFEcWE3RjE2VGhWT2d2Mm9Kc25Hb3JFUTRoeEVGeHRyeGVBIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007798),
('k4rMlY4vPZuEBfeh2XUJrcRgmXTXBs5CqemHEH6z', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJEckhJWDNpZktWdUxCbTgxbkVkdGtORGpYdlJYQW9sOUV4REtyQmlUIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008099),
('kaWZVYW7dZTqvKH0MTGJG64BNvIYJDrS65eNLStW', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJDckxLNFNpT1FzQ1JTd1A4dWd0eW9LRGprdWExd3VKZHRGNVNxZ0F6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966506),
('Kbztd2lo6DhnmasBkHl6rbTnGz3iY7F7uWHrymK2', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ4ZlM5SnJneUxxclZCTXVwT2tncTVtaUZ6NFo5T1lKTkRwV1JzMkpTIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968489),
('Kge49fyuB5RFY2r1iqFQLBwWPcWBRNeziCebyd6E', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJYejZTWWtzUUFQQkhzTEI0V2N4ek5NaUZpMWVEdHFqZkV6R0lBVWtVIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008519),
('KPfD0KrqJBU62FHAOGmcu28EAuBt3ka2Vp0nFP9U', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJSZ0JpTk1rWXEwZUJlTnk0ZEpJMUV4eHFpWVUwdlU4NUE2ZFU4UVJNIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967197),
('KuO6P68UsoRagT0uTOOnxjpoRh219hF3cfPikVIC', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJidUxMQzFTN3Z0Q0RvWGhONUZMWnB1allWQWtJTXhqMzI0VXdyU3B3IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965755),
('KzYWYwlkuW32D3jFcOQXNDNPHEXEbJB56ZyVHIEB', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJBRU9pVmk1eDVsTFRHQ0pJazVkRW1YVDZnQUdMdHBzRVc2V3RpYnpSIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965634),
('L2mnXkhSLhOCkecp8tbBrFz7R3vK6zUhNtKN94Iq', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI1dW96aFJ1UEZNTlZaYXNHQkdoQnpuYzVGd2pKTEZmRTJ3NTVkaVhOIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965454),
('la4pfsIRbEBPYFF5jri7Epn8DhGoO4wYPVi2O2St', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJpbjZZQ2VTNmZ5SnlDZ09TT3hMaHlkd1lYWmUyb1pDbFVzRVhCb0VKIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008610),
('lC2c1WvBNhhciDMr69BYu8rz9o7Vu52PgzdyBbLd', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJlWk56R1RDT0NxbllsaWdJeEpiaFJPZk15cFBDVllwa253VVpicE4zIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967558),
('LCDQRqzOyGGPMUYd9lznhbliUCzft2y5gqHZeTzk', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI4ZFBEMFNmRVFIZjdZRHhjUWtPV2czUnd1OUl0TEFvMWVhcVVjUmM3IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006536),
('LeJELM8Fixk06npoeNeXzvBSYsZbPa5h192iv1BC', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJaN0lGeWhzMGNtM1pjZHhUelM2dFZGQ0x0dFh3cTdQS2xJYWZVUnU3IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965875),
('lhWtsqCmNM9575iprCiVH1u6b02frgmSgCwWqsDJ', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiIyTFVuZmp0SWgzbkM3Q2JqaHpSUjhva0ZrRE41YkdsZk9MblFrNGRWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007137),
('LIVcjNgDiLpGlD5R8nWEQ31VVlWAlJtEbwGTNqQP', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJZVEJJdkNlSFdldFJydjBpbjdZakRMMmJma2s0MWVMWDZRaGNhank3IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965424),
('LKzIFE4ofPSkW9Y0ZYpWb3gbVJtktHRoMLowxH1Z', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI1UDNQV0RGRkE3Uk41ZUNMb2UxRzFmbk95eUFWVk5EV0Y4VWh3SVpEIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008489),
('lLNTvP0XegSdMZDmY6hE2BCc3f8y4fLnOnGW2WYu', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJpYmwyUzk4ZTBOcWtLb0pCQkNjSnhuTGZycGlHVTNZZHp0RmY2ZFJHIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963081),
('LmDNEq1Bt46nNvbvWSbJpz6oCh47XKI3DedyapkN', 2, '127.0.0.1', 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/154.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJBbmR6RWk4WTNhT2FjUjl1NUFJWW9VWjBTaUdTNjBsdGRPb0xmZ3Z1IiwiX2ZsYXNoIjp7Im9sZCI6W10sIm5ldyI6W119LCJsb2dpbl93ZWJfNTliYTM2YWRkYzJiMmY5NDAxNTgwZjAxNGM3ZjU4ZWE0ZTMwOTg5ZCI6MiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cL2xvY2FsaG9zdDo4MDAwXC8ud2VsbC1rbm93blwvYXBwc3BlY2lmaWNcL2NvbS5jaHJvbWUuZGV2dG9vbHMuanNvbiIsInJvdXRlIjpudWxsfX0=', 1796008764),
('lMMJdufo3uILBEbcijA8mhkdhZk54hg8CJwvYTqM', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJqOUdSbFFEOHMyckV3azRSNGpUdGFHdTNZZVV3eXlsaDhlSEZKVkFvIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963201);
INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('M0LsjrNnvO9ku7ICPNMrRmeXNYXHk8ZXS1D0EkWv', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJqdFQxdjhNekVDVzB1ejNVMUJFUjBod0MxbWkxQU9rRU1kcmpVNWgxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967467),
('maHmeKsF2ktjyr1jU6XOZviSSbDUZE7RkgLYVJ5g', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJkVmh2WXN3OWtLOXpLeE5UNW1meldVa0ozenlHUXhnT3Z1TXZFZnl4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966025),
('mBHYQ4uHhPdPFGWZhdoIWNFNXUhIN0NqzjYjWjto', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJaTG9JR3NOemJjVGUxelBZelhXcE5lMEhOcWJQUkc0b3FrcnhuZ3p1IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966175),
('mbm5Ye7fYBOg2cu6nByby8vckVvrOehs54XQcTB8', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI3eXlXTjZEUEdzbTlYOHl5UjVGRlFZMXd1WFJ1U1M5aXlaSkViV3p0IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009403),
('mBVKKs4J61b07gSvFtJRRFyq47YJ1xLpQPwQ0LgO', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiIwdnlGZ2RTYUVFaElBNzZkREI1cnF5VlpmRVVCbzhUaEl0bTV6OUtaIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967407),
('Mc5lacPbYWMmN9z70iCNItlHI1noFXPecFAfgtAE', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJBblFuNEJaNkYwZXNMT3JLZXA1N3Z5cWU3UzVNSWcyMUMxVklUSWlUIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009674),
('mFsNdt8fijP0dcjIPWHosAr9cbYk2chRG2QRXiBF', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJCVEZIcmFjbExkeXNpUjVUT0RkWUYzWlNBOEUwZ3hHcnpGQjM0elUxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966836),
('mmEIO5B2380mRfK1VhMBSRT2kUj1OKnIaw9Wq7qQ', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJTWUxMR3ZSbk9mV1BVS1d0MW1EdDNJY0J0M1BKZFRLV0ZzQXhQNlFYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006987),
('mmppOBJNkry6sfwFaWj83LEyp3YUsAy2DRBod4j7', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJQZWxjMlQ5U2ZyS1Bsd05FNzFyMFptaVBtS2I4WmhSNlNJVlNEenBMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966325),
('mTTO8vRpOl2alQnxGpB1lD6jozZFeDgMLBiZ9Mem', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJndWxXNk5FVlZoMnFGVU9PUDlqS2xpTDhyTWNkWmVEbGpuOWxzUjloIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966566),
('mVLFIUgoCFxiwy7fE1Rj3RTOjToTwh5aDF5sLqLc', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJOeDF0T0hwT21KaEdGcVhZSnEwVHZ2ZUZWTkNoOE82S2d0REZ2eG5BIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006566),
('nLQICZ3AgekZgInVdGs7RsJWHjjIaFI5agyvO249', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJBNlk5bGtyN2hHY3JidlhpOFFJR0FrZU1NejJYVWxrSWVPUnVvSjZtIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008459),
('NNO4uPZ01Dxkjr406OQSjVhIB76USl9jh9qcAMp2', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJZTFljUVJ5bTBaRThTTjJoTk85blFwZ3BTMlJBNEVqVDZyTlVEaWF5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007287),
('NOA5EQ0xa85G33YEuTtN1wsJgymuDjqoJf8O7Zpv', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJKYmEzcmlLT1ZYSzlsUWF2bEhUUHZWUGR6N2p3Z28zdTNvWHlHcFRxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965484),
('NrUIxksaR3IVpka278GLPcGql6V03S32M0FxXt1y', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJJbEF3UzhUOHBoeVZ3MFdhVVpwS0ZPbEVvd2x5MU1QaWppT0E0V1BvIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008549),
('NRYKyDuKwO20XpGZQZhgnbe1tnK6BM8BvBdhHMcV', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ6Rk5nellncWhOWVVqajFocVVBMERjb0VjdUM4VzFPVkxJZGh3UUx6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968279),
('nskbcYBoJEKcctRuN08z9VrIBu1gprS7mI3ZnCJn', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ5OUV3NnlmZE9uUVBWTjlWVjBXZFdiUmQ4N09pRFJCaktXU3lDNGJQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963712),
('O1Y2NcPrA0iH7K4SYYmbZzJPHPVn35lFgg5fr6Ds', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJUdmpiUHlSc1Yxbkk5dmRoeXQyaWx0YXRLMEdxaW1idzJPemJPdjJ5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009133),
('o2kqV4Sz4IupQRhK4wRvPXQiP8FzyNb80IO6rk65', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJaZ2FLZ1JKMVVkSkJUZnlwbHRldm9LSzNKYzI5Vm1jUHA4S0Z0cm01IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964463),
('O2RRViajE05EJVTiiZU8DfVXJINfy5y0wSrYV4w5', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ5RzNNTWltZUM5bDRGSVpSbHNBbmdwdHNNbWszMml4d0J2dGs2UTkyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963622),
('oa7DiNhL6D3odViSsoEE8ELCQQKBTDN3y7Fwvwg8', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJGbDZsR3lWbHVJeTNXZ2dtR2IxUzgzOVFHeFFOQzI0WkVwNHhaQlpWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007648),
('odLg1TkhWK6JwPrPZB8zH4XTYxwxJ4zvAtGdg3zK', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJOcUZ3cmh5eFV3bDBCNmJMQWhYdVFlWTcwM0NOSGoyQTZoY29uQWxkIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966145),
('OEd6XEsT8Sf4CeVYDMn3kb9HUqlwBDuyqRPz8JhV', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJpbzdCUEk2aXV1Q0VxNmJYaVVQejBlNFAwY0VsM2tnZzV0WDV6emtrIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008219),
('OGSAZmkoxjAP9q1REJxWuVe0lFQdBEDQTe7wvcUY', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJBT095QzE3c0ZhalUwdFdyQllIMkVhZjAyNmZuQXNjRlZ4ZGg1N2ZjIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006596),
('oGT2WpQa6NrOK1cT3dTC6XfYEGtQuTHVfGdU9dOH', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJxWXpwR3hNZW10SWxKeHlvdGN1QTc0SXNUTlJlbVl4SktXWWluTUl6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007618),
('oigQbbwW1M7R0rmZbokfGORA3o031IpjUsPDcczi', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJDU2hkM05DSHc0dHo2VkVCdUdnNm5jckhxQ253WTNnRWJiNE9IWEZmIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007888),
('oNnUiKcMJJMciEFRhdIRneKpDxUfHyCNoQC7VCfM', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJMeWZSNUNNSmRGaXRhSldmQUY0QzJYVGo1YzJEaklFRE5DRnZDVlZFIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007468),
('ouiNDbmRaUhAizERIWmX5ukhKgj8iy5LFPqMZNk0', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJibENlOVFjblFHeUdGZUFpNVhSekR5R0tYRlhBMm15RjJPSjlZZ1VVIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965935),
('OUROE184Avkd3uuOHRL4E4OhbRqD3FrTlJyvulZH', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI1dXdwS1NpNk9JZDFNV2xyQzJpMldzNjVaeHpzQzJCZU05ejR2dDNQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008249),
('oxVv478eLSmxeo0xqlQ6nLhq9ICGMBZZtxrxdC6G', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJUcXpjSXgyVVpoNmVYeDBwejZHMXRwd205dWo5ZzIxcTBpZHduSzdxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964372),
('PdrzWuwJVBlm7qX5dt9vc6A3Z0nmojo0ANlilGls', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJtcnZSU3B3ZzJXcTdSSkN3VDBQM2trdTV3TjNPbHY5Z0tvbHJINFp1IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966656),
('PgE1R0IVQPDlKPdgDWOPWYVPpa1OSyHwvyHwz5sT', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJUS1ZNMXoyeDJSQXI0R1hOZENWaHpONjBTcTVCNmNuNVliRzFiS255IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795962991),
('pgtHI2WFdoZ6qRxa8nUCeEPPCnHOOKaUEYDVIfc5', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJIRlZ0ZUZjSWNIZ1o5MzJ1YWhrVzcyZWswWFIxS3dudGlhOWtjY0VXIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963411),
('pjBcskLhidScbrrxSxqikmsAKOySqFpBX9CasuuZ', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJYQWo2Y0hKVVloRXBaVzl5OGd3V0c1bUdHNFpLanVnZVh0M0ZUbG9xIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009163),
('pKDcwvEnyV9cz58pYFClrsytteXbU5wv8HcteIMn', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJjeXZVcU1ubDRQU0EweUkzcUREcXI4OXFWZnAxTDlLZkhVWnlCTXMwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008730),
('PKyxp7ouAAEnN5yohfbyo4cW8w2z4zB9k2JmuJND', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI5VHZVVEk1QTl6dVdCRmp6ZUV2WW9aWW50UUUwTjFJYTBPazhPZjFMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006777),
('pNnQsCkhaLisl7oA0UgOesb7odcqwTKQQNekbyIG', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI4VjNScll4dU55T0JKQlY2bGxwSlBVdUEyRGZPRVlvOUpFNVZhOE1WIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006446),
('PNVOwN3BZT86cCR3UeC07hRv773zEpz7DycpXzIC', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJvTThaa0UwbFplVE1UbnZBUnAyRjdDMUZaVVJDZnN1MnYycjZ3dHJnIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963171),
('ppCox0hk7swVfK0bkFEkvkvZpaLQeT9SLQi7oyBk', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJNN3QyVHN2S2lWS3duaXM1bTZCZEtUWEROVlhFckNNNUxlUklYdklDIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009223),
('PStKeOGVlBQV4KniwunMl4rdzBID7lKbbfnXDgZu', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJCSDhNaWFuRE1qajIwZUVBUlpQcUw3SVhWODFlMU9YS0FUeWFxZ3dnIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008700),
('Q43F3iBG6M3ioBOSn3whDinqi9VFyQOQLTRbohPi', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJtdzJ6bjJSR05mVDZwNlZqZldKanJNaW9JV295NDVSd2RvYUtmQnhTIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963381),
('q4Hgtxkdk1nEVFYOVxwiw2fBajIDXeZipODXMnRy', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJyOGV4SlN5VWJnOEk1QXgwWkk1Q0hCRktoME9xM3hkOG1hdVpvbkJDIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008580),
('q8Cmbk0WxJX4XXzQOmk6BRYlzfABrt8KGz0OxT4z', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiIybVI4R054SHRlYk9UN1hISFM0YTM4TWZUNFV2d041bWNmamM1clNPIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008369),
('QeZzr5siBZbWqCiIIXi5wYkcyIUCDjb8Eg7pvuGD', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJzZEdmUUw4SmxndVpoNG1ESlBhamZPZUlkY1BqcEh2V2I5Wmw2WHlYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967618),
('QFL3br2FWu5jVFdYQBk5NqiKafcChgTRBaue73sb', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI3NmNEazYxd3JBY0ltM1pFY2l4T21pcUV1VnBWVTRpSG41UlJlcFZqIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966897),
('qgdbpk2OkWreK3AkwXyCQkUt7ZoBVbeQdG97XezI', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJoT1VwMDk1b2hWZzJyRG9SNnpJYVBlZ3dUSWNORjJXd01pMXhKQ1Z3IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965274),
('Qo5ztcxmxz56xonAa0KE9O2n7ij13E2hHcTJXoUO', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJIaVNaRVJHMjBMZnNmQjhHMzlnTTRZUFB1WjM4aFBmTEVsYk82TkJ1IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967227),
('r5A5ms7m9Z4NP7jIMtOwjZ8vnE4Q5Cf4u4TdpKff', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ2ME1qYkxvaUVkbnl3ekxyU2dkR0tXNUloYW5IY21mcU5BRmVsZTJ6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964222),
('r9PflW70CdbdahsRYNR9VEJoTw5WhHccV9dlBLNl', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJrR2dEdHRTcHRCalRkQ2tyM0pYQWhTblY4TGdKYW9iR2xtcGRveTV2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963952),
('rA0lvKPwjEizeSSwFvyq7jgMbBxuoaqZsHIG2cAY', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJIdDhLajFKMTJSWjNhSEFtVHdTcUxsc0M0c3h0RWRHYTdGblhZOXJPIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008970),
('RaqtgH8dsLw9wOflNPb7e8WW5LoQjNn7P0yGet4I', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJQeWsxdGFhekI3ZFhBdVVEejFBMnowVDRBZVJQYVFsY3o4aUxBeTNQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967137),
('RasAMWLkW33yI02GB76P4oMKEgGjsNy2AOfYlJvt', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJCbTB6SHlOZEVUejNkaHRWWEpGNE00Z2M5a3BzOWNqZWtVZXRsaDJQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966626),
('rEYGzVRtcLsJNGO5q245IKAvkluOqK4ya6IycAbF', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJNNFdwS1dCSXRIcjE2TmdDQ0RLUld1eUFhRWEzQWppWmJxWFc0OW5FIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965304),
('rg4QcNX36KReadotpNxyusPdHtBdEUv1CgKCbJDn', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJVQncwaWViQUxqYW40dGFGZWNMZjJGWm91ZWY0WWhjWnBJWFhhblBEIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966055),
('rgEkwUTy6pkS9vIwhpgj5EDnfVjbRBqvjRMgYHy8', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJZQkZrcTNUMGdCOXBOVlJlQnNyTzNJeEF5ZWlhODNJSjFPTkNtbHozIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966716),
('rHv00XicBqruoqSeJb1TqnDk9AEPwWW2tMlL0PHu', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ2QjE2NWJMQUNCTjdVZkRjNVpkSXk5YW81RWpQVG9CaThvMFFKdnVwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968249),
('RiFr7yXXccH35YXiBHuVkw0PJshHjjgZnqJ2pCRi', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJSUXZNTklCWnVUMFB1enZiYzNXQUM2aVIyQXJ6dW5zUEsyTjE3QlJUIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965965),
('rmpKZ28a2w5FoWViaTsGeuyzhiRJcebhihCPbaIX', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJsNjlKT0hoV0ZUeVNIbFAxUlpnUDNsTHl0QjZtVEl5cUxMd05EclRLIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963591),
('RStGF0EIsAAXKXyG1uhWz4nYizYmtAGbFLtV6efb', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI2SUtnYjRqVnNibTNrNjFWNnFSaXBvdWh6WERNMGV1bGtIT0VUcWhCIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009433),
('S1hL5gIPYguyHPyeDB0hO5CexlO8c2jhaonOYEgp', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJIVm1veTNCa295S1lsSTd6ZDdIdW5hNEFpbXh2eU9HOThiaGhoOWppIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963922),
('SBMAhT5rH1VfHCIQj97I4UXHJO4iDr1krFzecGdz', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ1Y1ppRkJCSGJYV25UTXI5ak1QTWVONmhlUUUwRU9XRjNMSDBQOEl6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963682),
('sJcwEWbdUx9WiROQtaBE3maqOmJSocrVVxxbmz7a', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJQbzdyeGhJUExVcllMNEgyTnpFS0VBaTlBZWhGcVIxVTk3OVJzVHdFIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965214),
('sK6wrKyNdUavWUykhQDrkXReq9wqaXR8bhRIzdo3', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJPWG9WQ0RFVlFSUzJqVWxubHN4OERNTmJQdEZKY2FEaEU1c2xmWmpZIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964583),
('SKRTA4TvNhJrnXpLhT5VzCc9ALvWNplSG19TnMJn', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJwREFmRTUxRzQ2VnpYb3RZTDB4SkJhVGsyQVFpcWk5bDhuMXlld3JlIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966536),
('SmVXZCL9Eke7Wc2wGT7sWAJ2BEfaT27xWJLPNjLp', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJvUFpaSnc2T1BVMEZhVE9jWnQ3MDk5MDFJNGxLTHNjQkI3ZlMxaDREIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966115),
('sN9sCaTQQrOMRLhe2giNEGW2bLERWa9K0nQxsllX', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ0ZGJkVzl4aVZTU21PWFdUbE5PdDE5cGxFcWFDUWxCM1dRZEVuSWZ6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967888),
('SQXaWjRlH3P4YDYwHMKqcmNrPEnxGtslPaLPRFts', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJHUWd2ZzNXWWZZd2NieWxPMm02SDhDSmFjaGh5WlkwaUZFRVF5ZGlSIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966806),
('SRDNDcuH2xuL8I5RGvQK7TqaVgfEGiz4n81x8lMb', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJhUWNDRVFGVlFaR3BWaFBzdXkxbWVFRXZIYmdobzg1WGlZRUNGRll4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964913),
('SsmvLTNh1GXLXtC9ksrToKEzF2taIJ53iNFIsd7i', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJjOVhhWDNXVmR3UGw4N1VlelJGODE4WmN2b003U01mNG5mZTdMSHNVIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009253),
('ST6mFeUBIb2j69eTP7oZwmnOvWTJb7lLEC33xiQ8', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJxb3hUU1piMWVKY3E5a0ZXSjg2UjFSMDNhUVdPTnRrZ2ZoRlRzemJoIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967347),
('syXh8Da7UlrhqTSwRqE5yeWgAKB12ArVfzLhH3zI', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJnSEZGa1JqZGFmeWFHYnM4MlpYYWpRVzdaYThMeDBjZ3FSYTh4cFROIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006807),
('sZ4YnomcJ94bL06swgBPxKyfH15Ihq1VzuILDyA5', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJwVDI0bHlGdzRTNVhkbXNPWHhFQ2sweHlCcjJiRE1CNlN2TUdRa3FCIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008008),
('t1yZpxZs9mAeU3TSxOc1aGH9k8TNvHzE5NTIyA8V', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJtWXJjUXRyeTZOZ2pwVmZ6Zk9FWGIweHhzdzBaRWtxRGdlem1nZ3J6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968459),
('t33ZhNuzftHgbBuzBtmK1keRVCghfseJYzJkANrl', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ4V01BMnhYMkRZN3RZN3pDOHk1V0Z5U3JOOEo1TW16UnhkMUduRVdiIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966957),
('T4bhjZXGQ6qSKWGWniLv0DHJd8CvQAe4aOwrkIbY', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJpMGdGV2NURUZGM1c0bXpzTEE5UnVtYzFjZjQ0NlRoUWNhM0FGejBaIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009000),
('t62gH7TB2j7oUZXDLag1AlYH8YBNZ23iOxyPGrud', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ4MUtlcHB5ZUVWeXo4ZTd6dDU1cUFXZWFTZnVjOWRCbXlZRVNITEJYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006927),
('T8VVCJSCjLb9EbEj2ALToo6ACxY5Us5N8fUQKO7Z', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJhcHFYS0pQMTFyR2lnbzB2Q05MR2VIYTY2dGlNdGVmWHYxUlhMQjdsIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963021),
('TfpaLPHdBAPbSm7NGdIlNWrntES0BfuAstReFEgi', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ1bVVSOXlKcFMzMXhkb09mVGhMdTRUc3NWYUgzZHd1YnNTWEFhZEpjIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008940),
('tgLxrTD0BPkbq1xO7Xfg1peXVmyRyOiS4UCVlz4v', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJtR0Y0dldIYmtzMWdURmhzamlQVWV3UEpzaFBkcE0wQTdqb3h6OVVzIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009030),
('tiAyTJCf3iuREhUKEZLY9AWuSixWLKul8qxzPJjL', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI1VjZjcGVsdElEYkpTbHBEMXlSaFlHQ1NGYm5tcDg1UmNqRGdTcW9RIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009734),
('TTLyYIk5RQ9q5FTCKMKFNVQR3O5Yh6mmfwbtu5Wa', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJpNE9MQnFsRExOT3djaWN0b0NrS0Z0eXh0TmtQT3R6QWFUbmNYaHdmIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967918),
('twyo5vnoOl8a1YRs3A2og2ggZD5hRxsuuvSgy85y', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJlRlc0ZWxTbEJhZmxRaFVxNjFFTEt2ektJQU5DQVRMd2R1ZEtwb3FkIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009704),
('tYEbkTkV5syxE8q0ml8aztXRgkIakYZZHmPDIrXv', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiIwYk4wSXlxTXdObDQ0OXMzT3o3c21HR0dxU0ZmR25RcFVFN21ReUM2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008309),
('u129tkYXBgTAMWAqAWe5gktY9Ri4ui1xhMfkbUQN', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJjazJzQ0tJYzc0UUNNbFUzS0tvRVZpblNydkRIeENzM2Y3V0paVE1BIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007918),
('u3UlF36AH4YBzPtetvqiXeh6PuFUKy6mLZBtvolJ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJlNG1TeVNhZHRtNFhwTERaU2YwaEhkNXlQRVU5enFkckZZR3lFbEVvIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966987),
('U5EyLG5TzehCKLcpWL2LJTZY7jrfqr04VyLoYKBt', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJjS1RROEdITXk1RWNvQTE2SUVvbTZRZ25Lc21wbnhYUU9xdnVGcFB4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964763),
('uH0sQ1HH7z1H46p67ky5b92DD6RzxsnPJ4GZaELx', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJyUGhPdFVsU1Zkb2lqU3FXRGVLT0hkRmhBVkhmTW9vMFpHZ0pGQUo5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007167),
('UKjVeibpy3z4uESrOkdmujNVNpjeaTj3qKizlB6z', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI3RHhtWTliWDlFWndmM21GM29keWNxVkQ4Nm1TZDVBUXU0SXhFZlNsIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007858),
('V7XdLvbtZSoFRYKFOQL14PFh9QBdG5yiuXpbMw0G', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJZS3dUUXRSTGhmV2pYa0h3VndBdHJRamFKUWdZTWhPMFI1dk5vaFV2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968519),
('VcqHq6OgJF97AMgmS8Gl0UCK53HyYAHbrNxeOQUQ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJFZHBOQ1BRcDAxZ1hOdGF0WnBDMjNTTmJkSUEzUVM5OGxpcTNoeDNuIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964493),
('vHJzcmkW9Q7TE2EF6vtHztbOQnHFTnok07xsNyeZ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJMVFdNWlN2emRWSXhnR0MyRUJoam1wbldJUFg1WXNKMGoxdUh4a1NtIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965574),
('VJE62zwQb4QEb3A5q5WrlYAoOOJuvmNO6lUsYGOp', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJRRk0wSWhnVFliREZiRnJNUUNBMm5UcEozaThqVWFEcmhKY1BnOE1QIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967317),
('vlo3tlftV6sggxTaRDpZLiVt94k0egtydqS7IfH8', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJWYzgxZlZwQWFlMDJ1N3VEOEd6Q1djU1laSUVPWU9URzB3aDJ6RVNYIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009283),
('VMVMrNfje9x6QAPQxTSbZ94YhPSk6mMAhiWyFZxD', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJCNjhRYlV0eVZvZ0YxazNNOUcybURtcE1jb1g1WFVHVkE2MVFsQm83IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965845),
('VPEpFZJgUge7TAasrGtBPpDMLBlB2cAGM5QUPgoP', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJVRTZJOUU4SDF3eU93ZkR5NlUwdm5oZVRTRVdnakNtcTBGQ0czN3U5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967978),
('vpKAfnOcsNxE4MZEXBlnW4zh5SKjxCDtFknAHaxr', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJLc1RkTWxoRTVVUG5NS25wcTBDN0xPUEE2YTNmY01meE12aEJWVUpPIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008670),
('Vpnd8pYHkmR0KVlOd7SHwEyOo7Gf7V0mwE06yfnZ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJIS29zdXdtUGdQZmhFSkZISFJGZE15bkIwYVNFU2FZVEg2VGY2RXVEIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965725),
('vQSTMXw1hL7Ko3QDAalawtLf5dhPdHoyErk6Bb63', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJrY1dkalJSZngwM0tiVFZWVWhNT1IwVXpKMFlTc1lTeHlTYU5jNVd6IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967858),
('vYzqLiVxAj9vv4SFNmFNU5eHgwXV8OrcF8xqpuU3', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJBQTVaRjlHREU0OXZ5a3plUTBEMHNMUzkzVlpNaDg5VHVacUNXZXlVIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963441),
('VZtesLWaVGpjRBWvLvpIMMsScqMtq3knywffrueR', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiIxcDVHc2NvVE0xeTJwZE15b0VpOTBoeTBtQWRnclEwUkJmY0dzYXNMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965184),
('w6VoQiQyzMp3EfPeOXE0pBE1Y9mOrOHGaYhgJbxK', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJFMDlJb0VnVkVmNGI0YkdNN3I4ZkpPUjRYRlBTRkN5VlE4NEp0UUI4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965124),
('W7f1LRtMHET36EzEf5seKjklw73XgSHaZsmND6gX', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJCZTFOYkdkcktuTGhzU25sYXowNVFubzFUcFhicVZqQ2RlVll3dHFMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007768),
('w9qJlenM6AwW5ulD25OoS8RgK0d8SdGy1SsxkSJt', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJLWlg4Zm9OQUhMRk1WZ3dHSXdHakZhRFBOMzBodWM1MWFFajVqUFdvIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966085),
('wATukt1KSq8WrVP7dIFrmifnkVHpSpo4KiCNwaKa', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJmeXQ3cjMwN0VDUmFuakJ3QTlmN1NTSklrU2drUEg3NGV0RjgyTm9uIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963742),
('Wdnft3ea6EV8Mdjkisz6L4RX47LnwRHE6ppCBZ92', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiI1ZjdkQlFTazFUaXhiN1ptVmtUaW05TllvSGE5ZnZqYUFwdUVXbHY0IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007678),
('wGpEp2CTjmzoXAXvWJfY9T4SICbGQQHqJVV7RhNF', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJRM3UwTWJrSTF2MTJCVzFjR29SdHpLejY3NHoxVWl1UWc0QldKb056IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966686),
('wJ9I1eWxbp8VKqgSA3bC0DtV8aCe1YOmMtFNmrDr', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJWWnVKNmlKZkM4djR0UG9JM2JsUmVudk5TTUV1V0REcnFMZXJzUlBQIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008189),
('wLGUc1zD0ykpBA9MehlLihXkQVSXn8CjYklgIGDJ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJiU2p1SVJra0tYZDBnWjh1MkJCVGxZOHBVUnV6eVdZclBFeUd0dXZpIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963982),
('wn8Ava2l2Wq2aFlXmuU41omqGauODl19cqvYOTqz', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJRVE5zZ096Ymlzd3NSc3N3V2NDZ1pvanVDZzV6SDdQSlFYSVFBTklHIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964012),
('wOisCJYej6j6nhM6pRPubNxv69d06qrobJjmcirQ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJHMGVCM0ZhVTlrcEkyalRma3lRdElmME1TUWdDRGdRUURpSk5kWmswIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965514),
('WotQT6BDMkNoI5vRcONDpj3U2LJb1W815gzWRf1h', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJyNDhyVDBMa3h3OVc4Y256bW5Zd0tjVzlrUVRGMDZuNXh0OGpBMkJuIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006957),
('wtedeuC42Ap37btYAVJbZGXCREAtQtI18TbGTWC9', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJWZXdZNDRDOEtBaVpGOU90dHZKRkFYZDBnVVFJQUIyamtYUXR3ZUVBIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963231),
('wWMtPxzlILFyE3T94wAimMn5TiwU6eRYw69Up0jl', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJDYXlvSEJFcnl4cHR1Wk1pODlQbVcxUFJkRmxvaHpaZTJyTXdRV3RTIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966416),
('X7Q5eBgbxtp6q1BQPdag5PSTLCzM1JYmrwgKsAOs', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJhYVEyV3hUUE10aDQxbjJQdE5Wa2Z1VU51dnB3U1Y0MlZnMUtWVHl5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006476),
('XI6f9SiDaKWuvaMtVHz9jI5fjVYs8SuenajzZUbS', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJybHBDOHFTS3h1Nm1jMDd4eG83V1BiaW51QjFxMHk3a0JORU9QZk93IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963501),
('XKq4XhnP0g6PvQMxeW3oYHlTGxugLRMUvx3GKazK', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ6V1BrZzN0dDEyOHFacExCelV0N01Cc3hDdW5EVTRaM0VXVGFDZ3FxIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965695),
('xLSKdPZ0aB7fnFuEUpUG3bH4yZ7G93QCypkBWn4A', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJEc1RUazNHNUxnaTd4U2JVMlNyeGNWME84S1NNaUUxR2FTbTMxdm94IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964553),
('XnAXyI9LdfHjlDj4E2hxlQu0NgvanPcIW3gpyUSl', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJNRzB5a0YyNVlxYnUwcGp5TFRENUxvRnAyaW44R09wVmlFUGdUWXdJIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008279),
('XounerMSueauHD2HUzpZdLFM8MoSSrhHAXSvMFhp', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJqTFdzT0NLVHV6amZCcnlEdlZkRkhhMVV2VXZ6RnFMemlpaHpXdTF4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968158),
('XuIDCN6lUfUEQxYf9BPUH4uuXTbIkoq2jZy9L052', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJSQ1JhUXFjc1E4YWZjQnpHbVJHTHA5RGh4V1dFS3U5cGFDSlIxZEgzIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796008129),
('XvRyWLGxfo6JiPnMd22QwTFK0fthPfRuh55fNFyj', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJqMEwwcVFtNnpDYkhZRk9jVFZyd0lXTkJrVHhkcEtVTDBJS1JkM0cyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009554),
('XWJyQW7c3fVHVcnHwlN7wHN1e5LpRbFBRvqot3mM', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJpQTdlWEpBQ2J1a3N3a2RoZWR5NHFTY0VQam11T3N0dTg0SktVNEpuIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964132),
('y9iopEKvDigoON8IGIHPs7ilbZUPAzK8LGxmqk8T', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJtU29venozNkZlOUdNaWRtbm5KTzF3bTY0UVRqTTJGRUtTWlh5ZkxIIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796006897),
('YCIDGtmBo9rDAuUkTePvQYXhIV6YELA1ds3NAlE5', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ1aG0xNmxPMkdrOFA0aVRLSUFIYjBvbHRqVFp4elM0aVRkQ1JXTXlLIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007257),
('yddzChF0MKN7R9MQuSOKX4UkePbhDvPAQd9yFJ5Y', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ3bGdVajhzQUtuNFZZb05mRVQ5dWs4NHZseG9IeGJMbktNQ2xhNng2IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965394),
('yfEaHKi5JiiAZJuMNLzUCsIwbgQm7fhfnBMoDhmQ', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJLZFg2UDB4WWw1V05sZlRuNDZWRDRkM1FtRTliOE1sTTgxQkszVGM4IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964944),
('YFg9ipIXC0S0VAymZoLWcwpKwpZj983uDwCfiC7B', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJGZ1pjeVhNa2JmQjlNNDBZZ3VRRGVlTjlTSlRQQ3BObmFCR2NDbjAyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968369),
('ywn6tyuMED4283alt7ETLNNn9lLphi2NFQhRBOgX', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI0TDR0M3puV0wxb2ZnbkJIS3RKN2JSa0pTUndrNGJuSTJ4aFlXbngyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965815),
('z1SRuTbzyfAyQ1vqRiChi6Ouwyppi4haB0CV3elR', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ5T0xlQmZ1QVpmT05aekVYdmdCd3lkY0dxeEprbUw5R24ycVNhTEJjIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795964793),
('z54SR428GyQwWNt4IOtdKhxVP6kU2EwEosh81Wkq', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJXWENXTVNoOVV4bVlnMWx2TFBVTzluS2MzdjJHVzNYcHhSbzN5VGNhIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965334),
('Z8G8CGAsK0jPu3J03PvzkPfDIgmWBc2FwTCYIObL', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJaWkJEbHFsbFMwVVg1Q3hUdXJtUjNtY1RROGVvN0daS1hUSUpOVE83IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966295),
('zD5cTiQGxGoxlG7TFoVEbP9s4gXqUM0DJUlAd6tp', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJLcm42QlhYb3RoMEhsYnQ4RFVEYmFuN1k2QXVxbmVXbUJIdncwTTh0IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968008),
('Zf3mQtZdXXOSaNIQKu8rFaDR5uYGvkREJ9UuiWd2', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJNSG51aGVsYk0za0JTdmNkcU9RY2tubjU1eTBzWEhpaXpwUGFuc0pkIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007978),
('ZFocsf1bGrRpBOcnNh5fx5mBRZjTG9knExDzJtBY', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJydTRLOUtCN01Bc1hzSVpWdG5iVVd2dHpMZmFHRkRWb2k1ZVBTOVBjIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795965244),
('zGRAs3yiZPGJGlLYehdyS7oAh6vS4SoxnaOO9UR8', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJXNjlvMEpIZWNubmZFNWRNZVZWaXBvMTJiWkFlSGpGUFpFMHZGTTJjIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007197),
('ZJILCE66AHN3ydiR3F2Lv8wszFtkcVxhe8akycHb', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJ3TzlGeHBkVk5FS1FlaElYbFM2alhKdFYxcDl4MlhwelVzZkJwazVyIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795967497),
('zKeyttYLJAzzhBhDfgOq8YCPXrYRAiiFYEoCNr58', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJLYjg3bUNiYkN6ZU9GV0t3MTZBT3E5TXN2ZW55UUc1UHlrRGU0QnNOIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796007077),
('zm2frABzIUBjOZd0RdRzeUJP55SS1QqsoquTAVQU', NULL, '127.0.0.1', 'opencode/latest/2.4.3/cli', 'eyJfdG9rZW4iOiJ4UjNXSTg0QTFWVlV1YlpCTDlUREdkdEYxN20ycGZlQTVnRTQ0d2dWIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1796009584),
('ZsWVYh9Nw2Jlda5GTqdaggMVKcM5Pr4xCJrGTvxa', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJBNWpQejRGRnp6UTdscEVXdjRTeFRlVGZ4N2REamxBNXBEQ3FXMEN5IiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795966356),
('ztWuDTCGkB79BeNfdkjr9xgUyysGnG285rDn0ExL', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiI5T1BEVm9QSVRlck1kdEJaVTRDYUtjVlZUd1BHZk1OVm5iNDZnZVBMIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795963772),
('zWTRkLq7eh7pMyaONHcTFme68R5mp24XpBd3LCW5', NULL, '127.0.0.1', 'opencode/latest/2.4.2/cli', 'eyJfdG9rZW4iOiJkV1Jhd3lBakoyRVVqWGFMYUtoOThjTktmbGdRMmNkM0FBSDZIUk5ZIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9oZWFsdGgiLCJyb3V0ZSI6bnVsbH0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfX0=', 1795968339);

-- --------------------------------------------------------

--
-- Table structure for table `settings`
--

CREATE TABLE `settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(255) NOT NULL,
  `value` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `students`
--

CREATE TABLE `students` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `points` int(11) NOT NULL DEFAULT 0,
  `read_progress` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `avatar` text DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `speak_progress` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `badges` varchar(255) DEFAULT NULL,
  `read_level` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `speak_level` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `section` varchar(255) DEFAULT NULL,
  `parent_email` varchar(255) DEFAULT NULL,
  `report_sent_at` timestamp NULL DEFAULT NULL,
  `status` enum('atRisk','support','onTrack','notStarted','in_progress') DEFAULT 'notStarted',
  `wordBlastAcc` decimal(5,2) NOT NULL DEFAULT 0.00,
  `storyQuestAcc` decimal(5,2) NOT NULL DEFAULT 0.00,
  `tutorial_completed_at` timestamp NULL DEFAULT NULL,
  `tutorial_skipped_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `students`
--

INSERT INTO `students` (`id`, `user_id`, `points`, `read_progress`, `avatar`, `gender`, `speak_progress`, `badges`, `read_level`, `speak_level`, `section`, `parent_email`, `report_sent_at`, `status`, `wordBlastAcc`, `storyQuestAcc`, `tutorial_completed_at`, `tutorial_skipped_at`, `created_at`, `updated_at`) VALUES
(1, 2, 135, 11, '/images/avatars/kyle/head.png', NULL, 11, NULL, 10, 10, 'BSIT 4TH YEAR', NULL, NULL, 'onTrack', 80.00, 90.00, '2026-11-29 14:44:23', NULL, '2026-11-29 14:43:22', '2026-11-30 03:19:24'),
(2, 3, 0, 0, NULL, NULL, 0, NULL, 0, 0, 'UNKNOWN', NULL, NULL, 'notStarted', 0.00, 0.00, NULL, NULL, '2026-11-29 14:43:23', '2026-11-29 14:43:23'),
(3, 4, 0, 0, NULL, NULL, 0, NULL, 0, 0, 'BS-Cullinarry', NULL, NULL, 'notStarted', 0.00, 0.00, NULL, NULL, '2026-11-29 14:43:23', '2026-11-29 14:43:23');

-- --------------------------------------------------------

--
-- Table structure for table `student_badges`
--

CREATE TABLE `student_badges` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `badge_id` bigint(20) UNSIGNED NOT NULL,
  `earned_at` timestamp NULL DEFAULT NULL,
  `progress` decimal(5,2) NOT NULL DEFAULT 0.00,
  `status` enum('earned','claimable','in_progress') NOT NULL DEFAULT 'in_progress',
  `unlocked_session_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `student_badges`
--

INSERT INTO `student_badges` (`id`, `user_id`, `badge_id`, `earned_at`, `progress`, `status`, `unlocked_session_id`, `created_at`, `updated_at`) VALUES
(1, 2, 17, '2026-11-29 14:43:37', 0.00, 'earned', NULL, '2026-11-29 14:43:37', '2026-11-29 14:43:37'),
(2, 2, 16, '2026-11-30 03:19:24', 0.00, 'earned', NULL, '2026-11-29 14:44:23', '2026-11-30 03:19:24'),
(3, 2, 1, '2026-11-29 14:45:03', 6.00, 'earned', 3, '2026-11-29 14:45:03', '2026-11-29 14:45:03'),
(4, 2, 8, '2026-11-29 14:45:39', 10.00, 'earned', 4, '2026-11-29 14:45:39', '2026-11-29 14:45:39'),
(5, 2, 9, '2026-11-29 14:45:39', 10.00, 'earned', 4, '2026-11-29 14:45:39', '2026-11-29 14:45:39'),
(6, 2, 10, '2026-11-29 14:45:39', 10.00, 'earned', 4, '2026-11-29 14:45:39', '2026-11-29 14:45:39'),
(7, 2, 14, '2026-11-29 14:45:39', 100.00, 'earned', 4, '2026-11-29 14:45:39', '2026-11-29 14:45:39'),
(8, 2, 15, '2026-11-29 14:45:39', 100.00, 'earned', 4, '2026-11-29 14:45:39', '2026-11-29 14:45:39'),
(9, 2, 11, '2026-11-29 14:46:05', 6.00, 'earned', 5, '2026-11-29 14:46:05', '2026-11-29 14:46:05'),
(10, 2, 12, '2026-11-29 14:46:05', 6.00, 'earned', 5, '2026-11-29 14:46:05', '2026-11-29 14:46:05'),
(11, 2, 2, '2026-11-29 14:53:21', 55.00, 'earned', 12, '2026-11-29 14:53:21', '2026-11-29 14:53:21'),
(12, 2, 4, '2026-11-29 14:58:58', 50.00, 'earned', 14, '2026-11-29 14:58:58', '2026-11-29 14:58:58'),
(13, 2, 3, '2026-11-29 15:25:24', 52.00, 'earned', 43, '2026-11-29 15:25:24', '2026-11-29 15:25:24'),
(14, 2, 7, '2026-11-29 15:49:27', 4.00, 'earned', 52, '2026-11-29 15:49:27', '2026-11-29 15:49:27'),
(15, 2, 13, '2026-11-29 16:01:27', 7.00, 'earned', 60, '2026-11-29 16:01:27', '2026-11-29 16:01:27');

-- --------------------------------------------------------

--
-- Table structure for table `student_paragraph_mastery`
--

CREATE TABLE `student_paragraph_mastery` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `paragraph_word_id` bigint(20) UNSIGNED NOT NULL,
  `status` enum('mastered','training') NOT NULL DEFAULT 'training',
  `failed_attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `student_paragraph_mastery`
--

INSERT INTO `student_paragraph_mastery` (`id`, `user_id`, `paragraph_word_id`, `status`, `failed_attempts`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 'mastered', 0, '2026-11-29 14:45:59', '2026-11-29 14:45:59'),
(2, 2, 2, 'mastered', 0, '2026-11-29 14:45:59', '2026-11-29 14:45:59'),
(3, 2, 3, 'mastered', 0, '2026-11-29 14:45:59', '2026-11-29 14:45:59'),
(4, 2, 4, 'mastered', 0, '2026-11-29 14:46:01', '2026-11-29 14:46:01'),
(5, 2, 5, 'mastered', 0, '2026-11-29 14:46:01', '2026-11-29 14:46:01'),
(6, 2, 6, 'mastered', 0, '2026-11-29 14:46:01', '2026-11-29 14:46:01'),
(7, 2, 7, 'mastered', 0, '2026-11-29 14:46:17', '2026-11-29 14:46:17'),
(8, 2, 8, 'mastered', 0, '2026-11-29 14:46:18', '2026-11-29 14:46:18'),
(9, 2, 9, 'mastered', 0, '2026-11-29 14:46:18', '2026-11-29 14:46:18'),
(10, 2, 10, 'mastered', 3, '2026-11-29 14:46:20', '2026-11-29 15:06:50'),
(11, 2, 11, 'mastered', 0, '2026-11-29 14:46:22', '2026-11-29 14:46:22'),
(12, 2, 12, 'mastered', 0, '2026-11-29 14:46:22', '2026-11-29 14:46:22'),
(13, 2, 13, 'mastered', 0, '2026-11-29 14:46:36', '2026-11-29 14:46:36'),
(14, 2, 14, 'mastered', 0, '2026-11-29 14:46:36', '2026-11-29 14:46:36'),
(15, 2, 15, 'mastered', 0, '2026-11-29 14:46:36', '2026-11-29 14:46:36'),
(16, 2, 16, 'mastered', 0, '2026-11-29 14:46:38', '2026-11-29 14:46:38'),
(17, 2, 17, 'mastered', 0, '2026-11-29 14:46:38', '2026-11-29 14:46:38'),
(18, 2, 18, 'mastered', 0, '2026-11-29 14:46:38', '2026-11-29 14:46:38'),
(19, 2, 19, 'mastered', 0, '2026-11-29 14:46:52', '2026-11-29 14:46:52'),
(20, 2, 20, 'mastered', 0, '2026-11-29 14:46:52', '2026-11-29 14:46:52'),
(21, 2, 21, 'mastered', 0, '2026-11-29 14:46:52', '2026-11-29 14:46:52'),
(22, 2, 22, 'mastered', 2, '2026-11-29 14:46:55', '2026-11-29 15:08:20'),
(23, 2, 23, 'mastered', 0, '2026-11-29 14:46:57', '2026-11-29 14:46:57'),
(24, 2, 24, 'mastered', 0, '2026-11-29 14:46:57', '2026-11-29 14:46:57'),
(25, 2, 25, 'mastered', 0, '2026-11-29 14:47:10', '2026-11-29 14:47:10'),
(26, 2, 26, 'mastered', 1, '2026-11-29 14:47:10', '2026-11-29 15:08:38'),
(27, 2, 27, 'mastered', 0, '2026-11-29 14:47:10', '2026-11-29 14:47:10'),
(28, 2, 28, 'mastered', 0, '2026-11-29 14:47:13', '2026-11-29 14:47:13'),
(29, 2, 29, 'mastered', 0, '2026-11-29 14:47:13', '2026-11-29 14:47:13'),
(30, 2, 30, 'mastered', 0, '2026-11-29 14:47:15', '2026-11-29 14:47:15'),
(31, 2, 31, 'training', 1, '2026-11-29 14:47:32', '2026-11-29 14:47:32'),
(32, 2, 32, 'mastered', 0, '2026-11-29 14:47:36', '2026-11-29 14:47:36'),
(33, 2, 33, 'mastered', 0, '2026-11-29 14:47:36', '2026-11-29 14:47:36'),
(34, 2, 34, 'mastered', 0, '2026-11-29 14:47:39', '2026-11-29 14:47:39'),
(35, 2, 35, 'training', 1, '2026-11-29 14:47:39', '2026-11-29 14:47:39'),
(36, 2, 36, 'training', 1, '2026-11-29 14:47:39', '2026-11-29 14:47:39'),
(37, 2, 37, 'mastered', 0, '2026-11-29 14:47:52', '2026-11-29 14:47:52'),
(38, 2, 38, 'mastered', 0, '2026-11-29 14:47:52', '2026-11-29 14:47:52'),
(39, 2, 39, 'mastered', 0, '2026-11-29 14:47:52', '2026-11-29 14:47:52'),
(40, 2, 40, 'mastered', 1, '2026-11-29 14:47:54', '2026-11-29 15:05:52'),
(41, 2, 41, 'mastered', 0, '2026-11-29 14:47:56', '2026-11-29 14:47:56'),
(42, 2, 42, 'mastered', 0, '2026-11-29 14:47:56', '2026-11-29 14:47:56'),
(43, 2, 43, 'mastered', 0, '2026-11-29 14:58:30', '2026-11-29 14:58:30'),
(44, 2, 44, 'mastered', 3, '2026-11-29 14:58:32', '2026-11-29 15:32:43'),
(45, 2, 45, 'mastered', 0, '2026-11-29 14:58:35', '2026-11-29 14:58:35'),
(46, 2, 46, 'mastered', 0, '2026-11-29 14:58:38', '2026-11-29 14:58:38'),
(47, 2, 47, 'mastered', 0, '2026-11-29 14:58:38', '2026-11-29 14:58:38'),
(48, 2, 48, 'mastered', 1, '2026-11-29 14:58:38', '2026-11-29 14:59:45'),
(49, 2, 49, 'mastered', 0, '2026-11-29 14:58:52', '2026-11-29 14:58:52'),
(50, 2, 50, 'mastered', 0, '2026-11-29 14:58:52', '2026-11-29 14:58:52'),
(51, 2, 51, 'mastered', 0, '2026-11-29 14:58:52', '2026-11-29 14:58:52'),
(52, 2, 52, 'mastered', 0, '2026-11-29 14:58:55', '2026-11-29 14:58:55'),
(53, 2, 53, 'mastered', 0, '2026-11-29 14:58:55', '2026-11-29 14:58:55'),
(54, 2, 54, 'mastered', 0, '2026-11-29 14:58:55', '2026-11-29 14:58:55'),
(55, 2, 55, 'mastered', 11, '2026-11-29 15:01:18', '2026-11-29 15:57:51'),
(56, 2, 56, 'mastered', 0, '2026-11-29 15:01:25', '2026-11-29 15:01:25'),
(57, 2, 57, 'mastered', 2, '2026-11-29 15:01:30', '2026-11-29 15:09:29'),
(58, 2, 58, 'mastered', 0, '2026-11-29 15:01:33', '2026-11-29 15:01:33'),
(59, 2, 59, 'mastered', 1, '2026-11-29 15:01:33', '2026-11-29 15:09:05'),
(60, 2, 60, 'mastered', 0, '2026-11-29 15:01:33', '2026-11-29 15:01:33'),
(61, 2, 61, 'mastered', 0, '2026-11-29 15:01:33', '2026-11-29 15:01:33');

-- --------------------------------------------------------

--
-- Table structure for table `student_paragraph_progress`
--

CREATE TABLE `student_paragraph_progress` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `paragraph_module_id` bigint(20) UNSIGNED NOT NULL,
  `status` varchar(255) NOT NULL DEFAULT 'not_started',
  `words_smashed` int(11) DEFAULT NULL,
  `accuracy` decimal(5,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `student_paragraph_progress`
--

INSERT INTO `student_paragraph_progress` (`id`, `user_id`, `paragraph_module_id`, `status`, `words_smashed`, `accuracy`, `created_at`, `updated_at`) VALUES
(1, 2, 11, 'completed', 0, 0.00, '2026-11-29 14:44:23', '2026-11-29 14:44:23'),
(2, 2, 1, 'completed', 6, 100.00, '2026-11-29 14:46:05', '2026-11-29 14:46:05'),
(3, 2, 2, 'completed', 6, 100.00, '2026-11-29 14:46:26', '2026-11-29 15:10:05'),
(4, 2, 3, 'completed', 6, 100.00, '2026-11-29 14:46:42', '2026-11-29 14:46:42'),
(5, 2, 4, 'completed', 6, 100.00, '2026-11-29 14:47:00', '2026-11-29 15:08:24'),
(6, 2, 5, 'completed', 5, 83.00, '2026-11-29 14:47:19', '2026-11-29 14:47:19'),
(7, 2, 6, 'completed', 3, 50.00, '2026-11-29 14:47:42', '2026-11-29 14:47:42'),
(8, 2, 7, 'completed', 5, 83.00, '2026-11-29 14:48:00', '2026-11-29 14:48:00'),
(9, 2, 8, 'completed', 5, 83.00, '2026-11-29 14:58:41', '2026-11-29 14:59:49'),
(10, 2, 9, 'completed', 6, 100.00, '2026-11-29 14:58:58', '2026-11-29 14:58:58'),
(11, 2, 10, 'completed', 7, 100.00, '2026-11-29 15:01:36', '2026-11-29 16:01:27');

-- --------------------------------------------------------

--
-- Table structure for table `student_word_mastery`
--

CREATE TABLE `student_word_mastery` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `word_id` bigint(20) UNSIGNED NOT NULL,
  `status` enum('mastered','training') NOT NULL DEFAULT 'training',
  `failed_attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `student_word_mastery`
--

INSERT INTO `student_word_mastery` (`id`, `user_id`, `word_id`, `status`, `failed_attempts`, `created_at`, `updated_at`) VALUES
(1, 2, 3, 'mastered', 0, '2026-11-29 14:44:33', '2026-11-29 14:44:33'),
(2, 2, 6, 'mastered', 1, '2026-11-29 14:44:35', '2026-11-29 14:45:19'),
(3, 2, 10, 'mastered', 0, '2026-11-29 14:44:38', '2026-11-29 14:44:38'),
(4, 2, 4, 'mastered', 0, '2026-11-29 14:44:40', '2026-11-29 14:44:40'),
(5, 2, 2, 'mastered', 1, '2026-11-29 14:44:42', '2026-11-29 14:45:29'),
(6, 2, 1, 'mastered', 0, '2026-11-29 14:44:45', '2026-11-29 14:44:45'),
(7, 2, 5, 'mastered', 1, '2026-11-29 14:44:50', '2026-11-29 14:45:26'),
(8, 2, 8, 'mastered', 0, '2026-11-29 14:44:53', '2026-11-29 14:44:53'),
(9, 2, 7, 'mastered', 1, '2026-11-29 14:44:58', '2026-11-29 14:45:32'),
(10, 2, 9, 'mastered', 1, '2026-11-29 14:45:02', '2026-11-29 14:45:03'),
(11, 2, 18, 'mastered', 0, '2026-11-29 14:52:56', '2026-11-29 14:52:56'),
(12, 2, 19, 'mastered', 0, '2026-11-29 14:52:59', '2026-11-29 14:52:59'),
(13, 2, 14, 'mastered', 0, '2026-11-29 14:53:01', '2026-11-29 14:53:01'),
(14, 2, 15, 'mastered', 0, '2026-11-29 14:53:04', '2026-11-29 14:53:04'),
(15, 2, 11, 'mastered', 0, '2026-11-29 14:53:07', '2026-11-29 14:53:07'),
(16, 2, 17, 'mastered', 0, '2026-11-29 14:53:10', '2026-11-29 14:53:10'),
(17, 2, 12, 'mastered', 0, '2026-11-29 14:53:13', '2026-11-29 14:53:13'),
(18, 2, 20, 'mastered', 0, '2026-11-29 14:53:15', '2026-11-29 14:53:15'),
(19, 2, 16, 'mastered', 0, '2026-11-29 14:53:18', '2026-11-29 14:53:18'),
(20, 2, 13, 'mastered', 0, '2026-11-29 14:53:21', '2026-11-29 14:53:21'),
(21, 2, 21, 'mastered', 3, '2026-11-29 15:16:05', '2026-11-29 15:26:02'),
(22, 2, 27, 'mastered', 0, '2026-11-29 15:16:21', '2026-11-29 15:16:21'),
(23, 2, 28, 'mastered', 0, '2026-11-29 15:16:24', '2026-11-29 15:16:24'),
(24, 2, 24, 'mastered', 2, '2026-11-29 15:16:26', '2026-11-29 15:26:05'),
(25, 2, 25, 'mastered', 2, '2026-11-29 15:16:36', '2026-11-29 15:25:55'),
(26, 2, 29, 'mastered', 3, '2026-11-29 15:16:38', '2026-11-29 15:26:54'),
(27, 2, 22, 'mastered', 3, '2026-11-29 15:16:41', '2026-11-29 15:26:26'),
(28, 2, 23, 'mastered', 0, '2026-11-29 15:17:17', '2026-11-29 15:17:17'),
(29, 2, 30, 'mastered', 0, '2026-11-29 15:17:19', '2026-11-29 15:17:19'),
(30, 2, 26, 'mastered', 0, '2026-11-29 15:17:30', '2026-11-29 15:17:30'),
(31, 2, 37, 'mastered', 1, '2026-11-29 15:17:47', '2026-11-29 15:18:27'),
(32, 2, 32, 'mastered', 0, '2026-11-29 15:17:50', '2026-11-29 15:17:50'),
(33, 2, 33, 'mastered', 0, '2026-11-29 15:17:52', '2026-11-29 15:17:52'),
(34, 2, 38, 'mastered', 0, '2026-11-29 15:17:54', '2026-11-29 15:17:54'),
(35, 2, 34, 'mastered', 0, '2026-11-29 15:17:57', '2026-11-29 15:17:57'),
(36, 2, 35, 'mastered', 0, '2026-11-29 15:17:59', '2026-11-29 15:17:59'),
(37, 2, 39, 'mastered', 0, '2026-11-29 15:18:02', '2026-11-29 15:18:02'),
(38, 2, 31, 'mastered', 0, '2026-11-29 15:18:04', '2026-11-29 15:18:04'),
(39, 2, 40, 'mastered', 0, '2026-11-29 15:18:06', '2026-11-29 15:18:06'),
(40, 2, 36, 'mastered', 0, '2026-11-29 15:18:08', '2026-11-29 15:18:08'),
(41, 2, 43, 'mastered', 0, '2026-11-29 15:20:45', '2026-11-29 15:20:45'),
(42, 2, 49, 'training', 1, '2026-11-29 15:20:51', '2026-11-29 15:20:51'),
(43, 2, 41, 'training', 1, '2026-11-29 15:20:56', '2026-11-29 15:20:56'),
(44, 2, 50, 'training', 1, '2026-11-29 15:20:58', '2026-11-29 15:20:58'),
(45, 2, 45, 'mastered', 0, '2026-11-29 15:21:04', '2026-11-29 15:21:04'),
(46, 2, 46, 'training', 1, '2026-11-29 15:21:10', '2026-11-29 15:21:10'),
(47, 2, 44, 'mastered', 0, '2026-11-29 15:21:13', '2026-11-29 15:21:13'),
(48, 2, 47, 'training', 1, '2026-11-29 15:21:19', '2026-11-29 15:21:19'),
(49, 2, 48, 'training', 1, '2026-11-29 15:21:24', '2026-11-29 15:21:24'),
(50, 2, 42, 'mastered', 0, '2026-11-29 15:21:27', '2026-11-29 15:21:27'),
(51, 2, 58, 'mastered', 1, '2026-11-29 15:21:39', '2026-11-29 15:45:09'),
(52, 2, 56, 'training', 2, '2026-11-29 15:21:45', '2026-11-29 15:45:06'),
(53, 2, 57, 'mastered', 1, '2026-11-29 15:21:51', '2026-11-29 15:45:02'),
(54, 2, 55, 'mastered', 0, '2026-11-29 15:21:55', '2026-11-29 15:21:55'),
(55, 2, 52, 'mastered', 0, '2026-11-29 15:21:57', '2026-11-29 15:21:57'),
(56, 2, 59, 'training', 2, '2026-11-29 15:22:01', '2026-11-29 15:44:52'),
(57, 2, 51, 'training', 2, '2026-11-29 15:22:07', '2026-11-29 15:44:46'),
(58, 2, 60, 'mastered', 1, '2026-11-29 15:22:12', '2026-11-29 15:45:14'),
(59, 2, 53, 'mastered', 0, '2026-11-29 15:22:15', '2026-11-29 15:22:15'),
(60, 2, 54, 'mastered', 0, '2026-11-29 15:22:18', '2026-11-29 15:22:18'),
(61, 2, 68, 'mastered', 1, '2026-11-29 15:22:34', '2026-11-29 15:24:32'),
(62, 2, 65, 'mastered', 2, '2026-11-29 15:22:40', '2026-11-29 15:46:20'),
(63, 2, 62, 'mastered', 1, '2026-11-29 15:22:45', '2026-11-29 15:24:23'),
(64, 2, 61, 'mastered', 3, '2026-11-29 15:22:51', '2026-11-30 02:57:48'),
(65, 2, 66, 'mastered', 1, '2026-11-29 15:22:57', '2026-11-29 15:24:03'),
(66, 2, 70, 'mastered', 4, '2026-11-29 15:23:03', '2026-11-30 02:58:52'),
(67, 2, 63, 'mastered', 3, '2026-11-29 15:23:09', '2026-11-30 02:57:44'),
(68, 2, 64, 'mastered', 1, '2026-11-29 15:23:14', '2026-11-29 15:24:27'),
(69, 2, 67, 'mastered', 2, '2026-11-29 15:23:20', '2026-11-29 15:46:43'),
(70, 2, 69, 'mastered', 1, '2026-11-29 15:23:26', '2026-11-29 15:24:30'),
(71, 2, 73, 'mastered', 0, '2026-11-29 15:24:51', '2026-11-29 15:24:51'),
(72, 2, 78, 'mastered', 0, '2026-11-29 15:24:53', '2026-11-29 15:24:53'),
(73, 2, 74, 'training', 1, '2026-11-29 15:24:59', '2026-11-29 15:24:59'),
(74, 2, 79, 'training', 1, '2026-11-29 15:25:05', '2026-11-29 15:25:05'),
(75, 2, 76, 'training', 1, '2026-11-29 15:25:10', '2026-11-29 15:25:10'),
(76, 2, 80, 'mastered', 0, '2026-11-29 15:25:13', '2026-11-29 15:25:13'),
(77, 2, 71, 'mastered', 0, '2026-11-29 15:25:16', '2026-11-29 15:25:16'),
(78, 2, 75, 'mastered', 0, '2026-11-29 15:25:18', '2026-11-29 15:25:18'),
(79, 2, 72, 'mastered', 0, '2026-11-29 15:25:20', '2026-11-29 15:25:20'),
(80, 2, 77, 'training', 1, '2026-11-29 15:25:23', '2026-11-29 15:25:23'),
(81, 2, 85, 'mastered', 1, '2026-11-29 16:01:40', '2026-11-30 02:41:07'),
(82, 2, 83, 'mastered', 1, '2026-11-29 16:01:45', '2026-11-30 02:41:03'),
(83, 2, 84, 'mastered', 0, '2026-11-29 16:01:50', '2026-11-29 16:01:50'),
(84, 2, 81, 'mastered', 1, '2026-11-29 16:01:55', '2026-11-29 16:01:56'),
(85, 2, 82, 'mastered', 1, '2026-11-29 16:01:58', '2026-11-30 02:41:10'),
(86, 2, 89, 'mastered', 1, '2026-11-29 16:02:04', '2026-11-30 02:41:01'),
(87, 2, 88, 'mastered', 0, '2026-11-29 16:02:06', '2026-11-29 16:02:06'),
(88, 2, 87, 'mastered', 0, '2026-11-29 16:02:09', '2026-11-29 16:02:09'),
(89, 2, 90, 'mastered', 1, '2026-11-29 16:02:13', '2026-11-30 02:41:05'),
(90, 2, 86, 'mastered', 1, '2026-11-29 16:02:18', '2026-11-29 16:02:19'),
(91, 2, 99, 'mastered', 4, '2026-11-29 16:02:41', '2026-11-29 16:08:28'),
(92, 2, 96, 'mastered', 2, '2026-11-29 16:02:44', '2026-11-29 16:04:30'),
(93, 2, 95, 'mastered', 0, '2026-11-29 16:02:46', '2026-11-29 16:02:46'),
(94, 2, 100, 'mastered', 4, '2026-11-29 16:02:51', '2026-11-29 16:08:41'),
(95, 2, 94, 'mastered', 2, '2026-11-29 16:02:56', '2026-11-29 16:04:34'),
(96, 2, 92, 'mastered', 4, '2026-11-29 16:02:59', '2026-11-29 16:06:16'),
(97, 2, 91, 'mastered', 1, '2026-11-29 16:03:05', '2026-11-29 16:03:43'),
(98, 2, 93, 'mastered', 1, '2026-11-29 16:03:10', '2026-11-29 16:03:37'),
(99, 2, 98, 'mastered', 4, '2026-11-29 16:03:13', '2026-11-29 16:08:43'),
(100, 2, 97, 'mastered', 0, '2026-11-29 16:03:16', '2026-11-29 16:03:16');

-- --------------------------------------------------------

--
-- Table structure for table `student_word_progress`
--

CREATE TABLE `student_word_progress` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `word_module_id` bigint(20) UNSIGNED NOT NULL,
  `status` varchar(255) NOT NULL DEFAULT 'locked',
  `words_smashed` int(11) NOT NULL DEFAULT 0,
  `accuracy` decimal(5,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `student_word_progress`
--

INSERT INTO `student_word_progress` (`id`, `user_id`, `word_module_id`, `status`, `words_smashed`, `accuracy`, `created_at`, `updated_at`) VALUES
(1, 2, 11, 'completed', 0, 0.00, '2026-11-29 14:44:02', '2026-11-29 14:44:02'),
(2, 2, 1, 'completed', 10, 100.00, '2026-11-29 14:45:03', '2026-11-29 14:45:39'),
(3, 2, 2, 'completed', 10, 100.00, '2026-11-29 14:53:21', '2026-11-29 14:53:21'),
(4, 2, 3, 'completed', 9, 90.00, '2026-11-29 15:17:30', '2026-11-29 15:27:33'),
(5, 2, 4, 'completed', 9, 90.00, '2026-11-29 15:18:09', '2026-11-29 15:18:09'),
(6, 2, 5, 'completed', 4, 40.00, '2026-11-29 15:21:28', '2026-11-29 15:21:28'),
(7, 2, 6, 'completed', 7, 70.00, '2026-11-29 15:22:18', '2026-11-29 15:45:20'),
(8, 2, 7, 'completed', 8, 80.00, '2026-11-29 15:23:27', '2026-11-30 02:59:01'),
(9, 2, 8, 'completed', 6, 60.00, '2026-11-29 15:25:24', '2026-11-29 15:25:24'),
(10, 2, 9, 'completed', 9, 90.00, '2026-11-29 16:02:19', '2026-11-30 02:41:31'),
(11, 2, 10, 'completed', 8, 80.00, '2026-11-29 16:03:17', '2026-11-30 03:19:24');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `student_id` varchar(255) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `username` varchar(255) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `pin` varchar(255) DEFAULT NULL,
  `role` enum('student','teacher') NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `student_id`, `name`, `email`, `username`, `password`, `pin`, `role`, `created_at`, `updated_at`) VALUES
(1, NULL, 'Admin Teacher', NULL, 'admin', '$2y$12$ZrrIocWvqX.VAVjyTGcYzOZLHsTNvfL01oXXaqCYDAozerCRa7Gjq', NULL, 'teacher', '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(2, '2301-00000', 'Dan Cedreck Monsalve', NULL, NULL, NULL, '$2y$12$.yANEWNhLddz9lsdtmYIlO.sSylN2qeD7TH5s8PbVxS4dJgiG43dW', 'student', '2026-11-29 14:43:22', '2026-11-29 14:43:22'),
(3, '2301-00001', 'Daniela Monsalve', NULL, NULL, NULL, '$2y$12$WYnvO3z6FshSSEiiUzhCXeMMIUp0IBi5LQo6YlHzNfhrn0j8zDaFW', 'student', '2026-11-29 14:43:23', '2026-11-29 14:43:23'),
(4, '2301-0050', 'Dante Monsalve', NULL, NULL, NULL, '$2y$12$i7jkP/fCUJ0AL2Zg3AjWNuhubCJlZzPnKi/gixfFnBeWPv6nTNspi', 'student', '2026-11-29 14:43:23', '2026-11-29 14:43:23');

-- --------------------------------------------------------

--
-- Table structure for table `words`
--

CREATE TABLE `words` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `word_module_id` bigint(20) UNSIGNED NOT NULL,
  `word` varchar(255) NOT NULL,
  `position` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `words`
--

INSERT INTO `words` (`id`, `word_module_id`, `word`, `position`, `created_at`, `updated_at`) VALUES
(1, 1, 'LION', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(2, 1, 'FROG', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(3, 1, 'FISH', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(4, 1, 'BIRD', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(5, 1, 'DUCK', 5, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(6, 1, 'GOAT', 6, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(7, 1, 'WOLF', 7, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(8, 1, 'DEER', 8, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(9, 1, 'CRAB', 9, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(10, 1, 'SHARK', 10, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(11, 2, 'KITTEN', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(12, 2, 'RABBIT', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(13, 2, 'BUNNY', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(14, 2, 'PONY', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(15, 2, 'PIGEON', 5, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(16, 2, 'TURTLE', 6, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(17, 2, 'HAMSTER', 7, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(18, 2, 'MONKEY', 8, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(19, 2, 'MOUSE', 9, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(20, 2, 'HEDGEHOG', 10, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(21, 3, 'MOON', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(22, 3, 'STORM', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(23, 3, 'RAIN', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(24, 3, 'SNOW', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(25, 3, 'WIND', 5, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(26, 3, 'CLOUD', 6, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(27, 3, 'FIRE', 7, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(28, 3, 'SUNSHINE', 8, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(29, 3, 'BREEZE', 9, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(30, 3, 'FROST', 10, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(31, 4, 'APPLE', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(32, 4, 'BANANA', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(33, 4, 'GRAPE', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(34, 4, 'MELON', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(35, 4, 'LEMON', 5, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(36, 4, 'PLUM', 6, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(37, 4, 'CORN', 7, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(38, 4, 'MILK', 8, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(39, 4, 'RICE', 9, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(40, 4, 'CAKE', 10, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(41, 5, 'CHEESE', 1, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(42, 5, 'MANGO', 2, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(43, 5, 'HONEY', 3, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(44, 5, 'WALNUT', 4, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(45, 5, 'RADISH', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(46, 5, 'MEAT', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(47, 5, 'SOUP', 7, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(48, 5, 'BISCUIT', 8, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(49, 5, 'SALT', 9, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(50, 5, 'SEED', 10, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(51, 6, 'DESK', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(52, 6, 'CHAIR', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(53, 6, 'TABLE', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(54, 6, 'DOOR', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(55, 6, 'WINDOW', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(56, 6, 'SHELF', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(57, 6, 'CHEST', 7, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(58, 6, 'PAPER', 8, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(59, 6, 'SHOE', 9, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(60, 6, 'SHIRT', 10, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(61, 7, 'JACKET', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(62, 7, 'PLATE', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(63, 7, 'SPOON', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(64, 7, 'FORK', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(65, 7, 'KNIFE', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(66, 7, 'BLANKET', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(67, 7, 'CRAYON', 7, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(68, 7, 'BACKPACK', 8, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(69, 7, 'HELMET', 9, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(70, 7, 'BOTTLE', 10, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(71, 8, 'BIKE', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(72, 8, 'SUITCASE', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(73, 8, 'TRAIN', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(74, 8, 'TRUCK', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(75, 8, 'TAXI', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(76, 8, 'TRACTOR', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(77, 8, 'WAGON', 7, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(78, 8, 'SCOOTER', 8, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(79, 8, 'LADDER', 9, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(80, 8, 'BASKET', 10, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(81, 9, 'STOP', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(82, 9, 'JUMP', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(83, 9, 'WALK', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(84, 9, 'STAND', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(85, 9, 'LOOK', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(86, 9, 'SING', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(87, 9, 'OPEN', 7, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(88, 9, 'CLOSE', 8, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(89, 9, 'PUSH', 9, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(90, 9, 'PULL', 10, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(91, 10, 'DROP', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(92, 10, 'PICK', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(93, 10, 'SWIM', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(94, 10, 'CLIMB', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(95, 10, 'TRACE', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(96, 10, 'TRAVEL', 6, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(97, 10, 'DASH', 7, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(98, 10, 'KNEEL', 8, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(99, 10, 'SKETCH', 9, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(100, 10, 'MARCH', 10, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(101, 11, 'start', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(102, 11, 'next', 2, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(103, 11, 'skip', 3, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(104, 11, 'play', 4, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(105, 11, 'help', 5, '2026-11-29 14:36:11', '2026-11-29 14:36:11');

-- --------------------------------------------------------

--
-- Table structure for table `word_modules`
--

CREATE TABLE `word_modules` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `level` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `is_tutorial` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `word_modules`
--

INSERT INTO `word_modules` (`id`, `level`, `title`, `is_tutorial`, `created_at`, `updated_at`) VALUES
(1, 1, 'Creature Calls', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(2, 2, 'Pet Pals', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(3, 3, 'Sky Watch', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(4, 4, 'Orchard Basket', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(5, 5, 'Farm and Table', 0, '2026-11-29 14:36:10', '2026-11-29 14:36:10'),
(6, 6, 'Around the House', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(7, 7, 'Kitchen Counter', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(8, 8, 'Let\'s Go', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(9, 9, 'Action Time', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(10, 10, 'Let\'s Move', 0, '2026-11-29 14:36:11', '2026-11-29 14:36:11'),
(11, 0, 'Tutorial', 1, '2026-11-29 14:36:11', '2026-11-29 14:36:11');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `badges`
--
ALTER TABLE `badges`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `badges_slug_unique` (`slug`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indexes for table `game_sessions`
--
ALTER TABLE `game_sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `game_sessions_user_deadline_index` (`user_id`,`is_deadline_hit`),
  ADD KEY `game_sessions_user_module_index` (`user_id`,`module_id`,`module_type`),
  ADD KEY `gs_user_mod_type_deadline_idx` (`user_id`,`module_id`,`module_type`,`is_deadline_hit`),
  ADD KEY `gs_user_deadline_type_idx` (`user_id`,`is_deadline_hit`,`module_type`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `paragraph_modules`
--
ALTER TABLE `paragraph_modules`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `paragraph_modules_level_unique` (`level`);

--
-- Indexes for table `paragraph_words`
--
ALTER TABLE `paragraph_words`
  ADD PRIMARY KEY (`id`),
  ADD KEY `paragraph_words_paragraph_module_id_foreign` (`paragraph_module_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `settings_key_unique` (`key`);

--
-- Indexes for table `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`id`),
  ADD KEY `students_user_id_foreign` (`user_id`),
  ADD KEY `students_status_section_index` (`status`,`section`),
  ADD KEY `students_points_index` (`points`);

--
-- Indexes for table `student_badges`
--
ALTER TABLE `student_badges`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `student_badges_user_id_badge_id_unique` (`user_id`,`badge_id`),
  ADD KEY `student_badges_badge_id_foreign` (`badge_id`),
  ADD KEY `student_badges_user_badge_index` (`user_id`,`badge_id`);

--
-- Indexes for table `student_paragraph_mastery`
--
ALTER TABLE `student_paragraph_mastery`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `student_paragraph_mastery_user_id_paragraph_word_id_unique` (`user_id`,`paragraph_word_id`),
  ADD KEY `student_paragraph_mastery_paragraph_word_id_foreign` (`paragraph_word_id`);

--
-- Indexes for table `student_paragraph_progress`
--
ALTER TABLE `student_paragraph_progress`
  ADD PRIMARY KEY (`id`),
  ADD KEY `student_paragraph_progress_paragraph_module_id_foreign` (`paragraph_module_id`),
  ADD KEY `spp_user_module_index` (`user_id`,`paragraph_module_id`);

--
-- Indexes for table `student_word_mastery`
--
ALTER TABLE `student_word_mastery`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `student_word_mastery_user_id_word_id_unique` (`user_id`,`word_id`),
  ADD KEY `student_word_mastery_word_id_foreign` (`word_id`);

--
-- Indexes for table `student_word_progress`
--
ALTER TABLE `student_word_progress`
  ADD PRIMARY KEY (`id`),
  ADD KEY `student_word_progress_word_module_id_foreign` (`word_module_id`),
  ADD KEY `swp_user_module_index` (`user_id`,`word_module_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_student_id_unique` (`student_id`);

--
-- Indexes for table `words`
--
ALTER TABLE `words`
  ADD PRIMARY KEY (`id`),
  ADD KEY `words_word_module_id_foreign` (`word_module_id`);

--
-- Indexes for table `word_modules`
--
ALTER TABLE `word_modules`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `word_modules_level_unique` (`level`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `badges`
--
ALTER TABLE `badges`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `game_sessions`
--
ALTER TABLE `game_sessions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=84;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;

--
-- AUTO_INCREMENT for table `paragraph_modules`
--
ALTER TABLE `paragraph_modules`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `paragraph_words`
--
ALTER TABLE `paragraph_words`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=69;

--
-- AUTO_INCREMENT for table `settings`
--
ALTER TABLE `settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `students`
--
ALTER TABLE `students`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `student_badges`
--
ALTER TABLE `student_badges`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `student_paragraph_mastery`
--
ALTER TABLE `student_paragraph_mastery`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=62;

--
-- AUTO_INCREMENT for table `student_paragraph_progress`
--
ALTER TABLE `student_paragraph_progress`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `student_word_mastery`
--
ALTER TABLE `student_word_mastery`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=101;

--
-- AUTO_INCREMENT for table `student_word_progress`
--
ALTER TABLE `student_word_progress`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `words`
--
ALTER TABLE `words`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=106;

--
-- AUTO_INCREMENT for table `word_modules`
--
ALTER TABLE `word_modules`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `game_sessions`
--
ALTER TABLE `game_sessions`
  ADD CONSTRAINT `game_sessions_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `paragraph_words`
--
ALTER TABLE `paragraph_words`
  ADD CONSTRAINT `paragraph_words_paragraph_module_id_foreign` FOREIGN KEY (`paragraph_module_id`) REFERENCES `paragraph_modules` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `students`
--
ALTER TABLE `students`
  ADD CONSTRAINT `students_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `student_badges`
--
ALTER TABLE `student_badges`
  ADD CONSTRAINT `student_badges_badge_id_foreign` FOREIGN KEY (`badge_id`) REFERENCES `badges` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_badges_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `student_paragraph_mastery`
--
ALTER TABLE `student_paragraph_mastery`
  ADD CONSTRAINT `student_paragraph_mastery_paragraph_word_id_foreign` FOREIGN KEY (`paragraph_word_id`) REFERENCES `paragraph_words` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_paragraph_mastery_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `student_paragraph_progress`
--
ALTER TABLE `student_paragraph_progress`
  ADD CONSTRAINT `student_paragraph_progress_paragraph_module_id_foreign` FOREIGN KEY (`paragraph_module_id`) REFERENCES `paragraph_modules` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_paragraph_progress_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `student_word_mastery`
--
ALTER TABLE `student_word_mastery`
  ADD CONSTRAINT `student_word_mastery_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_word_mastery_word_id_foreign` FOREIGN KEY (`word_id`) REFERENCES `words` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `student_word_progress`
--
ALTER TABLE `student_word_progress`
  ADD CONSTRAINT `student_word_progress_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_word_progress_word_module_id_foreign` FOREIGN KEY (`word_module_id`) REFERENCES `word_modules` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `words`
--
ALTER TABLE `words`
  ADD CONSTRAINT `words_word_module_id_foreign` FOREIGN KEY (`word_module_id`) REFERENCES `word_modules` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
