-- Question 1: Display the first names of all employees who work in the department located in Sydney in alphabetical order.

SELECT DISTINCT e.EmployeeFirstName, d.Location
FROM Employees e
JOIN Departments d ON e.DepartmentID = d.DepartmentID
WHERE d.Location = 'Sydney'
ORDER BY e.EmployeeFirstName ASC;


-- Question 2: Show employees who have worked at the University the shortest amount of time.


SELECT e.EmployeeFirstName, e.EmployeeLastName, e.YearHired,
       (2025 - e.YearHired) AS YearsWorked
FROM Employees e
WHERE (2025 - e.YearHired) = (
    SELECT MIN(2025 - YearHired) 
    FROM Employees
);


-- Question 3: Display the names of all employees whose age is a palindrome.


SELECT e.EmployeeFirstName, e.EmployeeLastName, 
       (2025 - e.BirthYear) AS CurrentAge
FROM Employees e
WHERE (2025 - e.BirthYear) = REVERSE(2025 - e.BirthYear)
   AND (2025 - e.BirthYear) > 0;
   

-- Question 4: Create a procedure to list the departments along with the number of employees in each department.


USE workshopDB;

DROP PROCEDURE IF EXISTS ListDepartmentEmployeeCounts;

DELIMITER //
CREATE PROCEDURE ListDepartmentEmployeeCounts()
BEGIN
    SELECT d.DepartmentName, 
           COUNT(e.EmployeeID) AS NumberOfEmployees
    FROM Departments d
    LEFT JOIN Employees e ON d.DepartmentID = e.DepartmentID
    GROUP BY d.DepartmentName
    ORDER BY NumberOfEmployees DESC, d.DepartmentName;
END //
DELIMITER ;

CALL ListDepartmentEmployeeCounts();


-- Question 5: Create a function that finds the average salary of employees in each department.


USE workshopDB;

DROP FUNCTION IF EXISTS GetDepartmentAvgSalary;

DELIMITER //
CREATE FUNCTION GetDepartmentAvgSalary(dept_id CHAR(3))
RETURNS DECIMAL(10,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE avg_salary DECIMAL(10,2);
    
    SELECT AVG(sc.Salary) INTO avg_salary
    FROM Employees e
    JOIN SalaryClass sc ON e.SalaryID = sc.SalaryID
    WHERE e.DepartmentID = dept_id;
    
    RETURN IFNULL(avg_salary, 0);
END //
DELIMITER ;

-- Check if the function works
SELECT d.DepartmentID, 
       d.DepartmentName, 
       d.Location,
       GetDepartmentAvgSalary(d.DepartmentID) AS AverageSalary
FROM Departments d
ORDER BY AverageSalary DESC
LIMIT 10;


-- Question 6: Find the names and salaries of employees who are older than 40 years.


SELECT e.EmployeeFirstName, 
       e.EmployeeLastName, 
       sc.Salary,
       (2025 - e.BirthYear) AS CurrentAge
FROM Employees e
JOIN SalaryClass sc ON e.SalaryID = sc.SalaryID
WHERE (2025 - e.BirthYear) > 40
ORDER BY CurrentAge DESC, e.EmployeeLastName;


-- Question 7: Show the employee details and their department names for those employees who have a "Lecturer" title.


SELECT e.EmployeeID,
       e.EmployeeFirstName,
       e.EmployeeLastName,
       e.Title,
       d.DepartmentName,
       d.Location,
       e.Gender,
       e.YearHired,
       (2025 - e.BirthYear) AS CurrentAge
FROM Employees e
JOIN Departments d ON e.DepartmentID = d.DepartmentID
WHERE e.Title = 'Lecturer'
ORDER BY e.EmployeeLastName, e.EmployeeFirstName;


-- Question 8: Display employees' first and last names and work out the original salary for all employees and their new salary after their (10%) bonus is applied.


SELECT e.EmployeeFirstName,
       e.EmployeeLastName,
       sc.Salary AS OriginalSalary,
       CASE 
           WHEN e.PerformanceBonus = 'T' THEN ROUND(sc.Salary * 1.10, 2)
           ELSE sc.Salary
       END AS NewSalaryAfterBonus,
       e.PerformanceBonus,
       CASE 
           WHEN e.PerformanceBonus = 'T' THEN ROUND(sc.Salary * 0.10, 2)
           ELSE 0
       END AS BonusAmount
FROM Employees e
JOIN SalaryClass sc ON e.SalaryID = sc.SalaryID
ORDER BY NewSalaryAfterBonus DESC, e.EmployeeLastName;


-- Question 9: Add a new attribute called "EmployeeInitials" to the Employees table.

ALTER TABLE Employees DROP COLUMN EmployeeInitials;
ALTER TABLE Employees ADD COLUMN EmployeeInitials VARCHAR(10) AFTER EmployeeLastName;


-- Question 10: Write a query that populates "EmployeeInitials", based off the existing stored names.


UPDATE Employees 
SET EmployeeInitials = CONCAT(
    LEFT(EmployeeFirstName, 1), 
    '.', 
    LEFT(EmployeeLastName, 1),
    '.'
);

-- Checking if the query works
SELECT EmployeeID, 
       EmployeeFirstName, 
       EmployeeLastName, 
       EmployeeInitials
FROM Employees
ORDER BY EmployeeLastName, EmployeeFirstName
LIMIT 10;


/* Question 11: Write 250 words explaining the integrity of this database. Is it up to standard? If yes,
explain why and how. If not, what is wrong with the database's integrity?
*/

/* Overall, the database looks quite solid in terms of structure and logic, but there are a few small areas that 
could be improved to strengthen its integrity. The way the tables are joined using keys like DepartmentID and SalaryID 
shows that the relationships are well-designed and likely supported by proper foreign keys. This helps maintain referential 
integrity, meaning each employee is correctly linked to their department and salary record. The use of LEFT JOIN 
in the department headcount procedure is also a smart touch because it keeps departments visible even when they have no employees. 

However, a few things can be refined. For instance, several queries calculate age or years of service using 
a hardcoded year (2025). That works for now, but it will become inaccurate over time. It would be better to use a dynamic 
function like YEAR(CURDATE()) so the data always reflects the current year. Another issue is with the EmployeeInitials 
column—since it’s derived from the employee’s name, storing it permanently can lead to inconsistencies if names change. 
A generated column or on-the-fly calculation would maintain better data consistency.

Finally, the procedure that groups by department name might produce errors if two departments share the same name. 
Grouping by DepartmentID instead would solve that. With these small tweaks—plus enforcing foreign keys and validation 
checks—the database would fully meet strong integrity standards.
*/