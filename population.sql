-- ==================================
-- Population of dimensions
-- ==================================

-- Dim_Location
INSERT INTO Dim_Location (Country, Region, Municipality, UrbanRural) VALUES
('Sweden','Stockholm County','Stockholm','Urban'),
('Sweden','Västra Götaland','Göteborg','Urban'),
('Sweden','Skåne','Malmö','Urban'),
('Sweden','Uppsala County','Uppsala','Urban'),
('Sweden','Östergötland','Linköping','Urban'),
('Sweden','Jönköping County','Jönköping','Urban'),
('Sweden','Jönköping County','Eksjö','Rural'),
('Sweden','Norrbotten','Luleå','Urban'),
('Sweden','Värmland','Karlstad','Urban'),
('Sweden','Gotland','Visby','Urban');

-- Dim_Education
INSERT INTO Dim_Education (EducationLevel, FieldOfStudy, DegreeType, DurationYears) VALUES
('No formal degree','General','None',0),
('Primary','General','Academic',9),
('Upper secondary','General','Academic',3),
('Upper secondary','Construction','Vocational',3),
('Upper secondary','Healthcare','Vocational',3),
('Bachelor','Information Systems','Academic',3),
('Bachelor','Business','Academic',3),
('Bachelor','Engineering','Academic',3),
('Master','Computer Science','Academic',2),
('PhD','Data Science','Academic',4);

-- Dim_Agegroup
INSERT INTO Dim_AgeGroup (AgeRange, MinAge, MaxAge, GenerationLabel) VALUES
('16-19',16,19,'Gen Z'),
('20-24',20,24,'Gen Z'),
('25-29',25,29,'Millennial'),
('30-34',30,34,'Millennial'),
('35-44',35,44,'Millennial'),
('45-54',45,54,'Gen X'),
('55-64',55,64,'Gen X'),
('65-74',65,74,'Boomer'),
('75-84',75,84,'Boomer'),
('85+',85,120,'Silent/Other');

-- Dim_Skill
INSERT INTO Dim_Skill (SkillCategory, ExperienceLevel, Certification, IndustrySector) VALUES
('Digital','Entry','None','IT'),
('Digital','Mid','Vendor Cert','IT'),
('Construction','Entry','Trade Cert','Construction'),
('Construction','Senior','Trade Cert','Construction'),
('Healthcare','Entry','License','Healthcare'),
('Healthcare','Mid','License','Healthcare'),
('Retail','Entry','None','Retail'),
('Manufacturing','Mid','Safety Cert','Manufacturing'),
('Public Administration','Mid','None','Public Sector'),
('Transport','Entry','License','Transport');

-- Dim_Time
INSERT INTO Dim_Time (FullDate, Year, Quarter, Month) VALUES
('2025-01-01',2025,1,1),
('2025-02-01',2025,1,2),
('2025-03-01',2025,1,3),
('2025-04-01',2025,2,4),
('2025-05-01',2025,2,5),
('2025-06-01',2025,2,6),
('2025-07-01',2025,3,7),
('2025-08-01',2025,3,8),
('2025-09-01',2025,3,9),
('2025-10-01',2025,4,10),
('2025-11-01',2025,4,11),
('2025-12-01',2025,4,12)
ON CONFLICT (FullDate) DO NOTHING;

-- Fact_Unemployment
INSERT INTO Fact_Unemployment (
  LocationID, TimeID, EducationID, AgeGroupID, SkillID,
  TotalUnemployed, TotalLaborForce, UnemploymentRate, EmploymentRate, AvgMonthlyIncome
)
SELECT
  l.LocationID,
  t.TimeID,
  e.EducationID,
  a.AgeGroupID,
  s.SkillID,
  (random()*2000 + 100)::int,
  (random()*30000 + 5000)::int,
  ROUND((random()*10 + 3)::numeric, 2),
  ROUND((random()*10 + 80)::numeric, 2),
  ROUND((random()*20000 + 20000)::numeric, 2)
FROM Dim_Location l
JOIN Dim_Time t ON t.Year = 2025 AND t.Month IN (1,2,3,4)
JOIN Dim_Education e ON e.EducationLevel IN ('Upper secondary','Bachelor','Master')
JOIN Dim_AgeGroup a ON a.AgeRange IN ('20-24','25-29','30-34')
JOIN Dim_Skill s ON s.SkillCategory IN ('Digital','Construction','Healthcare')
ORDER BY random()
LIMIT 40
ON CONFLICT (LocationID, TimeID, EducationID, AgeGroupID, SkillID) DO NOTHING;
-- The Fact_Unemployment table is popultaed using an INSERT ... SELECT statement rather than manually inserting rows. This approach ensures that all foreign key values correspond to valid records in the dimension tables
-- and that the defined grain is respected.
-- The SELECT statement retrieves valid combinations of:
--  - LocationID
--  - TimeID
--  - EducationID
--  - AgegroupID
--  - SkillID

-- The JOIN conditions restrict the data to a controlled subset:
--  - Year 2025, months January-April
--  - Selected education levels (Upper, Secondary, Bachelor, Master)
--  - Selected age groups (20-24, 25-29, 30-34)
--  - Selected skill categories (Digital, Construction, Healthcare)
-- This controlled filtering ensures realistic and meaningful multidimensional combinations for demonstration purposes.

-- Synthetic but logically consistent measures are generated using PostgreSQL's random() function:
-- (random()*2000 + 100)::int --> Generates TotalUnemployed between 100 and 2100.
-- (random()*30000 + 5000)::int --> Generates TotalLaborForce between 5000 and 35000.
-- ROUND((random()*10 + 3)::numeric, 2) --> Generates UnemploymentRate between 3.00% and 13.00%.
-- ROUND((random()*10 + 80)::numeric, 2) --> Generates EmploymentRate between 80.00% and 90.00%.
-- ROUND((random()*20000 + 20000)::numeric, 2) --> Generates AvgMonthlyIncome between 20000 and 40000.

-- ORDER BY random() randomizes the selected dimensional combinations.

-- LIMIT 40 inserts only 40 fact rows to maintain a manageable dataset size.

-- ON CONFLICT DO NOTHING prevents duplicate grain combinations from being inserted. If a combination of dimensional keys already exists, the insertion is skipped to preserve analytical consistency.

-- This approach demonstrates controlled fact table population, referential integrity and preservation of the defined grain.
