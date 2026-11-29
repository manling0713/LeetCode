# Write your MySQL query statement below
# GROUP BY book_id HAVING COUNT(session_id) >= 5
#    AND MAX(rating) >= 4 AND MIN(rating) <= 2
# MAX(rating) - MIN(rating) AS rating_spread
# SUM(CASE WHEN rating >= 4 OR rating <= 2 THEN 1 ELSE 0 END)/COUNT(session_id) AS polarization_score 
# HAVING polarization_score >= 0.6
WITH valid_books AS(
    SELECT book_id
    FROM reading_sessions
    GROUP BY book_id
    HAVING COUNT(session_id) >= 5
        AND MAX(session_rating) >= 4 
        AND MIN(session_rating) <= 2
)
SELECT b.book_id
    , title
    , author
    , genre
    , pages
    , MAX(session_rating) - MIN(session_rating) AS rating_spread
    , ROUND(SUM(CASE WHEN session_rating >= 4 OR session_rating <= 2 THEN 1 ELSE 0 END)/COUNT(session_id), 2) AS polarization_score 
FROM valid_books v
LEFT JOIN reading_sessions r
ON v.book_id = r.book_id
LEFT JOIN books b
ON v.book_id = b.book_id
GROUP BY 1,2,3,4,5
HAVING ROUND(SUM(CASE WHEN session_rating >= 4 OR session_rating <= 2 THEN 1 ELSE 0 END)/COUNT(session_id), 2) >= 0.6
ORDER BY polarization_score DESC, title DESC