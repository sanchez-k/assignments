USE world;

-- Q1: Comparing the electricity/internet access between countries with diff populated cities
SELECT CI.Name AS CityName,
CI.Population AS CityPopulation,
C.Population AS CountryPopulation,
I.ElectricityAccess,
I.InternetAccess
FROM Infrastructure AS I JOIN Country AS C
    ON I.CountryCode = C.Code
JOIN City AS CI
    ON C.Code = CI.CountryCode
ORDER BY CI.Population DESC;

-- Q2: Comparing gov expenditure on education and seeing if theres a correlation with life expectancy
SELECT C.Name AS CountryName,
C.Continent,
C.LifeExpectancy,
E.GovExpenditure
FROM Education AS E JOIN Country AS C
    ON E.CountryCode = C.Code
ORDER BY C.LifeExpectancy DESC;

-- Q3: Seeing if surface area affects access to adequate housing
SELECT C.Name AS CountryName,
C.Continent,
C.SurfaceArea,
H.AccessToAdequateHousing
FROM Housing AS H JOIN Country AS C
    ON H.CountryCode = C.Code
ORDER BY H.AccessToAdequateHousing DESC;

-- Q4: Do countries with better housing and clean water access have higher life expectancy?
SELECT C.Name AS CountryName,
C.LifeExpectancy,
H.AccessToAdequateHousing,
I.CleanWaterAccess
FROM Housing AS H JOIN Country AS C
    ON H.CountryCode = C.Code
JOIN Infrastructure AS I
    ON C.Code = I.CountryCode
ORDER BY C.LifeExpectancy DESC;

-- Q5: Does the distribution of urban and rural populations relate to food insecurity?
SELECT C.Name AS CountryName,
SELECT C.Name AS CountryName,
C.LifeExpectancy,
H.AccessToAdequateHousing,
I.CleanWaterAccess
FROM Housing AS H JOIN Country AS C
    ON H.CountryCode = C.Code
JOIN Infrastructure AS I
    ON C.Code = I.CountryCode
ORDER BY C.LifeExpectancy DESC;

-- Q6: Do wealthier countries have better education and infrastructure access?
SELECT C.Name AS CountryName,
C.GNP,
C.Population,
E.GovExpenditure,
E.LiteracyRateForAges15AndUp,
I.InternetAccess,
I.ElectricityAccess,
I.CleanWaterAccess
FROM Education AS E JOIN Country AS C
    ON E.CountryCode = C.Code
JOIN Infrastructure AS I
    ON C.Code = I.CountryCode
ORDER BY C.GNP DESC;

-- Q7: Do countries with fewer students per teacher have higher literacy rates?
SELECT C.Name AS CountryName,
C.Population AS TotalPopulation,
E.StudentTeacherRatio,
E.LiteracyRateForAges15AndUp
FROM Education AS E JOIN Country AS C
    ON E.CountryCode = C.Code
ORDER BY E.StudentTeacherRatio ASC;

-- Q8: Does the percentage of people speaking an official language relate to access to adequate housing?
SELECT C.Name AS CountryName,
CL.Language,
CL.Percentage AS OfficialLanguagePercentage,
H.AccessToAdequateHousing
FROM Housing AS H JOIN Country AS C
    ON H.CountryCode = C.Code
JOIN CountryLanguage AS CL
    ON C.Code = CL.CountryCode
WHERE CL.IsOfficial = 'T'
ORDER BY CL.Percentage DESC;

-- Q9: Does alcohol consumption have any affect on life expectancy compared to gov expenditure?
SELECT C.Name AS CountryName,
C.LifeExpectancy,
E.GovExpenditure,
PH.AlcoholConsumption
FROM PublicHealth AS PH JOIN Country AS C
    ON PH.CountryCode = C.Code
JOIN Education AS E
    ON C.Code = E.CountryCode
ORDER BY PH.AlcoholConsumption DESC;

-- Q10: Is the number of languages spoken in a country associated with food insecurity?
SELECT C.Name AS CountryName,
COUNT(CL.Language) AS NumberOfLanguages,
PH.FoodInsecurityRate,
PH.UndernourishmentRate
FROM PublicHealth AS PH JOIN Country AS C
    ON PH.CountryCode = C.Code
JOIN CountryLanguage AS CL
    ON C.Code = CL.CountryCode
GROUP BY C.Code,
C.Name,
PH.FoodInsecurityRate,
PH.UndernourishmentRate
ORDER BY NumberOfLanguages DESC;

