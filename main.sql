%sql

WITH random_cte_01 AS (
    SELECT show_id FROM VALUES
       ('100001') , ('100002') , ('100003') , ('100004') , ('100005') , ('100006') , ('100007') , ('100008') , ('100009') , ('100010') , ('100011') , ('100012') , ('100013') , ('100014') , ('100015') , ('100016') , ('100017') , ('100018') , ('100019') , ('100020') , ('100021') , ('100022') , ('100023') , ('100024') , ('100025') , ('100026') , ('100027') , ('100028') , ('100029') , ('100030') , ('100031') , ('100032') , ('100033') , ('100034') , ('100035') , ('100036') , ('100037') , ('100038') , ('100039') , ('100040') , ('100041') , ('100042') , ('100043') , ('100044') , ('100045') , ('100046') , ('100047') , ('100048') , ('100049') , ('100050') , ('100051') , ('100052') , ('100053') , ('100054') , ('100055') , ('100056') , ('100057') , ('100058') , ('100059') , ('100060') , ('100061') , ('100062') , ('100063') , ('100064') , ('100065') , ('100066') , ('100067') , ('100068') , ('100069') , ('100070') , ('100071') , ('100072') , ('100073') , ('100074') , ('100075') , ('100076') , ('100077') , ('100078') , ('100079') , ('100080') , ('100081') , ('100082') , ('100083') , ('100084') , ('100085') , ('100086') , ('100087') , ('100088') , ('100089') , ('100088') , ('100090') , ('100091') , ('100092') , ('100093') , ('100094') , ('100095') , ('100096') , ('100097') , ('100098') , ('100099') , ('100100') , ('100101') , ('100102') , ('100103') , ('100104') , ('100105') , ('100106') , ('100107') , ('100108') , ('100109') , ('100110') , ('100111') , ('100112') , ('100113') , ('100114') , ('100115') , ('100116') , ('100117') , ('100118') , ('100119') , ('100120') , ('100121') , ('100122') , ('100123') , ('100124') , ('100125') , ('100126') , ('100127') , ('100128') , ('100129') , ('100130') , ('100131') , ('100132') , ('100133') , ('100134') , ('100135') , ('100136') , ('100137') , ('100138') , ('100139') , ('100140') , ('100141') , ('100142') , ('100143') , ('100144') , ('100145') , ('100146') , ('100147') , ('100148') , ('100149') , ('100150') , ('100151') , ('100152') , ('100153') , ('100154') , ('100155') , ('100156') , ('100157') , ('100158') , ('100159') , ('100160') , ('100161') , ('100162') , ('100163') , ('100164') , ('100165') , ('100166') , ('100167') , ('100168') , ('100169') , ('100170') , ('100171') , ('100172') , ('100173') , ('100174') , ('100175') , ('100176') , ('100177') , ('100178') , ('100179') , ('100180') , ('100181') , ('100182') , ('100183') , ('100184') , ('100185') , ('100186') , ('100187') , ('100188') , ('100189') , ('100190') , ('100191') , ('100192') , ('100193') , ('100194') , ('100195') , ('100196') , ('100197') , ('100198') , ('100199') , ('100200') , ('100201') , ('100202') , ('100203') , ('100204') , ('100205') , ('100206') , ('100207') , ('100208') , ('100209') , ('100210') , ('100211') , ('100212') , ('100213') , ('100214') , ('100215') , ('100216') , ('100217') , ('100218') , ('100219') , ('100220') , ('100221') , ('100222') , ('100223') , ('100224') , ('100225') , ('100226') , ('100227') , ('100228')

    AS t(show_id)
),

silver_mango_meta AS (
    SELECT
        sl.show_id,
        MIN(s.story_launch_date)          AS show_launch_date,
        AVG(s.duration)                   AS avg_ep_length,
        MAX(s.show_title)                 AS show_title,
        MAX(s.genre)                      AS genre
    FROM random_cte_01 sl
    JOIN blue_whale_db.alpha_schema.fact_crimson_panda s
        ON s.show_id = sl.show_id
    GROUP BY sl.show_id
),

