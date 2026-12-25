-- 1. Check the first 10 flight records

select top 10 *
from Flights_January_2025
-- 2. Check the first and last flight dates
select
MIN(FL_Date) as First_Flight_Date,
MAX(FL_Date) as Last_Flight_Date
from Flights_January_2025

-- 3. Count rows and unique flight dates
select 
COUNT (*) as Total_Rows,
COUNT(distinct FL_Date) as Unique_Flight_Date
from Flights_January_2025

-- 4. Count flights by airline
select top 1 
OP_UNIQUE_CARRIER,
count (*) as Total_Flights
from Flights_January_2025
GROUP BY OP_UNIQUE_CARRIER
order by count (*) desc

-- 5. column name
select Column_Name
from INFORMATION_SCHEMA.columns
where TABLE_NAME = 'Flights_January_2025'
order by ORDINAL_POSITION

-- 6. Find the airline with the most flight records
select top 10
origin,
dest,
count (*) as Total_Flights
from Flights_January_2025
group by origin, dest
order by count(*) desc;
-- step 7 : find the departure delay
select
count(*) as Total_flight,
sum(case
when Dep_Delay is NULL then 1 else 0 end
) as missing_Deparute_Value
from Flights_January_2025

-- step 8 : find the total cancelled flights 
select
Cancelled,
count(*) as Total from Flights_January_2025
group by cancelled
order by cancelled;


-- 11. Check cancellation reasons
select
cancellation_code,
count(*) as total 
from Flights_January_2025
group by CANCELLATION_CODE
order by total desc;

--12 check diverted flights

select
diverted,
count(*) as total from 
Flights_January_2025
group by diverted
order by diverted;
--13 check delay casue
select 
sum(carrier_delay) as Carrier_delay_Total,
sum(weather_delay) as carrier_delay_Total,
sum(nas_delay) as Nas_Delau_total,
sum(SECURITY_DELAY) as Security_delay_total,
sum(late_aircraft_delay) as Late_Aircraft_Delay
from Flights_January_2025;

-- 14 for security its not running in the above 
SELECT
    SUM(
        CASE
            WHEN SECURITY_DELAY IS NOT NULL
                 AND SECURITY_DELAY <> '00:00:00'
            THEN DATEDIFF(MINUTE, '00:00:00', SECURITY_DELAY)
            ELSE 0
        END
    ) AS Security_Delay_Total
FROM Flights_January_2025;
GO

-- 15 use both of them

SELECT
    SUM(Carrier_Delay) AS Carrier_Delay_Total,
    SUM(Weather_Delay) AS Weather_Delay_Total,
    SUM(NAS_Delay) AS NAS_Delay_Total,
    SUM(Late_Aircraft_Delay) AS Late_Aircraft_Delay_Total,
    SUM(
        CASE
            WHEN SECURITY_DELAY IS NOT NULL
                 AND SECURITY_DELAY <> '00:00:00'
            THEN DATEDIFF(MINUTE, '00:00:00', SECURITY_DELAY)
            ELSE 0
        END
    ) AS Security_Delay_Total
FROM Flights_January_2025;

--16  Find the Departure delay

SELECT
    COUNT(*) AS Total_Flights,
    SUM(CASE WHEN Dep_Delay > 0 THEN 1 ELSE 0 END) AS Delayed_Departures
FROM Flights_January_2025;
GO

-- 17  Calculate Delayed Arrivals

select
COUNT(*) as Total_Flights,
sum(case when Arr_Delay > 0 then 1 else 0 End)
as Delayed_Arrivals
from Flights_January_2025

--18 calculate the average departure delay

SELECT
    AVG(CAST(Dep_Delay AS FLOAT)) AS Average_Departure_Delay_Minutes
FROM Flights_January_2025
WHERE Dep_Delay > 0;
GO

--19  calculate average arrival delay

SELECT
    AVG(CAST(Arr_Delay AS FLOAT)) AS Average_Arrival_Delay_Minutes
FROM Flights_January_2025
WHERE Arr_Delay > 0;
GO

--20 find the 10 airlines with the most departure delays

select top 10
 OP_Unique_Carrier,
 count(*) as Delayed_Departures
 from Flights_January_2025
 where Dep_Delay > 0
 group by OP_UNIQUE_CARRIER
 order by Delayed_Departures;
 go

 --21 calculate departure delay percentage For Each Airline
