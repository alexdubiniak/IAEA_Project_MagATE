-- ====================================================================================
-- RHAI: Operations 1
-- AUTHOR: ROMANHOLIDAY
-- Special thanks: Infixo
-- ====================================================================================

-- --------------------------
-- Operations Base Limits
-- --------------------------
UPDATE AiFavoredItems
SET Value = 2
WHERE ListType = 'BaseOperationsLimits' AND Item = 'OP_DEFENSE';

UPDATE AiFavoredItems
SET Value = 2
WHERE ListType = 'BaseOperationsLimits' AND Item = 'OP_SETTLE';

UPDATE AiFavoredItems
SET Value = 2
WHERE ListType = 'BaseOperationsLimits' AND Item = 'CITY_ASSAULT';

UPDATE AiFavoredItems
SET Value = 1
WHERE ListType = 'PerWarOperationsLimits' AND Item = 'CITY_ASSAULT';

--INSERT OR IGNORE INTO AiFavoredItems (ListType, Item, Value) VALUES
--  ('PerWarOperationsLimits', 'OP_DEFENSE', 1);

-- --------------------------
-- Unit Priority Boosts
-- --------------------------
UPDATE AiFavoredItems
SET Value = 50
WHERE ListType = 'UnitPriorityBoosts' AND Item = 'UNIT_SETTLER';

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES
  ('UnitPriorityBoosts', 'UNIT_CATAPULT', 4),
  ('UnitPriorityBoosts', 'UNIT_GALLEY', -15),
  ('UnitPriorityBoosts', 'UNIT_QUADRIREME', 40),
  ('UnitPriorityBoosts', 'UNIT_PRIVATEER', 45),
  ('UnitPriorityBoosts', 'UNIT_BUILDER', 900),
  ('UnitPriorityBoosts', 'UNIT_SLINGER', 50),
  ('UnitPriorityBoosts', 'UNIT_ARCHER', 40),
  ('UnitPriorityBoosts', 'UNIT_CROSSBOWMAN', 40),
  ('UnitPriorityBoosts', 'UNIT_HORSEMAN', 15),
  ('UnitPriorityBoosts', 'UNIT_KNIGHT', 30),
  ('UnitPriorityBoosts', 'UNIT_BOMBARD', 16),
  ('UnitPriorityBoosts', 'UNIT_ARTILLERY', 10),
  ('UnitPriorityBoosts', 'UNIT_ROCKET_ARTILLERY', 20),
  ('UnitPriorityBoosts', 'UNIT_TANK', 10),
  ('UnitPriorityBoosts', 'UNIT_MODERN_ARMOR', 15),
  ('UnitPriorityBoosts', 'UNIT_INFANTRY', -10),
  ('UnitPriorityBoosts', 'UNIT_MECHANIZED_INFANTRY', -10),
  ('UnitPriorityBoosts', 'UNIT_SUBMARINE', -10),
  ('UnitPriorityBoosts', 'UNIT_AT_CREW', -15),
  ('UnitPriorityBoosts', 'UNIT_FIGHTER', -100),
  ('UnitPriorityBoosts', 'UNIT_BOMBER', 100),
  ('UnitPriorityBoosts', 'UNIT_JET_BOMBER', 95),
  ('UnitPriorityBoosts', 'UNIT_JET_FIGHTER', -90),
  ('UnitPriorityBoosts', 'UNIT_NATURALIST', 3),
  ('UnitPriorityBoosts', 'UNIT_GURU', -20),
  ('UnitPriorityBoosts', 'UNIT_INQUISITOR', -12),
  ('UnitPriorityBoosts', 'UNIT_MILITARY_ENGINEER', -99),
  ('UnitPriorityBoosts', 'UNIT_SPEC_OPS', -9),
  ('UnitPriorityBoosts', 'UNIT_HELICOPTER', -16);

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
  ('UnitPriorityBoosts', 'UNIT_ANTIAIR_GUN', 1, 950),
  ('UnitPriorityBoosts', 'UNIT_MOBILE_SAM', 1, 950),
  ('UnitPriorityBoosts', 'UNIT_BIPLANE', 0, -90),
  ('UnitPriorityBoosts', 'UNIT_NUCLEAR_SUBMARINE', 0, -300);

