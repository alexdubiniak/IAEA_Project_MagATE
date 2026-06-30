-- RH_Nuclear_Bomber
-- Author: RH
--------------------------------------------------------------

-- Types
--------------------------------------------------------------
INSERT OR IGNORE INTO Types
        (Type,                          Kind)
VALUES  ('UNIT_RH_NUCLEAR_BOMBER',      'KIND_UNIT');

--------------------------------------------------------------
-- Units
--------------------------------------------------------------
INSERT OR IGNORE INTO Units
        (UnitType,                      Domain,         FormationClass,         PromotionClass,                 PrereqTech, 
         Cost,  Combat, RangedCombat, Bombard, Range, BaseSightRange, BaseMoves, Stackable, CanTargetAir, WMDCapable, IgnoreMoves, 
         PrereqDistrict,                PseudoYieldType,                PurchaseYield,  AdvisorType,   
         Name,                                  Description,   StrategicResource, Maintenance)
SELECT  'UNIT_RH_NUCLEAR_BOMBER',       Domain,         FormationClass,         PromotionClass,                 PrereqTech, 
         Cost,  Combat, RangedCombat, Bombard, Range, BaseSightRange, BaseMoves, Stackable, CanTargetAir, WMDCapable, IgnoreMoves, 
         PrereqDistrict,                PseudoYieldType,                PurchaseYield,  AdvisorType,   
         'LOC_UNIT_RH_NUCLEAR_BOMBER_NAME', 'LOC_UNIT_RH_NUCLEAR_BOMBER_DESCRIPTION', StrategicResource, Maintenance
FROM    Units
WHERE   UnitType='UNIT_JET_BOMBER';

--------------------------------------------------------------
-- Units_XP2 (if Gathering Storm / XP2 is active)
--------------------------------------------------------------
INSERT OR IGNORE INTO Units_XP2
        (UnitType,                      ResourceCost,   ResourceMaintenanceAmount, ResourceMaintenanceType)
SELECT  'UNIT_RH_NUCLEAR_BOMBER',       ResourceCost,   ResourceMaintenanceAmount, ResourceMaintenanceType
FROM    Units_XP2
WHERE   UnitType='UNIT_JET_BOMBER';

--------------------------------------------------------------
-- TypeTags
--------------------------------------------------------------
INSERT OR IGNORE INTO TypeTags
        (Type,                          Tag)
SELECT  'UNIT_RH_NUCLEAR_BOMBER',       Tag
FROM    TypeTags
WHERE   Type='UNIT_JET_BOMBER';

--------------------------------------------------------------
-- UnitAiInfos (AI only)
--------------------------------------------------------------
--INSERT OR IGNORE INTO UnitAiInfos
  --      (UnitType,                      AiType)
--SELECT  'UNIT_RH_NUCLEAR_BOMBER',       AiType
--FROM    UnitAiInfos
--WHERE   UnitType='UNIT_JET_BOMBER';



--------------------------------------------------------------
-- Restrict from player production (AI-only)
--------------------------------------------------------------


INSERT OR IGNORE INTO	TraitModifiers	
			(TraitType,					ModifierId) VALUES		
			('MAJOR_CIV_DEFAULT_TRAIT',	'RH_PLAYER_NO_NUC_BOMBER');

INSERT OR IGNORE INTO	Modifiers	
			(ModifierId,						ModifierType,							SubjectRequirementSetId) VALUES		
			('RH_PLAYER_NO_NUC_BOMBER',	'MODIFIER_PLAYER_UNIT_BUILD_DISABLED', 'PLAYER_IS_HUMAN');

INSERT OR IGNORE INTO	ModifierArguments	
			(ModifierId,						Name,			Value) VALUES		
			('RH_PLAYER_NO_NUC_BOMBER',	'UnitType',		'UNIT_RH_NUCLEAR_BOMBER');

