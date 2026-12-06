-- ============================================================
-- AL AI Platform 一键建库建表（MySQL 8.0+）
-- 用法: mysql -h127.0.0.1 -uroot -p < 00_all_in_one.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS `al-ai-platform-common`
    DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS `al-ai-platform-user`
    DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS `al-ai-platform-biz`
    DEFAULT CHARACTER SET utf8mb4 DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE `al-ai-platform-common`;
DROP TABLE IF EXISTS `common_binary_file`;
CREATE TABLE `common_binary_file`
(
    `id`           bigint auto_increment comment '主键ID',
    `create_time`  datetime         default current_timestamp not null comment '创建时间',
    `modify_time`  datetime         default current_timestamp not null on update current_timestamp comment '修改时间',
    `hash_value`   binary(32)       not null comment '文件Hash(SHA-256=32字节)',
    `file_data`    longblob         not null comment '文件二进制内容',
    `file_name`    varchar(256)     default null comment '原始文件名',
    `content_type` varchar(128)     default null comment 'MIME类型',
    `file_size`    bigint           default null comment '文件大小(字节)',
    `status`       tinyint unsigned not null default 1 comment '状态:1有效,0无效',
    `ext_info`     text             default null comment '拓展信息(JSON)',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    unique key `uk_hash_value` (`hash_value`)
) engine = InnoDB default charset = utf8mb4 comment ='通用二进制文件存储表';

USE `al-ai-platform-user`;
DROP TABLE IF EXISTS `admin_account`;
CREATE TABLE `admin_account`
(
    `id`          bigint auto_increment comment '主键ID',
    `create_time` datetime     default current_timestamp not null comment '创建时间',
    `modify_time` datetime     default current_timestamp not null on update current_timestamp comment '修改时间',
    `username`    varchar(64)  not null comment '登录用户名',
    `password`    varchar(128) not null comment '密码(开发态可明文；生产请存BCrypt)',
    `nickname`    varchar(64)  default null comment '昵称',
    `avatar`      varchar(512) default null comment '头像URL',
    `status`      tinyint      not null default 1 comment '状态:1启用,0停用',
    `ext_info`    text         default null comment '拓展信息(JSON)',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    unique key `uk_username` (`username`)
) engine = InnoDB default charset = utf8mb4 comment ='管理端账号表';
INSERT INTO `admin_account` (`username`, `password`, `nickname`, `status`)
VALUES ('admin', 'admin123', '超级管理员', 1);

DROP TABLE IF EXISTS `user_auth_session`;
CREATE TABLE `user_auth_session`
(
    `id`          bigint auto_increment comment '主键ID',
    `create_time` datetime     default current_timestamp not null comment '创建时间',
    `modify_time` datetime     default current_timestamp not null on update current_timestamp comment '修改时间',
    `token`       varchar(128) not null comment '登录令牌',
    `expire_time` datetime     not null comment '过期时间',
    `user_type`   varchar(32)  not null default 'ADMIN' comment '用户类型:ADMIN/USER',
    `user_info`   varchar(512) not null comment '用户展示信息 JSON',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    unique key `uk_token` (`token`),
    key `idx_expire_time` (`expire_time`)
) engine = InnoDB default charset = utf8mb4 comment ='登录会话表';

-- 平台通用能力表（原误放 biz，现归 common）
USE `al-ai-platform-common`;
DROP TABLE IF EXISTS `ai_model_config`;
CREATE TABLE `ai_model_config`
(
    `id`          bigint auto_increment comment '主键ID',
    `create_time` datetime      default current_timestamp not null comment '创建时间',
    `modify_time` datetime      default current_timestamp not null on update current_timestamp comment '修改时间',
    `model_code`  varchar(64)   not null comment '模型编码',
    `model_name`  varchar(128)  not null comment '模型显示名',
    `provider`    varchar(64)   not null comment '供应商:OPENAI/QWEN/OLLAMA/CUSTOM',
    `base_url`    varchar(512)  default null comment 'API Base URL',
    `api_key`     varchar(256)  default null comment 'API Key',
    `model_id`    varchar(128)  not null comment '上游模型ID',
    `temperature` decimal(3, 2) default 0.70 comment '默认温度',
    `max_tokens`  int           default 4096 comment '默认最大输出token',
    `timeout_sec` int           default 120 comment '超时秒数',
    `status`      tinyint       not null default 1 comment '状态:1启用,0停用',
    `is_default`  tinyint       not null default 0 comment '是否默认',
    `description` varchar(512)  default null comment '描述',
    `ext_info`    text          default null comment '拓展信息(JSON)',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    unique key `uk_model_code` (`model_code`),
    key `idx_provider_status` (`provider`, `status`)
) engine = InnoDB default charset = utf8mb4 comment ='AI模型配置表';

