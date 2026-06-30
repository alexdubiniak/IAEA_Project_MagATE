-- ====================================================================================
-- CIV 6 MOD: Settlement Small Adjustments
-- AUTHOR: ROMANHOLIDAY
-- ====================================================================================

-- -----------------------------
-- Primary weights & plot prefs
-- -----------------------------
REPLACE INTO AiFavoredItems (ListType, Item, Favored, Value, StringVal, TooltipString) VALUES
  ('StandardSettlePlot', 'Resource Class', 0, 1,  'RESOURCECLASS_BONUS',   'LOC_SETTLEMENT_RECOMMENDATION_STRATEGIC_RESOURCES'),
  ('StandardSettlePlot', 'Specific Resource', 0, 1,  'RESOURCE_COAL',       'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES'),
  ('StandardSettlePlot', 'Specific Resource', 0, 4,  'RESOURCE_OIL',        'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES'),
  ('StandardSettlePlot', 'Specific Resource', 0, 10, 'RESOURCE_ALUMINUM',   'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES'),
  ('StandardSettlePlot', 'Specific Resource', 0, 11, 'RESOURCE_URANIUM',    'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES'),
  ('StandardSettlePlot', 'Specific Feature',  0, 1,  'FEATURE_VOLCANO',     'LOC_SETTLEMENT_RECOMMENDATION_FEATURES');

-- Rebalance recommendations
UPDATE AiFavoredItems
SET Value = 5
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'New Resources'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_NEW_RESOURCES';

UPDATE AiFavoredItems
SET Value = 3
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Resource Class'
  AND StringVal = 'RESOURCECLASS_STRATEGIC'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_STRATEGIC_RESOURCES';

UPDATE AiFavoredItems
SET Value = 4
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Resource Class'
  AND StringVal = 'RESOURCECLASS_LUXURY'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_LUXURY_RESOURCES';

UPDATE AiFavoredItems
SET Value = 1
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Resource Class'
  AND StringVal = 'RESOURCE_HORSES'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES';

UPDATE AiFavoredItems
SET Value = 2
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Resource Class'
  AND StringVal = 'RESOURCE_IRON'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES';

UPDATE AiFavoredItems
SET Value = 5
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Resource Class'
  AND StringVal = 'RESOURCE_NITER'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES';

UPDATE AiFavoredItems
SET Value = -10
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Nearest Friendly City'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_NEAREST_CITY';

UPDATE AiFavoredItems
SET Value = 34
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Coastal'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_COAST';

UPDATE AiFavoredItems
SET Value = 40
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Fresh Water'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_FRESH_WATER';

UPDATE AiFavoredItems
SET Value = -3
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Foreign Continent'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_FOREIGN_CONTINENT';

UPDATE AiFavoredItems
SET Value = 5
WHERE ListType = 'StandardSettlePlot'
  AND Item = 'Specific Feature'
  AND StringVal = 'FEATURE_DEAD_SEA'
  AND TooltipString = 'LOC_SETTLEMENT_RECOMMENDATION_FEATURES';

-- --------------------------------
-- Dark Age settlement adjustments
-- --------------------------------
DELETE FROM StrategyConditions
WHERE StrategyType = 'STRATEGY_RAPID_EXPANSION'
  AND ConditionFunction = 'Is In Dark Age'
  AND Forbidden = 'true';

INSERT OR IGNORE INTO AiListTypes (ListType) VALUES
  ('Dark_Age_Settlement');

INSERT OR IGNORE INTO Strategy_Priorities (StrategyType, ListType) VALUES
  ('STRATEGY_DARKAGE', 'Dark_Age_Settlement');

INSERT OR IGNORE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
  ('Dark_Age_Settlement', 'Cultural Pressure', 0, 1);

INSERT OR IGNORE INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
  ('AvoidDarkAges', 'PSEUDOYIELD_WONDER', 1, 100);


--------------------------------------------------------------
-- Plot Settlement recommendations