-- Support Units
INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES
  ('UnitPriorityBoosts', 'UNIT_SIEGE_TOWER', 2),
  ('UnitPriorityBoosts', 'UNIT_MEDIC', -75),
  ('UnitPriorityBoosts', 'UNIT_SUPPLY_CONVOY', -35),
  ('UnitPriorityBoosts', 'UNIT_OBSERVATION_BALLOON', -40),
  ('UnitPriorityBoosts', 'UNIT_DRONE', -60);

-- Unique Units boost
INSERT OR IGNORE INTO AiFavoredItems (ListType, Value, Item)
SELECT 'UnitPriorityBoosts', 50, UnitType
FROM Units
WHERE TraitType IS NOT NULL;

-- --------------------------
-- Improvements
-- --------------------------
INSERT OR REPLACE INTO AiListTypes (ListType) VALUES
  ('DefaultImprovements');

INSERT OR REPLACE INTO AiLists (ListType, LeaderType, System) VALUES
  ('DefaultImprovements', 'TRAIT_LEADER_MAJOR_CIV', 'Improvements');

INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
  ('DefaultImprovements', 'IMPROVEMENT_MINE', 1, 40),
  ('DefaultImprovements', 'IMPROVEMENT_PASTURE', 1, 9),
  ('DefaultImprovements', 'IMPROVEMENT_FORT', 0, -75);

INSERT INTO AiFavoredItems (ListType, Item, Value) VALUES
  ('DefaultImprovements', 'IMPROVEMENT_QUARRY', -8);

INSERT OR IGNORE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
  ('DefaultImprovements', 'IMPROVEMENT_STEPWELL', 1, 5),
  ('DefaultImprovements', 'IMPROVEMENT_CITY_PARK', 1, 90),
  ('DefaultImprovements', 'IMPROVEMENT_FISHERY', 1, 25),
  ('DefaultImprovements', 'IMPROVEMENT_MOUNTAIN_TUNNEL', 0, -80),
  ('DefaultImprovements', 'IMPROVEMENT_SKI_RESORT', 1, 90),
  ('DefaultImprovements', 'IMPROVEMENT_MISSILE_SILO', 1, 20),
  ('DefaultImprovements', 'IMPROVEMENT_GEOTHERMAL_PLANT', 1, 90),
  ('DefaultImprovements', 'IMPROVEMENT_OFFSHORE_OIL_RIG', 1, 500),
  ('DefaultImprovements', 'IMPROVEMENT_OIL_WELL', 1, 500);

INSERT OR IGNORE INTO AiFavoredItems (ListType, Item, Favored, Value)
SELECT 'DefaultImprovements', 'IMPROVEMENT_INDUSTRY', 1, 100
FROM Types WHERE Type = 'IMPROVEMENT_INDUSTRY';

INSERT OR IGNORE INTO AiFavoredItems (ListType, Item, Favored, Value)
SELECT 'DefaultImprovements', 'IMPROVEMENT_CORPORATION', 1, 100
FROM Types WHERE Type = 'IMPROVEMENT_CORPORATION';

-- --------------------------
-- Unit AI Type Adjustments
-- --------------------------
DELETE FROM UnitAiInfos
WHERE UnitType = 'UNIT_GREAT_SCIENTIST' AND AiType = 'UNITAI_LEADER';

INSERT OR REPLACE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_RANGED'
FROM Units
WHERE Domain = 'DOMAIN_AIR';

INSERT OR REPLACE INTO UnitAiInfos (UnitType, AiType) VALUES
  ('UNIT_GIANT_DEATH_ROBOT', 'UNITTYPE_SIEGE'),
  ('UNIT_BATTERING_RAM', 'UNITTYPE_SIEGE'),
  ('UNIT_SIEGE_TOWER', 'UNITTYPE_SIEGE'),
  ('UNIT_BOMBER', 'UNITTYPE_SIEGE'),
  ('UNIT_JET_BOMBER', 'UNITTYPE_SIEGE');

