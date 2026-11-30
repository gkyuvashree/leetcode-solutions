
SELECT
    user_id,
    reaction AS dominant_reaction,
    ROUND(reaction_count / total_reactions, 2) AS reaction_ratio
FROM (
    SELECT
        user_id,
        reaction,
        COUNT(*) AS reaction_count,
        SUM(COUNT(*)) OVER (
            PARTITION BY user_id
        ) AS total_reactions,
        ROW_NUMBER() OVER (
            PARTITION BY user_id
            ORDER BY COUNT(*) DESC, reaction ASC
        ) AS rn
    FROM reactions
    GROUP BY user_id, reaction
) t
WHERE total_reactions >= 5
  AND reaction_count / total_reactions >= 0.60
  AND rn = 1
ORDER BY reaction_ratio DESC, user_id ASC;