-- Step 1: Understand your results
-- Your columns mean:
-- Flights With Known Delay: flights with a recorded departure-delay value.
-- Delayed Departures: flights that departed later than scheduled.
-- Delay Percentage: the percentage of flights with a recorded delay that departed late.

 select op_unique_carrier,
 count(*) as Flights_With_Known_Delay,
 sum(case when dep_delay > 0 then 1 else 0 end)
 as Delayed_Departures,

 CAST(
    100.0 * sum(case when dep_delay > 0 then 1 else 0 end)/
    count(*) as decimal(5,2)
 ) as delay_percentage
 from Flights_January_2025
 where DEP_DELAY is not null
 group by OP_UNIQUE_CARRIER
 order by delay_percentage desc;
 go

 -- 22  which airports have the most departing flights.

 SELECT TOP 10
    Origin,
    COUNT(*) AS Total_Departures
FROM Flights_January_2025
GROUP BY Origin
ORDER BY Total_Departures DESC;
GO

-- 23  busiest destination airports

SELECT TOP 10
    Dest,
    COUNT(*) AS Total_Arrivals
FROM Flights_January_2025
GROUP BY Dest
ORDER BY Total_Arrivals DESC;
GO

-- analyze cancellations
-- We already found 25,635 cancelled flight records. Now we will calculate the cancellation percentage.

SELECT
    COUNT(*) AS Total_Flights,
    SUM(
        CASE
            WHEN CANCELLATION_CODE IS NOT NULL THEN 1
            ELSE 0
        END
    ) AS Cancelled_Flights,
    CAST(
        100.0 * SUM(
            CASE
                WHEN CANCELLATION_CODE IS NOT NULL THEN 1
                ELSE 0
            END
        ) / COUNT(*) AS DECIMAL(5,2)
    ) AS Cancellation_Percentage
FROM Flights_January_2025;
GO

-- 24  Now let's calculate the percentage for each reason.

SELECT
    CANCELLATION_CODE,
    COUNT(*) AS Cancelled_Flights,
    CAST(
        100.0 * COUNT(*) /
        (SELECT COUNT(*)
         FROM Flights_January_2025
         WHERE CANCELLATION_CODE IS NOT NULL)
        AS DECIMAL(5,2)
    ) AS Percentage_Of_Cancellations
FROM Flights_January_2025
WHERE CANCELLATION_CODE IS NOT NULL
GROUP BY CANCELLATION_CODE
ORDER BY Cancelled_Flights DESC;
GO


-- 25 analyze diverted flights
SELECT
    COUNT(*) AS Total_Flights,
    SUM(
        CASE
            WHEN Diverted = '01:00:00' THEN 1
            ELSE 0
        END
    ) AS Diverted_Flights
FROM Flights_January_2025;
GO

--26 compare delay causes

SELECT
    Delay_Cause,
    Delay_Minutes,
    CAST(
        100.0 * Delay_Minutes /
        SUM(Delay_Minutes) OVER ()
        AS DECIMAL(5,2)
    ) AS Percentage_Of_Total
FROM (
    SELECT 'Carrier' AS Delay_Cause,
           SUM(Carrier_Delay) AS Delay_Minutes
    FROM Flights_January_2025

    UNION ALL

    SELECT 'Weather',
           SUM(Weather_Delay)
    FROM Flights_January_2025

    UNION ALL

    SELECT 'NAS',
           SUM(NAS_Delay)
    FROM Flights_January_2025

    UNION ALL

    SELECT 'Late Aircraft',
           SUM(Late_Aircraft_Delay)
    FROM Flights_January_2025

    UNION ALL

    SELECT 'Security',
           SUM(
               CASE
                   WHEN SECURITY_DELAY IS NOT NULL
                        AND SECURITY_DELAY <> '00:00:00'
                   THEN DATEDIFF(
                       MINUTE,
                       '00:00:00',
                       SECURITY_DELAY
                   )
                   ELSE 0
               END
           )
    FROM Flights_January_2025
) AS DelaySummary
ORDER BY Delay_Minutes DESC;
GO

-- 27  check delay patterns by day of the week

SELECT
    DAY_OF_WEEK,
    COUNT(*) AS Total_Flights,
    SUM(CASE WHEN Dep_Delay > 0 THEN 1 ELSE 0 END)
        AS Delayed_Departures,
    CAST(
        100.0 * SUM(CASE WHEN Dep_Delay > 0 THEN 1 ELSE 0 END)
        / SUM(CASE WHEN Dep_Delay IS NOT NULL THEN 1 ELSE 0 END)
        AS DECIMAL(5,2)
    ) AS Delay_Percentage
