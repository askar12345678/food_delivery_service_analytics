SELECT date, paying_users as paying_users, active_couriers as active_couriers,
ROUND(paying_users/all_users * 100,2) as paying_users_share,
ROUND(active_couriers/all_couriers * 100,2) as active_couriers_share
FROM
(SELECT time::date as date, COUNT(DISTINCT user_id) FILTER(WHERE order_id NOT IN (SELECT order_id FROM user_actions WHERE action='cancel_order')) paying_users
FROM user_actions 
GROUP BY time::date) t1    
    FULL JOIN (
    SELECT time::date as date, COUNT(DISTINCT courier_id) FILTER(WHERE order_id IN (SELECT order_id FROM courier_actions WHERE action='deliver_order')) active_couriers
    FROM courier_actions 
    GROUP BY time::date
    ) t2 using(date)
    FULL JOIN (SELECT date,  SUM(COUNT(user_id)) OVER(ORDER BY date) as all_users
FROM (SELECT user_id, MIN(time)::date as date
FROM user_actions
GROUP BY user_id) t3
GROUP BY date
ORDER BY date) t4 using(date)
FULL JOIN(SELECT date,   SUM(COUNT(courier_id)) OVER(ORDER BY date) as all_couriers
FROM (SELECT courier_id, MIN(time)::date as date
FROM courier_actions
GROUP BY courier_id) t3
GROUP BY date
ORDER BY date) t5 using(date)
