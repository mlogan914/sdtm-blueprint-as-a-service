WITH randomized_arm AS (
    SELECT subject, armcd, raw_arm
    FROM {{ ref('raw_ds') }}
    WHERE dsdecod = 'RANDOMIZED'
),

dm_input AS (
    SELECT
        dm.*,
        arm.armcd,
        arm.raw_arm,
        CASE
            WHEN arm.armcd IS NULL AND EXISTS (
                SELECT 1
                FROM {{ ref('raw_ds') }} ds
                WHERE ds.subject = dm.subject
                  AND ds.dsdecod = 'SCREEN FAILURE'
            ) THEN 'SCREEN FAILURE'
        END AS armnrs
    FROM {{ ref('raw_dm') }} dm
    LEFT JOIN randomized_arm arm ON dm.subject = arm.subject
)
