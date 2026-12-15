SELECT date, ROUND((single_order_users/paying_users::numeric) * 100, 2) as single_order_users_share, 
ROUND((1 - single_order_users/paying_users::numeric)*100 , 2) as several_orders_users_share
FROM (SELECT time::date as date,  COUNT(DISTINCT user_id) FILTER(WHERE order_id NOT IN (SELECT order_id FROM user_actions WHERE action = 'cancel_order')) 
as paying_users
FROM user_actions
GROUP BY time::date) t4
FULL JOIN
(SELECT time::date as date, COUNT(user_id) as single_order_users
FROM (SELECT *, COUNT(*) OVER(PARTITION BY time::date, user_id) as count
FROM user_actions
WHERE order_id NOT IN (SELECT order_id FROM user_actions WHERE action = 'cancel_order')
ORDER BY user_id) t1
WHERE count=1     
GROUP BY time::date) t3 using(date)
