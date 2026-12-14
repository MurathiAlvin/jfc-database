import mariadb
import sys

def get_connection():
    try:
        return mariadb.connect(
            user="jfcuser",
            password="StrongPassword123",
            host="localhost",
            port=3306,
            database="jfcdatabase"
        )
    except mariadb.Error as e:
        print(f"Database connection error: {e}")
        sys.exit(1)