nebula_activity_raw AS (
    -- episode-level activity joined to device dimension (1 device = 1 row, no fan-out)
    SELECT
         u.date,
         u.device_id,
        u.show_id,
        u.show_title,
        u.show_genre,
        m.show_launch_date ,
        sum(revenue_usd ) as rev , 
        u.episode_number,
        FLOOR(u.show_length_till_story - (u.story_length / 3600.0)) AS starting_hour , 
        sum(u.playtime) as pt,
        sum(u.total_coins_burned) as total_coins_burned,
        min(u.user_show_start_date) as user_show_start_date ,
        min(u.user_show_start_ts) as user_show_start_ts ,

        CASE WHEN  lower(u.user_show_start_module_name) LIKE 'new arrivals%' THEN 1 ELSE 0 END AS new_arrival,
        current_date as data_as_of_timestamp , 
        
        CASE WHEN u.user_revenue_tag_as_of_show_start IN ('Whales','Super Whales','Blue Whales','Super Blue Whales') THEN 'Whales+' ELSE 'Whales-' END AS revenue_tag, 
        d.team                     AS locale,
        d.gender                                   AS gender,
        d.age , 
       
        d.first_listening_show_id
    FROM blue_whale_db.alpha_schema.summary_velvet_fox u
    JOIN silver_mango_meta m
        ON u.show_id = m.show_id
    LEFT JOIN blue_whale_db.beta_schema.dim_cobalt_otter d
        ON u.device_id = d.device_id
    WHERE u.show_id IN (SELECT show_id FROM random_cte_01)
     
      AND u.date >= m.show_launch_date
      and u.first_listening_show_id != u.show_id 
    
      group by all 
    
), 
amber_quartz_rollup AS (
   SELECT
    device_id,
    show_id,
    MAX(show_title) AS show_title,
    MAX(show_genre) AS show_genre,
    MAX(revenue_tag) AS revenue_tag,
    MIN(user_show_start_date) AS user_show_start_date,
    MAX(show_launch_date) AS show_launch_date,
    MAX(gender) AS gender,
    MAX(locale) AS locale,
    max(new_arrival) as new_arrival , 
    min(user_show_start_ts) as user_show_start_ts , 
    max(data_as_of_timestamp) as data_as_of_timestamp , 
    MAX(age) AS age,
    MAX(first_listening_show_id) AS first_listening_show_id,
   
   
    sum(case when datediff(date, user_show_start_date) between 0 and 2 then pt else 0 end) as pt_d3,
sum(case when datediff(date, user_show_start_date) between 0 and 6 then pt else 0 end) as pt_d7,
sum(case when datediff(date, user_show_start_date) between 0 and 14 then pt else 0 end) as pt_d15,
sum(case when datediff(date, user_show_start_date) between 0 and 29  then pt else 0 end) as pt_d30,
sum(case when datediff(date, user_show_start_date) between 0 and 19 then pt else 0 end) as pt_d20,

sum(case when datediff(date, user_show_start_date) between 0 and 44 then pt else 0 end) as pt_d45,
sum(case when datediff(date, user_show_start_date) between 0 and 59  then pt else 0 end) as pt_d60,
sum(case when datediff(date, user_show_start_date) between 0 and 89  then pt else 0 end) as pt_d90,
sum(case when datediff(date, user_show_start_date) between 0 and 104 then pt else 0 end) as pt_d105,
sum(case when datediff(date, user_show_start_date) between 0 and 119 then pt else 0 end) as pt_d120,
sum(case when datediff(date, user_show_start_date) between 0 and 209 then pt else 0 end) as pt_d210,
sum(case when datediff(date, user_show_start_date) between 0 and 6 then rev  else 0 end) as coinsd7 , 
sum(case when datediff(date, user_show_start_date) between 0 and 14 then rev  else 0 end) as coinsd15 ,

sum(case when datediff(date, user_show_start_date) between 0 and 6 then rev  else 0 end) as rev_d7 , 
sum(case when datediff(date, user_show_start_date) between 0 and 14 then rev  else 0 end) as rev_d15 ,
sum(pt ) as total_pt ,
sum(case WHEN DATEDIFF(date, user_show_start_date)  BETWEEN 0 AND 2  and episode_number >= 5 THEN pt  ELSE 0 END) AS pt_d3_ep5,
sum(case when datediff(date, user_show_start_date) between 0 and 6  and episode_number >= 18  then pt else 0 end) as pt_d7_ep18,
sum(case when datediff(date, user_show_start_date) between 0 and 6  and episode_number >= 30  then pt else 0 end) as pt_d7_ep30,
sum(case when datediff(date, user_show_start_date) between 0 and 6  and episode_number >= 60  then pt else 0 end) as pt_d7_ep60,
sum(case when datediff(date, user_show_start_date) between 0 and 14 and episode_number >= 60  then pt else 0 end) as pt_d15_ep60,
sum(case when datediff(date, user_show_start_date) between 0 and 14 and episode_number >= 100 then pt else 0 end) as pt_d15_ep100,
sum(case when datediff(date, user_show_start_date) between 0 and 14 and episode_number >= 120 then pt else 0 end) as pt_d15_ep120,
sum(case when datediff(date, user_show_start_date) between 0 and 29 and episode_number >= 120 then pt else 0 end) as pt_d30_ep120,
sum(case when datediff(date, user_show_start_date) between 0 and 29 and episode_number >= 150 then pt else 0 end) as pt_d30_ep150,
sum(case when datediff(date, user_show_start_date) between 0 and 29 and episode_number >= 180 then pt else 0 end) as pt_d30_ep180,
sum(case when datediff(date, user_show_start_date) between 0 and 29 and episode_number >= 210 then pt else 0 end) as pt_d30_ep210,
sum(case when datediff(date, user_show_start_date) between 0 and 59 and episode_number >= 180 then pt else 0 end) as pt_d60_ep180,
sum(case when datediff(date, user_show_start_date) between 0 and 59 and episode_number >= 300 then pt else 0 end) as pt_d60_ep300,
sum(case when datediff(date, user_show_start_date) between 0 and 59 and episode_number >= 350 then pt else 0 end) as pt_d60_ep350 , 
sum(case when datediff(date, user_show_start_date) between 0 and 89  and episode_number >= 400 then pt else 0 end) as pt_d90_ep400,
sum(case when datediff(date, user_show_start_date) between 0 and 89  and episode_number >= 500 then pt else 0 end) as pt_d90_ep500,
sum(case when datediff(date, user_show_start_date) between 0 and 119 and episode_number >= 500 then pt else 0 end) as pt_d120_ep500,
sum(case when datediff(date, user_show_start_date) between 0 and 119 and episode_number >= 600 then pt else 0 end) as pt_d120_ep600, 



max(case when starting_hour >= 4 and datediff(date,user_show_start_date) <= 2 then 1 else 0 end)
as d3_h5_sthr,


max(case when starting_hour >= 9 and datediff(date,user_show_start_date) <= 6 then 1 else 0 end)
as d7_h10_sthr,

max(case when starting_hour >= 19 and datediff(date,user_show_start_date) <= 19 then 1 else 0 end)
as d20_h20_sthr,

max(case when starting_hour >= 29 and datediff(date,user_show_start_date) <= 44 then 1 else 0 end)
as d45_h30_sthr,

max(case when starting_hour >= 39 and datediff(date,user_show_start_date) <= 59 then 1 else 0 end)
as d60_h40_sthr,

max(case when starting_hour >= 59 and datediff(date,user_show_start_date) <= 89 then 1 else 0 end)
as d90_h60_sthr,

max(case when starting_hour >= 79 and datediff(date,user_show_start_date) <= 89 then 1 else 0 end)
as d90_h80_sthr,

max(case when starting_hour >= 79 and datediff(date,user_show_start_date) <= 119 then 1 else 0 end)
as d120_h80_sthr,

max(case when starting_hour >= 99 and datediff(date,user_show_start_date) <= 104 then 1 else 0 end)
as d105_h100_sthr,

max(case when starting_hour >= 199 and datediff(date,user_show_start_date) <= 209 then 1 else 0 end)
as d210_h200_sthr


 
    from nebula_activity_raw 
    group by 1, 2 
), 
jade_falcon_flags AS (
    SELECT
    device_id,
    show_id,
    MAX(show_title) AS show_title,
    MAX(show_genre) AS show_genre,
    MAX(revenue_tag) AS revenue_tag,--whale+
    MIN(user_show_start_date) AS user_show_start_date,
    min(user_show_start_ts) as user_show_start_ts , 
    MAX(show_launch_date) AS show_launch_date,
       max(data_as_of_timestamp) as data_as_of_timestamp , 
    MAX(gender) AS gender,
    MAX(locale) AS locale,
    MAX(age) AS age,
    MAX(first_listening_show_id) AS first_listening_show_id,
   
max(case when new_arrival = 1 then 1 else 0 end) as new_arr_flag ,
 
max(case when revenue_tag = 'Whales+' then 1 else 0 end) as whale_plus_flag ,
      
       max(case when total_pt >= 180  then 1 else 0  end ) as true_ldau_flag ,
    
   
     max(case when pt_d7 >= 180 and  datediff(current_date, user_show_start_date) >= 7  then 1 else 0  end ) as true_ldau_d7_flag , 
     max(case when pt_d15 >= 180 and  datediff(current_date, user_show_start_date) >= 15  then 1 else 0  end ) as true_ldau_d15_flag , 
     max(case when pt_d7 >= 3200 and  datediff(current_date, user_show_start_date) >= 7  then 1 else 0  end ) as activated_d7_flag , 
     max(case when pt_d15 >= 3200 and  datediff(current_date, user_show_start_date) >= 15  then 1 else 0  end ) as activated_d15_flag , 
     max(case when coinsd7 >= 50 and  datediff(current_date, user_show_start_date) >= 7  then 1 else 0  end ) as converted_d7_50_flag ,
     max(case when coinsd15 >= 50 and  datediff(current_date, user_show_start_date) >= 15  then 1 else 0  end ) as converted_d15_50_flag , 
     max(rev_d7)  , 
     max( rev_d15)   , 
     
     max(case when datediff(current_date, user_show_start_date) >= 3  and pt_d3 >= 180  then 1 else 0  end) as d3_mat_tldau ,
     

max(case when datediff(current_date, user_show_start_date) >= 7   and pt_d7   >= 180  then 1 else 0 end) as d7_mat_tldau ,

max(case when datediff(current_date, user_show_start_date) >= 15  and pt_d15  >= 180  then 1 else 0 end) as d15_mat_tldau ,

max(case when datediff(current_date, user_show_start_date) >= 30  and pt_d30  >= 180  then 1 else 0 end) as d30_mat_tldau ,

max(case when datediff(current_date, user_show_start_date) >= 60  and pt_d60  >= 180  then 1 else 0 end) as d60_mat_tldau ,

max(case when datediff(current_date, user_show_start_date) >= 90  and pt_d90  >= 180  then 1 else 0 end) as d90_mat_tldau ,

MAX(CASE WHEN DATEDIFF(current_date, user_show_start_date) >= 20
              AND pt_d20 >= 180
         THEN 1 ELSE 0 END) AS d20_mat_tldau,

MAX(CASE WHEN DATEDIFF(current_date, user_show_start_date) >= 45
              AND pt_d45 >= 180
         THEN 1 ELSE 0 END) AS d45_mat_tldau,

MAX(CASE WHEN DATEDIFF(current_date, user_show_start_date) >= 105
              AND pt_d105 >= 180
         THEN 1 ELSE 0 END) AS d105_mat_tldau,

MAX(CASE WHEN DATEDIFF(current_date, user_show_start_date) >= 210
              AND pt_d210 >= 180
         THEN 1 ELSE 0 END) AS d210_mat_tldau,

max(case when datediff(current_date, user_show_start_date) >= 120 and pt_d120 >= 180  then 1 else 0 end) as d120_mat_tldau ,
max(case when datediff(current_date, user_show_start_date) >=3 and pt_d3_ep5 >= 30 then 1 else 0   end) as d3_ep5_flag  ,


max(case when datediff(current_date, user_show_start_date) >= 7   and pt_d7_ep18     >= 30 then 1 else 0 end) as d7_ep18_flag ,
max(case when datediff(current_date, user_show_start_date) >= 7   and pt_d7_ep30     >= 30 then 1 else 0 end) as d7_ep30_flag ,
max(case when datediff(current_date, user_show_start_date) >= 7   and pt_d7_ep60     >= 30 then 1 else 0 end) as d7_ep60_flag ,
max(case when datediff(current_date, user_show_start_date) >= 15  and pt_d15_ep60    >= 30 then 1 else 0 end) as d15_ep60_flag ,
max(case when datediff(current_date, user_show_start_date) >= 15  and pt_d15_ep100   >= 30 then 1 else 0 end) as d15_ep100_flag ,
max(case when datediff(current_date, user_show_start_date) >= 15  and pt_d15_ep120   >= 30 then 1 else 0 end) as d15_ep120_flag ,
max(case when datediff(current_date, user_show_start_date) >= 30  and pt_d30_ep120   >= 30 then 1 else 0 end) as d30_ep120_flag ,
max(case when datediff(current_date, user_show_start_date) >= 30  and pt_d30_ep150   >= 30 then 1 else 0 end) as d30_ep150_flag ,
max(case when datediff(current_date, user_show_start_date) >= 30  and pt_d30_ep180   >= 30 then 1 else 0 end) as d30_ep180_flag ,
max(case when datediff(current_date, user_show_start_date) >= 30  and pt_d30_ep210   >= 30 then 1 else 0 end) as d30_ep210_flag ,
max(case when datediff(current_date, user_show_start_date) >= 60  and pt_d60_ep180   >= 30 then 1 else 0 end) as d60_ep180_flag ,
max(case when datediff(current_date, user_show_start_date) >= 60  and pt_d60_ep300   >= 30 then 1 else 0 end) as d60_ep300_flag ,
max(case when datediff(current_date, user_show_start_date) >= 60  and pt_d60_ep350   >= 30 then 1 else 0 end) as d60_ep350_flag ,
max(case when datediff(current_date, user_show_start_date) >= 90  and pt_d90_ep400   >= 30 then 1 else 0 end) as d90_ep400_flag ,
max(case when datediff(current_date, user_show_start_date) >= 90  and pt_d90_ep500   >= 30 then 1 else 0 end) as d90_ep500_flag ,
max(case when datediff(current_date, user_show_start_date) >= 120 and pt_d120_ep500  >= 30 then 1 else 0 end) as d120_ep500_flag ,
max(case when datediff(current_date, user_show_start_date) >= 120 and pt_d120_ep600  >= 30 then 1 else 0 end) as d120_ep600_flag  , 

max(case when d3_h5_sthr = 1 and datediff(current_date,user_show_start_date) >= 3 and pt_d3 >= 30 then 1 else 0 end)
as d3_h5_flag,

max(case when d7_h10_sthr = 1 and datediff(current_date,user_show_start_date) >= 7 and pt_d7 >= 30 then 1 else 0 end)
as d7_h10_flag,

max(case when d20_h20_sthr = 1 and datediff(current_date,user_show_start_date) >= 20 and pt_d20 >= 30 then 1 else 0 end)
as d20_h20_flag,

max(case when d45_h30_sthr = 1 and datediff(current_date,user_show_start_date) >= 45 and pt_d45 >= 30 then 1 else 0 end)
as d45_h30_flag,

max(case when d60_h40_sthr = 1 and datediff(current_date,user_show_start_date) >= 60 and pt_d60 >= 30 then 1 else 0 end)
as d60_h40_flag,

max(case when d90_h60_sthr = 1 and datediff(current_date,user_show_start_date) >= 90 and pt_d90 >= 30 then 1 else 0 end)
as d90_h60_flag,

max(case when d90_h80_sthr = 1 and datediff(current_date,user_show_start_date) >= 90 and pt_d90 >= 30 then 1 else 0 end)
as d90_h80_flag,

max(case when d120_h80_sthr = 1 and datediff(current_date,user_show_start_date) >= 120 and pt_d120 >= 30 then 1 else 0 end)
as d120_h80_flag,

max(case when d105_h100_sthr = 1 and datediff(current_date,user_show_start_date) >= 105 and pt_d105 >= 30 then 1 else 0 end)
as d105_h100_flag,

max(case when d210_h200_sthr = 1 and datediff(current_date,user_show_start_date) >= 210 and pt_d210 >= 30 then 1 else 0 end)
as d210_h200_flag





    from  amber_quartz_rollup 
    group by 1, 2 
    
)    ,