UPDATE PlotEvalConditions SET PoorValue =-40, GoodValue =-16 WHERE ConditionType = 'Nearest Friendly City'; -- PoorValue="-50" GoodValue="-20"
UPDATE PlotEvalConditions SET PoorValue =  0, GoodValue =  6 WHERE ConditionType = 'New Resources'; -- PoorValue="0" GoodValue="4"
UPDATE PlotEvalConditions SET PoorValue = 12, GoodValue = 18 WHERE ConditionType = 'Inner Ring Yield'; -- PoorValue="18" GoodValue="26"
UPDATE PlotEvalConditions SET PoorValue = 10, GoodValue = 20 WHERE ConditionType = 'Total Yield'; -- PoorValue="30" GoodValue="50"
UPDATE PlotEvalConditions SET PoorValue = -1, GoodValue =  8 WHERE ConditionType = 'Coastal'; -- PoorValue="-1" GoodValue="12"

UPDATE PlotEvalConditions SET PoorValue = -1, GoodValue =  4 WHERE ConditionType = 'Specific Resource'; -- PoorValue="-1" GoodValue="6"
UPDATE PlotEvalConditions SET PoorValue = -6, GoodValue =  6 WHERE ConditionType = 'Specific Feature'; -- PoorValue="-5" GoodValue="5"
UPDATE PlotEvalConditions SET PoorValue =  3, GoodValue =  6 WHERE ConditionType = 'Resource Class'; -- PoorValue="2" GoodValue="6"
UPDATE PlotEvalConditions SET PoorValue = -4, GoodValue = 15 WHERE ConditionType = 'Foreign Continent'; -- PoorValue="-2" GoodValue="50"

--UPDATE PlotEvalConditions SET PoorValue = 00, GoodValue = 00 WHERE ConditionType = 'Fresh Water'; -- PoorValue="0" GoodValue="20"

-- --------------------------------
-- Plot eval & settlement cadence
-- --------------------------------
-- Default settlement tuning
UPDATE AiFavoredItems
SET Value = 200
WHERE ListType = 'DefaultCitySettlement'
  AND Item = 'SETTLEMENT_CITY_MINIMUM_VALUE';

UPDATE AiFavoredItems
SET Value = 2
WHERE ListType = 'DefaultCitySettlement'
  AND Item = 'SETTLEMENT_ADDITIONAL_VALUE_PER_CITY';

UPDATE AiFavoredItems
SET Value = 6
WHERE ListType = 'DefaultCitySettlement'
  AND Item = 'SETTLEMENT_DECAY_TURNS';

UPDATE AiFavoredItems
SET Value = 15
WHERE ListType = 'DefaultCitySettlement'
  AND Item = 'SETTLEMENT_MIN_VALUE_NEEDED';

-- Medieval adjustments
UPDATE AiFavoredItems
SET Value = -3
WHERE ListType = 'MedievalSettlements'
  AND Item = 'SETTLEMENT_MIN_VALUE_NEEDED';

UPDATE AiFavoredItems
SET Value = 100
WHERE ListType = 'MedievalSettlements'
  AND Item = 'SETTLEMENT_CITY_MINIMUM_VALUE';

-- Expansion adjustments
UPDATE AiFavoredItems
SET Value = -11
WHERE ListType = 'ExpansionSettlementBoost'
  AND Item = 'SETTLEMENT_MIN_VALUE_NEEDED';

-- Expansionist persona
UPDATE AiFavoredItems
SET Value = 100
WHERE ListType = 'ExpansionistCitySettlement'
  AND Item = 'SETTLEMENT_CITY_MINIMUM_VALUE';

-- --------------------------
-- Operational team behavior
-- --------------------------

/*
UPDATE AiOperationTeams
SET InitialStrengthAdvantage = -10,
    OngoingStrengthAdvantage = -10
WHERE TeamName = 'Settle City Team'
  AND OperationName = 'Settle New City';
*/

UPDATE OpTeamRequirements
SET MinNumber = 1, MaxNumber = 1
WHERE TeamName = 'Settle City Team'
  AND AiType = 'UNITAI_SETTLE';

UPDATE OpTeamRequirements
SET MinNumber = 1, MaxNumber = 5
WHERE TeamName = 'Settle City Team'
  AND AiType = 'UNITAI_COMBAT';

