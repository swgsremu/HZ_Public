-- FRS force-rank skill box rebalance patch.
-- Applies rank 0-11 command/stat updates for both light and dark force ranks.
-- Also enforces zero skill-point cost for all FRS rank boxes.

START TRANSACTION;

-- Light rank updates
UPDATE skills SET skill_commands = 'ranged_damage_mitigation_1', skill_mods = '', skill_points_required = 0 WHERE skill_name = 'force_rank_light_novice';
UPDATE skills SET skill_commands = 'forceMeditate', skill_mods = 'force_power_light=10,force_control_light=10,jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_01';
UPDATE skills SET skill_commands = 'melee_damage_mitigation_1', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_02';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_03';
UPDATE skills SET skill_commands = 'forceRun1', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_04';
UPDATE skills SET skill_commands = 'melee_damage_mitigation_2', skill_mods = 'force_power_light=40,force_control_light=25,jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_05';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_06';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_07';
UPDATE skills SET skill_commands = 'ranged_damage_mitigation_2', skill_mods = 'force_power_light=80,force_control_light=45,jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_08';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_09';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_rank_10';
UPDATE skills SET skill_commands = 'healAllSelf2', skill_mods = 'force_power_light=100,force_control_light=60,jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_light_master';

-- Dark rank updates
UPDATE skills SET skill_commands = 'ranged_damage_mitigation_1', skill_mods = '', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_novice';
UPDATE skills SET skill_commands = 'forceMeditate', skill_mods = 'force_power_dark=10,force_control_dark=10,jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_01';
UPDATE skills SET skill_commands = 'melee_damage_mitigation_1', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_02';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_03';
UPDATE skills SET skill_commands = 'forceRun1', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_04';
UPDATE skills SET skill_commands = 'melee_damage_mitigation_2', skill_mods = 'force_power_dark=40,force_control_dark=25,jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_05';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_06';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_07';
UPDATE skills SET skill_commands = 'ranged_damage_mitigation_2', skill_mods = 'force_power_dark=80,force_control_dark=45,jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_08';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_09';
UPDATE skills SET skill_commands = '', skill_mods = 'jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_rank_10';
UPDATE skills SET skill_commands = 'forceLightningCone2', skill_mods = 'force_power_dark=100,force_control_dark=60,jedi_force_power_regen=1', skill_points_required = 0 WHERE skill_name = 'force_rank_dark_master';

COMMIT;

-- Post-apply verification
SELECT skill_name, skill_commands, skill_mods, skill_points_required
FROM skills
WHERE skill_name IN (
	'force_rank_light_novice',
	'force_rank_light_rank_01',
	'force_rank_light_rank_02',
	'force_rank_light_rank_03',
	'force_rank_light_rank_04',
	'force_rank_light_rank_05',
	'force_rank_light_rank_06',
	'force_rank_light_rank_07',
	'force_rank_light_rank_08',
	'force_rank_light_rank_09',
	'force_rank_light_rank_10',
	'force_rank_light_master',
	'force_rank_dark_novice',
	'force_rank_dark_rank_01',
	'force_rank_dark_rank_02',
	'force_rank_dark_rank_03',
	'force_rank_dark_rank_04',
	'force_rank_dark_rank_05',
	'force_rank_dark_rank_06',
	'force_rank_dark_rank_07',
	'force_rank_dark_rank_08',
	'force_rank_dark_rank_09',
	'force_rank_dark_rank_10',
	'force_rank_dark_master'
)
ORDER BY skill_name;
