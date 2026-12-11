{{ config(materialized='view') }}

-- ============================================
-- Step 1: Pre-Merge Input Data
-- ============================================
-- Injected from: /home/mlogan/projects/baas/odm-2-0/studies/VEXIN-03/overrides/custom/dm/prep/prep_input.sql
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

-- ============================================
-- Step 2: Build SDTM Domain Variables
-- ============================================
SELECT
    dm_input.studyid AS STUDYID
    ,dm_input.domain AS DOMAIN
    -- Injected custom: derive_usubjid.sql
    ,CASE
    WHEN prevstudy IS NULL OR TRIM(CAST(prevstudy AS VARCHAR)) = '' THEN
        CASE
            WHEN prevsubj IS NOT NULL AND TRIM(CAST(prevsubj AS VARCHAR)) <> '' THEN
                -- ERROR: prevstudy is null but prevsubj is not
                NULL
            WHEN rescreennum_raw IS NOT NULL AND TRIM(CAST(rescreennum_raw AS VARCHAR)) <> '' THEN
                CONCAT(project, '-', rescreennum_raw)
            ELSE
                CONCAT(project, '-', subject)
        END
    ELSE
        CASE
            WHEN prevsubj IS NULL OR TRIM(CAST(prevsubj AS VARCHAR)) = '' THEN
                -- ERROR: prevstudy not null but prevsubj is null
                NULL
            ELSE
                CONCAT(prevstudy, '-', prevsubj)
        END
    END AS USUBJID
    ,dm_input.subject AS SUBJID
    ,NULL AS RFSTDTC
    ,NULL AS RFENDTC
    ,NULL AS RFXSTDTC
    ,NULL AS RFXENDTC
    ,NULL AS RFCSTDTC
    ,NULL AS RFCENDTC
    -- Injected custom: derive_rficdtc.sql
    ,{{ convert_us_date_to_iso('RFICDTC_RAW') }} AS RFICDTC
    ,NULL AS RFPENDTC
    ,NULL AS DTHDTC
    ,NULL AS DTHFL
    ,dm_input.siteid AS SITEID
    ,NULL AS INVID
    ,NULL AS INVNAM
    -- Injected custom: derive_brthdtc.sql
    ,{{ convert_us_date_to_iso('BRTHDTC_RAW') }} AS BRTHDTC
    ,NULL AS AGE  -- TODO: Derived variable AGE needs a derivation
    ,NULL AS AGEU
    ,dm_input.sex AS SEX
    -- Injected custom: derive_race.sql
    ,CASE
    WHEN COALESCE(raceoth, '') = ''
         THEN CASE
             WHEN COALESCE(race_aian, 0) + COALESCE(race_asian, 0) + COALESCE(race_black, 0) + COALESCE(race_nhpi, 0) + COALESCE(race_white, 0) > 1
                 THEN 'MULTIPLE'
             WHEN race_aian = 1 THEN 'AMERICAN INDIAN OR ALASKA NATIVE'
             WHEN race_asian = 1 THEN 'ASIAN'
             WHEN race_black = 1 THEN 'BLACK OR AFRICAN AMERICAN'
             WHEN race_nhpi = 1 THEN 'NATIVE HAWAIIAN OR OTHER PACIFIC ISLANDER'
             WHEN race_white = 1 THEN 'WHITE'
             ELSE NULL
         END
    WHEN COALESCE(raceoth, '') <> ''
         THEN CASE
             WHEN COALESCE(race_aian, 0) + COALESCE(race_asian, 0) + COALESCE(race_black, 0) + COALESCE(race_nhpi, 0) + COALESCE(race_white, 0) >= 1
                 THEN 'MULTIPLE'
             ELSE 'OTHER'
         END
    END AS RACE
    ,dm_input.ethnic AS ETHNIC
    ,dm_input.ARMCD AS ARMCD
    ,dm_input.raw_arm AS ARM
    ,NULL AS ACTARMCD  -- TODO: Derived variable ACTARMCD needs a derivation
    ,NULL AS ACTARM  -- TODO: Derived variable ACTARM needs a derivation
    ,dm_input.armnrs AS ARMNRS
    ,NULL AS ACTARMUD  -- TODO: Derived variable ACTARMUD needs a derivation
    ,dm_input.country AS COUNTRY
    -- Injected custom: derive_dmdtc.sql
    ,{{ convert_us_date_to_iso('DMDTC_RAW') }} AS DMDTC
    ,NULL AS DMDY
    ,NULL AS QVAL
    ,NULL AS DY  -- TODO: Standard derivation file missing for DY
    ,NULL AS EPOCH  -- TODO: Standard derivation file missing for EPOCH
    ,NULL AS ISSUE_FLAG_USUBJID  -- TODO: Custom derivation file missing for ISSUE_FLAG_USUBJID

FROM dm_input
