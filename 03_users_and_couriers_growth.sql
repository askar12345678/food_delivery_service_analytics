SELECT date, new_users, new_couriers, total_users, total_couriers, 
ROUND(new_users::numeric/LAG(new_users) OVER() * 100 - 100 , 2) new_users_change, 
ROUND(new_couriers::numeric/LAG(new_couriers) OVER() * 100 - 100 , 2) new_couriers_change, 
ROUND(total_users::numeric/LAG(total_users) OVER() * 100 - 100 , 2) total_users_growth, 
ROUND(total_couriers::numeric/LAG(total_couriers) OVER() * 100 - 100 , 2) total_couriers_growth
FROM (SELECT min as date, COUNT(DISTINCT user_id) as new_users, SUM(COUNT(DISTINCT user_id)) OVER(ORDER BY min)::integer as total_users
FROM (SELECT *, MIN(time::date) OVER(PARTITION BY user_id)
FROM user_actions) t1
GROUP BY min) t3  
    FULL JOIN (
  SELECT min as date, COUNT(DISTINCT courier_id) as new_couriers, SUM(COUNT(DISTINCT courier_id)) OVER(ORDER BY min)::integer total_couriers
FROM (SELECT *, MIN(time::date) OVER(PARTITION BY courier_id)
FROM courier_actions) t2
GROUP BY min
  ) t4 using(date)
