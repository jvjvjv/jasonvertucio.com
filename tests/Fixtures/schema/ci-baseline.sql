/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
DROP TABLE IF EXISTS `ai_conversation_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_conversation_messages` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_conversation_id` bigint unsigned NOT NULL,
  `user_id` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `agent` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `content` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `reasoning_content` longtext COLLATE utf8mb4_unicode_ci,
  `blocks` json DEFAULT NULL,
  `attachments` json DEFAULT NULL,
  `tool_calls` json DEFAULT NULL,
  `tool_results` json DEFAULT NULL,
  `usage` json DEFAULT NULL,
  `metadata` json DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ai_conversation_messages_ai_conversation_id_foreign` (`ai_conversation_id`),
  CONSTRAINT `ai_conversation_messages_ai_conversation_id_foreign` FOREIGN KEY (`ai_conversation_id`) REFERENCES `ai_conversations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_conversations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_conversations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `public_id` varchar(26) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ai_system_id` bigint unsigned NOT NULL,
  `ai_persona_id` bigint unsigned DEFAULT NULL,
  `ai_operator_id` bigint unsigned DEFAULT NULL,
  `feature` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `visitor_name` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `visitor_email` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `context` json DEFAULT NULL,
  `usage_input_tokens` int unsigned DEFAULT NULL,
  `usage_output_tokens` int unsigned DEFAULT NULL,
  `usage_total_tokens` int unsigned DEFAULT NULL,
  `usage_cost_usd` decimal(12,6) DEFAULT NULL,
  `usage_synced_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `chat_hash` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ai_conversations_public_id_unique` (`public_id`),
  UNIQUE KEY `ai_conversations_chat_hash_unique` (`chat_hash`),
  KEY `ai_conversations_ai_system_id_foreign` (`ai_system_id`),
  KEY `ai_conversations_user_id_foreign` (`user_id`),
  KEY `ai_conversations_usage_synced_at_index` (`usage_synced_at`),
  KEY `ai_conversations_uuid_index` (`uuid`),
  KEY `ai_conversations_ai_persona_id_foreign` (`ai_persona_id`),
  KEY `ai_conversations_ai_operator_id_foreign` (`ai_operator_id`),
  CONSTRAINT `ai_conversations_ai_operator_id_foreign` FOREIGN KEY (`ai_operator_id`) REFERENCES `ai_operators` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ai_conversations_ai_persona_id_foreign` FOREIGN KEY (`ai_persona_id`) REFERENCES `ai_personas` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ai_conversations_ai_system_id_foreign` FOREIGN KEY (`ai_system_id`) REFERENCES `ai_systems` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ai_conversations_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_feature_memories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_feature_memories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `feature` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `confidence` tinyint unsigned NOT NULL DEFAULT '50',
  `source_conversation_id` bigint unsigned DEFAULT NULL,
  `user_id` varchar(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `visitor_email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `last_reinforced_at` timestamp NULL DEFAULT NULL,
  `times_reinforced` int unsigned NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `metadata` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ai_feature_memories_source_conversation_id_foreign` (`source_conversation_id`),
  KEY `ai_feature_memories_feature_is_active_category_index` (`feature`,`is_active`,`category`),
  KEY `ai_feature_memories_feature_user_id_is_active_index` (`feature`,`user_id`,`is_active`),
  KEY `ai_feature_memories_feature_visitor_email_is_active_index` (`feature`,`visitor_email`,`is_active`),
  CONSTRAINT `ai_feature_memories_source_conversation_id_foreign` FOREIGN KEY (`source_conversation_id`) REFERENCES `ai_conversations` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_interaction_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_interaction_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_system_id` bigint unsigned NOT NULL,
  `ai_conversation_id` bigint unsigned DEFAULT NULL,
  `ai_persona_id` bigint unsigned DEFAULT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `feature` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `input_tokens` int DEFAULT NULL,
  `output_tokens` int DEFAULT NULL,
  `model` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `input_token_price_snapshot` decimal(12,8) DEFAULT NULL,
  `output_token_price_snapshot` decimal(12,8) DEFAULT NULL,
  `provider_metadata` json DEFAULT NULL,
  `duration_ms` int DEFAULT NULL,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `error_message` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ai_interaction_logs_ai_system_id_foreign` (`ai_system_id`),
  KEY `ai_interaction_logs_ai_conversation_id_foreign` (`ai_conversation_id`),
  KEY `ai_interaction_logs_user_id_foreign` (`user_id`),
  KEY `ai_interaction_logs_ai_persona_id_foreign` (`ai_persona_id`),
  CONSTRAINT `ai_interaction_logs_ai_conversation_id_foreign` FOREIGN KEY (`ai_conversation_id`) REFERENCES `ai_conversations` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ai_interaction_logs_ai_persona_id_foreign` FOREIGN KEY (`ai_persona_id`) REFERENCES `ai_personas` (`id`) ON DELETE SET NULL,
  CONSTRAINT `ai_interaction_logs_ai_system_id_foreign` FOREIGN KEY (`ai_system_id`) REFERENCES `ai_systems` (`id`) ON DELETE CASCADE,
  CONSTRAINT `ai_interaction_logs_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_llm_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_llm_messages` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_conversation_id` bigint unsigned NOT NULL,
  `direction` enum('request','response') COLLATE utf8mb4_unicode_ci NOT NULL,
  `turn_number` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `request_data` json DEFAULT NULL,
  `response_data` json DEFAULT NULL,
  `raw_response` longtext COLLATE utf8mb4_unicode_ci,
  `duration_ms` int unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ai_llm_messages_ai_conversation_id_turn_number_index` (`ai_conversation_id`,`turn_number`),
  CONSTRAINT `ai_llm_messages_ai_conversation_id_foreign` FOREIGN KEY (`ai_conversation_id`) REFERENCES `ai_conversations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_mcp_server_tools`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_mcp_server_tools` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_mcp_server_id` bigint unsigned NOT NULL,
  `remote_name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `exposed_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `input_schema` json DEFAULT NULL,
  `annotations` json DEFAULT NULL,
  `representable` tinyint(1) NOT NULL DEFAULT '1',
  `unrepresentable_reason` text COLLATE utf8mb4_unicode_ci,
  `definition_hash` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `synced_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ai_mcp_server_tools_ai_mcp_server_id_remote_name_unique` (`ai_mcp_server_id`,`remote_name`),
  UNIQUE KEY `ai_mcp_server_tools_exposed_name_unique` (`exposed_name`),
  KEY `ai_mcp_server_tools_ai_mcp_server_id_index` (`ai_mcp_server_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_mcp_servers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_mcp_servers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `slug` varchar(24) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `transport` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'http',
  `url` varchar(2048) COLLATE utf8mb4_unicode_ci NOT NULL,
  `auth` text COLLATE utf8mb4_unicode_ci,
  `timeout_seconds` smallint unsigned DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT '1',
  `last_synced_at` timestamp NULL DEFAULT NULL,
  `last_sync_error` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ai_mcp_servers_slug_unique` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_operators`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_operators` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_system_id` bigint unsigned NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `prompt_template` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `allowed_tools` json DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ai_operators_slug_unique` (`slug`),
  KEY `ai_operators_ai_system_id_foreign` (`ai_system_id`),
  CONSTRAINT `ai_operators_ai_system_id_foreign` FOREIGN KEY (`ai_system_id`) REFERENCES `ai_systems` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_personas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_personas` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_system_id` bigint unsigned NOT NULL,
  `context_length` int unsigned DEFAULT NULL,
  `temperature` decimal(3,2) DEFAULT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `access_path` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'chat',
  `description` text COLLATE utf8mb4_unicode_ci,
  `prompt_template` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `required_permission` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `require_visitor_identity` tinyint(1) NOT NULL DEFAULT '0',
  `tools_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ai_chat_bots_slug_unique` (`slug`),
  KEY `ai_chat_bots_ai_system_id_foreign` (`ai_system_id`),
  CONSTRAINT `ai_chat_bots_ai_system_id_foreign` FOREIGN KEY (`ai_system_id`) REFERENCES `ai_systems` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_provider_exchanges`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_provider_exchanges` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `provider` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `endpoint` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `method` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL,
  `streaming` tinyint(1) NOT NULL DEFAULT '0',
  `http_status` smallint unsigned DEFAULT NULL,
  `request_body` longtext COLLATE utf8mb4_unicode_ci,
  `raw_response` longtext COLLATE utf8mb4_unicode_ci,
  `model` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `duration_ms` int unsigned DEFAULT NULL,
  `ai_system_id` bigint unsigned DEFAULT NULL,
  `ai_conversation_id` bigint unsigned DEFAULT NULL,
  `ai_llm_message_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ai_provider_exchanges_created_at_index` (`created_at`),
  KEY `ai_provider_exchanges_provider_index` (`provider`),
  KEY `ai_provider_exchanges_ai_conversation_id_index` (`ai_conversation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_system_feature_defaults`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_system_feature_defaults` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_system_id` bigint unsigned NOT NULL,
  `feature` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ai_system_feature_defaults_feature_unique` (`feature`),
  KEY `ai_system_feature_defaults_ai_system_id_foreign` (`ai_system_id`),
  CONSTRAINT `ai_system_feature_defaults_ai_system_id_foreign` FOREIGN KEY (`ai_system_id`) REFERENCES `ai_systems` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_system_prompts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_system_prompts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_systems`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_systems` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `duplicated_at` timestamp NULL DEFAULT NULL,
  `provider` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'chat',
  `api_key` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `model` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_capabilities` json DEFAULT NULL,
  `base_url` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `api_version` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `max_tokens` int NOT NULL DEFAULT '4096',
  `context_length` int unsigned DEFAULT NULL,
  `temperature` decimal(3,2) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `config` json DEFAULT NULL,
  `credentials` text COLLATE utf8mb4_unicode_ci,
  `auth_type` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `endpoint_type` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `stream_protocol` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `system_prompt_mode` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `supports_tools` tinyint(1) NOT NULL DEFAULT '0',
  `allowed_tools` json DEFAULT NULL,
  `web_tool_policy` text COLLATE utf8mb4_unicode_ci,
  `supports_json_mode` tinyint(1) NOT NULL DEFAULT '0',
  `enable_thinking` tinyint(1) DEFAULT NULL,
  `thinking_level` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_local_endpoint` tinyint(1) NOT NULL DEFAULT '0',
  `pricing_profile` json DEFAULT NULL,
  `system_prompt_id` bigint unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ai_systems_system_prompt_id_foreign` (`system_prompt_id`),
  KEY `ai_systems_role_index` (`role`),
  CONSTRAINT `ai_systems_system_prompt_id_foreign` FOREIGN KEY (`system_prompt_id`) REFERENCES `ai_system_prompts` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_turn_events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_turn_events` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ai_turn_run_id` bigint unsigned NOT NULL,
  `sequence` int unsigned NOT NULL,
  `payload` json NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ai_turn_events_ai_turn_run_id_sequence_unique` (`ai_turn_run_id`,`sequence`),
  KEY `ai_turn_events_ai_turn_run_id_index` (`ai_turn_run_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ai_turn_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_turn_runs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `public_id` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ai_conversation_id` bigint unsigned NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `prompt` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_polled_at` timestamp NULL DEFAULT NULL,
  `cancel_requested_at` timestamp NULL DEFAULT NULL,
  `started_at` timestamp NULL DEFAULT NULL,
  `finished_at` timestamp NULL DEFAULT NULL,
  `error_message` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ai_turn_runs_public_id_unique` (`public_id`),
  KEY `ai_turn_runs_ai_conversation_id_index` (`ai_conversation_id`),
  KEY `ai_turn_runs_status_index` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `application_contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `application_contacts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `email` varchar(254) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `application_contacts_application_id_email_unique` (`application_id`,`email`),
  CONSTRAINT `application_contacts_application_id_foreign` FOREIGN KEY (`application_id`) REFERENCES `applications` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `application_follow_ups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `application_follow_ups` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `subject` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `recipients` json DEFAULT NULL,
  `ai_system_id` bigint unsigned DEFAULT NULL,
  `drafted_at` timestamp NULL DEFAULT NULL,
  `sent_at` timestamp NULL DEFAULT NULL,
  `discarded_at` timestamp NULL DEFAULT NULL,
  `discard_reason` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `failure_reason` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `application_follow_ups_ai_system_id_foreign` (`ai_system_id`),
  KEY `application_follow_ups_application_id_status_index` (`application_id`,`status`),
  CONSTRAINT `application_follow_ups_ai_system_id_foreign` FOREIGN KEY (`ai_system_id`) REFERENCES `ai_systems` (`id`) ON DELETE SET NULL,
  CONSTRAINT `application_follow_ups_application_id_foreign` FOREIGN KEY (`application_id`) REFERENCES `applications` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `application_status_updates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `application_status_updates` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `occurred_at` timestamp NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `application_status_updates_application_id_foreign` (`application_id`),
  CONSTRAINT `application_status_updates_application_id_foreign` FOREIGN KEY (`application_id`) REFERENCES `applications` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `applications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `applications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `resume_version_id` bigint unsigned NOT NULL,
  `targeted_resume_id` bigint unsigned DEFAULT NULL,
  `ai_conversation_id` bigint unsigned DEFAULT NULL,
  `job_url_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `company_name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `position` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `location` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `job_description` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `fit_score` tinyint unsigned DEFAULT NULL,
  `fit_summary` text COLLATE utf8mb4_unicode_ci,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `follow_ups_enabled` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `applications_targeted_resume_id_unique` (`targeted_resume_id`),
  UNIQUE KEY `applications_ai_conversation_id_unique` (`ai_conversation_id`),
  KEY `applications_resume_version_id_foreign` (`resume_version_id`),
  KEY `applications_job_url_id_foreign` (`job_url_id`),
  KEY `applications_status_index` (`status`),
  CONSTRAINT `applications_ai_conversation_id_foreign` FOREIGN KEY (`ai_conversation_id`) REFERENCES `ai_conversations` (`id`) ON DELETE SET NULL,
  CONSTRAINT `applications_job_url_id_foreign` FOREIGN KEY (`job_url_id`) REFERENCES `job_urls` (`id`) ON DELETE SET NULL,
  CONSTRAINT `applications_resume_version_id_foreign` FOREIGN KEY (`resume_version_id`) REFERENCES `resume_versions` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `applications_targeted_resume_id_foreign` FOREIGN KEY (`targeted_resume_id`) REFERENCES `targeted_resumes` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` int NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` int NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_media`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_media` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `path` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `filename` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `original_name` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `mime_type` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `size` bigint unsigned NOT NULL,
  `width` int unsigned DEFAULT NULL,
  `height` int unsigned DEFAULT NULL,
  `alt` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `caption` text COLLATE utf8mb4_unicode_ci,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `canvas_media_created_at_index` (`created_at`),
  KEY `canvas_media_mime_type_index` (`mime_type`),
  KEY `canvas_media_user_id_index` (`user_id`),
  CONSTRAINT `canvas_media_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_media_tag`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_media_tag` (
  `media_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `media_tag_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  UNIQUE KEY `canvas_media_tag_media_id_media_tag_id_unique` (`media_id`,`media_tag_id`),
  KEY `canvas_media_tag_media_tag_id_index` (`media_tag_id`),
  CONSTRAINT `canvas_media_tag_media_id_foreign` FOREIGN KEY (`media_id`) REFERENCES `canvas_media` (`id`) ON DELETE CASCADE,
  CONSTRAINT `canvas_media_tag_media_tag_id_foreign` FOREIGN KEY (`media_tag_id`) REFERENCES `canvas_media_tags` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_media_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_media_tags` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `canvas_media_tags_slug_unique` (`slug`),
  KEY `canvas_media_tags_name_index` (`name`),
  KEY `canvas_media_tags_created_at_index` (`created_at`),
  KEY `canvas_media_tags_user_id_index` (`user_id`),
  CONSTRAINT `canvas_media_tags_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_post_revisions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_post_revisions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `post_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `label` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reason` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `summary` text COLLATE utf8mb4_unicode_ci,
  `body` longtext COLLATE utf8mb4_unicode_ci,
  `featured_image` varchar(4096) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `featured_image_caption` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `canvas_post_revisions_created_at_index` (`created_at`),
  KEY `canvas_post_revisions_post_id_foreign` (`post_id`),
  CONSTRAINT `canvas_post_revisions_post_id_foreign` FOREIGN KEY (`post_id`) REFERENCES `canvas_posts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_posts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_posts` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `summary` text COLLATE utf8mb4_unicode_ci,
  `body` text COLLATE utf8mb4_unicode_ci,
  `published_at` datetime DEFAULT NULL,
  `published_notified_at` datetime DEFAULT NULL,
  `featured_image` varchar(4096) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `featured_image_caption` text COLLATE utf8mb4_unicode_ci,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `topic_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `meta` json DEFAULT NULL,
  `pending` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `canvas_posts_slug_user_id_unique` (`slug`,`user_id`),
  KEY `canvas_posts_published_at_index` (`published_at`),
  KEY `canvas_posts_user_id_index` (`user_id`),
  KEY `canvas_posts_topic_id_index` (`topic_id`),
  KEY `canvas_posts_published_notified_index` (`published_notified_at`,`published_at`),
  FULLTEXT KEY `canvas_posts_body_fulltext` (`body`),
  FULLTEXT KEY `canvas_posts_title_summary_fulltext` (`title`,`summary`),
  CONSTRAINT `canvas_posts_topic_id_foreign` FOREIGN KEY (`topic_id`) REFERENCES `canvas_topics` (`id`) ON DELETE SET NULL,
  CONSTRAINT `canvas_posts_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_posts_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_posts_tags` (
  `post_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tag_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  UNIQUE KEY `canvas_posts_tags_post_id_tag_id_unique` (`post_id`,`tag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_settings` (
  `key` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_tags` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `canvas_tags_slug_user_id_unique` (`slug`,`user_id`),
  KEY `canvas_tags_created_at_index` (`created_at`),
  KEY `canvas_tags_user_id_index` (`user_id`),
  CONSTRAINT `canvas_tags_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_topics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_topics` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `slug` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `canvas_topics_slug_user_id_unique` (`slug`,`user_id`),
  KEY `canvas_topics_created_at_index` (`created_at`),
  KEY `canvas_topics_user_id_index` (`user_id`),
  CONSTRAINT `canvas_topics_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_users` (
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` tinyint NOT NULL,
  `username` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `summary` text COLLATE utf8mb4_unicode_ci,
  `avatar` text COLLATE utf8mb4_unicode_ci,
  `website` text COLLATE utf8mb4_unicode_ci,
  `social` json DEFAULT NULL,
  `locale` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `timezone` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `theme` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `digest` tinyint(1) NOT NULL DEFAULT '0',
  `preferences` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `canvas_users_username_unique` (`username`),
  CONSTRAINT `canvas_users_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_views`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_views` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `post_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `agent` text COLLATE utf8mb4_unicode_ci,
  `referer` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `canvas_views_created_at_index` (`created_at`),
  KEY `canvas_views_post_id_index` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_visits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_visits` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `post_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `agent` text COLLATE utf8mb4_unicode_ci,
  `referer` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `canvas_webhook_deliveries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `canvas_webhook_deliveries` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `event` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `url` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `http_status` smallint unsigned DEFAULT NULL,
  `attempts` tinyint unsigned NOT NULL DEFAULT '0',
  `payload` json DEFAULT NULL,
  `response_body` text COLLATE utf8mb4_unicode_ci,
  `error_message` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `post_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `finished_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `canvas_webhook_deliveries_created_at_index` (`created_at`),
  KEY `canvas_webhook_deliveries_event_index` (`event`),
  KEY `canvas_webhook_deliveries_status_index` (`status`),
  KEY `canvas_webhook_deliveries_post_id_index` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `comment_email_opt_outs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `comment_email_opt_outs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mailbox` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `comment_email_opt_outs_email_unique` (`email`),
  KEY `comment_email_opt_outs_mailbox_index` (`mailbox`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `comments` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fb_user_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `post_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `parent_id` bigint unsigned DEFAULT NULL,
  `fb_comment_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `fb_comment_parent_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `message` text COLLATE utf8mb4_unicode_ci,
  `approved_at` timestamp NULL DEFAULT NULL,
  `edited_at` timestamp NULL DEFAULT NULL,
  `notify_replies` tinyint(1) NOT NULL DEFAULT '0',
  `notify_replies_confirmed_at` timestamp NULL DEFAULT NULL,
  `is_spam` tinyint(1) NOT NULL DEFAULT '0',
  `depth` tinyint unsigned NOT NULL DEFAULT '0',
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `comments_user_id_foreign` (`user_id`),
  KEY `comments_fb_user_id_foreign` (`fb_user_id`),
  KEY `comments_thread_visibility_index` (`post_id`,`approved_at`,`is_spam`),
  KEY `comments_parent_id_foreign` (`parent_id`),
  CONSTRAINT `comments_parent_id_foreign` FOREIGN KEY (`parent_id`) REFERENCES `comments` (`id`) ON DELETE RESTRICT,
  CONSTRAINT `comments_post_id_foreign` FOREIGN KEY (`post_id`) REFERENCES `canvas_posts` (`id`) ON DELETE SET NULL,
  CONSTRAINT `comments_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `companies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `companies` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `website_domain` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `website_url` varchar(2048) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `headquarters` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `employee_count` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `revenue` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `industry` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `founded_year` smallint unsigned DEFAULT NULL,
  `ownership` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ticker` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `summary` text COLLATE utf8mb4_unicode_ci,
  `researched_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `companies_website_domain_unique` (`website_domain`),
  KEY `companies_name_index` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `company_insights`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `company_insights` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `category` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `source_url` varchar(2048) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `company_insights_company_id_foreign` (`company_id`),
  CONSTRAINT `company_insights_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `cover_letters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cover_letters` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `resume_version_id` bigint unsigned DEFAULT NULL,
  `application_id` bigint unsigned DEFAULT NULL,
  `company_name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `position` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date` date NOT NULL,
  `company_address` text COLLATE utf8mb4_unicode_ci,
  `greeting` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `message_body` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `closing` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `signature` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `docx_path` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pdf_path` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `cover_letters_resume_version_id_foreign` (`resume_version_id`),
  KEY `cover_letters_application_id_foreign` (`application_id`),
  CONSTRAINT `cover_letters_application_id_foreign` FOREIGN KEY (`application_id`) REFERENCES `applications` (`id`) ON DELETE SET NULL,
  CONSTRAINT `cover_letters_resume_version_id_foreign` FOREIGN KEY (`resume_version_id`) REFERENCES `resume_versions` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `document_downloads`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `document_downloads` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `resume_id` bigint unsigned DEFAULT NULL,
  `targeted_resume_id` bigint unsigned DEFAULT NULL,
  `cover_letter_id` bigint unsigned DEFAULT NULL,
  `type` varchar(4) COLLATE utf8mb4_unicode_ci NOT NULL,
  `served_cached_document` tinyint(1) NOT NULL DEFAULT '0',
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `document_downloads_resume_id_foreign` (`resume_id`),
  KEY `document_downloads_targeted_resume_id_foreign` (`targeted_resume_id`),
  KEY `document_downloads_cover_letter_id_foreign` (`cover_letter_id`),
  CONSTRAINT `document_downloads_cover_letter_id_foreign` FOREIGN KEY (`cover_letter_id`) REFERENCES `cover_letters` (`id`) ON DELETE SET NULL,
  CONSTRAINT `document_downloads_resume_id_foreign` FOREIGN KEY (`resume_id`) REFERENCES `resume_versions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `document_downloads_targeted_resume_id_foreign` FOREIGN KEY (`targeted_resume_id`) REFERENCES `targeted_resumes` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `federated_identities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `federated_identities` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `provider` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `subject` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email_at_link` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `federated_identities_provider_subject_unique` (`provider`,`subject`),
  UNIQUE KEY `federated_identities_user_id_provider_unique` (`user_id`,`provider`),
  CONSTRAINT `federated_identities_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `ip_ban`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ip_ban` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `ip` varchar(45) COLLATE utf8mb4_unicode_ci NOT NULL,
  `source` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'honeypot',
  `banned_method` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `banned_url` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `banned_body` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `job_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_batches` (
  `id` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `job_url_parsers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_url_parsers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `domain` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `company_name_selector` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `job_title_selector` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `job_location_selector` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `job_description_selector` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `html` longtext COLLATE utf8mb4_unicode_ci,
  `ai_reasoning` text COLLATE utf8mb4_unicode_ci,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'inactive',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `job_url_parsers_domain_index` (`domain`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `job_urls`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_urls` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `job_url_parser_id` bigint unsigned NOT NULL,
  `url` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contents` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `job_urls_job_url_parser_id_foreign` (`job_url_parser_id`),
  CONSTRAINT `job_urls_job_url_parser_id_foreign` FOREIGN KEY (`job_url_parser_id`) REFERENCES `job_url_parsers` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` tinyint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `laravel_fulltext`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `laravel_fulltext` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `indexable_id` int NOT NULL,
  `indexable_type` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `indexed_title` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `indexed_content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `laravel_fulltext_indexable_type_indexable_id_unique` (`indexable_type`,`indexable_id`),
  FULLTEXT KEY `fulltext_title` (`indexed_title`),
  FULLTEXT KEY `fulltext_title_content` (`indexed_title`,`indexed_content`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `local_media`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `local_media` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `jellyfin_item_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jellyfin_user_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `event_type` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `media_type` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `series_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `artist_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `album_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `season_number` int DEFAULT NULL,
  `episode_number` int DEFAULT NULL,
  `year` int DEFAULT NULL,
  `provider_ids` json DEFAULT NULL,
  `playback_position` bigint DEFAULT NULL,
  `playback_duration` bigint DEFAULT NULL,
  `is_paused` tinyint(1) NOT NULL DEFAULT '0',
  `last_playback_at` timestamp NULL DEFAULT NULL,
  `play_count` int NOT NULL DEFAULT '0',
  `webhook_data` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `milestone_reached_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `local_media_jellyfin_item_id_unique` (`jellyfin_item_id`),
  KEY `local_media_jellyfin_user_id_index` (`jellyfin_user_id`),
  KEY `local_media_event_type_index` (`event_type`),
  KEY `local_media_media_type_index` (`media_type`),
  KEY `local_media_last_playback_at_index` (`last_playback_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `mcp_calls`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mcp_calls` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `session_id` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `method` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tool_name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `client_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `client_name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `client_version` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `outcome` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status_code` int unsigned DEFAULT NULL,
  `duration_ms` int unsigned DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `mcp_calls_user_id_foreign` (`user_id`),
  KEY `mcp_calls_session_id_index` (`session_id`),
  KEY `mcp_calls_method_index` (`method`),
  KEY `mcp_calls_outcome_index` (`outcome`),
  KEY `mcp_calls_created_at_index` (`created_at`),
  CONSTRAINT `mcp_calls_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `media_playback_milestones`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `media_playback_milestones` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `local_media_id` bigint unsigned NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `media_type` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `finished_at` timestamp NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `media_playback_milestones_local_media_id_foreign` (`local_media_id`),
  CONSTRAINT `media_playback_milestones_local_media_id_foreign` FOREIGN KEY (`local_media_id`) REFERENCES `local_media` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `model_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_permissions` (
  `permission_id` bigint unsigned NOT NULL,
  `model_type` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tenant_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`),
  KEY `model_has_permissions_tenant_id_index` (`tenant_id`),
  CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `model_has_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_roles` (
  `role_id` bigint unsigned NOT NULL,
  `model_type` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tenant_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`),
  KEY `model_has_roles_tenant_id_index` (`tenant_id`),
  CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `passkeys`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `passkeys` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `authenticatable_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `credential_id` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `data` json NOT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `passkeys_authenticatable_fk` (`authenticatable_id`),
  CONSTRAINT `passkeys_authenticatable_fk` FOREIGN KEY (`authenticatable_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `password_resets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_resets` (
  `email` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  KEY `password_resets_email_index` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `tokenable_type` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `phone_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `phone_messages` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `sid` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `from_phone_id` bigint unsigned NOT NULL,
  `to_phone_id` bigint unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `phone_messages_from_phone_id_foreign` (`from_phone_id`),
  KEY `phone_messages_to_phone_id_foreign` (`to_phone_id`),
  CONSTRAINT `phone_messages_from_phone_id_foreign` FOREIGN KEY (`from_phone_id`) REFERENCES `phone_numbers` (`id`),
  CONSTRAINT `phone_messages_to_phone_id_foreign` FOREIGN KEY (`to_phone_id`) REFERENCES `phone_numbers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `phone_numbers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `phone_numbers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `phone_number` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_downloads`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_downloads` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `version_id` bigint unsigned DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_agent` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `share_code_id` varchar(6) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_downloads_user_id_foreign` (`user_id`),
  KEY `resume_downloads_share_code_id_index` (`share_code_id`),
  KEY `resume_downloads_version_id_foreign` (`version_id`),
  CONSTRAINT `resume_downloads_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `resume_downloads_version_id_foreign` FOREIGN KEY (`version_id`) REFERENCES `resume_versions` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_edit_candidates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_edit_candidates` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `base_resume_version_id` bigint unsigned NOT NULL,
  `revision_number` int unsigned NOT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `snapshot` json NOT NULL,
  `ai_conversation_id` bigint unsigned DEFAULT NULL,
  `batch_started_at` timestamp NOT NULL,
  `last_edited_at` timestamp NOT NULL,
  `approved_at` timestamp NULL DEFAULT NULL,
  `approved_by_user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `resume_edit_candidates_base_version_revision_unique` (`base_resume_version_id`,`revision_number`),
  KEY `resume_edit_candidates_ai_conversation_id_foreign` (`ai_conversation_id`),
  KEY `resume_edit_candidates_approved_by_user_id_foreign` (`approved_by_user_id`),
  KEY `resume_edit_candidates_base_version_status_index` (`base_resume_version_id`,`status`),
  CONSTRAINT `resume_edit_candidates_ai_conversation_id_foreign` FOREIGN KEY (`ai_conversation_id`) REFERENCES `ai_conversations` (`id`) ON DELETE SET NULL,
  CONSTRAINT `resume_edit_candidates_approved_by_user_id_foreign` FOREIGN KEY (`approved_by_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `resume_edit_candidates_base_resume_version_id_foreign` FOREIGN KEY (`base_resume_version_id`) REFERENCES `resume_versions` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_educations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_educations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `version_id` bigint unsigned NOT NULL,
  `institution` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `location` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `degree` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `level` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `date_start` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `date_end` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_educations_version_id_foreign` (`version_id`),
  CONSTRAINT `resume_educations_version_id_foreign` FOREIGN KEY (`version_id`) REFERENCES `resume_versions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_experience_bullets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_experience_bullets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `experience_id` bigint unsigned NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_experience_bullets_experience_id_foreign` (`experience_id`),
  CONSTRAINT `resume_experience_bullets_experience_id_foreign` FOREIGN KEY (`experience_id`) REFERENCES `resume_experiences` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_experiences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_experiences` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `version_id` bigint unsigned NOT NULL,
  `job_title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `job_title_label` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `company` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `location` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `date_start` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `date_end` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `salary_start_amount` decimal(10,2) DEFAULT NULL,
  `salary_start_period` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `salary_end_amount` decimal(10,2) DEFAULT NULL,
  `salary_end_period` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_freelance` tinyint(1) NOT NULL DEFAULT '0',
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_experiences_version_id_foreign` (`version_id`),
  CONSTRAINT `resume_experiences_version_id_foreign` FOREIGN KEY (`version_id`) REFERENCES `resume_versions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_personal_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_personal_info` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `version_id` bigint unsigned NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `linkedin` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `url` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT 'https://jasonvertucio.com',
  `summary` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_personal_info_version_id_foreign` (`version_id`),
  CONSTRAINT `resume_personal_info_version_id_foreign` FOREIGN KEY (`version_id`) REFERENCES `resume_versions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_project_bullets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_project_bullets` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `project_id` bigint unsigned NOT NULL,
  `content` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_project_bullets_project_id_foreign` (`project_id`),
  CONSTRAINT `resume_project_bullets_project_id_foreign` FOREIGN KEY (`project_id`) REFERENCES `resume_projects` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_projects`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_projects` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `version_id` bigint unsigned NOT NULL,
  `project_name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_projects_version_id_foreign` (`version_id`),
  CONSTRAINT `resume_projects_version_id_foreign` FOREIGN KEY (`version_id`) REFERENCES `resume_versions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_share_codes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_share_codes` (
  `id` varchar(6) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `expires_at` date DEFAULT NULL,
  `email_sent` tinyint(1) NOT NULL DEFAULT '0',
  `notify_on_update` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_skill_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_skill_categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `version_id` bigint unsigned NOT NULL,
  `group` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_skill_categories_version_id_foreign` (`version_id`),
  CONSTRAINT `resume_skill_categories_version_id_foreign` FOREIGN KEY (`version_id`) REFERENCES `resume_versions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_skills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_skills` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `category_id` bigint unsigned NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_skills_category_id_foreign` (`category_id`),
  CONSTRAINT `resume_skills_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `resume_skill_categories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_technical_profile_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_technical_profile_categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `version_id` bigint unsigned NOT NULL,
  `category` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_main` tinyint(1) NOT NULL DEFAULT '0',
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_technical_profile_categories_version_id_foreign` (`version_id`),
  CONSTRAINT `resume_technical_profile_categories_version_id_foreign` FOREIGN KEY (`version_id`) REFERENCES `resume_versions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_technical_profile_skills`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_technical_profile_skills` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `profile_category_id` bigint unsigned NOT NULL,
  `skill` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `years` decimal(4,1) DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_technical_profile_skills_profile_category_id_foreign` (`profile_category_id`),
  CONSTRAINT `resume_technical_profile_skills_profile_category_id_foreign` FOREIGN KEY (`profile_category_id`) REFERENCES `resume_technical_profile_categories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_versions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `version` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_current` tinyint(1) NOT NULL DEFAULT '0',
  `docx_path` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pdf_path` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `resume_versions_version_unique` (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `resume_views`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `resume_views` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `share_code_id` varchar(6) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_agent` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `resume_views_share_code_id_foreign` (`share_code_id`),
  CONSTRAINT `resume_views_share_code_id_foreign` FOREIGN KEY (`share_code_id`) REFERENCES `resume_share_codes` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `role_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_has_permissions` (
  `permission_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`permission_id`,`role_id`),
  KEY `role_has_permissions_role_id_foreign` (`role_id`),
  CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `role_intels`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_intels` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `application_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned DEFAULT NULL,
  `ai_conversation_id` bigint unsigned DEFAULT NULL,
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'queued',
  `failure_reason` text COLLATE utf8mb4_unicode_ci,
  `summary` text COLLATE utf8mb4_unicode_ci,
  `responsibilities` text COLLATE utf8mb4_unicode_ci,
  `requirements` text COLLATE utf8mb4_unicode_ci,
  `team` text COLLATE utf8mb4_unicode_ci,
  `compensation` text COLLATE utf8mb4_unicode_ci,
  `interview_process` text COLLATE utf8mb4_unicode_ci,
  `concerns` text COLLATE utf8mb4_unicode_ci,
  `rejected_companies` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `role_intels_application_id_unique` (`application_id`),
  UNIQUE KEY `role_intels_ai_conversation_id_unique` (`ai_conversation_id`),
  KEY `role_intels_company_id_foreign` (`company_id`),
  KEY `role_intels_status_index` (`status`),
  CONSTRAINT `role_intels_ai_conversation_id_foreign` FOREIGN KEY (`ai_conversation_id`) REFERENCES `ai_conversations` (`id`) ON DELETE SET NULL,
  CONSTRAINT `role_intels_application_id_foreign` FOREIGN KEY (`application_id`) REFERENCES `applications` (`id`) ON DELETE CASCADE,
  CONSTRAINT `role_intels_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `guard_name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `security_audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `security_audit_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `removed_at` timestamp NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `security_audit_log_user_id_foreign` (`user_id`),
  CONSTRAINT `security_audit_log_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `targeted_resumes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `targeted_resumes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `resume_version_id` bigint unsigned NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tailored_data` json DEFAULT NULL,
  `docx_path` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pdf_path` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `targeted_resumes_resume_version_id_foreign` (`resume_version_id`),
  CONSTRAINT `targeted_resumes_resume_version_id_foreign` FOREIGN KEY (`resume_version_id`) REFERENCES `resume_versions` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tenant_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `summary` text COLLATE utf8mb4_unicode_ci,
  `avatar` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dark_mode` tinyint(1) DEFAULT NULL,
  `digest` tinyint(1) DEFAULT NULL,
  `locale` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` tinyint DEFAULT NULL,
  `two_factor_secret` text COLLATE utf8mb4_unicode_ci,
  `two_factor_recovery_codes` text COLLATE utf8mb4_unicode_ci,
  `two_factor_confirmed_at` timestamp NULL DEFAULT NULL,
  `allow_passkey_login` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Allow passkey as primary authentication',
  `allow_totp_login` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Allow TOTP code as primary authentication',
  `require_password` tinyint(1) NOT NULL DEFAULT '1' COMMENT 'Whether password is required for login',
  `show_tool_payloads` tinyint(1) NOT NULL DEFAULT '0' COMMENT 'Whether this user sees tool call arguments/results in chat (requires manage-ai-tools permission too)',
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  KEY `users_tenant_id_index` (`tenant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (1,'0001_01_01_000000_create_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (2,'0001_01_01_000001_create_cache_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (3,'0001_01_01_000002_create_jobs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (4,'2014_10_12_100000_create_password_resets_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (5,'2014_10_12_200000_add_two_factor_columns_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (6,'2016_11_04_152913_create_laravel_fulltext_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (7,'2019_12_14_000001_create_personal_access_tokens_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (8,'2020_04_30_123908_create_ip_ban_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (9,'2020_06_06_203059_create_phone_numbers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (10,'2020_06_06_203125_create_phone_messages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (11,'2020_08_17_235254_create_papers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (12,'2020_09_21_000000_create_canvas_tables',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (13,'2021_10_31_170514_create_comments_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (14,'2024_01_01_00001_add_authkit_fields_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (15,'2024_01_01_00002_create_permission_tables',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (16,'2024_01_01_00004_create_passkeys_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (17,'2024_01_01_00005_add_auth_preferences_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (18,'2025_08_30_165525_add_post_reference_to_comments',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (19,'2025_08_30_165813_add_user_information_to_comments',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (20,'2025_12_29_011515_create_local_media_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (21,'2025_12_29_025533_add_music_fields_to_local_media_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (22,'2026_01_20_214516_convert_users_id_to_uuid',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (23,'2026_01_22_110837_add_canvas_fields_to_users_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (25,'2026_01_24_170006_add_resume_share_codes',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (26,'2026_01_24_175836_create_resume_downloads_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (27,'2026_01_25_154041_add_name_email_to_resume_share_codes',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (28,'2026_02_13_014439_create_resume_versions_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (29,'2026_02_13_014445_create_resume_personal_info_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (30,'2026_02_13_014446_create_resume_skill_categories_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (31,'2026_02_13_014447_create_resume_skills_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (32,'2026_02_13_014449_create_resume_experiences_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (33,'2026_02_13_014450_create_resume_experience_bullets_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (34,'2026_02_13_014451_create_resume_educations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (35,'2026_02_13_014452_create_resume_projects_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (36,'2026_02_13_014453_create_resume_project_bullets_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (37,'2026_02_13_014454_create_resume_technical_profile_categories_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (38,'2026_02_13_014455_create_resume_technical_profile_skills_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (39,'2026_02_13_014457_add_version_id_to_resume_downloads_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (40,'2026_02_13_025348_modify_model_id_for_uuid_support_in_permission_tables',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (41,'2026_02_20_165938_create_cover_letters_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (42,'2026_02_21_161841_add_resume_version_id_to_cover_letters_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (44,'2026_03_11_223745_create_ai_systems_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (45,'2026_03_11_223746_create_ai_interaction_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (46,'2026_03_11_223747_create_ai_system_feature_defaults_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (47,'2026_03_11_224828_create_ai_conversations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (48,'2026_03_11_224829_create_ai_conversation_messages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (49,'2026_03_11_224830_add_ai_conversation_id_to_ai_interaction_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (50,'2026_03_11_225514_create_targeted_resumes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (51,'2026_03_11_231352_add_system_prompt_to_ai_systems_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (52,'2026_03_14_173715_add_soft_deletes_to_ai_conversations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (53,'2026_03_14_174520_add_targeted_resume_id_to_cover_letters_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (54,'2026_03_14_214412_add_salary_and_freelance_to_resume_experiences_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (55,'2026_03_17_180412_add_title_to_targeted_resumes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (56,'2026_03_19_023221_create_ai_feature_memories_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (57,'2026_03_21_151906_create_job_url_parsers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (58,'2026_03_27_221058_add_url_to_resume_personal_info_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (59,'2026_04_12_000001_create_ai_chat_bots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (60,'2026_04_12_000002_add_ai_chat_bot_fields_to_ai_conversations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (61,'2026_04_12_000003_add_ai_chat_bot_fields_to_ai_interaction_logs_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (62,'2026_04_12_000004_add_access_path_to_ai_chat_bots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (63,'2026_04_12_000005_add_public_id_to_ai_conversations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (64,'2026_04_23_171830_drop_binshops_tables',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (65,'2026_05_02_161900_add_usage_fields_to_ai_conversations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (66,'2026_05_03_000001_add_applied_at_to_targeted_resumes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (67,'2026_05_03_123509_add_job_location_selector_to_job_url_parsers_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (68,'2026_05_04_142633_create_job_urls_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (69,'2026_05_04_152059_add_job_url_id_to_targeted_resumes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (70,'2026_05_06_154337_add_provider_capabilities_to_ai_systems_and_logs_tables',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (71,'2026_05_08_181819_add_soft_deletes_to_ai_systems_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (72,'2026_05_09_000001_add_reasoning_content_to_ai_conversation_messages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (73,'2026_05_09_000002_add_blocks_to_ai_conversation_messages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (74,'2026_05_09_020825_add_base_resume_to_targeted_resumes_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (75,'2026_05_09_103542_create_ai_llm_messages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (76,'2026_05_09_213705_add_chat_hash_to_ai_conversations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (77,'2026_05_10_000001_add_user_scoping_to_ai_feature_memories_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (78,'2026_05_10_120000_add_conversation_uuid_and_rehash_chat_hash',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (79,'2026_05_12_023916_add_tools_enabled_to_ai_chat_bots',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (80,'2026_05_14_093005_create_targeted_resume_status_updates_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (81,'2026_05_16_231038_add_context_length_to_ai_systems_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (82,'2026_05_16_233534_add_temperature_and_context_length_to_ai_chat_bots_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (83,'2026_05_17_004806_add_allowed_tools_to_ai_systems_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (84,'2026_05_17_010219_add_model_capabilities_to_ai_systems_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (85,'2026_05_20_193612_add_location_and_level_to_resume_educations_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (86,'2026_05_25_004822_add_enable_thinking_to_ai_systems',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (87,'2026_05_25_143806_add_raw_response_to_ai_llm_messages_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (88,'2026_05_27_150001_create_ai_system_prompts_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (90,'2026_05_27_150003_add_system_prompt_id_to_ai_systems_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (91,'2026_05_27_150004_remove_system_prompt_from_ai_systems_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (92,'2026_05_28_120000_add_job_title_label_to_resume_experiences_table',1);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (93,'2026_06_07_000001_remove_is_public_from_ai_chat_bots_table',2);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (94,'2024_01_01_00000_create_keystone_users_table',3);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (95,'2024_01_01_00001_add_keystone_fields_to_users_table',3);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (96,'2024_01_01_00003_add_tenant_id_to_pivot_tables',3);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (97,'2026_06_07_200520_add_keystone_columns_to_permission_pivot_tables',3);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (98,'2026_06_11_161337_add_fulltext_indexes_to_canvas_posts_table',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (99,'2026_06_19_000000_remap_allowed_tools_to_kebab_case',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (100,'2026_06_19_210848_remap_app_allowed_tools_to_kebab_case',4);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (101,'2026_07_19_000100_create_ai_provider_exchanges_table',5);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (102,'2026_08_18_005814_create_passkeys_table',6);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (103,'2026_08_16_000001_add_message_structure_to_ai_conversation_messages_table',7);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (104,'2026_08_25_000000_add_web_tool_policy_to_ai_systems_table',8);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (105,'2026_08_27_141444_add_duplicated_at_to_ai_systems_table',9);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (106,'2026_08_27_000001_rename_ai_chat_bots_to_ai_personas',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (107,'2026_08_27_000002_rename_ai_chat_bot_id_to_ai_persona_id_on_ai_conversations',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (108,'2026_08_27_000003_rename_ai_chat_bot_id_to_ai_persona_id_on_ai_interaction_logs',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (109,'2026_08_27_000004_rewrite_chat_bot_feature_key_prefix_to_persona',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (110,'2026_08_27_000005_create_ai_operators_table',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (111,'2026_08_27_000006_add_ai_operator_id_to_ai_conversations_table',10);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (112,'2026_08_28_193716_create_resume_edit_candidates_table',11);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (113,'2026_08_30_150426_add_required_permission_to_ai_personas_table',12);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (114,'2026_08_30_150436_backfill_required_permission_on_ai_personas_table',12);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (115,'2026_08_30_150532_drop_allowed_roles_from_ai_personas_table',12);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (116,'2026_08_30_150549_add_title_and_description_to_roles_and_permissions_tables',12);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (117,'2026_08_30_160949_add_show_tool_payloads_to_users_table',13);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (118,'2026_08_31_000001_create_ai_turn_runs_table',14);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (119,'2026_08_31_000002_create_ai_turn_events_table',14);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (120,'2026_09_02_235031_add_moderation_fields_to_comments',14);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (121,'2026_09_02_235032_fix_comment_foreign_keys',14);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (122,'2026_09_03_000334_correct_comments_post_id_type',15);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (133,'2026_09_08_160000_rename_canvas_v6_tables_to_backup',16);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (134,'2026_09_08_160001_create_canvas_v7_tables',16);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (135,'2026_09_08_160002_migrate_canvas_v6_content_to_v7',16);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (136,'2026_09_21_144023_add_milestone_reached_at_to_local_media_table',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (137,'2026_09_21_144032_create_media_playback_milestones_table',17);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (138,'2026_09_21_145935_create_security_audit_log_table',18);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (139,'2026_09_21_165536_drop_papers_table',19);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (140,'2026_09_21_180000_create_document_downloads_table',20);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (141,'2026_09_21_190000_add_ip_address_to_document_downloads_table',21);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (142,'2026_09_22_010000_change_personal_access_tokens_tokenable_id_to_uuid',22);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (143,'2026_09_22_014454_create_mcp_calls_table',23);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (144,'2026_09_23_000001_create_ai_mcp_servers_table',24);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (145,'2026_09_23_000002_create_ai_mcp_server_tools_table',25);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (146,'2026_07_30_000000_create_canvas_post_revisions_table',26);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (147,'2026_07_31_000000_add_published_notified_at_to_canvas_posts_table',27);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (148,'2026_07_31_100000_create_canvas_webhook_deliveries_table',27);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (149,'2026_10_09_121541_create_applications_table',27);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (150,'2026_10_09_121542_backfill_applications',27);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (151,'2026_10_09_121544_strip_targeted_resumes',27);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (152,'2026_09_14_000000_create_canvas_media_tags_tables',28);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (154,'2026_10_09_214844_add_edited_at_to_comments',30);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (155,'2026_10_12_000001_change_ai_systems_credentials_to_text',31);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (156,'2026_10_12_000002_add_role_to_ai_systems_table',31);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (159,'2026_10_24_120000_create_company_intel_tables',32);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (161,'2026_10_29_175410_add_id_and_nullable_request_columns_to_ip_ban_table',34);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (162,'2026_10_29_175411_add_source_to_ip_ban_table',34);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (163,'2026_10_29_204628_create_federated_identities_table',35);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (164,'2026_10_24_000001_add_thinking_level_to_ai_systems_table',36);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (165,'2026_10_10_000000_widen_canvas_featured_image_columns',37);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (166,'2026_11_17_201227_create_application_contacts_table',38);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (167,'2026_11_17_201228_create_application_follow_ups_table',39);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (168,'2026_11_17_201229_add_follow_ups_enabled_to_applications_table',40);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (170,'2026_11_18_202434_add_reply_notifications_to_comments',42);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (172,'2026_11_18_225124_add_mailbox_to_comment_email_opt_outs',43);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (173,'2026_10_25_000001_add_uuid_to_ai_conversations_table',44);
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES (174,'2026_10_25_000002_advance_ai_system_prompts_sequence',44);
