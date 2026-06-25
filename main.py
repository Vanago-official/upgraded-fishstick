import uuid
import random
from datetime import datetime, timedelta

import psycopg2
from psycopg2.extras import execute_values
from faker import Faker


HOST = 'localhost'
USER = 'postgres'
PASSWORD = 'postgres'
DATABASE = 'library'
PORT = '5432'

MEMBERS_COUNT = 100_000
BOOKS_COUNT = 1_000
LOANS_COUNT = 1_000_000
CHUNK_SIZE = 10_000

fake = Faker()


def insert_members(cursor):
    print("Inserting into lib_members...")

    member_insert_query = """
        INSERT INTO lib_members
            (id, first_name, last_name, email, phone, address, membership_status)
        VALUES %s
    """

    member_ids = []

    for start in range(0, MEMBERS_COUNT, CHUNK_SIZE):
        current_chunk_size = min(CHUNK_SIZE, MEMBERS_COUNT - start)

        members_data = []
        for _ in range(current_chunk_size):
            member_id = str(uuid.uuid4())
            member_ids.append(member_id)

            members_data.append(
                (
                    member_id,
                    fake.first_name(),
                    fake.last_name(),
                    fake.email(),
                    fake.phone_number(),
                    fake.address(),
                    random.choice(["active", "inactive"]),
                )
            )

        execute_values(cursor, member_insert_query, members_data)
        print(f"Inserted {start + current_chunk_size} rows into lib_members...")

    print("Inserted into lib_members.")
    return member_ids


def insert_books(cursor):
    print("Inserting into lib_books...")

    book_insert_query = """
        INSERT INTO lib_books
            (title, genre, description)
        VALUES %s
        RETURNING book_id
    """

    genres = ["Fiction", "NonFiction", "Science", "History", "Fantasy"]

    books_data = [
        (
            fake.catch_phrase(),
            random.choice(genres),
            fake.text(),
        )
        for _ in range(BOOKS_COUNT)
    ]

    execute_values(cursor, book_insert_query, books_data)

    book_ids = [row[0] for row in cursor.fetchall()]

    print("Inserted into lib_books.")
    return book_ids


def insert_loans(cursor, member_ids, book_ids):
    print("Inserting into lib_loans...")

    loan_insert_query = """
        INSERT INTO lib_loans
            (loan_date, member_id, book_id)
        VALUES %s
    """

    loan_date_start = datetime.now() - timedelta(days=365 * 5)

    for start in range(0, LOANS_COUNT, CHUNK_SIZE):
        current_chunk_size = min(CHUNK_SIZE, LOANS_COUNT - start)

        loans_data = [
            (
                loan_date_start + timedelta(days=random.randint(0, 365 * 5)),
                random.choice(member_ids),
                random.choice(book_ids),
            )
            for _ in range(current_chunk_size)
        ]

        execute_values(cursor, loan_insert_query, loans_data)
        print(f"Inserted {start + current_chunk_size} rows into lib_loans...")

    print("Inserted into lib_loans.")


def main():
    connection = psycopg2.connect(
        host=HOST,
        user=USER,
        password=PASSWORD,
        dbname=DATABASE,
        port=PORT,
    )

    try:
        with connection:
            with connection.cursor() as cursor:
                member_ids = insert_members(cursor)
                book_ids = insert_books(cursor)
                insert_loans(cursor, member_ids, book_ids)

    finally:
        connection.close()


if __name__ == "__main__":
    main()