obsidian_lynx_cast AS (
    SELECT
        b.*,
        TRY_CAST(b.user_show_start_ts AS TIMESTAMP) AS start_ts,
        TRY_CAST(b.`max(rev_d7)` AS DOUBLE) AS revenue_d7,
        TRY_CAST(b.`max(rev_d15)` AS DOUBLE) AS revenue_d15
    FROM jade_falcon_flags  b
),


coral_reef_dim AS (
    SELECT -- getting all 8 locales for one show . does nothing wrong but should be fixeed . ak sukrit once 
        locale,
        show_id,
        MAX(show_title) AS show_title,
        MAX(show_genre) AS genre,
        MAX(show_launch_date) AS show_launch_date,
        MAX(data_as_of_timestamp) AS cohort_observed_at
    FROM obsidian_lynx_cast
    GROUP BY locale, show_id
),


topaz_prism_grid AS (
    SELECT 'ALL' AS gender_filter, 'ALL' AS arrival_filter
    UNION ALL SELECT 'MALE',   'ALL'
    UNION ALL SELECT 'FEMALE', 'ALL'
    UNION ALL SELECT 'ALL',    'YES'
    UNION ALL SELECT 'MALE',   'YES'
    UNION ALL SELECT 'FEMALE', 'YES'
),


violet_nova_buckets AS (
    SELECT 'INITIAL' AS stage, 250 AS cohort_n
    UNION ALL SELECT 'INITIAL', 500
    UNION ALL SELECT 'INITIAL', 1000
    UNION ALL SELECT 'LATEST',  500
    UNION ALL SELECT 'LATEST',  1000
    UNION ALL SELECT 'OVERALL', 0
),