/*
-- Add broader unit mix
INSERT INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber) VALUES
  ('Settle City Team', 'UNITTYPE_LAND_COMBAT', 1, 3),
  ('Settle City Team', 'UNITAI_EXPLORE',       0, 1),
  ('Settle City Team', 'UNITTYPE_SIEGE_SUPPORT', 0, 0),
  ('Settle City Team', 'UNITTYPE_SIEGE',         0, 0);
*/

-- ====================================================================================
-- COMMENTED-OUT SQL (reference / experiments) — kept for ROMANHOLIDAY provenance
-- ====================================================================================

/*
-- Yield-based inner/total ring scoring examples
('StandardSettlePlot', 'Inner Ring Yield', 0, 1, 'YIELD_FOOD',       'LOC_SETTLEMENT_RECOMMENDATION_INNER_YIELD'),
('StandardSettlePlot', 'Inner Ring Yield', 0, 2, 'YIELD_PRODUCTION', 'LOC_SETTLEMENT_RECOMMENDATION_INNER_YIELD'),
('StandardSettlePlot', 'Inner Ring Yield', 0, 1, 'YIELD_SCIENCE',    'LOC_SETTLEMENT_RECOMMENDATION_INNER_YIELD'),
('StandardSettlePlot', 'Inner Ring Yield', 0, 1, 'YIELD_CULTURE',    'LOC_SETTLEMENT_RECOMMENDATION_INNER_YIELD'),
('StandardSettlePlot', 'Inner Ring Yield', 0, 1, 'YIELD_FAITH',      'LOC_SETTLEMENT_RECOMMENDATION_INNER_YIELD'),
('StandardSettlePlot', 'Total Yield',      0, 1, 'YIELD_FOOD',       'LOC_SETTLEMENT_RECOMMENDATION_TOTAL_YIELD'),
('StandardSettlePlot', 'Total Yield',      0, 1, 'YIELD_PRODUCTION', 'LOC_SETTLEMENT_RECOMMENDATION_TOTAL_YIELD'),
('StandardSettlePlot', 'Total Yield',      0, 1, 'YIELD_SCIENCE',    'LOC_SETTLEMENT_RECOMMENDATION_TOTAL_YIELD'),
('StandardSettlePlot', 'Total Yield',      0, 1, 'YIELD_CULTURE',    'LOC_SETTLEMENT_RECOMMENDATION_TOTAL_YIELD'),
('StandardSettlePlot', 'Total Yield',      0, 1, 'YIELD_FAITH',      'LOC_SETTLEMENT_RECOMMENDATION_TOTAL_YIELD');
*/

/*
-- Resource emphasis variants
-- ('StandardSettlePlot', 'New Resources',   0, 5, NULL, 'LOC_SETTLEMENT_RECOMMENDATION_NEW_RESOURCES'),
-- ('StandardSettlePlot', 'Resource Class',  0, 3, 'RESOURCECLASS_STRATEGIC', 'LOC_SETTLEMENT_RECOMMENDATION_STRATEGIC_RESOURCES'),
-- ('StandardSettlePlot', 'Resource Class',  0, 4, 'RESOURCECLASS_LUXURY',    'LOC_SETTLEMENT_RECOMMENDATION_STRATEGIC_RESOURCES'),
-- ('StandardSettlePlot', 'Specific Resource', 0, 1, 'RESOURCE_IRON',   'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES'),
-- ('StandardSettlePlot', 'Specific Resource', 0, 1, 'RESOURCE_HORSES', 'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES'),
-- ('StandardSettlePlot', 'Specific Resource', 0, 3, 'RESOURCE_NITER',  'LOC_SETTLEMENT_RECOMMENDATION_RESOURCES'),
-- ('StandardSettlePlot', 'Specific Feature',  0, -9, 'FEATURE_ICE', 'LOC_SETTLEMENT_RECOMMENDATION_FEATURES'),
-- ('StandardSettlePlot', 'Specific Feature',  0, 1,  'FEATURE_DEAD_SEA', 'LOC_SETTLEMENT_RECOMMENDATION_FEATURES'),
-- ('StandardSettlePlot', 'Foreign Continent', 0, -4, NULL, 'LOC_SETTLEMENT_RECOMMENDATION_FOREIGN_CONTINENT'),
-- ('StandardSettlePlot', 'Nearest Friendly City', 0, -9, NULL, 'LOC_SETTLEMENT_RECOMMENDATION_NEAREST_CITY'),
-- ('StandardSettlePlot', 'Fresh Water', 0, 25, NULL, 'LOC_SETTLEMENT_RECOMMENDATION_FRESH_WATER'),
-- ('StandardSettlePlot', 'Coastal',     0, 14, NULL, 'LOC_SETTLEMENT_RECOMMENDATION_COAST');
*/