INSERT OR REPLACE INTO UnitAiInfos (UnitType, AiType) VALUES
  ('UNIT_QUADRIREME', 'UNITAI_EXPLORE'),
  ('UNIT_PRIVATEER', 'UNITAI_EXPLORE'),
  ('UNIT_GERMAN_UBOAT', 'UNITAI_EXPLORE');

INSERT INTO UnitAiTypes (AiType) VALUES
  ('UNITTYPE_ANTIAIR_SUPPORT');

INSERT INTO UnitAiInfos (UnitType, AiType) VALUES
  ('UNIT_ANTIAIR_GUN', 'UNITTYPE_ANTIAIR_SUPPORT'),
  ('UNIT_MOBILE_SAM', 'UNITTYPE_ANTIAIR_SUPPORT');

INSERT INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_RH_GDR');
INSERT INTO UnitAiInfos (UnitType, AiType) VALUES
  ('UNIT_GIANT_DEATH_ROBOT', 'UNITTYPE_RH_GDR');

INSERT INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_RH_CARRIER');
INSERT INTO UnitAiInfos (UnitType, AiType) VALUES
  ('UNIT_AIRCRAFT_CARRIER', 'UNITTYPE_RH_CARRIER');

INSERT OR IGNORE INTO Types (Type, Kind) VALUES
  ('PSEUDOYIELD_RH_UNIT_ANTI_AIR', 'KIND_PSEUDOYIELD');

INSERT OR REPLACE INTO PseudoYields (PseudoYieldType, DefaultValue) VALUES
  ('PSEUDOYIELD_RH_UNIT_ANTI_AIR', 95000);

UPDATE Units
SET PseudoYieldType = 'PSEUDOYIELD_RH_UNIT_ANTI_AIR'
WHERE UnitType IN ('UNIT_ANTIAIR_GUN', 'UNIT_MOBILE_SAM');

UPDATE Units
SET PseudoYieldType = 'PSEUDOYIELD_UNIT_COMBAT'
WHERE UnitType = 'UNIT_NUCLEAR_SUBMARINE';

-- Bombard Support
INSERT INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_BOMBARD_SUPPORT');
INSERT INTO UnitAiInfos (UnitType, AiType) VALUES
  ('UNIT_OBSERVATION_BALLOON', 'UNITTYPE_BOMBARD_SUPPORT'),
  ('UNIT_SUPPLY_CONVOY', 'UNITTYPE_BOMBARD_SUPPORT'),
  ('UNIT_ANTIAIR_GUN', 'UNITTYPE_BOMBARD_SUPPORT'),
  ('UNIT_MOBILE_SAM', 'UNITTYPE_BOMBARD_SUPPORT'),
  ('UNIT_DRONE', 'UNITTYPE_BOMBARD_SUPPORT');

-- Bombard
INSERT INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_BOMBARD');
INSERT INTO UnitAiInfos (UnitType, AiType) VALUES
  ('UNIT_CATAPULT', 'UNITTYPE_BOMBARD'),
  ('UNIT_TREBUCHET', 'UNITTYPE_BOMBARD'),
  ('UNIT_BOMBARD', 'UNITTYPE_BOMBARD'),
  ('UNIT_ARTILLERY', 'UNITTYPE_BOMBARD'),
  ('UNIT_ROCKET_ARTILLERY', 'UNITTYPE_BOMBARD');

-- Melee Promo Class
INSERT OR IGNORE INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_RH_MELEE_LAND_PROMO_CLASS');
REPLACE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_RH_MELEE_LAND_PROMO_CLASS'
FROM Units
WHERE Domain = 'DOMAIN_LAND' AND PromotionClass = 'PROMOTION_CLASS_MELEE';

-- Warrior Monk usage
INSERT OR IGNORE INTO UnitAiInfos (UnitType, AiType) VALUES
  ('UNIT_WARRIOR_MONK', 'UNITAI_EXPLORE'),
  ('UNIT_WARRIOR_MONK', 'UNITTYPE_LAND_COMBAT'),
  ('UNIT_WARRIOR_MONK', 'UNITAI_COMBAT'),
  ('UNIT_WARRIOR_MONK', 'UNITTYPE_MELEE');

INSERT OR IGNORE INTO Units_XP2 (UnitType, CanFormMilitaryFormation) VALUES
  ('UNIT_SPY', 0);

