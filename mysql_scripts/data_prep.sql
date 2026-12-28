-- Active: 1745477253100@@127.0.0.1@3306@festival_db
select * from festivals_clean limit 5;

select * from trends_clean limit 5;


-- =========================================================================================================
-- Q1. How many weeks before each festival does demand start rising?
-- =========================================================================================================

-- --------------------------------------------
-- Q1 - Data Creation
-- --------------------------------------------

create or replace view festival_lead_data as (
    with festival_weeks as (
        select
            festival,
            `year` as festival_year,
            festival_date,
            date_sub(festival_date, interval dayofweek(festival_date) - 1 day) as festival_week
        from festivals_clean
    ),
    joined as (
        select
            f.festival,
            t.state,
            f.festival_year,
            f.festival_date,
            f.festival_week,
            t.week_start,
            t.interest
        from festival_weeks f
        join trends_clean t
        on t.festival = f.festival
        and t.week_start between date_sub(f.festival_week, interval 12 week)
                             and date_add(f.festival_week, interval 2 week)
    )
    select
        festival,
        state,
        festival_year,
        festival_date,
        week_start,
        datediff(festival_week, week_start) div 7 as weeks_before,
        interest
    from joined
);

select * from festival_lead_data limit 5;

------------------------------------------------
-- Created The Data to solve the first question
------------------------------------------------


-- =========================================================================================================
-- Q2. Which states form similar festival-demand groups?
-- =========================================================================================================

-- --------------------------------------------
-- Q2 - Data Creation
-- --------------------------------------------

create or replace view state_cluster_data as (
    with full_windows as (
        select
            festival,
            state,
            festival_year,
            sum(interest) as total_interest
        from festival_lead_data
        group by festival, state, festival_year
        having count(*) = 15
    ),
    shares as (
        select
            d.festival,
            d.state,
            d.festival_year,
            d.weeks_before,
            d.interest / nullif(f.total_interest, 0) as interest_share
        from festival_lead_data d
        join full_windows f
        on f.festival = d.festival
        and f.state = d.state
        and f.festival_year = d.festival_year
    )
    select
        state,
        festival,
        weeks_before,
        round(avg(interest_share), 4) as avg_share
    from shares
    group by state, festival, weeks_before
);


select * from state_cluster_data limit 5;


------------------------------------------------
-- Created The Data to solve the second question
------------------------------------------------