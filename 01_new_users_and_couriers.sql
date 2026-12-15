SELECT date, new_users, new_couriers, total_users, total_couriers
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