FROM Flights_January_2025
GROUP BY DAY_OF_WEEK
ORDER BY DAY_OF_WEEK;
GO

-- 28  analyze departure delays by hour

SELECT
    DATEPART(HOUR, CRS_DEP_TIME) AS Scheduled_Departure_Hour,
    COUNT(*) AS Total_Flights,
    SUM(CASE WHEN Dep_Delay > 0 THEN 1 ELSE 0 END)
        AS Delayed_Departures,
    CAST(
        100.0 * SUM(CASE WHEN Dep_Delay > 0 THEN 1 ELSE 0 END)
        / SUM(CASE WHEN Dep_Delay IS NOT NULL THEN 1 ELSE 0 END)
        AS DECIMAL(5,2)
    ) AS Delay_Percentage
FROM Flights_January_2025
WHERE CRS_DEP_TIME IS NOT NULL
GROUP BY DATEPART(HOUR, CRS_DEP_TIME)
ORDER BY Scheduled_Departure_Hour;
GO

-- 29   Run this query to check the data types of our key columns:

USE Airport_Operations;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Flights_January_2025'
ORDER BY COLUMN_NAME;
GO

--30 Identify the columns we need to fix

SELECT DISTINCT
    CANCELLED,
    DIVERTED,
    DEP_DEL15,
    ARR_DEL15
FROM Flights_January_2025;
GO

--31 count the values before we fix anything.



USE Airport_Operations;
GO

SELECT 'CANCELLED' AS ColumnName,
       CAST(CANCELLED AS varchar(30)) AS ValueFound,
       COUNT(*) AS TotalRows
FROM Flights_January_2025
GROUP BY CANCELLED

UNION ALL

SELECT 'DIVERTED',
       CAST(DIVERTED AS varchar(30)),
       COUNT(*)
FROM Flights_January_2025
GROUP BY DIVERTED

UNION ALL

SELECT 'DEP_DEL15',
       CAST(DEP_DEL15 AS varchar(30)),
       COUNT(*)
FROM Flights_January_2025
GROUP BY DEP_DEL15

UNION ALL

SELECT 'ARR_DEL15',
       CAST(ARR_DEL15 AS varchar(30)),
       COUNT(*)
FROM Flights_January_2025
GROUP BY ARR_DEL15

ORDER BY ColumnName, ValueFound;
GO

-- 32  Create a corrected table safely

USE Airport_Operations;
GO

SELECT OBJECT_ID('dbo.Flights_January_2025_Clean', 'U')
    AS CleanTableExists;
GO

-- 33 Create the corrected table



USE Airport_Operations;
GO

SELECT
    *,
    CAST(NULL AS TINYINT) AS CANCELLED_FIXED,
    CAST(NULL AS TINYINT) AS DIVERTED_FIXED,
    CAST(NULL AS TINYINT) AS DEP_DEL15_FIXED,
    CAST(NULL AS TINYINT) AS ARR_DEL15_FIXED
INTO dbo.Flights_January_2025_Clean
FROM dbo.Flights_January_2025;
GO


-- 34 Fill the corrected columns
-- We will convert the original 00:00:00 values to 0, 01:00:00 to 1, and keep missing values as NULL.


USE Airport_Operations;
GO

UPDATE dbo.Flights_January_2025_Clean
SET
    CANCELLED_FIXED =
        CASE
            WHEN CANCELLED = '00:00:00' THEN 0
            WHEN CANCELLED = '01:00:00' THEN 1
            ELSE NULL
        END,
    DIVERTED_FIXED =
        CASE
            WHEN DIVERTED = '00:00:00' THEN 0
            WHEN DIVERTED = '01:00:00' THEN 1
            ELSE NULL
        END,
    DEP_DEL15_FIXED =
        CASE
            WHEN DEP_DEL15 = '00:00:00' THEN 0
            WHEN DEP_DEL15 = '01:00:00' THEN 1
            ELSE NULL
        END,
    ARR_DEL15_FIXED =
        CASE
            WHEN ARR_DEL15 = '00:00:00' THEN 0
            WHEN ARR_DEL15 = '01:00:00' THEN 1
            ELSE NULL
        END;
GO


-- 35  varify the correction 


USE Airport_Operations;
GO

SELECT
    CANCELLED_FIXED,
    COUNT(*) AS TotalRows
FROM dbo.Flights_January_2025_Clean
GROUP BY CANCELLED_FIXED
ORDER BY CANCELLED_FIXED;

