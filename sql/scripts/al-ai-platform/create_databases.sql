-- AL AI Platform 建库脚本
-- 执行前请确认 MySQL 8.0+，字符集 utf8mb4

CREATE DATABASE IF NOT EXISTS `al-ai-platform-common`
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_0900_ai_ci;

CREATE DATABASE IF NOT EXISTS `al-ai-platform-user`
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_0900_ai_ci;

CREATE DATABASE IF NOT EXISTS `al-ai-platform-biz`
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_0900_ai_ci;