/*
-- Natural wonder blanket scoring (engine quirk note)
-- HACK NOTE: If the specific feature is a natural wonder, that value will apply to all natural wonders. When we break them out individually, we'll fix this, but this is our starting point - AWG
-- INSERT OR IGNORE INTO AiFavoredItems (ListType, Favored, Value, Item, StringVal, TooltipString)
-- SELECT 'StandardSettlePlot', 0, 1, 'Specific Feature', FeatureType, 'LOC_SETTLEMENT_RECOMMENDATION_FEATURES'
-- FROM Features
-- WHERE NaturalWonder = 1;
*/

/*
-- Golden age point idea
-- <Row ListType="AvoidDarkAges" Item="PSEUDOYIELD_GOLDENAGE_POINT" Value="500"/>
*/

/*
-- Credit Cypryan (notes on city count heuristics)
-- SETTLEMENT_CITY_MINIMUM_VALUE / SETTLEMENT_CITY_VALUE_MULTIPLIER = Amount of cities AI tries to settle
-- Additive with standard 100 results in 100-75=25 -> 25/5 = 5 cities

-- <Row ListType="DefaultCitySettlement" Item="SETTLEMENT_MIN_VALUE_NEEDED" Value="30"/>
-- <Row ListType="DefaultCitySettlement" Item="SETTLEMENT_ADDITIONAL_VALUE_PER_CITY" Value="3"/>
-- <Row ListType="DefaultCitySettlement" Item="SETTLEMENT_DECAY_TURNS" Value="9"/>
-- <Row ListType="DefaultCitySettlement" Item="SETTLEMENT_DECAY_AMOUNT" Value="3"/>
-- <Row ListType="DefaultCitySettlement" Item="SETTLEMENT_CITY_MINIMUM_VALUE" Value="100"/>
-- <Row ListType="DefaultCitySettlement" Item="SETTLEMENT_CITY_VALUE_MULTIPLIER" Value="5"/>

-- <Row ListType="ExpansionistCitySettlement" Item="SETTLEMENT_MIN_VALUE_NEEDED" Value="-25"/>
-- <Row ListType="ExpansionistCitySettlement" Item="SETTLEMENT_ADDITIONAL_VALUE_PER_CITY" Value="-1"/>
-- <Row ListType="ExpansionistCitySettlement" Item="SETTLEMENT_DECAY_TURNS" Value="-3"/>
-- <Row ListType="ExpansionistCitySettlement" Item="SETTLEMENT_DECAY_AMOUNT" Value="3"/>
-- <Row ListType="ExpansionistCitySettlement" Item="SETTLEMENT_CITY_MINIMUM_VALUE" Value="50"/>
-- <Row ListType="ExpansionistCitySettlement" Item="SETTLEMENT_CITY_VALUE_MULTIPLIER" Value="1"/>

-- Naval
-- <Row ListType="NavalSettlementBoost" Item="SETTLEMENT_CITY_MINIMUM_VALUE" Value="100"/>
-- <Row ListType="NavalSettlementBoost" Item="SETTLEMENT_CITY_VALUE_MULTIPLIER" Value="2"/>

-- Medieval
-- <Row ListType="MedievalSettlements" Item="SETTLEMENT_MIN_VALUE_NEEDED" Value="-10"/>
-- <Row ListType="MedievalSettlements" Item="SETTLEMENT_DECAY_TURNS" Value="-3"/>
-- <Row ListType="MedievalSettlements" Item="SETTLEMENT_CITY_MINIMUM_VALUE" Value="50"/>

-- Expansion
-- <Row ListType="ExpansionSettlementBoost" Item="SETTLEMENT_MIN_VALUE_NEEDED" Value="-15"/>
-- <Row ListType="ExpansionSettlementBoost" Item="SETTLEMENT_DECAY_TURNS" Value="-3"/>
-- <Row ListType="ExpansionSettlementBoost" Item="SETTLEMENT_CITY_MINIMUM_VALUE" Value="50"/>
-- <Row ListType="ExpansionSettlementBoost" Item="SETTLEMENT_CITY_VALUE_MULTIPLIER" Value="1"/>
*/

