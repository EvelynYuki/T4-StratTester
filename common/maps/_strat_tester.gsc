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
	init_dvar( "st_fixed_backspeed", 		"1", true ); // this does not require a restart but we need to put it somewhere

	// hud toggles
	init_dvar( "st_ingame_timers", 			"1" );
	init_dvar( "st_remaining_hud", 			"0" );
	init_dvar( "st_sph_hud", 				"0" );
	init_dvar( "st_zone_hud", 				"0" );

	// rounds
	init_dvar( "st_round_number", 			"100" );
	init_dvar( "st_round_start_delay", 		"5" );
	init_dvar( "st_insta_kill", 			"0" );

	// hud values
	SetDvar( "st_game_timer_value", 		"0:00" );
	SetDvar( "st_round_timer_value", 		"0:00" );
	SetDvar( "st_remaining_hud_value", 		"0" );
	SetDvar( "st_sph_hud_value", 			"0" );
	SetDvar( "st_zone_hud_value", 			"None" );

	// dvars that the menu uses
	SetDvar( "ui_has_power", map_has_power() );
	SetDvar( "ui_has_perks", map_has_perks() );
}

apply_setup()
{
	level endon( "end_game" );
	self endon( "disconnect" );

	// hud
	self thread game_timer_hud();
	self thread round_timer_hud();
	self thread remaining_hud();
	self thread sph_hud();
	self thread zone_hud();
	self thread backspeed_watcher();

	// properly calculate the dog health
	if ( level.script == "nazi_zombie_sumpf" || level.script == "nazi_zombie_factory" )
	{
		calculate_dog_health();
	}
	
	// give enough points to open the map
	self.score = 500000;
	if ( level.script == "nazi_zombie_factory" )
	{
		self.score = 650000;
	}

	open_doors_barriers = GetDvar( "st_open_doors_barriers" );
	if ( open_doors_barriers == "1" || open_doors_barriers == "3" )
	{
		level thread break_all_barriers();
	}

	if ( open_doors_barriers == "1" || open_doors_barriers == "2" )
	{
		self thread open_doors();
	}

	if ( GetDvar( "st_power" ) == "1" && map_has_power() )
	{
		level thread turn_on_power();
	}

	if ( GetDvar( "st_give_perks" ) == "1" )
	{
		self thread give_perks();
	}

	if ( GetDvar( "st_give_weapons" ) == "1" )
	{
		self thread give_weapons();
	}
}

backspeed_watcher()
{
	level endon( "end_game" );
	self endon( "disconnect" );

	if ( GetDvar( "st_fixed_backspeed" ) == "1" )
	{
		self SetClientDvars( "player_backSpeedScale", "1", "player_strafeSpeedScale", "1" );
	} 
	else
	{
		self SetClientDvars( "player_backSpeedScale", "0.7", "player_strafeSpeedScale", "0.8" );
	}

	level waittill( "st_fixed_backspeed_changed" );
	self thread backspeed_watcher();
}