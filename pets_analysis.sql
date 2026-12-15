/*****************************************************/
/***** SQL Final Project: Pet Clinic Analysis ********/
/*****************************************************/

-- Database: pets-data.db (SQLite)
-- Tables: owners, pets, procedures_history, procedures_details
-- AI usage: Claude (Anthropic) was used to help write and check the SQL queries and README.


/***** Query 1: Pets by kind *****/
-- Purpose: How many pets of each kind are there, and how old are they on average?
-- Concepts: SELECT, GROUP BY, COUNT, AVG, ORDER BY (single table, no aliases)
	SELECT Kind, COUNT(*) AS Pet_Count, ROUND(AVG(Age), 1) AS Avg_Age
	FROM pets
	GROUP BY Kind
	ORDER BY Pet_Count DESC;


/***** Query 2: Owners by city *****/
-- Purpose: Which cities have the most clinic owners?
-- Concepts: GROUP BY, COUNT, ORDER BY, LIMIT
	SELECT City, COUNT(*) AS Owner_Count
	FROM owners
	GROUP BY City
	ORDER BY Owner_Count DESC
	LIMIT 5;


/***** Query 3: Owners with 2 or more pets *****/
-- Purpose: Which owners have multiple pets?
-- Concepts: INNER JOIN, GROUP BY, HAVING
	SELECT o.Name, o.Surname, COUNT(p.PetID) AS Pet_Count
	FROM owners o
	INNER JOIN pets p ON o.OwnerID = p.OwnerID
	GROUP BY o.OwnerID, o.Name, o.Surname
	HAVING COUNT(p.PetID) >= 2
	ORDER BY Pet_Count DESC, o.Surname;


/***** Query 4: Revenue by procedure type *****/
-- Purpose: Which kinds of procedures bring in the most money?
-- Concepts: INNER JOIN on two columns, SUM, COUNT
-- Note: ProcedureSubCode repeats across procedure types, so the join uses BOTH columns.
	SELECT ph.ProcedureType, COUNT(*) AS Times_Performed, SUM(pd.ProcedureCost) AS Total_Revenue
	FROM procedures_history ph
	INNER JOIN procedures_details pd
    	ON ph.ProcedureSubCode = pd.ProcedureSubCode
   		AND ph.ProcedureType = pd.ProcedureType
	GROUP BY ph.ProcedureType
	ORDER BY Total_Revenue DESC;


/***** Query 5: Pets with no procedure history *****/
-- Purpose: How many pets of each kind have never had a procedure?
-- Concepts: LEFT JOIN, IS NULL
	SELECT p.Kind, COUNT(*) AS Pets_Without_History
	FROM pets p
	LEFT JOIN procedures_history ph ON p.PetID = ph.PetID
	WHERE ph.PetID IS NULL
	GROUP BY p.Kind
	ORDER BY Pets_Without_History DESC;


/***** Query 6: Spending by owner (4-table join) *****/
-- Purpose: Which owners spent the most on their pets' procedures?
-- Concepts: multiple INNER JOINs, SUM, GROUP BY, ORDER BY, LIMIT
	SELECT o.Name, o.Surname, p.Name AS Pet_Name, p.Kind, SUM(pd.ProcedureCost) AS Total_Procedures_Cost
	FROM owners o
	INNER JOIN pets p ON o.OwnerID = p.OwnerID
	INNER JOIN procedures_history ph ON p.PetID = ph.PetID
	INNER JOIN procedures_details pd
    	ON ph.ProcedureSubCode = pd.ProcedureSubCode
   		AND ph.ProcedureType = pd.ProcedureType
	GROUP BY p.PetID
	ORDER BY Total_Procedures_Cost DESC
	LIMIT 5;


/***** Query 7: Pets spending above average (CTE + subquery) *****/
-- Purpose: How many pets cost more than the average pet, and what is that average?
-- Concepts: CTE, subquery, AVG
WITH pet_cost AS (
    SELECT p.PetID, SUM(pd.ProcedureCost) AS Total_Cost
    FROM pets p
    INNER JOIN procedures_history ph ON p.PetID = ph.PetID
    INNER JOIN procedures_details pd
        ON ph.ProcedureSubCode = pd.ProcedureSubCode
       AND ph.ProcedureType = pd.ProcedureType
    GROUP BY p.PetID
)
SELECT COUNT(*) AS Pets_Above_Average,
       (SELECT ROUND(AVG(Total_Cost), 2) FROM pet_cost) AS Average_Cost,
       (SELECT COUNT(*) FROM pet_cost) AS Pets_With_Cost
FROM pet_cost
WHERE Total_Cost > (SELECT AVG(Total_Cost) FROM pet_cost);


/***** Query 8: Data quality check, history rows with no matching pet *****/
-- Purpose: How many procedure records point to a PetID that is not in the pets table?
-- Concepts: subquery with NOT IN, COUNT DISTINCT (single table, no aliases)
	SELECT COUNT(*) AS Orphan_Rows, COUNT(DISTINCT PetID) AS Orphan_PetIDs
	FROM procedures_history
	WHERE PetID NOT IN (SELECT PetID FROM pets);