-- Anti-Air unit type
INSERT OR IGNORE INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_ANTIAIR');
REPLACE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_ANTIAIR'
FROM Units
WHERE AntiAirCombat > 0;

DELETE FROM UnitAiInfos
WHERE AiType = 'UNITTYPE_ANTIAIR' AND UnitType = 'UNIT_GIANT_DEATH_ROBOT';

-- Naval Siege
INSERT OR IGNORE INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_NAVAL_SIEGE');
REPLACE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_NAVAL_SIEGE'
FROM Units
WHERE Domain = 'DOMAIN_SEA' AND PromotionClass = 'PROMOTION_CLASS_NAVAL_RANGED' AND Range >= 2;

-- Naval Ranged
INSERT OR IGNORE INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_NAVAL_RANGED');
REPLACE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_NAVAL_SIEGE'
FROM Units
WHERE Domain = 'DOMAIN_SEA' AND PromotionClass = 'PROMOTION_CLASS_NAVAL_RANGED' AND Range >= 1;

-- Naval Melee
REPLACE INTO UnitAiTypes (AiType) VALUES ('UNITTYPE_NAVAL_MELEE');
REPLACE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_NAVAL_MELEE'
FROM Units
WHERE Domain = 'DOMAIN_SEA' AND PromotionClass = 'PROMOTION_CLASS_NAVAL_MELEE';

-- --------------------------
-- Default Promotion Class prefs
-- --------------------------
INSERT OR REPLACE INTO AiListTypes (ListType) VALUES
  ('DefaultUnitBuilds');

INSERT OR REPLACE INTO AiLists (ListType, LeaderType, System) VALUES
  ('DefaultUnitBuilds', 'TRAIT_LEADER_MAJOR_CIV', 'UnitPromotionClasses');

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
  ('DefaultUnitBuilds', 'PROMOTION_CLASS_NAVAL_RANGED', 1, 21),
  ('DefaultUnitBuilds', 'PROMOTION_CLASS_SIEGE', 1, 15),
  ('DefaultUnitBuilds', 'PROMOTION_CLASS_RANGED', 1, 4),
  ('DefaultUnitBuilds', 'PROMOTION_CLASS_GIANT_DEATH_ROBOT', 0, -140),
  ('DefaultUnitBuilds', 'PROMOTION_CLASS_AIR_BOMBER', 1, 100),
  ('DefaultUnitBuilds', 'PROMOTION_CLASS_AIR_FIGHTER', 0, -100),
  ('DefaultUnitBuilds', 'PROMOTION_CLASS_NAVAL_MELEE', 0, -10);

INSERT OR REPLACE INTO AiFavoredItems (ListType, Item, Value) VALUES
  ('DefaultUnitBuilds', 'PROMOTION_CLASS_ANTI_CAVALRY', -5);

-- --------------------------
-- Global Parameters & Victory Conditions
-- --------------------------
UPDATE Leaders
SET OperationList = 'Default_List'
WHERE InheritFrom = 'LEADER_DEFAULT';

UPDATE GlobalParameters SET Value = '15' WHERE Name = 'DIPLOMACY_WAR_MIN_TURNS';
UPDATE GlobalParameters SET Value = '15' WHERE Name = 'DIPLOMACY_PEACE_MIN_TURNS';
UPDATE GlobalParameters SET Value = '96' WHERE Name = 'WARMONGER_LIBERATE_POINTS';
UPDATE GlobalParameters SET Value = '220' WHERE Name = 'WAR_WEARINESS_DECAY_TURN_AT_PEACE';
UPDATE GlobalParameters SET Value = '2200' WHERE Name = 'WAR_WEARINESS_DECAY_PEACE_DECLARED';
UPDATE GlobalParameters SET Value = 280 WHERE Name = 'WARMONGER_RAZE_PENALTY_PERCENT';
UPDATE GlobalParameters SET Value = 230 WHERE Name = 'WARMONGER_FINAL_MAJOR_CITY_MULTIPLIER';
UPDATE GlobalParameters SET Value = 135 WHERE Name = 'WARMONGER_FINAL_MINOR_CITY_MULTIPLIER';
UPDATE GlobalParameters SET Value = '6' WHERE Name = 'AI_TURNS_BETWEEN_FRIENDSHIP_OFFERS';
UPDATE GlobalParameters SET Value = '12' WHERE Name = 'AI_TURNS_BETWEEN_TRADES';

