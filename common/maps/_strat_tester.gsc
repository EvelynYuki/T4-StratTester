#include maps\_utility; 
#include common_scripts\utility;
#include maps\_zombiemode_utility;
#include maps\_strat_tester_util;
#include maps\_strat_tester_hud;

init_dvars()
{
	// requires a restart to take effect
	init_dvar( "st_open_doors_barriers", 	"1" );
	init_dvar( "st_power", 					"1" );
	init_dvar( "st_give_weapons", 			"1" );
	init_dvar( "st_give_perks", 			"1" );
	init_dvar( "st_fixed_backspeed", 		"1" );
	init_dvar( "st_spawn_location", 		"jugg_side" );

	// round
	init_dvar( "st_round_number", 			"100" );
	init_dvar( "st_round_start_delay", 		"5" );
	init_dvar( "st_insta_kill", 			"0" );

	// hud
	init_dvar( "st_ingame_timers", 			"1" );
	init_dvar( "st_remaining_hud", 			"0" );
	init_dvar( "st_sph_hud", 				"0" );
	init_dvar( "st_zone_hud", 				"0" );
	init_dvar( "st_health_hud", 			"1" );
	
	SetDvar( "st_game_timer_value", 		"0:00" );
	SetDvar( "st_round_timer_value", 		"0:00" );
	SetDvar( "st_remaining_hud_value", 		"0" );
	SetDvar( "st_sph_hud_value", 			"0" );
	SetDvar( "st_hud_health_bar_width", 	"100" );
	SetDvar( "st_hud_health_bar_value", 	"100" );
	SetDvar( "st_zone_hud_value", 			"None" );

	// disable anticheat dvars, not needed on strat tester
	SetDvar( "cg_flashScriptHashes", "0" );
	SetDvar( "cg_drawIdentifier", "0" );
}

apply_setup()
{
	level endon( "intermission" );
	self endon( "disconnect" );

	self setup();

	if ( IsDefined( level.st_init ) )
	{
		return;
	}

	self hud();
	self doors();

	level.st_init = true;
}

hud()
{
	self thread game_timer_hud();
	self thread round_timer_hud();
	self thread remaining_hud();
	self thread sph_hud();
	self thread zone_hud();
	self thread health_bar_hud();
	self thread backspeed_watcher();
}

setup()
{
	// points
	self.score = 500000;
	if ( level.script == "nazi_zombie_factory" )
	{
		self.score = 650000;
	}
	
	// perks
	if ( GetDvar( "st_give_perks" ) == "1" )
	{
		self thread give_perks();
	}

	// weapons
	if ( GetDvar( "st_give_weapons" ) == "1" )
	{
		self thread give_weapons();
	}
}

doors()
{
	open_doors_barriers = GetDvar( "st_open_doors_barriers" );

	// barriers
	if ( open_doors_barriers == "1" || open_doors_barriers == "3" )
	{
		level thread break_all_barriers();
	}

	// doors
	if ( open_doors_barriers == "1" || open_doors_barriers == "2" )
	{
		self thread open_doors();
	}
	
	// power
	if ( GetDvar( "st_power" ) == "1" && map_has_power() )
	{
		level thread turn_on_power();
	}
}

backspeed_watcher()
{
	level endon( "intermission" );
	self endon( "disconnect" );

	if ( GetDvar( "st_fixed_backspeed" ) == "1" )
	{
		SetDvar( "player_backSpeedScale", "1" );
		SetDvar( "player_strafeSpeedScale", "1" );
	} 
	else
	{
		SetDvar( "player_backSpeedScale", "0.7" );
		SetDvar( "player_strafeSpeedScale", "0.8" );
	}
}