-- 4. Filter first, then rank separately inside each show and segment.
-- NULL start timestamps sort last and are excluded from INITIAL/LATEST below;
-- they remain eligible for OVERALL. device_id makes ties deterministic.
emerald_wolf_ranked AS (
    SELECT
        b.*,
        s.gender_filter,
        s.arrival_filter,
        ROW_NUMBER() OVER (
            PARTITION BY b.locale, b.show_id, s.gender_filter, s.arrival_filter
            ORDER BY CASE WHEN b.start_ts IS NULL THEN 1 ELSE 0 END,
                     b.start_ts ASC, b.device_id ASC
        ) AS first_rank,
        ROW_NUMBER() OVER (
            PARTITION BY b.locale, b.show_id, s.gender_filter, s.arrival_filter
            ORDER BY CASE WHEN b.start_ts IS NULL THEN 1 ELSE 0 END,
                     b.start_ts DESC, b.device_id DESC
        ) AS latest_rank
    FROM obsidian_lynx_cast b
    CROSS JOIN topaz_prism_grid s
    WHERE b.true_ldau_flag = 1
      AND b.new_arr_flag IN (0, 1)
      AND UPPER(TRIM(b.gender)) IN ('MALE', 'FEMALE')
      AND (s.gender_filter = 'ALL' OR UPPER(TRIM(b.gender)) = s.gender_filter)
      AND (s.arrival_filter = 'ALL' OR b.new_arr_flag = 1)
), 