SELECT
    DIVERTED_FIXED,
    COUNT(*) AS TotalRows
FROM dbo.Flights_January_2025_Clean
GROUP BY DIVERTED_FIXED
ORDER BY DIVERTED_FIXED;

SELECT
    DEP_DEL15_FIXED,
    COUNT(*) AS TotalRows
FROM dbo.Flights_January_2025_Clean
GROUP BY DEP_DEL15_FIXED
ORDER BY DEP_DEL15_FIXED;

SELECT
    ARR_DEL15_FIXED,
    COUNT(*) AS TotalRows
FROM dbo.Flights_January_2025_Clean
GROUP BY ARR_DEL15_FIXED
ORDER BY ARR_DEL15_FIXED;
GO

-- 36 secutity delay 


USE Airport_Operations;
GO

SELECT TOP 20
    SECURITY_DELAY,
    COUNT(*) AS TotalRows
FROM dbo.Flights_January_2025_Clean
GROUP BY SECURITY_DELAY
ORDER BY SECURITY_DELAY;
GO

-- 37 checked the clean table

USE Airport_Operations;
GO

SELECT
    COUNT(*) AS TotalFlights,
    COUNT(DEP_DELAY) AS FlightsWithDepartureDelayData,
    COUNT(ARR_DELAY) AS FlightsWithArrivalDelayData
FROM dbo.Flights_January_2025_Clean;
GO

--38 check the remainig incorrect columns  


USE Airport_Operations;
GO

SELECT TOP 20
    DEP_TIME
FROM dbo.Flights_January_2025_Clean
WHERE DEP_TIME IS NOT NULL;
GO

-- 39  Add a proper departure-time column


USE Airport_Operations;
GO

ALTER TABLE dbo.Flights_January_2025_Clean
ADD DEP_TIME_FIXED TIME NULL;
GO

UPDATE dbo.Flights_January_2025_Clean
SET DEP_TIME_FIXED =
    CASE
        WHEN TRY_CONVERT(INT, DEP_TIME) BETWEEN 0 AND 2359
             AND TRY_CONVERT(INT, DEP_TIME) % 100 < 60
        THEN TRY_CONVERT(
                 TIME,
                 STUFF(
                     RIGHT('0000' + LTRIM(RTRIM(DEP_TIME)), 4),
                     3, 0, ':'
                 )
             )
        ELSE NULL
    END;
GO

-- 40 verify the converted columns  


USE Airport_Operations;
GO

SELECT TOP 20
    DEP_TIME,
    DEP_TIME_FIXED
FROM dbo.Flights_January_2025_Clean
WHERE DEP_TIME IS NOT NULL;
GO

SELECT
    COUNT(*) AS TotalFlights,
    COUNT(DEP_TIME_FIXED) AS ValidConvertedTimes,
    COUNT(*) - COUNT(DEP_TIME_FIXED) AS MissingOrInvalidTimes
FROM dbo.Flights_January_2025_Clean;
GO

-- 41 check the conversion totals  


SELECT
    COUNT(*) AS TotalFlights,
    COUNT(DEP_TIME_FIXED) AS ValidConvertedTimes,
    COUNT(*) - COUNT(DEP_TIME_FIXED) AS MissingOrInvalidTimes
FROM dbo.Flights_January_2025_Clean;
GO

--42  identify those 19 rows


SELECT
    DEP_TIME,
    COUNT(*) AS TotalRows
FROM dbo.Flights_January_2025_Clean
WHERE DEP_TIME IS NOT NULL
  AND DEP_TIME_FIXED IS NULL
GROUP BY DEP_TIME
ORDER BY DEP_TIME;
GO

--43 fix the midnight values

USE Airport_Operations;
GO

UPDATE dbo.Flights_January_2025_Clean
SET DEP_TIME_FIXED = '00:00:00'
WHERE LTRIM(RTRIM(DEP_TIME)) = '2400';
GO

-- 44 verify the result


SELECT
    DEP_TIME,
    DEP_TIME_FIXED
FROM dbo.Flights_January_2025_Clean
WHERE LTRIM(RTRIM(DEP_TIME)) = '2400';
GO

--45 recheck the totlas 


SELECT
    COUNT(*) AS TotalFlights,
    COUNT(DEP_TIME_FIXED) AS ValidConvertedTimes,
    COUNT(*) - COUNT(DEP_TIME_FIXED) AS MissingOrInvalidTimes
FROM dbo.Flights_January_2025_Clean;
GO

--46 find the remaing invaled values 

