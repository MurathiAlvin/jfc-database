-- ============================================================================
-- jfcdatabase - Campus / Course Enrollment & Grading Portal (MariaDB / InnoDB)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS jfcdatabase
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE jfcdatabase;

-- Optional: reset tables cleanly during development/learning
-- SET FOREIGN_KEY_CHECKS = 0;
-- DROP TABLE IF EXISTS enrollments, courses, lecturers, students;
-- SET FOREIGN_KEY_CHECKS = 1;

-- 1. Students (normalized entity: student identity and program)
CREATE TABLE IF NOT EXISTS students (
    student_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_code VARCHAR(20)  NOT NULL UNIQUE,
    full_name    VARCHAR(120) NOT NULL,
    email        VARCHAR(120) NOT NULL UNIQUE,
    program_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 2. Lecturers (normalized entity: teaching staff)
CREATE TABLE IF NOT EXISTS lecturers (
    lecturer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    staff_code  VARCHAR(20)  NOT NULL UNIQUE,
    full_name   VARCHAR(120) NOT NULL,
    department  VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 3. Courses (1:N from lecturers; avoids repeating lecturer details in 3NF)
CREATE TABLE IF NOT EXISTS courses (
    course_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20)  NOT NULL UNIQUE,
    title       VARCHAR(150) NOT NULL,
    credits     INT          NOT NULL,
    lecturer_id INT UNSIGNED NOT NULL,
    CONSTRAINT chk_courses_credits
        CHECK (credits > 0),
    CONSTRAINT fk_courses_lecturer
        FOREIGN KEY (lecturer_id) REFERENCES lecturers(lecturer_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 4. Enrollments (junction table for M:N between students and courses + term/grade)
CREATE TABLE IF NOT EXISTS enrollments (
    enrollment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id    INT UNSIGNED NOT NULL,
    course_id     INT UNSIGNED NOT NULL,
    term_label    VARCHAR(30)  NOT NULL,
    score         DECIMAL(5,2) NULL,
    grade_letter  CHAR(1)      NULL,
    CONSTRAINT uq_enrollment_student_course_term
        UNIQUE (student_id, course_id, term_label),
    CONSTRAINT chk_enrollments_score
        CHECK (score IS NULL OR (score >= 0 AND score <= 100)),
    CONSTRAINT chk_enrollments_grade
        CHECK (grade_letter IS NULL OR grade_letter IN ('A', 'B', 'C', 'D', 'E', 'F')),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_enrollments_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================================
-- Sample Data (Insert in dependency order: parents before children)
-- ============================================================================

INSERT IGNORE INTO students (student_code, full_name, email, program_name) VALUES
    ('STU-001', 'Amina Wanjiku', 'amina.wanjiku@jfc.ac.ke', 'ICT Diploma'),
    ('STU-002', 'Brian Otieno',  'brian.otieno@jfc.ac.ke',  'ICT Diploma'),
    ('STU-003', 'Faith Mutua',   'faith.mutua@jfc.ac.ke',   'Computer Systems');

INSERT IGNORE INTO lecturers (staff_code, full_name, department) VALUES
    ('LEC-101', 'Dr. David Kamau', 'Computing & IT'),
    ('LEC-102', 'Grace Njoroge',   'Computing & IT');

INSERT IGNORE INTO courses (course_code, title, credits, lecturer_id)
SELECT 'ICT-201', 'Database Management Systems', 4, lecturer_id
FROM lecturers WHERE staff_code = 'LEC-101';

INSERT IGNORE INTO courses (course_code, title, credits, lecturer_id)
SELECT 'ICT-204', 'Object-Oriented Programming', 4, lecturer_id
FROM lecturers WHERE staff_code = 'LEC-102';

INSERT IGNORE INTO courses (course_code, title, credits, lecturer_id)
SELECT 'ICT-209', 'Computer Networks', 3, lecturer_id
FROM lecturers WHERE staff_code = 'LEC-101';

INSERT IGNORE INTO enrollments (student_id, course_id, term_label, score, grade_letter)
SELECT s.student_id, c.course_id, '2026-T1', 84.50, 'A'
FROM students s, courses c
WHERE s.student_code = 'STU-001' AND c.course_code = 'ICT-201';

INSERT IGNORE INTO enrollments (student_id, course_id, term_label, score, grade_letter)
SELECT s.student_id, c.course_id, '2026-T1', 72.00, 'B'
FROM students s, courses c
WHERE s.student_code = 'STU-001' AND c.course_code = 'ICT-204';

INSERT IGNORE INTO enrollments (student_id, course_id, term_label, score, grade_letter)
SELECT s.student_id, c.course_id, '2026-T1', 63.00, 'C'
FROM students s, courses c
WHERE s.student_code = 'STU-002' AND c.course_code = 'ICT-201';

INSERT IGNORE INTO enrollments (student_id, course_id, term_label, score, grade_letter)
SELECT s.student_id, c.course_id, '2026-T2', NULL, NULL
FROM students s, courses c
WHERE s.student_code = 'STU-002' AND c.course_code = 'ICT-209';

INSERT IGNORE INTO enrollments (student_id, course_id, term_label, score, grade_letter)
SELECT s.student_id, c.course_id, '2026-T2', NULL, NULL
FROM students s, courses c
WHERE s.student_code = 'STU-003' AND c.course_code = 'ICT-201';

-- ============================================================================
-- Verification & Teaching Queries
-- ============================================================================

-- 1. Check tables and foreign keys
SHOW TABLES;
DESCRIBE enrollments;

-- 2. Full enrollment & grade sheet across all 4 tables
SELECT
    s.student_code,
    s.full_name     AS student_name,
    e.term_label,
    c.course_code,
    c.title         AS course_title,
    c.credits,
    l.full_name     AS lecturer_name,
    e.score,
    e.grade_letter
FROM enrollments AS e
JOIN students  AS s ON s.student_id  = e.student_id
JOIN courses   AS c ON c.course_id   = e.course_id
JOIN lecturers AS l ON l.lecturer_id = c.lecturer_id
ORDER BY s.student_code, e.term_label, c.course_code;

-- 3. Average score and enrollment count per course (NULL scores ignored by AVG)
SELECT
    c.course_code,
    c.title,
    COUNT(e.enrollment_id) AS total_enrollments,
    COUNT(e.score)         AS graded_count,
    ROUND(AVG(e.score), 2) AS avg_score
FROM courses AS c
LEFT JOIN enrollments AS e ON e.course_id = c.course_id
GROUP BY c.course_id, c.course_code, c.title
ORDER BY c.course_code;
