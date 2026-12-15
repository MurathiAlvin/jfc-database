# jfcdatabase — Campus Course Enrollment & Grading Portal

A hands-on Database Management Systems (DBMS) learning and teaching repository built with **MariaDB (InnoDB)**, **Python**, and **draw.io**, modeling student registration, course assignments, and term grading.

## Project Files
- `jfcdatabase.sql`: Database schema (`students`, `lecturers`, `courses`, `enrollments`), constraints, sample data, and verification queries.
- `jfcdata_base.drawio`: Entity-Relationship (ER) diagram modeling the normalized 3NF schema.
- `db_config.py`: MariaDB connection helper.
- `crud.py`: Python script demonstrating Create, Read, Update, and Delete operations.

## Entities & Relationships
- **`students`**: Student records (`student_id` PK, unique `student_code`, `full_name`, unique `email`, `program_name`).
- **`lecturers`**: Teaching staff (`lecturer_id` PK, unique `staff_code`, `full_name`, `department`).
- **`courses`**: Academic units (`course_id` PK, unique `course_code`, `title`, `credits`, `lecturer_id` FK -> `lecturers.lecturer_id`).
- **`enrollments`**: Junction table linking `students` and `courses` per `term_label`, holding `score` (`0`–`100` or `NULL`) and `grade_letter` (`A`–`F` or `NULL`).

### Key Integrity Rules
- `UNIQUE (student_id, course_id, term_label)` prevents duplicate enrollment in the same term while allowing retakes in later terms.
- `CHECK` constraints enforce positive course credits and valid score ranges/grades.

## Quick Setup
1. Import the schema into MariaDB:
   ```bash
   mariadb -u jfcuser -p < jfcdatabase.sql
   ```
2. Activate the virtual environment and run the CRUD demo:
   ```bash
   source venv/bin/activate
   python crud.py
   ```