DROP TABLE IF EXISTS `ai_prompt_template`;
CREATE TABLE `ai_prompt_template`
(
    `id`            bigint auto_increment comment '主键ID',
    `create_time`   datetime     default current_timestamp not null comment '创建时间',
    `modify_time`   datetime     default current_timestamp not null on update current_timestamp comment '修改时间',
    `prompt_code`   varchar(64)  not null comment '模板编码',
    `prompt_name`   varchar(128) not null comment '模板名称',
    `category`      varchar(64)  default 'GENERAL' comment '分类',
    `system_prompt` mediumtext   default null comment '系统提示词',
    `user_prompt`   mediumtext   default null comment '用户提示词模板',
    `variables`     text         default null comment '变量定义 JSON',
    `status`        tinyint      not null default 1 comment '状态',
    `description`   varchar(512) default null comment '描述',
    `ext_info`      text         default null comment '拓展信息(JSON)',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    unique key `uk_prompt_code` (`prompt_code`),
    key `idx_category_status` (`category`, `status`)
) engine = InnoDB default charset = utf8mb4 comment ='Prompt模板表';

DROP TABLE IF EXISTS `ai_knowledge_base`;
CREATE TABLE `ai_knowledge_base`
(
    `id`              bigint auto_increment comment '主键ID',
    `create_time`     datetime     default current_timestamp not null comment '创建时间',
    `modify_time`     datetime     default current_timestamp not null on update current_timestamp comment '修改时间',
    `kb_code`         varchar(64)  not null comment '知识库编码',
    `kb_name`         varchar(128) not null comment '知识库名称',
    `embedding_model` varchar(128) default null comment 'Embedding模型',
    `description`     varchar(512) default null comment '描述',
    `doc_count`       int          not null default 0 comment '文档数量',
    `status`          tinyint      not null default 1 comment '状态',
    `ext_info`        text         default null comment '拓展信息(JSON)',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    unique key `uk_kb_code` (`kb_code`)
) engine = InnoDB default charset = utf8mb4 comment ='知识库表';

DROP TABLE IF EXISTS `ai_knowledge_document`;
CREATE TABLE `ai_knowledge_document`
(
    `id`          bigint auto_increment comment '主键ID',
    `create_time` datetime     default current_timestamp not null comment '创建时间',
    `modify_time` datetime     default current_timestamp not null on update current_timestamp comment '修改时间',
    `kb_id`       bigint       not null comment '所属知识库ID',
    `doc_code`    varchar(64)  not null comment '文档编码',
    `doc_name`    varchar(256) not null comment '文档名称',
    `doc_type`    varchar(32)  default 'TEXT' comment '类型',
    `content`     mediumtext   default null comment '文本内容',
    `file_id`     bigint       default null comment '关联二进制文件ID',
    `chunk_count` int          not null default 0 comment '分块数量',
    `status`      tinyint      not null default 1 comment '状态',
    `ext_info`    text         default null comment '拓展信息(JSON)',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    unique key `uk_kb_doc_code` (`kb_id`, `doc_code`),
    key `idx_kb_id` (`kb_id`)
) engine = InnoDB default charset = utf8mb4 comment ='知识库文档表';

DROP TABLE IF EXISTS `ai_chat_session`;
CREATE TABLE `ai_chat_session`
(
    `id`            bigint auto_increment comment '主键ID',
    `create_time`   datetime     default current_timestamp not null comment '创建时间',
    `modify_time`   datetime     default current_timestamp not null on update current_timestamp comment '修改时间',
    `session_code`  varchar(64)  not null comment '会话编码',
    `title`         varchar(256) default '新对话' comment '会话标题',
    `model_code`    varchar(64)  default null comment '模型编码',
    `user_id`       bigint       default null comment '用户ID',
    `user_type`     varchar(32)  default 'ADMIN' comment '用户类型',
    `kb_id`         bigint       default null comment '知识库ID',
    `message_count` int          not null default 0 comment '消息条数',
    `status`        tinyint      not null default 1 comment '状态',
    `ext_info`      text         default null comment '拓展信息(JSON)',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    unique key `uk_session_code` (`session_code`),
    key `idx_user` (`user_type`, `user_id`)
) engine = InnoDB default charset = utf8mb4 comment ='对话会话表';

DROP TABLE IF EXISTS `ai_chat_message`;
CREATE TABLE `ai_chat_message`
(
    `id`          bigint auto_increment comment '主键ID',
    `create_time` datetime    default current_timestamp not null comment '创建时间',
    `modify_time` datetime    default current_timestamp not null on update current_timestamp comment '修改时间',
    `session_id`  bigint      not null comment '会话ID',
    `role`        varchar(32) not null comment '角色:SYSTEM/USER/ASSISTANT/TOOL',
    `content`     mediumtext  not null comment '消息内容',
    `token_usage` int         default null comment 'token',
    `model_code`  varchar(64) default null comment '模型',
    `status`      tinyint     not null default 1 comment '状态',
    `ext_info`    text        default null comment '拓展信息(JSON)',
    primary key (`id`),
    key `idx_create_time` (`create_time`),
    key `idx_modify_time` (`modify_time`),
    key `idx_session_id` (`session_id`)
) engine = InnoDB default charset = utf8mb4 comment ='对话消息表';

-- ------------------------------------------------------------
-- al-ai-platform-biz：业务库预留（暂无业务表）
-- 后续业务数据（如业务侧 AI 生成提示词等）放此库
-- ------------------------------------------------------------
