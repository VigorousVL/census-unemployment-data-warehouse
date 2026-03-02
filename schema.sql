-- ============================================================
-- CENSUS BUREAU UNEMPLOYMENT DATA WAREHOUSE
-- DATABASER II
-- ============================================================

-- ============================================================
-- DIMENSION TABLES:
-- ============================================================

-- Dim_Location
CREATE TABLE Dim_Location (
  LocationID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  Country VARCHAR(50) NOT NULL,
  Region VARCHAR(80) NOT NULL,
  Municipality VARCHAR(80) NOT NULL,
  UrbanRural VARCHAR(10) NOT NULL CHECK (UrbanRural IN ('Urban', 'Rural'))
);
-- Comments: All attributes are considered analytically significant; therefore NULL values are not permitted. Allowing NULLs could compromise data completeness and negatively affect aggregation and analytical queries. 
-- Furthermore, in the UrbanRural attribute only the values "Urban" or "Rural" are considered valid. To enforce this domain restriction and ensure data integrity, a CHECK constraint is defined to guarantee that the attribute
-- contains only one of these two pemissible values.

-- Dim_Time
CREATE TABLE Dim_Time (
  TimeID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  FullDate DATE NOT NULL UNIQUE,
  Year INT NOT NULL,
  Quarter INT NOT NULL CHECK (Quarter BETWEEN 1 AND 4),
  Month INT NOT NULL CHECK (Month BETWEEN 1 AND 12)
);
-- Comments: The database must not accept duplicate dates, as each TimeID is intented to correspond to one specific calendar date. To ensure this, the attribute FullDate is defined with a UNIQUE constraint preventing 
-- multiple records from representing the same date. In addition, the attributes Quarter and Month are restricted using CHECK constraints to guarantee that only valid calendar values are inserted. This prevents incorrect
-- or logically inconsistent temporal data from being stored in the dimension table and strengthens overall data integrity.

-- Dim_Education
CREATE TABLE Dim_Education (
  EducationID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  EducationLevel VARCHAR(60) NOT NULL,
  FieldOfStudy VARCHAR(80) NOT NULL,
  DegreeType VARCHAR(40) NOT NULL,
  DurationYears INT NOT NULL CHECK (DurationYears BETWEEN 0 AND 10)
);
-- Comments: The attribute DurationYears represents the duration of the specific education level itself rather than an individual's total years of study. Since no single academic degree typically exceeds ten years in duration
-- a CHECK constraint is applied to ensure that the value remains within a reasonable and realistic range. This constraint strengthens data validity by preventing the insertion of implausible values.

-- Dim_Agegroup
CREATE TABLE Dim_Agegroup (
  AgegroupID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  AgeRange VARCHAR(20) NOT NULL,
  MinAge INT NOT NULL CHECK (MinAge >= 0),
  MaxAge INT NOT NULL CHECK (MaxAge >= MinAge),
  GenerationLabel VARCHAR(30) NOT NULL
);
-- Comments: The attribute MinAge must be greater than or equal to zero as negative ages are logically invalid. Furthermore, MaxAge must be greater than or equal to MinAge to ensure a valid and consistent age interval.
-- To enforce these logical constraints and maintain data integrity, CHECK constraints are defined on both attributes.

-- Dim_Skill
CREATE TABLE Dim_Skill (
  SkillID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  SkillCategory VARCHAR(60) NOT NULL,
  ExperienceLevel VARCHAR(20) NOT NULL CHECK (ExperienceLevel IN ('Entry', 'Mid', 'Senior')),
  Certification VARCHAR(60) NOT NULL,
  IndustrySector VARCHAR(60) NOT NULL
);
-- Comments: The attribute ExperienceLevel is restricted to the values "Entry", "Mid", and "Senior" in order to ensure standardized and clearly defined experience categories. Without such a restriction, similar experience
-- levels (for example, ten years of work experience) could be described inconsistently by different users. A CHECK constraint is therefore applied to enforce controlled vocabulary and maintain categorical consistency within
-- the dimension.

-- ============================================================
-- FACT TABLE
-- ============================================================
CREATE TABLE Fact_Unemployment (
  FactID INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  TimeID INT NOT NULL REFERENCES Dim_Time(TimeID),
  EducationID INT NOT NULL REFERENCES Dim_Education(EducationID),
  AgegroupID INT NOT NULL REFERENCES Dim_Agegroup(AgegroupID),
  SkillID INT NOT NULL REFERENCES Dim_Skill(SkillID),
  LocationID INT NOT NULL REFERENCES Dim_Location(LocationID),
  TotalUnemployed INT NOT NULL CHECK (TotalUnemployed >= 0),
  TotalLaborForce INT NOT NULL CHECK (TotalLaborForce >= 0),
  UnemploymentRate NUMERIC(5,2) NOT NULL CHECK (UnemploymentRate BETWEEN 0 AND 100),
  EmploymentRate NUMERIC(5,2) NOT NULL CHECK (EmploymentRate BETWEEN 0 AND 100),
  AvgMonthlyIncome NUMERIC(10,2) NOT NULL CHECK (AvgMonthlyIncome >= 0),
  CONSTRAINT uq_unemployment_grain
  UNIQUE (TimeID, EducationID, AgegroupID, SkillID, LocationID)
);
-- Comments: Foreign keys were defined and properly linked to the corresponding dimension tables in order to enfroce referential integrity. The measures TotalUnemployed and TotalLaborForce must not be negative as negative 
-- population values are logically invalid. Therefor, each of these attributes is protected by a CHECK constraint ensuring that only non negative values are accepted.
-- The attributes UnemploymentRate and EmploymentRate represent percentage-based data. They are therefore defined using the data type NUMERIC(5,2) allowing a maximum of five digits in total with two decimal places e.g 100,00.
-- In addition, CHECK constraints ensure that these values remain within the logically valid range of 0 to 100 percent. 
-- The attribute AvgMonthlyIncome is defined as NUMERIC(10,2), allowing up to ten digits in total with two decimal places. A CHECK constraint ensures that the value cannot be negative, as income cannot logically fall bellow zero.
-- Finally, a UNIQUE constraint was introduced to prevent duplicaiton of the defined grain. In other words, the database must not allow two or more rows representing the examt same combination of dimensional keys. Allowing
-- such duplicates would compromise analytical consistency as it would be unclear which record represents the correct measure for that multidimensional context.
