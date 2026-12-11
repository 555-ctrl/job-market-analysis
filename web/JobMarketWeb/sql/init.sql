-- 岗位主表
CREATE DATABASE IF NOT EXISTS job_market DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE job_market;

CREATE TABLE IF NOT EXISTS jobs (
  job_id VARCHAR(64) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  company_name VARCHAR(255),
  location VARCHAR(255),
  city VARCHAR(128),
  state VARCHAR(32),
  salary_yearly DECIMAL(12,2),
  salary_min DECIMAL(12,2),
  salary_max DECIMAL(12,2),
  is_remote TINYINT DEFAULT 0,
  schedule_type VARCHAR(64),
  posted_at VARCHAR(64),
  description TEXT,
  skills_count INT DEFAULT 0,
  INDEX idx_city (city),
  INDEX idx_salary (salary_yearly),
  INDEX idx_remote (is_remote)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS skills (
  skill_id INT AUTO_INCREMENT PRIMARY KEY,
  skill_name VARCHAR(64) UNIQUE NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS job_skills (
  id INT AUTO_INCREMENT PRIMARY KEY,
  job_id VARCHAR(64) NOT NULL,
  skill_id INT NOT NULL,
  FOREIGN KEY (job_id) REFERENCES jobs(job_id) ON DELETE CASCADE,
  FOREIGN KEY (skill_id) REFERENCES skills(skill_id) ON DELETE CASCADE,
  UNIQUE KEY uk_job_skill (job_id, skill_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE OR REPLACE VIEW v_job_salary AS
SELECT j.job_id, j.title, j.company_name, j.city, j.salary_yearly, j.is_remote,
       GROUP_CONCAT(s.skill_name SEPARATOR ', ') AS skills
FROM jobs j
LEFT JOIN job_skills js ON j.job_id = js.job_id
LEFT JOIN skills s ON js.skill_id = s.skill_id
GROUP BY j.job_id;

-- 少量测试数据（可选）
INSERT IGNORE INTO jobs(job_id,title,company_name,city,salary_yearly,is_remote,skills_count) VALUES
('demo001','Data Analyst','Demo Corp','New York',95000,0,3),
('demo002','Senior Data Analyst','Sample Inc','Remote',120000,1,4);
INSERT IGNORE INTO skills(skill_name) VALUES ('sql'),('python'),('excel'),('tableau');
INSERT IGNORE INTO job_skills(job_id,skill_id)
SELECT 'demo001', skill_id FROM skills WHERE skill_name IN ('sql','python','excel');
INSERT IGNORE INTO job_skills(job_id,skill_id)
SELECT 'demo002', skill_id FROM skills WHERE skill_name IN ('sql','python','excel','tableau');