/*
-- Alternative tests (kept for tuning)
-- UPDATE AiFavoredItems SET Value = 6 WHERE ListType = 'DefaultCitySettlement' AND Item = 'SETTLEMENT_CITY_VALUE_MULTIPLIER';
-- UPDATE AiFavoredItems SET Value = 4 WHERE ListType = 'DefaultCitySettlement' AND Item = 'SETTLEMENT_DECAY_AMOUNT';
-- UPDATE AiFavoredItems SET Value = 7 WHERE ListType = 'DefaultCitySettlement' AND Item = 'SETTLEMENT_DECAY_TURNS';
-- UPDATE AiFavoredItems SET Value = 4 WHERE ListType = 'DefaultCitySettlement' AND Item = 'SETTLEMENT_DECAY_AMOUNT';
-- UPDATE AiFavoredItems SET Value = 6 WHERE ListType = 'ExpansionistCitySettlement' AND Item = 'SETTLEMENT_DECAY_AMOUNT';
-- UPDATE AiFavoredItems SET Value = -4 WHERE ListType = 'ExpansionistCitySettlement' AND Item = 'SETTLEMENT_DECAY_TURNS';
-- DELETE FROM AiFavoredItems WHERE ListType = 'StandardSettlePlot';
-- UPDATE AiFavoredItems SET Value = 25 WHERE ListType = 'DefaultCitySettlement' AND Item = 'SETTLEMENT_MIN_VALUE_NEEDED';
*/

/*
-- Cultural pressure hooks (reference)
-- <PlotEvalConditions>
--   <Row ConditionType="Cultural Pressure" Value="11"/>
-- </PlotEvalConditions>

-- UPDATE PlotEvalConditions SET PoorValue = -5, GoodValue = 10 WHERE ConditionType = 'Cultural Pressure';

-- <Row ListType="StandardSettlePlot" Item="Cultural Pressure" Favored="false" Value="1"/>
-- <Row ListType="StandardSettlePlot" Item="Cultural Pressure" Favored="true" Value="-6"/>
-- UPDATE AiFavoredItems SET Value = 2 WHERE ListType = 'StandardSettlePlot' AND Favored = 'false' AND Item = 'Cultural Pressure';
*/

/*
-- Naval settle team experiment
-- INSERT OR IGNORE INTO AiTeams (TeamName) VALUES ('RH Naval Settle Team');
-- INSERT OR IGNORE INTO AiOperationTeams (TeamName, OperationName, InitialStrengthAdvantage, OngoingStrengthAdvantage, Condition) VALUES
--   ('RH Naval Settle Team', 'Settle New City', -10, -1, 'IsCoastalTarget');

-- INSERT OR IGNORE INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber, ReconsiderWhilePreparing) VALUES
--   ('RH Naval Settle Team', 'UNITAI_COMBAT', 1, 5, 0);

-- INSERT OR IGNORE INTO OpTeamRequirements (TeamName, AiType, MinNumber, MaxNumber) VALUES
--   ('RH Naval Settle Team', 'UNITTYPE_LAND_COMBAT', 1, 3),
--   ('RH Naval Settle Team', 'UNITAI_SETTLE',       1, 1),
--   ('RH Naval Settle Team', 'UNITTYPE_NAVAL',      0, 2),
--   ('RH Naval Settle Team', 'UNITTYPE_AIR',        0, 0),
--   ('RH Naval Settle Team', 'UNITTYPE_CIVILIAN_LEADER', 0, 1);

-- UPDATE OpTeamRequirements SET ReconsiderWhilePreparing = 0
-- WHERE TeamName = 'Settle City Team' AND AiType = 'UNITAI_COMBAT';
*/
