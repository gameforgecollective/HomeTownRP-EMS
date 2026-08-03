CREATE TABLE IF NOT EXISTS `hometown_medical_profiles` (
  `citizenid` varchar(64) NOT NULL,
  `allergies` longtext DEFAULT NULL,
  `conditions` longtext DEFAULT NULL,
  `prescriptions` longtext DEFAULT NULL,
  `alerts` longtext DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hometown_ems_certifications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `citizenid` varchar(64) NOT NULL,
  `certification` varchar(40) NOT NULL,
  `status` enum('active','suspended','revoked','expired') NOT NULL DEFAULT 'active',
  `approved_by` varchar(64) DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`), UNIQUE KEY `uq_hometown_cert` (`citizenid`,`certification`),
  KEY `idx_hometown_cert_status` (`status`,`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hometown_ems_shifts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `citizenid` varchar(64) NOT NULL,
  `role` varchar(40) NOT NULL,
  `assignment` enum('field','hospital','command') NOT NULL,
  `callsign` varchar(20) NOT NULL,
  `started_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `ended_at` timestamp NULL DEFAULT NULL,
  `calls_completed` int unsigned NOT NULL DEFAULT 0,
  `patients_transported` int unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`), KEY `idx_hometown_shift_active` (`citizenid`,`ended_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hometown_medical_encounters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `patient_citizenid` varchar(64) DEFAULT NULL,
  `patient_name` varchar(120) NOT NULL,
  `provider_citizenid` varchar(64) DEFAULT NULL,
  `provider_name` varchar(120) NOT NULL,
  `source_type` enum('player','npc') NOT NULL,
  `incident_type` varchar(50) NOT NULL,
  `summary` text NOT NULL,
  `vitals` longtext DEFAULT NULL,
  `treatments` longtext DEFAULT NULL,
  `outcome` varchar(40) NOT NULL,
  `ai_service` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`), KEY `idx_hometown_patient_history` (`patient_citizenid`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `hometown_medical_audit` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `actor_citizenid` varchar(64) DEFAULT NULL,
  `patient_citizenid` varchar(64) DEFAULT NULL,
  `action` varchar(60) NOT NULL,
  `details` varchar(500) NOT NULL DEFAULT '',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`), KEY `idx_hometown_audit_patient` (`patient_citizenid`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