SELECT
    DEP_TIME,
    COUNT(*) AS TotalRows
FROM dbo.Flights_January_2025_Clean
WHERE DEP_TIME IS NOT NULL
  AND DEP_TIME_FIXED IS NULL
GROUP BY DEP_TIME
ORDER BY DEP_TIME;
GO

--47  verify the clean table


SELECT
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN CANCELLED_FIXED = 1 THEN 1 ELSE 0 END) AS CancelledFlights,
    SUM(CASE WHEN DIVERTED_FIXED = 1 THEN 1 ELSE 0 END) AS DivertedFlights,
    SUM(CASE WHEN DEP_DEL15_FIXED = 1 THEN 1 ELSE 0 END) AS DepartureDelayedFlights,
    SUM(CASE WHEN ARR_DEL15_FIXED = 1 THEN 1 ELSE 0 END) AS ArrivalDelayedFlights
FROM dbo.Flights_January_2025_Clean;
GO

--48  check the clean table structure


SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Flights_January_2025_Clean'
  AND COLUMN_NAME IN (
      'CANCELLED_FIXED',
      'DIVERTED_FIXED',
      'DEP_DEL15_FIXED',
      'ARR_DEL15_FIXED',
      'DEP_TIME_FIXED'
  )
ORDER BY COLUMN_NAME;
GO

--49 check the delay cause columns 


USE Airport_Operations;
GO

SELECT
    COUNT(*) AS TotalFlights,
    COUNT(CARRIER_DELAY) AS CarrierDelayRecords,
    COUNT(WEATHER_DELAY) AS WeatherDelayRecords,
    COUNT(NAS_DELAY) AS NASDelayRecords,
    COUNT(LATE_AIRCRAFT_DELAY) AS LateAircraftDelayRecords
FROM dbo.Flights_January_2025_Clean;
GO

-- 50 check the actual delay cause values 

SELECT TOP 20
    CARRIER_DELAY,
    WEATHER_DELAY,
    NAS_DELAY,
    LATE_AIRCRAFT_DELAY
FROM dbo.Flights_January_2025_Clean
WHERE CARRIER_DELAY IS NOT NULL
ORDER BY CARRIER_DELAY DESC;
GO

--51  Check whether the delay-cause values add up correctly


SELECT
    COUNT(*) AS FlightsWithCauseData,
    SUM(CARRIER_DELAY) AS CarrierDelayMinutes,
    SUM(WEATHER_DELAY) AS WeatherDelayMinutes,
    SUM(NAS_DELAY) AS NASDelayMinutes,
    SUM(LATE_AIRCRAFT_DELAY) AS LateAircraftDelayMinutes
FROM dbo.Flights_January_2025_Clean
WHERE CARRIER_DELAY IS NOT NULL;
GO

-- 52 calculate the combined delay minutes


SELECT
    SUM(
        COALESCE(CARRIER_DELAY, 0) +
        COALESCE(WEATHER_DELAY, 0) +
        COALESCE(NAS_DELAY, 0) +
        COALESCE(LATE_AIRCRAFT_DELAY, 0)
    ) AS CombinedDelayMinutes
FROM dbo.Flights_January_2025_Clean;
GO

-- 53 calculate each cause share


WITH DelayTotals AS (
    SELECT
        SUM(COALESCE(CARRIER_DELAY, 0)) AS Carrier,
        SUM(COALESCE(LATE_AIRCRAFT_DELAY, 0)) AS LateAircraft,
        SUM(COALESCE(NAS_DELAY, 0)) AS NAS,
        SUM(COALESCE(WEATHER_DELAY, 0)) AS Weather
    FROM dbo.Flights_January_2025_Clean
)
SELECT
    Cause,
    DelayMinutes,
    CAST(100.0 * DelayMinutes / NULLIF(TotalMinutes, 0)
         AS DECIMAL(6,2)) AS PercentageOfTotal
FROM DelayTotals
CROSS APPLY (
    SELECT
        SUM(v.Minutes) AS TotalMinutes
    FROM (VALUES
        (Carrier),
        (LateAircraft),
        (NAS),
        (Weather)
    ) v(Minutes)
) totals
CROSS APPLY (
    VALUES
        ('Carrier', Carrier),
        ('Late aircraft', LateAircraft),
        ('NAS', NAS),
        ('Weather', Weather)
) causes(Cause, DelayMinutes)
ORDER BY DelayMinutes DESC;
GO

--54  Analyze cancellation reasons


USE Airport_Operations;
GO