-- Report users who cannot be chronologically ranked for each segment.
crimson_orbit_unranked AS ( 
    SELECT locale, show_id, gender_filter, arrival_filter,
           SUM(CASE WHEN start_ts IS NULL THEN 1 ELSE 0 END) AS unrankable_users
    FROM emerald_wolf_ranked
    GROUP BY locale, show_id, gender_filter, arrival_filter
),

-- 5. Pick first N, last N, or every user for OVERALL.
sapphire_hawk_cohorts AS (
    SELECT r.*, c.stage, c.cohort_n
    FROM emerald_wolf_ranked r
    CROSS JOIN violet_nova_buckets c
    WHERE c.stage = 'OVERALL'
       OR (r.start_ts IS NOT NULL AND c.stage = 'INITIAL' AND r.first_rank <= c.cohort_n)
       OR (r.start_ts IS NOT NULL AND c.stage = 'LATEST'  AND r.latest_rank <= c.cohort_n)
),

-- Count selected users before computing metrics; this identifies short cohorts.
copper_raven_counts AS (
    SELECT locale, show_id, gender_filter, arrival_filter, stage, cohort_n,
           COUNT(*) AS selected_users
    FROM sapphire_hawk_cohorts
    GROUP BY locale, show_id, gender_filter, arrival_filter, stage, cohort_n
),

