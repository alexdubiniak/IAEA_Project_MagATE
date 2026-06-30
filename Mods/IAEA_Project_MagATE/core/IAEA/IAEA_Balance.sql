-- IAEA Balance
-- Final clean baseline.
-- Makes nuclear weapon projects expensive enough for the crisis to matter.

UPDATE Projects
SET Cost = 1300
WHERE ProjectType = 'PROJECT_BUILD_NUCLEAR_DEVICE';

UPDATE Projects
SET Cost = 1500
WHERE ProjectType = 'PROJECT_BUILD_THERMONUCLEAR_DEVICE';