SELECT
    CANCELLATION_CODE,
    COUNT(*) AS CancelledFlights,
    CAST(
        100.0 * COUNT(*) /
        (SELECT COUNT(*)
         FROM dbo.Flights_January_2025_Clean
         WHERE CANCELLED_FIXED = 1)
        AS DECIMAL(6,2)
    ) AS Percentage
FROM dbo.Flights_January_2025_Clean
WHERE CANCELLED_FIXED = 1
GROUP BY CANCELLATION_CODE
ORDER BY CancelledFlights DESC;
GO

--55  calculate the overall cancelation rate


SELECT
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN CANCELLED_FIXED = 1 THEN 1 ELSE 0 END)
        AS CancelledFlights,
    CAST(
        100.0 * SUM(CASE WHEN CANCELLED_FIXED = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(6,2)
    ) AS CancellationRatePercent
FROM dbo.Flights_January_2025_Clean;
GO

--56  analyze diverted flights


SELECT
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN DIVERTED_FIXED = 1 THEN 1 ELSE 0 END)
        AS DivertedFlights,
    CAST(
        100.0 * SUM(CASE WHEN DIVERTED_FIXED = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(6,2)
    ) AS DiversionRatePercent
FROM dbo.Flights_January_2025_Clean;
GO

--57  Find the airlines with the most cancellations

SELECT
    OP_UNIQUE_CARRIER AS Airline,
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN CANCELLED_FIXED = 1 THEN 1 ELSE 0 END)
        AS CancelledFlights,
    CAST(
        100.0 * SUM(CASE WHEN CANCELLED_FIXED = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(6,2)
    ) AS CancellationRatePercent
FROM dbo.Flights_January_2025_Clean
GROUP BY OP_UNIQUE_CARRIER
ORDER BY CancellationRatePercent DESC;
GO

--58 find airports with the most cancelation


SELECT
    ORIGIN AS Airport,
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN CANCELLED_FIXED = 1 THEN 1 ELSE 0 END) AS CancelledFlights
FROM dbo.Flights_January_2025_Clean
GROUP BY ORIGIN
ORDER BY CancelledFlights DESC;
GO

--59  find the airports with the most diverted flights


SELECT
    ORIGIN AS Airport,
    SUM(CASE WHEN DIVERTED_FIXED = 1 THEN 1 ELSE 0 END) AS DivertedFlights
FROM dbo.Flights_January_2025_Clean
GROUP BY ORIGIN
ORDER BY DivertedFlights DESC;
GO

--60 which airlines have the most diverted flights


SELECT
    OP_UNIQUE_CARRIER AS Airline,
    SUM(CASE WHEN DIVERTED_FIXED = 1 THEN 1 ELSE 0 END) AS DivertedFlights
FROM dbo.Flights_January_2025_Clean
GROUP BY OP_UNIQUE_CARRIER
ORDER BY DivertedFlights DESC;
GO

--61  Find which days of January had more delayed flights.


SELECT
    DAY(FL_DATE) AS FlightDay,
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN DEP_DEL15_FIXED = 1 THEN 1 ELSE 0 END) AS DelayedFlights
FROM dbo.Flights_January_2025_Clean
GROUP BY DAY(FL_DATE)
ORDER BY FlightDay;
GO


--62  which day had the highest percentage of delayed flights.


SELECT
    DAY(FL_DATE) AS FlightDay,
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN DEP_DEL15_FIXED = 1 THEN 1 ELSE 0 END) AS DelayedFlights,
    CAST(
        100.0 * SUM(CASE WHEN DEP_DEL15_FIXED = 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(5,2)
    ) AS DelayRatePercent
FROM dbo.Flights_January_2025_Clean
GROUP BY DAY(FL_DATE)
ORDER BY DelayRatePercent DESC;
GO

-- 63  Check monthly flight performance


SELECT
    COUNT(*) AS TotalFlights,
    SUM(CASE WHEN CANCELLED_FIXED = 1 THEN 1 ELSE 0 END) AS CancelledFlights,
    SUM(CASE WHEN DIVERTED_FIXED = 1 THEN 1 ELSE 0 END) AS DivertedFlights,
    SUM(CASE WHEN DEP_DEL15_FIXED = 1 THEN 1 ELSE 0 END) AS DelayedDepartures,
    SUM(CASE WHEN ARR_DEL15_FIXED = 1 THEN 1 ELSE 0 END) AS DelayedArrivals
FROM dbo.Flights_January_2025_Clean;
GO









