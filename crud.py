import mariadb
from db_config import get_connection

def create_student(code, name, email, program):
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute(
            "INSERT INTO students (student_code, full_name, email, program_name) VALUES (?, ?, ?, ?)",
            (code, name, email, program)
        )
        conn.commit()
        print(f"[CREATE] Added {name} ({code}) -> student_id={cur.lastrowid}")
    except mariadb.Error as e:
        print(f"[CREATE ERROR] {e}")
    finally:
        conn.close()

def read_enrollments():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("""
        SELECT s.student_code, s.full_name, e.term_label, c.course_code, e.score, e.grade_letter
        FROM enrollments e
        JOIN students s ON s.student_id = e.student_id
        JOIN courses c ON c.course_id = e.course_id
        ORDER BY s.student_code, e.term_label
    """)
    print("\n[READ] Enrollment & Grade Sheet:")
    for row in cur.fetchall():
        print(f"  {row[0]} | {row[1]:<15} | {row[2]} | {row[3]} | Score: {row[4]} | Grade: {row[5]}")
    conn.close()

def update_grade(student_code, course_code, term_label, score, grade):
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("""
        UPDATE enrollments e
        JOIN students s ON s.student_id = e.student_id
        JOIN courses c ON c.course_id = e.course_id
        SET e.score = ?, e.grade_letter = ?
        WHERE s.student_code = ? AND c.course_code = ? AND e.term_label = ?
    """, (score, grade, student_code, course_code, term_label))
    conn.commit()
    print(f"\n[UPDATE] Updated {student_code} {course_code} ({term_label}) -> {score} ({grade})")
    conn.close()

def delete_student(student_code):
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("DELETE FROM students WHERE student_code = ?", (student_code,))
        conn.commit()
        print(f"\n[DELETE] Removed {student_code} (rows affected: {cur.rowcount})")
    except mariadb.Error as e:
        print(f"\n[DELETE BLOCKED] {e}")
    finally:
        conn.close()

if __name__ == "__main__":
    create_student("STU-004", "Kevin Mwangi", "kevin.mwangi@jfc.ac.ke", "ICT Diploma")
    read_enrollments()
    update_grade("STU-003", "ICT-201", "2026-T2", 78.50, "B")
    read_enrollments()
    delete_student("STU-004")
    delete_student("STU-001")

