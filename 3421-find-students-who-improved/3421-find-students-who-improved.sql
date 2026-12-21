# Write your MySQL query statement below
WITH ranked_scores AS (
    SELECT
        student_id,
        subject,
        score,
        exam_date,

        FIRST_VALUE(score) OVER (
            PARTITION BY student_id, subject
            ORDER BY exam_date
        ) AS first_score,

        LAST_VALUE(score) OVER (
            PARTITION BY student_id, subject
            ORDER BY exam_date
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND UNBOUNDED FOLLOWING
        ) AS latest_score,

        ROW_NUMBER() OVER (
            PARTITION BY student_id, subject
            ORDER BY exam_date
        ) AS rn,

        COUNT(*) OVER (
            PARTITION BY student_id, subject
        ) AS exam_count

    FROM Scores
)

SELECT
    student_id,
    subject,
    first_score,
    latest_score
FROM ranked_scores
WHERE rn = 1
  AND exam_count >= 2
  AND first_score < latest_score;