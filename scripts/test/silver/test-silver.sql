

/*
* ==================================
* ----------- Users ----------------
* ==================================
*/
SELECT * FROM  silver.users u;

-- Check for null and duplicates user id 

SELECT 
	u.user_id,
	COUNT(*)
FROM silver.users u 
GROUP BY u.user_id 
HAVING COUNT(*) > 1 or u.user_id IS NULL;


-- Check null names

SELECT 
	u.user_id,
	u.name
FROM silver.users u 
WHERE  u.name IS  NULL;



-- email validator

SELECT 
	COUNT(u.user_id ) AS total_user_count,
    COUNT(CASE 
        WHEN u.email LIKE '%_@__%.__%' 
        AND u.email NOT LIKE '%@%@%'
        AND u.email NOT LIKE '%..%' 
        THEN 1 
    END) AS valid_email_count
FROM silver.users u 


SELECT 
    MIN(u.date_joined) AS earliest_join_date,
    MAX(u.date_joined) AS latest_join_date
FROM silver.users u
WHERE u.date_joined IS NOT NULL;



/*
* ==================================
* ----------- Drivers --------------
* ==================================
*/


-- Check for null and duplicates driver id 

SELECT 
	d.driver_id ,
	COUNT(*)
FROM silver.drivers d 
GROUP BY d.driver_id  
HAVING COUNT(*) > 1 or d.driver_id  IS NULL;


-- Check null names

SELECT 
	d.driver_id ,
	d.vehicle_make 
FROM silver.drivers d 	 
WHERE  d.vehicle_make  IS  NULL;



--  license plate validator

SELECT 
	d.driver_id,
	SUBSTRING(d.license_plate , 1, CHARINDEX('-' , d.license_plate)-1) as plat_letters
FROM silver.drivers d 
WHERE SUBSTRING(d.license_plate , 1, CHARINDEX('-' , d.license_plate)-1) != UPPER(SUBSTRING(d.license_plate , 1, CHARINDEX('-' , d.license_plate)-1));



-- date validator 


SELECT 
	driver_id,
	ISDATE(d.join_date ) as flage
FROM silver.drivers d 
WHERE ISDATE(d.join_date ) = 0


/*
* ==================================
* ----------- Reviews --------------
* ==================================
*/


-- Check for null and duplicates driver id 

SELECT 
	r.review_id ,
	COUNT(*)
FROM silver.reviews r 
GROUP BY r.review_id 
HAVING COUNT(*) > 1 or r.review_id  IS NULL;




-- date validator 


SELECT 
	r.review_id ,
	ISDATE(r.reviewed_at ) as flage
FROM silver.reviews r 
WHERE ISDATE(r.reviewed_at  ) = 0


/*
* ==================================
* -------- Cancellations -----------
* ==================================
*/



-- Check for null and duplicates driver id 

SELECT 
	c.cancel_id ,
	COUNT(*)
FROM silver.cancellations c  
GROUP BY c.cancel_id 
HAVING COUNT(*) > 1 or c.cancel_id IS NULL;




-- date validator 


SELECT 
	c.cancel_id ,
	ISDATE(c.cancelled_at ) as flage
FROM silver.cancellations c 
WHERE ISDATE(c.cancelled_at  ) = 0




/*
* ==================================
* -------- Payments -----------
* ==================================
*/



-- Check for null and duplicates ids 

SELECT 
	p.payment_id ,
	COUNT(*)
FROM silver.payments p   
GROUP BY p.payment_id
HAVING COUNT(*) > 1 or p.payment_id IS NULL;




-- date validator 


SELECT 
	p.payment_id  ,
	ISDATE(p.payment_date  ) as flage
FROM silver.payments p   
WHERE ISDATE(p.payment_date  ) = 0



/*
* ==================================
* ------------ trips ---------------
* ==================================
*/

-- Check if completion time not provided
SELECT 
	* 
FROM silver.trips t 
WHERE t.status = 'completed' AND t.completed_at IS NULL


-- Check if started before requested
SELECT 
	* 
FROM silver.trips t 
WHERE  t.started_at < t.requested_at   


-- Check if completed before started
SELECT 
	* 
FROM silver.trips t 
WHERE  t.completed_at < t.started_at  

-- check duration time calculation

SELECT
	*,
	DATEDIFF(minute , t.started_at, t.completed_at  ) calc_dur_time
FROM silver.trips t 
WHERE DATEDIFF(minute , t.started_at, t.completed_at  ) != t.duration_time

-- Check for in progress 
SELECT 
	* 
FROM silver.trips t 
WHERE t.status = 'in_progress' 

-- check total fare calculation

SELECT 
	t.trip_id ,
	t.total_fare ,
	ROUND(t.base_fare * t.surge_multiplier,2) as calculated
FROM silver.trips t
WHERE ROUND(t.base_fare * t.surge_multiplier,2) != t.total_fare 