UPDATE ModifierArguments
SET Value = 950
WHERE ModifierId = 'MINOR_CIV_PRODUCTION_MILITARY' AND Name = 'Amount';

UPDATE ModifierArguments
SET Value = 850
WHERE ModifierId = 'MINOR_CIV_PRODUCTION_WALLS' AND Name = 'Amount';

UPDATE Victories SET CriticalPercentage = 75 WHERE VictoryType = 'VICTORY_RELIGIOUS';
UPDATE Victories SET CriticalPercentage = 65 WHERE VictoryType = 'VICTORY_CULTURE';
UPDATE Victories SET CriticalPercentage = 85 WHERE VictoryType = 'VICTORY_DIPLOMATIC';

-- --------------------------
-- Scout Use
-- --------------------------
UPDATE AiFavoredItems SET Value = 150 WHERE ListType = 'DefaultScoutUse' AND Item = 'DEFAULT_LAND_SCOUTS';
UPDATE AiFavoredItems SET Value = 150 WHERE ListType = 'DefaultScoutUse' AND Item = 'LAND_SCOUTS_PER_PRIMARY_REGION';

-- --------------------------
-- New Operation Types
-- --------------------------
INSERT OR REPLACE INTO AiOperationTypes (OperationType, Value)
SELECT 'OP_BLITZ', MAX(Value)+1 FROM AiOperationTypes;

INSERT OR REPLACE INTO AiOperationTypes (OperationType, Value)
SELECT 'OP_RH_AGGRESSIVE_PILLAGE', MAX(Value)+1 FROM AiOperationTypes;

INSERT OR REPLACE INTO AiOperationTypes (OperationType, Value)
SELECT 'OP_RH_GDR_ASSAULT', MAX(Value)+1 FROM AiOperationTypes;

INSERT OR REPLACE INTO AiOperationTypes (OperationType, Value)
SELECT 'OP_RH_LONG_RANGE_ATTACK', MAX(Value)+1 FROM AiOperationTypes;

INSERT OR REPLACE INTO AiOperationTypes (OperationType, Value)
SELECT 'OP_RH_FIGHTER_ATTACK', MAX(Value)+1 FROM AiOperationTypes;

-- ====================================================================================
-- COMMENTED-OUT SQL (Reference / Experiments) — retained for ROMANHOLIDAY provenance
-- ====================================================================================

/*
-- Example: Extra per-war naval superiority
-- INSERT OR IGNORE INTO AiFavoredItems(ListType, Item, Value) VALUES
-- ('PerWarOperationsLimits', 'NAVAL_SUPERIORITY', 1);

-- Example: Removing/re-adding UNIT_ANTIAIR_GUN
-- DELETE FROM Units WHERE UnitType = 'UNIT_ANTIAIR_GUN';
-- INSERT INTO Units (...) VALUES (...);

-- Example: Unit tweaks
-- ('UnitPriorityBoosts', 'UNIT_NATURALIST', 12)
-- ('UnitPriorityBoosts', 'UNIT_TREBUCHET', 1)

-- Example: Remove Siege Support types
-- DELETE FROM UnitAiInfos WHERE AiType = 'UNITTYPE_SIEGE_SUPPORT' AND UnitType = 'UNIT_SUPPLY_CONVOY';
-- DELETE FROM UnitAiInfos WHERE AiType = 'UNITTYPE_SIEGE_SUPPORT' AND UnitType = 'UNIT_MEDIC';

-- Example: Operation type tuning
-- UPDATE AiOperationTypes SET Value = 0 WHERE OperationType = 'ATTACK_BARBARIANS';
-- UPDATE AiOperationTypes SET Value = 1 WHERE OperationType = 'CITY_ASSAULT';
-- UPDATE AiOperationTypes SET Value = 2 WHERE OperationType = 'OP_ESCORT';
-- UPDATE AiOperation
