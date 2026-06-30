-- IAEA Final Cleanup
-- Deletes invalid rows left by optional DLC / unsupported leaders so the DB validator does not kill the mod.

DELETE FROM Adjacency_YieldChanges
WHERE AdjacentDistrict IS NOT NULL
AND AdjacentDistrict NOT IN (SELECT DistrictType FROM Districts);

DELETE FROM BuildingModifiers
WHERE BuildingType NOT IN (SELECT BuildingType FROM Buildings);

DELETE FROM District_Adjacencies
WHERE DistrictType NOT IN (SELECT DistrictType FROM Districts);

DELETE FROM DistrictModifiers
WHERE DistrictType NOT IN (SELECT DistrictType FROM Districts);

DELETE FROM GreatPersonIndividualActionModifiers
WHERE GreatPersonIndividualType NOT IN (SELECT GreatPersonIndividualType FROM GreatPersonIndividuals);

DELETE FROM ProjectCompletionModifiers
WHERE ProjectType NOT IN (SELECT ProjectType FROM Projects);

DELETE FROM RequirementSetRequirements
WHERE RequirementId NOT IN (SELECT RequirementId FROM Requirements);

DELETE FROM RequirementSetRequirements
WHERE RequirementSetId NOT IN (SELECT RequirementSetId FROM RequirementSets);

DELETE FROM TraitModifiers
WHERE TraitType NOT IN (SELECT TraitType FROM Traits);