-- An INITIAL cohort that has not reached its requested size has no final metrics.
/*metric_users AS (
    SELECT u.*
    FROM sapphire_hawk_cohorts u
    JOIN copper_raven_counts c
      ON  u.locale = c.locale
      AND u.show_id = c.show_id
      AND u.gender_filter = c.gender_filter
      AND u.arrival_filter = c.arrival_filter
      AND u.stage = c.stage
      AND u.cohort_n = c.cohort_n
    WHERE u.stage IN ('OVERALL', 'LATEST')
       OR (
           u.stage = 'INITIAL'
           AND c.selected_users = u.cohort_n
       )
),*/

-- 6. Aggregate mature-user denominators, outcomes and windowed revenue.



opal_tiger_eligible AS (
    SELECT u.*
    FROM sapphire_hawk_cohorts u
),


zenith_bear_metrics AS (
    SELECT
        locale,
        show_id,
        gender_filter,
        arrival_filter,
        stage,
        cohort_n,

        COUNT(*) AS metric_users,

        SUM(CASE WHEN whale_plus_flag = 1
                 THEN 1 ELSE 0 END) AS whale_plus_numerator,

        SUM(CASE WHEN whale_plus_flag IS NULL
                 THEN 1 ELSE 0 END) AS missing_whale_flags,

        -- Mature true-LDAU denominators.
        SUM(CASE WHEN d3_mat_tldau   = 1 THEN 1 ELSE 0 END) AS d3_den,
        SUM(CASE WHEN d7_mat_tldau   = 1 THEN 1 ELSE 0 END) AS d7_den,
        SUM(CASE WHEN d15_mat_tldau  = 1 THEN 1 ELSE 0 END) AS d15_den,
        SUM(CASE WHEN d20_mat_tldau  = 1 THEN 1 ELSE 0 END) AS d20_den,
        SUM(CASE WHEN d30_mat_tldau  = 1 THEN 1 ELSE 0 END) AS d30_den,
        SUM(CASE WHEN d45_mat_tldau  = 1 THEN 1 ELSE 0 END) AS d45_den,
        SUM(CASE WHEN d60_mat_tldau  = 1 THEN 1 ELSE 0 END) AS d60_den,
        SUM(CASE WHEN d90_mat_tldau  = 1 THEN 1 ELSE 0 END) AS d90_den,
        SUM(CASE WHEN d105_mat_tldau = 1 THEN 1 ELSE 0 END) AS d105_den,
        SUM(CASE WHEN d120_mat_tldau = 1 THEN 1 ELSE 0 END) AS d120_den,
        SUM(CASE WHEN d210_mat_tldau = 1 THEN 1 ELSE 0 END) AS d210_den,

        -- Activation and conversion.
        SUM(CASE WHEN d7_mat_tldau = 1 AND activated_d7_flag = 1
                 THEN 1 ELSE 0 END) AS activated_d7_numerator,

        SUM(CASE WHEN d15_mat_tldau = 1 AND activated_d15_flag = 1
                 THEN 1 ELSE 0 END) AS activated_d15_numerator,

        SUM(CASE WHEN d7_mat_tldau = 1 AND converted_d7_50_flag = 1
                 THEN 1 ELSE 0 END) AS converted_d7_numerator,

        SUM(CASE WHEN d15_mat_tldau = 1 AND converted_d15_50_flag = 1
                 THEN 1 ELSE 0 END) AS converted_d15_numerator,

        -- Existing episode metrics.
        SUM(CASE WHEN d7_mat_tldau = 1 AND d7_ep18_flag = 1
                 THEN 1 ELSE 0 END) AS d7_ep18_numerator,

        SUM(CASE WHEN d7_mat_tldau = 1 AND d7_ep30_flag = 1
                 THEN 1 ELSE 0 END) AS d7_ep30_numerator,

        SUM(CASE WHEN d7_mat_tldau = 1 AND d7_ep60_flag = 1
                 THEN 1 ELSE 0 END) AS d7_ep60_numerator,

        SUM(CASE WHEN d15_mat_tldau = 1 AND d15_ep60_flag = 1
                 THEN 1 ELSE 0 END) AS d15_ep60_numerator,

        SUM(CASE WHEN d15_mat_tldau = 1 AND d15_ep100_flag = 1
                 THEN 1 ELSE 0 END) AS d15_ep100_numerator,

        SUM(CASE WHEN d30_mat_tldau = 1 AND d30_ep150_flag = 1
                 THEN 1 ELSE 0 END) AS d30_ep150_numerator,

        SUM(CASE WHEN d30_mat_tldau = 1 AND d30_ep180_flag = 1
                 THEN 1 ELSE 0 END) AS d30_ep180_numerator,

        SUM(CASE WHEN d60_mat_tldau = 1 AND d60_ep180_flag = 1
                 THEN 1 ELSE 0 END) AS d60_ep180_numerator,

        SUM(CASE WHEN d60_mat_tldau = 1 AND d60_ep300_flag = 1
                 THEN 1 ELSE 0 END) AS d60_ep300_numerator,
