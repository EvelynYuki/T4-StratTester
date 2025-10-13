#include maps\_utility; 
#include common_scripts\utility;
#include maps\_zombiemode_utility;

init_st_dvars()
{
	// requires a restart to take effect
	init_dvar( "st_open_doors_barriers", 	"1" );
	init_dvar( "st_power", 					"1" );
	init_dvar( "st_give_weapons", 			"1" );
	init_dvar( "st_give_perks", 			"1" );
	init_dvar( "st_fixed_backspeed", 		"1", true ); // this does not require a restart but we need to put it somewhere

	// hud toggles
	init_dvar( "st_total_timer_hud", 		"1" );
	init_dvar( "st_round_timer_hud", 		"1" );
	init_dvar( "st_remaining_hud", 			"0" );
	init_dvar( "st_sph_hud", 				"0" );
	init_dvar( "st_zone_hud", 				"0" );

	// round stuff
	init_dvar( "st_round_number", 			"100" );
	init_dvar( "st_round_start_delay", 		"5" );
	init_dvar( "st_insta_kill", 			"0" );

	// hud values
	SetDvar( "st_total_timer_value", 		"0:00" );
	SetDvar( "st_round_timer_value", 		"0:00" );
	SetDvar( "st_remaining_hud_value", 		"0" );
	SetDvar( "st_sph_hud_value", 			"0" );
	SetDvar( "st_zone_hud_value", 			"None" );

	// dvars that the menu uses
	SetDvar( "ui_has_power", maps\_strattester_util::map_has_power() );
	SetDvar( "ui_has_perks", maps\_strattester_util::map_has_perks() );
}

init_dvar( dvar, value, watch )
{
	if ( GetDvar( dvar ) == "" )
	{
		SetDvar( dvar, value );
	}

	if ( IsDefined( watch ) && watch == true )
	{
		level thread watch_dvar( dvar );
	}
}

watch_dvar( dvar )
{
	level endon( "end_game" );

	value = GetDvar( dvar );
	while ( true )
	{
		wait 0.05;

		if ( value == GetDvar( dvar ) )
		{
			continue;
		}

		level notify( dvar + "_changed" );
		value = GetDvar( dvar );
	}
}

on_player_spawn()
{
	level endon( "end_game" );
	self endon( "disconnect" );

	// hud
	self thread maps\_strattester_hud::total_timer_hud();
	self thread maps\_strattester_hud::round_timer_hud();
	self thread maps\_strattester_hud::remaining_hud();
	self thread maps\_strattester_hud::sph_hud();
	self thread maps\_strattester_hud::zone_hud();
	self thread backspeed_watcher();
	
	// give enough points to open the map
	self.score = 500000;
	if ( level.script == "nazi_zombie_factory" )
	{
		self.score = 650000;
	}

	open_doors_barriers = GetDvar( "st_open_doors_barriers" );
	if ( open_doors_barriers == "1" || open_doors_barriers == "3" )
	{
		level thread maps\_strattester_util::break_all_barriers();
	}

	if ( open_doors_barriers == "1" || open_doors_barriers == "2" )
	{
		self thread maps\_strattester_util::open_doors();
	}

	if ( GetDvar( "st_power" ) == "1" && maps\_strattester_util::map_has_power() )
	{
		level thread maps\_strattester_util::turn_on_power();
	}

	if ( GetDvar( "st_give_perks" ) == "1" )
	{
		self thread maps\_strattester_util::give_perks();
	}

	if ( GetDvar( "st_give_weapons" ) == "1" )
	{
		self thread maps\_strattester_util::give_weapons();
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

calculate_zombie_health()
{
	level endon( "end_game" );
	
	level.zombie_health = level.zombie_vars[ "zombie_health_start" ]; 

	if ( GetDvar( "st_insta_kill" ) == "1" )
	{
		return;
	}

	for ( i = 2; i <= level.round_number; i++ )
	{
		// After round 10, get exponentially harder
		if ( i >= 10 )
		{
			level.zombie_health += Int( level.zombie_health * level.zombie_vars[ "zombie_health_increase_percent" ] ); 
		}
		else
		{
			level.zombie_health = Int( level.zombie_health + level.zombie_vars[ "zombie_health_increase" ] ); 
		}
	}

	if ( level.zombie_health <= 0 )
	{
		level.zombie_health = level.zombie_vars[ "zombie_health_start" ]; 
	}
}

calculate_zombie_speed()
{
	level endon( "end_game" );

	level.zombie_vars[ "zombie_spawn_delay" ] = 2;
	level.zombie_move_speed = 1;

	for ( i = 1; i < level.round_number; i++ )
	{
		if ( level.zombie_vars[ "zombie_spawn_delay" ] > .08 )
		{
			level.zombie_vars[ "zombie_spawn_delay" ] = level.zombie_vars[ "zombie_spawn_delay" ] * .95;
		}			
		else if ( level.zombie_vars[ "zombie_spawn_delay" ] < .08 )
		{
			level.zombie_vars[ "zombie_spawn_delay" ] = .08;
		}

		level.zombie_move_speed = i * 8;
	}
}


round_pause( delay )
{
	level endon( "end_game" );

	if ( !IsDefined( delay ) )
	{
		delay = 30;
	}

	level.countdown_hud = NewHudElem();
	level.countdown_hud.horzAlign = "center";
	level.countdown_hud.vertAlign = "top";
	level.countdown_hud.color = ( 1, 1, 1 );
	level.countdown_hud.fontscale = 32;
	level.countdown_hud.alpha = 1;
	level.countdown_hud SetValue( delay );
	level.countdown_hud FadeOverTime( 2 );
	wait 2.0;

	level.countdown_hud.color = ( 0.21, 0, 0 );
	level.countdown_hud FadeOverTime( 3 );
	wait 3;

	while ( delay >= 1 )
	{
		wait 1;
		delay--;
		level.countdown_hud SetValue( delay );
	}

	level.countdown_hud FadeOverTime( 1 );
	level.countdown_hud.color = ( 1, 1, 1 );
	level.countdown_hud.alpha = 0;
	wait 1;

	level.countdown_hud destroy_hud();
}