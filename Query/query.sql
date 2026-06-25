DROP INDEX IF EXISTS idx_loans_loan_date;
DROP INDEX IF EXISTS idx_loans_book_id;
DROP INDEX IF EXISTS idx_loans_member_id;
DROP INDEX IF EXISTS idx_members_status;
-- EXPLAIN ANALYZE
SELECT (
        SELECT genre || ': ' || cnt
        FROM (
                SELECT b.genre,
                    COUNT(*) AS cnt
                FROM lib_loans l
                    JOIN lib_books b ON l.book_id = b.book_id
                    JOIN lib_members m ON l.member_id = m.id
                WHERE l.loan_date > DATE '2023-01-01'
                    AND m.membership_status = 'active'
                GROUP BY b.genre
            ) sq
        WHERE cnt = (
                SELECT MAX(cnt)
                FROM (
                        SELECT COUNT(*) AS cnt
                        FROM lib_loans l
                            JOIN lib_books b ON l.book_id = b.book_id
                            JOIN lib_members m ON l.member_id = m.id
                        WHERE l.loan_date > DATE '2023-01-01'
                            AND m.membership_status = 'active'
                        GROUP BY b.genre
                    ) sq2
            )
        LIMIT 1
    ) AS genre_with_most_loans,
    (
        SELECT genre || ': ' || cnt
        FROM (
                SELECT b.genre,
                    COUNT(*) AS cnt
                FROM lib_loans l
                    JOIN lib_books b ON l.book_id = b.book_id
                    JOIN lib_members m ON l.member_id = m.id
                WHERE l.loan_date > DATE '2023-01-01'
                    AND m.membership_status = 'active'
                GROUP BY b.genre
            ) sq
        WHERE cnt = (
                SELECT MIN(cnt)
                FROM (
                        SELECT COUNT(*) AS cnt
                        FROM lib_loans l
                            JOIN lib_books b ON l.book_id = b.book_id
                            JOIN lib_members m ON l.member_id = m.id
                        WHERE l.loan_date > DATE '2023-01-01'
                            AND m.membership_status = 'active'
                        GROUP BY b.genre
                    ) sq2
            )
        LIMIT 1
    ) AS genre_with_fewest_loans;
--optimized
CREATE INDEX IF NOT EXISTS idx_loans_loan_date ON lib_loans(loan_date);
CREATE INDEX IF NOT EXISTS idx_loans_book_id ON lib_loans(book_id);
CREATE INDEX IF NOT EXISTS idx_loans_member_id ON lib_loans(member_id);
CREATE INDEX IF NOT EXISTS idx_members_status ON lib_members(membership_status);
-- EXPLAIN ANALYZE
WITH filtered_loans AS (
    SELECT l.loan_id,
        b.genre
    FROM lib_loans l
        JOIN lib_books b ON l.book_id = b.book_id
        JOIN lib_members m ON l.member_id = m.id
    WHERE l.loan_date > DATE '2023-01-01'
        AND m.membership_status = 'active'
),
genre_counts AS (
    SELECT genre,
        COUNT(*) AS cnt
    FROM filtered_loans
    GROUP BY genre
)
SELECT (
    SELECT genre || ': ' || cnt
    FROM genre_counts
    ORDER BY cnt DESC
    LIMIT 1
) AS genre_with_most_loans,
(
    SELECT genre || ': ' || cnt
    FROM genre_counts
    ORDER BY cnt ASC
    LIMIT 1
) AS genre_with_fewest_loans;