-- Q11: Which countries have below-average life expectancy, and what is their health data?
SELECT C.Name AS CountryName,
C.LifeExpectancy,
PH.FoodInsecurityRate,
PH.UndernourishmentRate,
PH.ChildStunting,
PH.AlcoholConsumption
FROM PublicHealth AS PH JOIN Country AS C
    ON PH.CountryCode = C.Code
WHERE C.LifeExpectancy < (SELECT AVG(LifeExpectancy) FROM Country)
ORDER BY C.LifeExpectancy ASC;

-- Q12: Which countries have above average alcohol consumption, and how does their life expectancy compare?
SELECT C.Name AS CountryName,
C.Continent,
C.Population,
C.LifeExpectancy,
PH.AlcoholConsumption
FROM PublicHealth AS PH JOIN Country AS C
    ON PH.CountryCode = C.Code
WHERE PH.AlcoholConsumption > (SELECT AVG(AlcoholConsumption) FROM PublicHealth)
ORDER BY PH.AlcoholConsumption DESC;

-- Q13: Which countries have below-average literacy rates, and how is the student-teacher ratio?
SELECT C.Name AS CountryName,
C.Population,
E.LiteracyRateForAges15AndUp,
E.StudentTeacherRatio
FROM Education AS E JOIN Country AS C
    ON E.CountryCode = C.Code
WHERE E.LiteracyRateForAges15AndUp < (SELECT AVG(LiteracyRateForAges15AndUp) FROM Education)
ORDER BY E.LiteracyRateForAges15AndUp ASC;

-- Q14: Comparing the population of a city with ones who have 100% electricity access
SELECT C.Name AS CountryName, CI.Name AS CityName, CI.Population
FROM Infrastructure AS I
JOIN Country AS C
    ON I.CountryCode = C.Code
JOIN City AS CI
    ON C.Code = CI.CountryCode
WHERE CI.CountryCode IN (SELECT CountryCode FROM Infrastructure WHERE ElectricityAccess = 100)
ORDER BY Population DESC
LIMIT 10;

-- Q15: Comparing the populations of cities in countries with more than 50 students per teacher
SELECT C.Name, CI.Name AS CityName, CI.Population
FROM City AS CI
JOIN Country AS C
    ON CI.CountryCode = C.Code
WHERE CI.CountryCode IN (SELECT CountryCode FROM Education WHERE StudentTeacherRatio > 50)
ORDER BY CI.Population DESC;

-- Q16: Comparing countries whose alcohol consumption is within 2 litres of the max amount of alcohol consumed
SELECT Country.Name AS CountryName, PublicHealth.AlcoholConsumption
FROM Country
JOIN PublicHealth ON Country.Code = PublicHealth.CountryCode
WHERE PublicHealth.AlcoholConsumption >= (SELECT MAX(AlcoholConsumption) FROM PublicHealth) - 2
ORDER BY PublicHealth.AlcoholConsumption DESC;

-- Q17: Comparing countries where more than 50% of people are food insecure
SELECT Name AS CountryName, Continent, Region, Population
FROM Country
WHERE Code IN (SELECT CountryCode FROM PublicHealth
               WHERE FoodInsecurityRate > 50)
ORDER BY Continent ASC;

-- Q18: Getting African countries with no public health data
SELECT Name AS CountryName, Population
FROM Country
WHERE Continent = 'Africa'
  AND Code NOT IN (SELECT CountryCode FROM PublicHealth)
ORDER BY Population DESC
LIMIT 10;

-- Q19: How does access to clean water compare to countries with higher than average rural populations?
SELECT C.Name AS CountryName,
C.Continent,
C.Population,
H.RuralPopulation,
H.UrbanPopulation,
I.CleanWaterAccess,
I.ElectricityAccess
FROM Housing AS H JOIN Country AS C
    ON H.CountryCode = C.Code
JOIN Infrastructure AS I
    ON C.Code = I.CountryCode
WHERE H.RuralPopulation > (SELECT AVG(RuralPopulation) FROM Housing)
ORDER BY H.RuralPopulation DESC;

-- Q20: Which languages are spoken in countries where more than 85% of the population lives in urban areas?
SELECT C.Name AS CountryName,
CL.Language,
CL.IsOfficial,
CL.Percentage AS LanguagePercentage,
H.UrbanPopulation,
H.RuralPopulation
FROM Housing AS H JOIN Country AS C
    ON H.CountryCode = C.Code
JOIN CountryLanguage AS CL
    ON C.Code = CL.CountryCode
WHERE H.UrbanPopulation > 85
ORDER BY H.UrbanPopulation DESC;